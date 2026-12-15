extends Node
## Multijugador LAN (autoload "Red").
## - Crea una sala (servidor ENet) o se une a una (cliente).
## - Anuncia la sala en la red local y encuentra las salas de otras PCs
##   (broadcast UDP), así no hace falta escribir la IP.
## - Pasa los mensajes del juego entre las dos PCs: cursor y personaje en la
##   selección, y los botones de cada frame durante la pelea.
## El que crea la sala es siempre el J1 (izquierda) y el que se une, el J2.

signal salas_cambiaron
## Las dos PCs se conectaron y se saludaron (pasa en las dos).
signal conectado
## No se pudo crear la sala o conectarse (todavía no había partida).
signal fallo(motivo: String)
## Se cortó la conexión con el rival (ya estaban conectados).
signal desconectado(motivo: String)
signal cursor_rival(idx: int)
## El rival eligió personaje (-1 = volvió a elegir).
signal eleccion_rival(idx: int)
## El host arranca la pelea con estos personajes (índices de la selección).
signal empezar(idx_j1: int, idx_j2: int)

const PUERTO := 7777
const PUERTO_DESCUBRIR := 7778
## Las dos PCs tienen que tener la misma versión (si no, la pelea se desincroniza).
## Cambiar este texto cada vez que se toquen números de personajes o reglas.
const VERSION := "beta1-lan1"
const JUEGO := "TecnoBrawl2"
const SEGUNDOS_CONECTAR := 5.0
const MS_SALA_VIEJA := 3500

enum Modo { NADA, HOST_ESPERANDO, CONECTANDO, CONECTADO }

var modo: Modo = Modo.NADA
var es_host := false
var nombre_local := ""
var nombre_rival := ""
var nombre_sala := ""
## Salas encontradas: ip -> {nombre, puerto, version, visto}
var salas := {}

## Lo que manda el rival durante la pelea. Se guarda acá (y no en la Pelea)
## porque puede llegar antes de que la pelea exista en esta PC.
var inputs_rival := {}   # frame -> bits
var hashes_rival := {}   # frame -> hash del estado (para detectar desincronización)

var _peer: ENetMultiplayerPeer
var _anuncio: PacketPeerUDP
var _escucha: PacketPeerUDP
var _t_anuncio := 0.0
var _t_conectar := 0.0
var _id_rival := 0
var _motivo_rechazo := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	nombre_local = OS.get_environment("USERNAME")
	if nombre_local == "":
		nombre_local = OS.get_environment("USER")
	if nombre_local == "":
		nombre_local = "Jugador"
	nombre_local = nombre_local.left(14)
	multiplayer.peer_connected.connect(_al_conectarse_peer)
	multiplayer.peer_disconnected.connect(_al_irse_peer)
	multiplayer.connected_to_server.connect(_al_conectar_servidor)
	multiplayer.connection_failed.connect(_al_fallar_conexion)
	multiplayer.server_disconnected.connect(_al_caer_servidor)


func esta_conectado() -> bool:
	return modo == Modo.CONECTADO


## 1 si sos el host (J1), 2 si te uniste (J2).
func lado_local() -> int:
	return 1 if es_host else 2


func nombre_jugador(j: int) -> String:
	return nombre_local if j == lado_local() else nombre_rival


## IPs de esta PC en la red local (para mostrarlas en la sala).
func ips_locales() -> PackedStringArray:
	var res := PackedStringArray()
	for ip: String in IP.get_local_addresses():
		if ip.count(".") == 3 and not ip.begins_with("127.") and not ip.begins_with("169.254."):
			res.append(ip)
	return res


# ------------------------------------------------------------------ sala

func crear_sala(nombre: String) -> bool:
	salir()
	nombre_sala = nombre.strip_edges()
	if nombre_sala == "":
		nombre_sala = "Sala de %s" % nombre_local
	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_server(PUERTO, 1)  # 1 solo rival
	if err != OK:
		_peer = null
		fallo.emit("No se pudo crear la sala (¿ya hay un Tecno Brawl con sala abierta en esta PC?).")
		return false
	multiplayer.multiplayer_peer = _peer
	es_host = true
	modo = Modo.HOST_ESPERANDO
	_anuncio = PacketPeerUDP.new()
	_anuncio.set_broadcast_enabled(true)
	_anuncio.set_dest_address("255.255.255.255", PUERTO_DESCUBRIR)
	_t_anuncio = 0.0
	return true


func unirse(ip: String, puerto := PUERTO) -> void:
	salir()
	parar_busqueda()
	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_client(ip, puerto)
	if err != OK:
		_peer = null
		fallo.emit("No se pudo conectar a %s." % ip)
		return
	multiplayer.multiplayer_peer = _peer
	es_host = false
	modo = Modo.CONECTANDO
	_t_conectar = SEGUNDOS_CONECTAR


## Corta todo (sala, conexión, anuncio). El rival se entera y vuelve al menú LAN.
func salir() -> void:
	modo = Modo.NADA  # primero, así los avisos de ENet al cerrar se ignoran
	_cerrar_anuncio()
	if _peer:
		_peer.close()
		_peer = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	es_host = false
	nombre_rival = ""
	_id_rival = 0
	_motivo_rechazo = ""
	limpiar_partida()


func limpiar_partida() -> void:
	inputs_rival.clear()
	hashes_rival.clear()


func _cerrar_anuncio() -> void:
	if _anuncio:
		_anuncio.close()
		_anuncio = null


# ------------------------------------------------------------------ buscar salas

## Empieza a escuchar los anuncios de las salas de la red. False si no se pudo
## (por ejemplo, otro Tecno Brawl de esta misma PC ya está escuchando).
func empezar_busqueda() -> bool:
	if _escucha:
		return true
	salas.clear()
	_escucha = PacketPeerUDP.new()
	if _escucha.bind(PUERTO_DESCUBRIR) != OK:
		_escucha = null
		return false
	return true


func parar_busqueda() -> void:
	if _escucha:
		_escucha.close()
		_escucha = null
	salas.clear()


func _process(delta: float) -> void:
	# Host esperando: avisa "acá hay una sala" una vez por segundo.
	if _anuncio and modo == Modo.HOST_ESPERANDO:
		_t_anuncio -= delta
		if _t_anuncio <= 0.0:
			_t_anuncio = 1.0
			var msg := JSON.stringify({"juego": JUEGO, "version": VERSION, "nombre": nombre_sala, "puerto": PUERTO})
			_anuncio.put_packet(msg.to_utf8_buffer())

	if _escucha:
		var cambio := false
		while _escucha.get_available_packet_count() > 0:
			var datos := _escucha.get_packet()
			var ip := _escucha.get_packet_ip()
			var d: Variant = JSON.parse_string(datos.get_string_from_utf8())
			if typeof(d) != TYPE_DICTIONARY or d.get("juego", "") != JUEGO:
				continue
			var nombre := str(d.get("nombre", "Sala"))
			if not salas.has(ip) or salas[ip].nombre != nombre:
				cambio = true
			salas[ip] = {
				"nombre": nombre, "puerto": int(d.get("puerto", PUERTO)),
				"version": str(d.get("version", "")), "visto": Time.get_ticks_msec(),
			}
		var ahora := Time.get_ticks_msec()
		for ip: String in salas.keys():
			if ahora - int(salas[ip].visto) > MS_SALA_VIEJA:
				salas.erase(ip)
				cambio = true
		if cambio:
			salas_cambiaron.emit()

	if modo == Modo.CONECTANDO:
		_t_conectar -= delta
		if _t_conectar <= 0.0:
			salir()
			fallo.emit("No respondió nadie en esa IP. ¿La otra PC creó la sala? ¿Están en la misma red?")


# ------------------------------------------------------------------ conexión

func _al_conectarse_peer(id: int) -> void:
	if es_host and modo == Modo.HOST_ESPERANDO:
		_id_rival = id  # espera el saludo (_hola) para darlo por conectado
		_acortar_timeout(id)


func _al_conectar_servidor() -> void:
	if modo != Modo.CONECTANDO:
		return
	_id_rival = 1
	_acortar_timeout(1)
	_hola.rpc_id(1, nombre_local, VERSION)


## Si la otra PC se cuelga o se apaga, que se note en unos segundos (no 30).
func _acortar_timeout(id: int) -> void:
	if _peer:
		var p := _peer.get_peer(id)
		if p:
			p.set_timeout(32, 3000, 6000)


@rpc("any_peer", "call_remote", "reliable")
func _hola(nombre: String, version: String) -> void:
	if not es_host or modo != Modo.HOST_ESPERANDO:
		return
	var id := multiplayer.get_remote_sender_id()
	if version != VERSION:
		_rechazo.rpc_id(id, "La otra PC tiene otra versión del juego (%s / %s). Tienen que tener la misma." % [version, VERSION])
		get_tree().create_timer(0.5).timeout.connect(func() -> void:
			if _peer and modo == Modo.HOST_ESPERANDO:
				_peer.disconnect_peer(id))
		return
	_id_rival = id
	nombre_rival = nombre.left(14)
	modo = Modo.CONECTADO
	_cerrar_anuncio()
	_peer.refuse_new_connections = true
	_bienvenida.rpc_id(id, nombre_local)
	conectado.emit()


@rpc("any_peer", "call_remote", "reliable")
func _bienvenida(nombre_host: String) -> void:
	if es_host or modo != Modo.CONECTANDO:
		return
	nombre_rival = nombre_host.left(14)
	modo = Modo.CONECTADO
	conectado.emit()


@rpc("any_peer", "call_remote", "reliable")
func _rechazo(motivo: String) -> void:
	_motivo_rechazo = motivo


func _al_irse_peer(id: int) -> void:
	if es_host and modo == Modo.CONECTADO and id == _id_rival:
		_perder("El rival se desconectó.")


func _al_caer_servidor() -> void:
	if modo == Modo.CONECTADO:
		_perder("Se cerró la sala (el host salió o se cortó la red).")
	elif modo == Modo.CONECTANDO:
		var m := _motivo_rechazo if _motivo_rechazo != "" else "La sala no aceptó la conexión."
		salir()
		fallo.emit(m)


func _al_fallar_conexion() -> void:
	if modo == Modo.CONECTANDO:
		salir()
		fallo.emit("No se pudo conectar a esa IP.")


func _perder(motivo: String) -> void:
	salir()
	desconectado.emit(motivo)


# ------------------------------------------------------------------ mensajes del juego

func enviar_cursor(idx: int) -> void:
	if esta_conectado():
		_cursor.rpc(idx)


func enviar_eleccion(idx: int) -> void:
	if esta_conectado():
		_eleccion.rpc(idx)


func enviar_empezar(idx_j1: int, idx_j2: int) -> void:
	if esta_conectado() and es_host:
		limpiar_partida()
		_empezar.rpc(idx_j1, idx_j2)


func enviar_input(frame: int, bits: int) -> void:
	if esta_conectado():
		_recibir_input.rpc(frame, bits)


func enviar_hash(frame: int, h: int) -> void:
	if esta_conectado():
		_recibir_hash.rpc(frame, h)


@rpc("any_peer", "call_remote", "reliable")
func _cursor(idx: int) -> void:
	cursor_rival.emit(idx)


@rpc("any_peer", "call_remote", "reliable")
func _eleccion(idx: int) -> void:
	eleccion_rival.emit(idx)


@rpc("any_peer", "call_remote", "reliable")
func _empezar(idx_j1: int, idx_j2: int) -> void:
	limpiar_partida()
	empezar.emit(idx_j1, idx_j2)


# Todo va por el mismo canal y en orden: los inputs de la pelea siempre llegan
# después del "_empezar" que limpia los de la partida anterior.
@rpc("any_peer", "call_remote", "reliable")
func _recibir_input(frame: int, bits: int) -> void:
	inputs_rival[frame] = bits


@rpc("any_peer", "call_remote", "reliable")
func _recibir_hash(frame: int, h: int) -> void:
	hashes_rival[frame] = h
