class_name Pelea
extends Node2D
## Maneja una partida: rounds, tiempo, golpes, hitstop, ulti y pausa.

signal volver_al_menu
## Modo Torre: terminó la pelea (true si ganó el J1).
signal torre_terminada(gano: bool)

## ENTRADA: al empezar el combate cada uno entra caminando desde su esquina.
enum EstadoPelea { INTRO, PELEA, FIN_ROUND, FIN_PARTIDA, ENTRADA }

## Dónde arranca cada round cada uno, desde dónde entra (afuera de la pantalla)
## y cuántos frames tarda en llegar (60 = 1 segundo).
const LUGAR_INICIAL: Array[float] = [420.0, 860.0]
const ESQUINA: Array[float] = [210.0, 1070.0]
const ENTRADA_FRAMES := 80

## Cámara: muestra el mundo al doble y sigue a los dos luchadores (con el fondo).
## Es solo dibujo: daños, alcances y velocidades no cambian.
const ZOOM := 2.0
## Altura de la pantalla donde apoyan los pies (0 = arriba, 720 = abajo).
const PIES_PANTALLA := 640.0
## Lo máximo que se pueden separar, para que entren los dos en la pantalla.
const SEPARACION_MAX := 530.0
## Con un salto la cámara sube hasta esto (en unidades del mundo).
const CAMARA_SUBE := 35.0

const LIMITE_IZQ := 40.0
const LIMITE_DER := 1240.0
const ROUNDS_PARA_GANAR := 2
const TIEMPO_ROUND := 99
const OPCIONES_PAUSA: Array[String] = ["Continuar", "Controles", "Reiniciar pelea", "Volver al menú"]
## Modo Torre: en vez de "Volver al menú" se abandona la torre.
const OPCIONES_PAUSA_TORRE: Array[String] = ["Continuar", "Controles", "Reiniciar pelea", "Abandonar capítulo"]
## Online el menú no frena la pelea (el rival sigue jugando).
const OPCIONES_MENU_ONLINE: Array[String] = ["Continuar", "Controles", "Salir de la partida"]

## Personajes elegidos en la selección. Si vienen vacíos, se usa el Genérico.
var datos_p1: CharacterData
var datos_p2: CharacterData

## Contra la CPU: -1 = bot quieto (práctica); si no, ControladorBot.Nivel.
var dificultad := -1
## Modo Torre: al terminar no hay revancha, se vuelve a la torre.
var modo_torre := false
var _torre_avisada := false

## Online (LAN): las dos PCs simulan la misma pelea a la par (ver Lockstep).
var online := false
var sync: Lockstep
## Frames de pelea simulados (igual en las dos PCs; no usar Engine.get_physics_frames()).
var frame_sim := 0
## Frames seguidos esperando los botones del rival (si son muchos se avisa en pantalla).
var esperando_frames := 0
var revancha: Array[bool] = [false, false]
var desincronizado := false
var saliendo := false
var _hashes := {}
var opciones_pausa: Array[String] = OPCIONES_PAUSA

var mundo: Node2D
## Fondo de esta pelea (índice en Escenario.FONDOS; -1 = al azar).
var fondo := -1
## Centro de la cámara (x del mundo), cuánto subió y el temblor de este frame.
var camara_x := 640.0
var camara_sube := 0.0
var temblor := Vector2.ZERO
var efectos: CapaEfectos
var hud: Hud
var luchadores: Array[Luchador] = []
var proyectiles: Array[Proyectil] = []
## Tiradas de proyectiles: número de la última y cuántos pegaron de cada una.
var tirada_sig := 0
var golpes_tirada := {}
## Ayudantes invocados (Lore de Adrian).
var invocaciones: Array[Lore] = []

var estado: EstadoPelea = EstadoPelea.INTRO
var frames_estado := 0
var round_num := 1
var victorias: Array[int] = [0, 0]
var tiempo := TIEMPO_ROUND
var frames_tiempo := 0

var hitstop := 0
## Quién ganó el round que terminó: 1, 2 o 0 (empate). Para el anunciador.
var ganador_round := 0
var super_freeze := 0
var ulti_de: Luchador
var temblor_frames := 0
var temblor_fuerza := 0.0

var mensaje := ""
var submensaje := ""
var mensaje_frames := 0
var combos: Array[Dictionary] = [{"n": 0, "frames": 0}, {"n": 0, "frames": 0}]

var pausado := false
var opcion_pausa := 0
var controles: PantallaControles
var viendo_controles := false
var mostrar_cajas := false

## Corte de pantalla (ulti de Katana): un ColorRect con un shader que parte la
## imagen del mundo a la mitad por una línea horizontal.
const SHADER_CORTE := """
shader_type canvas_item;
uniform sampler2D pantalla : hint_screen_texture, filter_linear;
uniform float corte_y = 0.5;
uniform float desplaz = 0.0;
uniform float brillo = 0.0;
void fragment() {
	vec2 uv = SCREEN_UV;
	float d = uv.y - corte_y;
	vec4 c = texture(pantalla, uv + vec2(d < 0.0 ? desplaz : -desplaz * 0.5, 0.0));
	float linea = 1.0 - smoothstep(0.0, 0.004 + brillo * 0.01, abs(d));
	COLOR = mix(c, vec4(1.0), linea * brillo);
}
"""
const CORTE_DURACION := 50
## Cuánto se corre por frame el que cae encima del otro.
const EMPUJE_AIRE_MAX := 7.0
var corte: ColorRect
var corte_frames := 0


func _ready() -> void:
	mundo = Node2D.new()
	add_child(mundo)
	# El fondo sale al azar en cada pelea. Online depende de los personajes, así
	# las dos PCs ven el mismo.
	if fondo < 0:
		fondo = Escenario.al_azar()
		if online:
			fondo = posmod(hash(datos_p1.nombre + datos_p2.nombre), Escenario.FONDOS.size())
	mundo.add_child(Escenario.new(fondo))
	mundo.scale = Vector2(ZOOM, ZOOM)

	if datos_p1 == null:
		datos_p1 = PersonajeGenerico.crear()
	if datos_p2 == null:
		datos_p2 = PersonajeGenerico.crear()
	# Para jugar 2 jugadores en la misma PC alcanza con cambiar el del J2 por ControladorJugador.new(2).
	var c1: Controlador = ControladorJugador.new(1)
	var c2: Controlador = ControladorBotQuieto.new()
	if dificultad >= 0:
		c2 = ControladorBot.new(dificultad)
	if online:
		c1 = ControladorRed.new()
		c2 = ControladorRed.new()
		sync = Lockstep.new(Red.lado_local())
		opciones_pausa = OPCIONES_MENU_ONLINE
	elif modo_torre:
		opciones_pausa = OPCIONES_PAUSA_TORRE
	var p1 := Luchador.new()
	p1.configurar(datos_p1, 1, c1)
	var p2 := Luchador.new()
	p2.configurar(datos_p2, 2, c2)
	if c2 is ControladorBot:
		(c2 as ControladorBot).yo = p2
	p1.rival = p2
	p2.rival = p1
	p1.pelea = self
	p2.pelea = self
	mundo.add_child(p2)
	mundo.add_child(p1)
	luchadores.append(p1)
	luchadores.append(p2)

	Sonido.musica("pelea")
	efectos = CapaEfectos.new()
	efectos.pelea = self
	mundo.add_child(efectos)

	# El corte va dentro del mundo: al usarlo se pone entre el rival y el que
	# tira la ulti, así parte al rival y al escenario pero no a él.
	corte = ColorRect.new()
	corte.position = Vector2(-60, -60)
	corte.size = Vector2(1400, 840)
	corte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER_CORTE
	var mat := ShaderMaterial.new()
	mat.shader = sh
	corte.material = mat
	corte.visible = false
	mundo.add_child(corte)

	var capa := CanvasLayer.new()
	add_child(capa)
	hud = Hud.new()
	hud.pelea = self
	capa.add_child(hud)
	controles = PantallaControles.new()
	controles.visible = false
	capa.add_child(controles)

	_empezar_partida()


func nombre_jugador(j: int) -> String:
	if online:
		return Red.nombre_jugador(j)
	if j == 1:
		return "J1"
	var c := luchadores[1].controlador
	if modo_torre:
		return "CPU"  # en la torre la dificultad es interna
	if c is ControladorBot:
		return "CPU %s" % ControladorBot.NOMBRES[(c as ControladorBot).nivel].to_upper()
	return "BOT" if c is ControladorBotQuieto else "J2"


# ------------------------------------------------------------------ flujo

func _empezar_partida() -> void:
	victorias[0] = 0
	victorias[1] = 0
	round_num = 1
	revancha = [false, false]
	for l in luchadores:
		l.medidor = 0.0
	_empezar_round()


func _empezar_round() -> void:
	luchadores[0].reiniciar(LUGAR_INICIAL[0], 1)
	luchadores[1].reiniciar(LUGAR_INICIAL[1], -1)
	for l in luchadores:
		if l.controlador:
			l.controlador.reiniciar()
	for p in proyectiles:
		p.queue_free()
	proyectiles.clear()
	for inv in invocaciones:
		inv.queue_free()
	invocaciones.clear()
	tiempo = TIEMPO_ROUND
	frames_tiempo = 0
	hitstop = 0
	super_freeze = 0
	for c in combos:
		c.n = 0
		c.frames = 0
	_habilitar_input(false)
	camara_x = 640.0
	camara_sube = 0.0
	if round_num == 1:
		# Solo al empezar el combate; los otros rounds arrancan en el lugar.
		_mostrar_mensaje("", "", 0)
		_cambiar_estado(EstadoPelea.ENTRADA)
		_tick_entrada()
	else:
		_anunciar_round()


## Entran caminando; al llegar a su lugar arranca la cuenta ("ROUND 1... ¡PELEA!").
func _tick_entrada() -> void:
	var t := minf(1.0, float(frames_estado) / ENTRADA_FRAMES)
	for i in luchadores.size():
		luchadores[i].entrar_caminando(lerpf(ESQUINA[i], LUGAR_INICIAL[i], t), t >= 1.0)
	if t >= 1.0:
		_anunciar_round()


func _anunciar_round() -> void:
	_cambiar_estado(EstadoPelea.INTRO)
	var ultimo := victorias[0] == ROUNDS_PARA_GANAR - 1 and victorias[1] == ROUNDS_PARA_GANAR - 1
	_mostrar_mensaje("ROUND FINAL" if ultimo else "ROUND %d" % round_num, "", 65)
	Sonido.tocar("voz_round_final" if ultimo else "voz_round_%d" % clampi(round_num, 1, 3))


func _cambiar_estado(e: EstadoPelea) -> void:
	estado = e
	frames_estado = 0


func _habilitar_input(si: bool) -> void:
	for l in luchadores:
		l.input_habilitado = si


func _mostrar_mensaje(t: String, sub := "", frames := 90) -> void:
	mensaje = t
	submensaje = sub
	mensaje_frames = frames


# ------------------------------------------------------------------ loop

func _physics_process(_delta: float) -> void:
	if Debug.ACTIVO and Input.is_action_just_pressed("debug_cajas"):
		mostrar_cajas = not mostrar_cajas
		efectos.queue_redraw()
	if online:
		_physics_online()
		return

	if pausado:
		_tick_pausa()
		hud.queue_redraw()
		return
	if Input.is_action_just_pressed("pausa"):
		if estado == EstadoPelea.FIN_PARTIDA:
			if modo_torre:
				_terminar_torre()
			else:
				volver_al_menu.emit()
		else:
			pausado = true
			opcion_pausa = 0
			Sonido.tocar("menu_abrir")
			hud.queue_redraw()
		return
	_paso()


## Online: Esc abre un menú pero la pelea NO se frena (el otro sigue jugando).
## Mientras el menú está abierto tu luchador no recibe botones.
func _physics_online() -> void:
	if saliendo:
		return
	var en_menu := pausado
	if pausado:
		_tick_pausa()
		if saliendo:
			return
	elif Input.is_action_just_pressed("pausa"):
		pausado = true
		opcion_pausa = 0
		Sonido.tocar("menu_abrir")
	sync.muestrear(en_menu or pausado)
	if not sync.listo():
		esperando_frames += 1
		hud.queue_redraw()
		return
	esperando_frames = 0
	var inputs := sync.inputs()
	(luchadores[0].controlador as ControladorRed).actual = inputs[0]
	(luchadores[1].controlador as ControladorRed).actual = inputs[1]
	_paso()
	_chequear_sincronia()
	sync.avanzar()


## Un frame de pelea. Todo lo que pasa acá tiene que dar igual en las dos PCs
## (online): nada de azar ni de leer el teclado directo.
func _paso() -> void:
	frame_sim += 1
	efectos.tick()
	_tick_temblor()
	_mover_camara()
	_tick_corte()
	if mensaje_frames > 0:
		mensaje_frames -= 1
	for c in combos:
		if c.frames > 0:
			c.frames -= 1

	for l in luchadores:
		l.leer_input()

	if super_freeze > 0:
		super_freeze -= 1
		hud.queue_redraw()
		return
	if hitstop > 0:
		hitstop -= 1
		hud.queue_redraw()
		return

	frames_estado += 1
	match estado:
		EstadoPelea.ENTRADA:
			_tick_entrada()
			hud.queue_redraw()
			return  # todavía no hay combate: nadie se puede mover ni pegar
		EstadoPelea.INTRO:
			if frames_estado == 70:
				_mostrar_mensaje("¡PELEA!", "", 40)
				Sonido.tocar("voz_pelea")
			if frames_estado >= 85:
				_habilitar_input(true)
				_cambiar_estado(EstadoPelea.PELEA)
		EstadoPelea.PELEA:
			_tick_tiempo()
		EstadoPelea.FIN_ROUND:
			if frames_estado == 45:
				_anunciar_ganador_round()
			if frames_estado >= 210:  # 1 segundo más de espera entre rounds
				_siguiente_round()
		EstadoPelea.FIN_PARTIDA:
			if modo_torre:
				if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("p1_pina"):
					_terminar_torre()
			elif _quieren_revancha():
				_empezar_partida()
				return

	_tick_combate()
	hud.queue_redraw()


func _tick_combate() -> void:
	var antes: Array[float] = [luchadores[0].position.x, luchadores[1].position.x]
	for l in luchadores:
		l.tick()
	for p in proyectiles:
		p.tick()
	for inv in invocaciones.duplicate():
		inv.tick()
		if not inv.vivo:
			invocaciones.erase(inv)
			inv.queue_free()
	for l in luchadores:
		l.bloqueo_recien = false  # los dos ya lo pudieron leer en este frame
	_chequear_golpes()
	_chequear_proyectiles()
	_resolver_empuje()
	_limitar_separacion(antes)
	_chequear_ko()


func _tick_tiempo() -> void:
	if luchadores[0].relato_t > 0 or luchadores[1].relato_t > 0:
		return  # durante el "Storytime" de Mateo el reloj espera
	frames_tiempo += 1
	if frames_tiempo < 60:
		return
	frames_tiempo = 0
	tiempo -= 1
	if tiempo > 0:
		return
	tiempo = 0
	var p1 := luchadores[0]
	var p2 := luchadores[1]
	var pct1 := p1.vida / p1.datos.vida_maxima
	var pct2 := p2.vida / p2.datos.vida_maxima
	if pct1 >= pct2:
		victorias[0] += 1
	if pct2 >= pct1:
		victorias[1] += 1
	ganador_round = 0
	if pct1 > pct2:
		p1.festejar()
		ganador_round = 1
	elif pct2 > pct1:
		p2.festejar()
		ganador_round = 2
	Sonido.tocar("voz_tiempo")
	_terminar_round("¡TIEMPO!")


func _chequear_ko() -> void:
	if estado != EstadoPelea.PELEA:
		return
	var ko1 := luchadores[0].vida <= 0.0
	var ko2 := luchadores[1].vida <= 0.0
	if not ko1 and not ko2:
		return
	if ko2:
		victorias[0] += 1
	if ko1:
		victorias[1] += 1
	ganador_round = 0
	if ko2 and not ko1:
		luchadores[0].festejar()
		ganador_round = 1
	elif ko1 and not ko2:
		luchadores[1].festejar()
		ganador_round = 2
	temblar(16, 10.0)
	hitstop = 30
	Sonido.tocar("ko", 0.8)
	_terminar_round("K.O.")


func _terminar_round(texto: String) -> void:
	_habilitar_input(false)
	_cambiar_estado(EstadoPelea.FIN_ROUND)
	_mostrar_mensaje(texto, "", 120)


## El anunciador dice quién ganó el round ("Player 1... Winner!").
## Si ganó sin recibir daño: "Flawless victory!".
## En pantalla también sale quién ganó, como el cartel de "ROUND 1".
func _anunciar_ganador_round() -> void:
	if ganador_round == 0:
		Sonido.tocar("voz_empate_round")
		_mostrar_mensaje("¡EMPATE!", "", 150)
		return
	var g := luchadores[ganador_round - 1]
	var nombre := g.datos.nombre.to_upper()
	if g.vida >= g.datos.vida_maxima:
		Sonido.tocar("voz_perfecto")
		_mostrar_mensaje("¡VICTORIA PERFECTA!", "Gana %s (%s)" % [nombre, nombre_jugador(ganador_round)], 150)
	else:
		Sonido.secuencia(["voz_jugador_%d" % ganador_round, "voz_ganador"])
		_mostrar_mensaje("¡GANA %s!" % nombre, nombre_jugador(ganador_round), 150)


func _siguiente_round() -> void:
	var gana1 := victorias[0] >= ROUNDS_PARA_GANAR
	var gana2 := victorias[1] >= ROUNDS_PARA_GANAR
	if gana1 or gana2:
		_cambiar_estado(EstadoPelea.FIN_PARTIDA)
		var titulo := "¡EMPATE!"
		if gana1 and not gana2:
			titulo = "¡GANA %s!" % nombre_jugador(1)
		elif gana2 and not gana1:
			titulo = "¡GANA %s!" % nombre_jugador(2)
		var sub := "A o Enter: revancha    ·    Esc: menú" if online else "Enter: revancha    ·    Esc: menú"
		if modo_torre:
			sub = "A o Enter: continuar"
		_mostrar_mensaje(titulo, sub, 999999)
		# Desde el punto de vista de quien juega en esta PC
		var yo := Red.lado_local() if online else 1
		var gane := (gana1 and not gana2 and yo == 1) or (gana2 and not gana1 and yo == 2)
		var perdi := (gana1 and not gana2 and yo == 2) or (gana2 and not gana1 and yo == 1)
		if gane:
			Sonido.tocar("voz_ganaste")
		elif perdi:
			Sonido.tocar("voz_perdiste")
		else:
			Sonido.tocar("voz_empate")
		return
	round_num += 1
	_empezar_round()


# ------------------------------------------------------------------ golpes

func _chequear_golpes() -> void:
	for atacante in luchadores:
		if not (atacante.en_activo() and atacante.golpe_disponible):
			continue
		var a := atacante.ataque_golpe()  # en un combo, el golpe que toca ahora
		var defensor := atacante.rival
		if a.es_agarre and not defensor.puede_ser_agarrado():
			continue
		var hb := atacante.hitbox_mundo()
		if not hb.has_area():
			continue  # ataques que no pegan (moonwalk)
		# Combo (ulti de Elias): si el primer golpe conectó, el resto entra seguro.
		if atacante.ataque_actual.secuencia.size() > 0 and atacante.sec_conecto and defensor.estado != Luchador.Estado.KO:
			defensor.position.x = atacante.position.x + atacante.mirando * 75.0
			atacante.golpe_conectado()
			_resolver_golpe(atacante, defensor, a, defensor.position + Vector2(0, -120), atacante.mirando)
			continue
		for caja in defensor.hurtboxes():
			if hb.intersects(caja):
				atacante.golpe_conectado()
				var pego := _resolver_golpe(atacante, defensor, a, hb.intersection(caja).get_center(), atacante.mirando)
				if pego and atacante.ataque_actual.secuencia.size() > 0:
					atacante.sec_conecto = true
				break


## JOIN de Mr. Increíble: si la primera columna pegó y el rival, todavía aturdido,
## choca contra la otra, recibe el segundo golpe.
func _chequear_joins() -> void:
	for p in proyectiles:
		if p.ataque.proyectil_tipo != "join" or not p.pego or p.segundo or not is_instance_valid(p.pareja):
			continue
		var r := p.dueno.rival
		if r.estado != Luchador.Estado.HITSTUN:
			continue
		for caja in r.hurtboxes():
			if p.pareja.caja().intersects(caja):
				p.segundo = true
				_resolver_golpe(p.dueno, r, p.pareja.ataque, p.pareja.position, p.dir)
				p.apagar_join()
				break


func _chequear_proyectiles() -> void:
	_chequear_joins()
	# Dos proyectiles que chocan se anulan.
	for i in proyectiles.size():
		for j in range(i + 1, proyectiles.size()):
			var a := proyectiles[i]
			var b := proyectiles[j]
			if not (a.choca_con_proyectiles() and b.choca_con_proyectiles()):
				continue
			if a.vivo and b.vivo and a.dueno != b.dueno and a.caja().intersects(b.caja()):
				a.vivo = false
				b.vivo = false
				efectos.texto("¡CHOQUE!", (a.position + b.position) / 2.0, Color.WHITE, 28)
	for p in proyectiles:
		if not p.vivo or p.esperando() or p.ya_pego:
			if p.position.x < -450.0 or p.position.x > 1730.0:
				p.vivo = false
			continue
		var defensor := p.dueno.rival
		# Caparazón de Elias: los proyectiles lo atraviesan.
		if defensor.estado == Luchador.Estado.ATACANDO and defensor.ataque_actual and defensor.ataque_actual.inmune_proyectiles:
			continue
		for caja in defensor.hurtboxes():
			if p.caja().intersects(caja):
				if p.ataque.proyectil_tipo == "vehiculo" or p.ataque.proyectil_tipo == "fijo" or p.ataque.proyectil_sigue:
					p.ya_pego = true  # la moto sigue de largo; el aire queda soplando
				else:
					p.vivo = false
				if p.ataque.proyectil_un_golpe:
					# Los que salieron juntos ya no pegan (ulti del Psico: un solo daño).
					for q in proyectiles:
						if q != p and q.dueno == p.dueno and q.ataque == p.ataque:
							q.ya_pego = true
				p.salpicar(false)
				p.pego = _resolver_golpe(p.dueno, defensor, _con_bonus_tirada(p), p.position, p.dir)
				break
		if p.position.x < -450.0 or p.position.x > 1730.0:
			p.vivo = false
	for p in proyectiles.duplicate():
		if not p.vivo:
			proyectiles.erase(p)
			p.queue_free()


## Devuelve true si el golpe pegó (no fue bloqueado ni aguantado con armadura).
func _resolver_golpe(atacante: Luchador, defensor: Luchador, a: AttackData, punto: Vector2, dir: int) -> bool:
	# El daño de una ulti no carga la barra de nadie (ni del que pega ni del que
	# recibe o bloquea). También cubre la moto de Ian y los golpes del combo de Elias.
	var es_ulti := a.id == "ulti" or (atacante.ataque_actual != null and atacante.ataque_actual.id == "ulti")
	# Ulti de Katana: saca un porcentaje de la vida máxima del rival.
	if a.danio_pct_vida_rival > 0.0:
		a = a.duplicate() as AttackData
		a.danio = roundf(defensor.datos.vida_maxima * a.danio_pct_vida_rival)
	# Personajes con más daño (multiplicador_danio).
	if atacante.datos.multiplicador_danio != 1.0:
		a = a.duplicate() as AttackData
		a.danio = roundf(a.danio * atacante.datos.multiplicador_danio)
	# Psico: mientras dura su nube de gas, todos sus golpes hacen +25%.
	if atacante.gas_frames > 0:
		a = a.duplicate() as AttackData
		a.danio = roundf(a.danio * 1.25)
	var medidor_antes := defensor.medidor
	var pego := _resolver_golpe_interno(atacante, defensor, a, punto, dir, es_ulti)
	if es_ulti:
		defensor.medidor = medidor_antes
	return pego


func _resolver_golpe_interno(atacante: Luchador, defensor: Luchador, a: AttackData, punto: Vector2, dir: int, es_ulti: bool) -> bool:
	# Reglas de bloqueo de cada ulti (u = la ulti, aunque el golpe sea un sub-ataque).
	var u: AttackData = null
	if es_ulti:
		u = a if a.id == "ulti" else atacante.ataque_actual
	var bloquea := defensor.puede_bloquear(a)
	# Ninguna ulti se puede bloquear, salvo la de Katana (agachado y bloqueando).
	if es_ulti and not (u and u.ulti_bloqueable):
		bloquea = false
	if u and u.solo_bloqueo_bajo:
		bloquea = bloquea and defensor.bloqueo_bajo
	# Golpe cargado contra la guardia: el bloqueo tapa hasta 75 de daño; si pega
	# más, la guardia se rompe y el resto entra igual. (Con los demás golpes el
	# resto también entra, pero la guardia aguanta: ver recibir_bloqueo.)
	if bloquea and a.id.ends_with("_cargada") and a.danio > Luchador.BLOQUEO_TAPA:
		a = a.duplicate() as AttackData
		a.danio -= Luchador.BLOQUEO_TAPA
		a.hitstun = maxi(a.hitstun, 25)
		bloquea = false
		efectos.texto("¡GUARDIA ROTA!", punto + Vector2(0, -40), Color(1.0, 0.45, 0.3), 30, 45)
	if bloquea:
		var ab := a
		if u and not u.chip_por_golpe.is_empty():
			ab = a.duplicate() as AttackData
			var i := clampi(atacante.golpes_dados - 1, 0, u.chip_por_golpe.size() - 1)
			ab.chip = float(u.chip_por_golpe[i])
		defensor.recibir_bloqueo(ab, dir)
		atacante.bloqueos_seguidos += 1
		if u and u.cancela_tras_bloqueos > 0 and atacante.bloqueos_seguidos >= u.cancela_tras_bloqueos and atacante.ataque_actual == u:
			atacante.cortar_ataque()
			efectos.texto("¡CORTADO!", punto + Vector2(0, -40), Color(0.5, 0.8, 1.0), 30, 40)
		Sonido.tocar("bloqueo")
		hitstop = maxi(hitstop, maxi(3, a.hitstop - 2))
		efectos.texto("BLOQUEO", punto, Color(0.5, 0.8, 1.0), 26, 30)
		return false
	# Armadura (caparazón de Elias): recibe el daño pero no se frena.
	if defensor.aguantar_golpe(a):
		Sonido.tocar("bloqueo", 0.8)
		hitstop = maxi(hitstop, 4)
		efectos.texto("¡AGUANTA!", punto, Color(0.6, 1.0, 0.6), 28, 35)
		return false
	# Agarre que cruza (Elias): el rival cae del otro lado y sale despedido para allá.
	if a.cruza_lado:
		defensor.position.x = atacante.position.x - atacante.mirando * 85.0
		dir = -atacante.mirando
	# Agarre que atrae (Ian): lo trae hasta quedar pegado adelante.
	if a.atrae:
		defensor.position.x = atacante.position.x + atacante.mirando * 70.0

	atacante.bloqueos_seguidos = 0
	var en_combo := defensor.estado == Luchador.Estado.HITSTUN
	defensor.combo_recibido = defensor.combo_recibido + 1 if en_combo else 1
	a = _escalar_combo(atacante, a, defensor.combo_recibido)
	var vida_antes := defensor.vida
	defensor.recibir_golpe(a, dir)
	# Tizi en la ulti: sus golpes lo curan un 25% del daño que hacen.
	if atacante.transformado() and atacante.datos.cura_por_golpe_transformado > 0.0:
		var cura := (vida_antes - defensor.vida) * atacante.datos.cura_por_golpe_transformado
		var antes := atacante.vida
		atacante.vida = minf(atacante.datos.vida_maxima, atacante.vida + cura)
		if atacante.vida > antes:
			efectos.texto("+%d" % int(atacante.vida - antes), atacante.position + Vector2(0, -atacante.alto() - 40), Color(0.5, 1.0, 0.5), 22, 40)
	if a.enchufa_frames > 0 and defensor.vida > 0.0 and atacante.ataque_actual:
		atacante.empezar_enchufe(a.enchufa_frames)
	if a.agarre_espera > 0 and defensor.vida > 0.0 and atacante.ataque_actual:
		atacante.empezar_agarre(a)
	if not es_ulti:
		atacante.sumar_medidor(a.danio * Luchador.MEDIDOR_POR_PEGAR)
	hitstop = maxi(hitstop, a.hitstop)
	if a.temblor:
		temblar(8, 6.0)
	if Sonido.ataque(atacante.datos.nombre, a, "pega"):
		pass
	elif a.sonido_impacto != "":
		Sonido.tocar(a.sonido_impacto)
	elif a.temblor or a.es_agarre or a.id.ends_with("_cargada"):
		Sonido.tocar("impacto_fuerte")
	elif a.id.begins_with("patada"):
		Sonido.tocar("impacto_patada")
	else:
		Sonido.tocar("impacto")

	var etiqueta := "¡AGARRE!" if a.es_agarre else "¡HIT!"
	if a.id.ends_with("_cargada"):
		etiqueta = "¡CARGADO!"
	if a.etiqueta != "":
		etiqueta = a.etiqueta
	efectos.texto(etiqueta, punto, Color(1.0, 0.9, 0.2), 34)
	# En verde si viene con el extra del gas del Psico.
	var col_dano := Color(0.45, 1.0, 0.35) if atacante.gas_frames > 0 else Color.WHITE
	if a.danio > 0.0:
		efectos.texto("-%d" % int(defensor.dano_real(a.danio)), defensor.position + Vector2(0, -200), col_dano, 22, 45)
	if defensor.combo_recibido >= 2:
		var c := combos[atacante.jugador - 1]
		c.n = defensor.combo_recibido
		c.frames = 90
		if c.n == 3:
			Sonido.tocar("voz_combo")
	_chequear_dialogo_golpe(atacante, a)
	_chequear_dialogo_combo(atacante)
	return true


## Frase que sale a veces al pegar un golpe básico (Mr. Increíble). Es solo el
## globo: no cambia nada de la pelea, así que puede ser al azar.
func _chequear_dialogo_golpe(l: Luchador, a: AttackData) -> void:
	if l.datos.dialogo_golpe == "" or not (a.id.begins_with("pina") or a.id.begins_with("patada")):
		return
	if frame_sim < l.proximo_dialogo_golpe or randf() >= l.datos.dialogo_golpe_chance:
		return
	l.proximo_dialogo_golpe = frame_sim + l.datos.dialogo_golpe_cada
	efectos.dialogo(l, l.datos.dialogo_golpe, 80)


## 3 golpes que conectan en menos de 2 segundos: el personaje dice su frase de
## combo (Ian: "¡Soy Ian del Abastecedor!"). Después vuelve a contar de cero.
const COMBO_DIALOGO_FRAMES := 120


func _chequear_dialogo_combo(l: Luchador) -> void:
	if l.datos.dialogo_combo == "" or (l.ataque_actual and l.ataque_actual.sin_dialogo_combo):
		return
	var ahora := frame_sim
	l.golpes_recientes.append(ahora)
	while not l.golpes_recientes.is_empty() and ahora - l.golpes_recientes[0] > COMBO_DIALOGO_FRAMES:
		l.golpes_recientes.pop_front()
	if l.golpes_recientes.size() >= 3:
		l.golpes_recientes.clear()
		efectos.dialogo(l, l.datos.dialogo_combo, 90)


## Escalado de combos (para que no se pueda ganar spameando un golpe rápido):
## cada golpe seguido dentro del mismo combo hace menos daño, deja menos tiempo
## aturdido y empuja más lejos. Al 3er o 4to golpe el aturdimiento ya es más
## corto que el golpe siguiente y el rival puede bloquear o escaparse.
## No se aplica a la ulti ni a los ataques de varios golpes (rayo, ráfagas).
const COMBO_BAJA_DANIO := 0.10      # -10% de daño por golpe (mínimo 50%)
const COMBO_BAJA_STUN := 0.18       # -18% de aturdimiento por golpe (mínimo 35%)
const COMBO_SUBE_EMPUJE := 0.35     # +35% de empuje por golpe


## Pollos de Ian: si de la misma tirada pega más de uno, el segundo que pega
## hace +bonus_varios_golpes (uno solo tiene el extra).
func _con_bonus_tirada(p: Proyectil) -> AttackData:
	var a := p.ataque
	if a.bonus_varios_golpes <= 0.0:
		return a
	var n: int = golpes_tirada.get(p.tirada, 0)
	golpes_tirada[p.tirada] = n + 1
	if n != 1:
		return a
	var b := a.duplicate() as AttackData
	b.danio = roundf(a.danio * (1.0 + a.bonus_varios_golpes))
	return b


func _escalar_combo(atacante: Luchador, a: AttackData, n: int) -> AttackData:
	if n <= 1 or a.sin_escalado:
		return a
	var actual := atacante.ataque_actual
	if actual and (actual.id == "ulti" or actual.golpes > 1 or actual.secuencia.size() > 0):
		return a
	var b := a.duplicate() as AttackData
	var k := float(n - 1)
	b.danio = roundf(a.danio * maxf(0.5, 1.0 - COMBO_BAJA_DANIO * k))
	b.hitstun = maxi(4, roundi(a.hitstun * maxf(0.35, 1.0 - COMBO_BAJA_STUN * k)))
	b.empuje = a.empuje * (1.0 + COMBO_SUBE_EMPUJE * k)
	return b


## JOIN de Mr. Increíble: la columna que avanza y la que espera detrás del rival.
func lanzar_join(l: Luchador, a: AttackData) -> void:
	var mueve := lanzar_proyectil(l, a.join[0])
	var fija := lanzar_proyectil(l, a.join[1])
	var lejos := minf(absf(l.rival.position.x - l.position.x) + a.join_detras, a.join_alcance)
	fija.position.x = clampf(l.position.x + l.mirando * lejos, LIMITE_IZQ, LIMITE_DER)
	fija.ya_pego = true  # no pega sola: ver _chequear_joins
	mueve.pareja = fija
	fija.pareja = mueve


## Ulti de Mr. Increíble: se borra lo que quedó adentro de la zona.
func borrar_zona(l: Luchador, a: AttackData) -> void:
	efectos.borrados.append({"x": l.zona_x, "ancho": a.zona_ancho, "vida": CapaEfectos.BORRADO_DURA})
	temblar(14, 8.0)
	Sonido.tocar("rayo")
	var r := l.rival
	if r.estado != Luchador.Estado.KO and absf(r.position.x - l.zona_x) <= a.zona_ancho / 2.0:
		_resolver_golpe(l, r, a, r.position + Vector2(0, -120), l.mirando)


## Un golpe del "Storytime" de Mateo: a oscuras, no se ve qué le pega.
func golpe_de_relato(l: Luchador, a: AttackData, i: int, ultimo: bool) -> void:
	l.golpes_dados += 1
	if ultimo or not l.ataque_actual.relato_con_luz:  # los "¡BIP!" de la caja no llevan fogonazo
		efectos.fogonazos.append({"pos": l.rival.position + Vector2((i % 2) * 36.0 - 18.0, -115.0 + i * 12.0), "vida": CapaEfectos.FOGONAZO_DURA, "grande": ultimo, "luz": l.ataque_actual.relato_con_luz})
	_resolver_golpe(l, l.rival, a, l.rival.position + Vector2(0, -150), l.mirando)
	temblar(18 if ultimo else 8, 9.0 if ultimo else 6.0)


## Segundo golpe del agarre del Capitán Delphi ("End!") y empujón de la selfie de Mateo.
func golpe_de_agarre(l: Luchador, a: AttackData) -> void:
	_resolver_golpe(l, l.rival, a, l.rival.position + Vector2(0, -120), l.mirando)


## Devuelve el último proyectil que salió.
func lanzar_proyectil(l: Luchador, a: AttackData) -> Proyectil:
	tirada_sig += 1
	var ultimo: Proyectil = null
	for i in maxi(1, a.proyectil_cantidad):
		var p := Proyectil.new()
		p.tirada = tirada_sig
		p.dueno = l
		p.ataque = a
		p.dir = l.mirando
		p.position = l.position + Vector2(a.proyectil_origen.x * l.mirando, a.proyectil_origen.y)
		p.vel = Vector2(a.proyectil_velocidad * l.mirando, 0.0)
		match a.proyectil_tipo:
			"arco":
				if i < a.proyectil_vy.size():
					p.vel.y = float(a.proyectil_vy[i])
				p.gravedad = a.proyectil_gravedad
			"cae":
				# Cae desde arriba justo donde está el rival ahora.
				var dx := (i - (maxi(1, a.proyectil_cantidad) - 1) / 2.0) * a.proyectil_separacion
				p.position = Vector2(l.rival.position.x + dx, 350.0 if a.proyectil_visible_esperando else -80.0)
				p.vel = Vector2(0.0, 4.0)
				p.gravedad = a.proyectil_gravedad
				p.espera = a.proyectil_espera
			"vehiculo":
				# Entra desde el borde de atrás y cruza toda la pantalla.
				var x0 := LIMITE_IZQ - 250.0 if l.mirando == 1 else LIMITE_DER + 250.0
				p.position = Vector2(x0, Luchador.SUELO_Y + a.proyectil_origen.y)
			"fijo":
				# Queda quieto adelante (el aire del Psico).
				p.vel = Vector2.ZERO
			"rueda":
				# Cae en el medio de los dos; al tocar el piso rueda hacia el rival.
				p.position = Vector2((l.position.x + l.rival.position.x) / 2.0, -80.0)
				p.vel = Vector2(0.0, 4.0)
				p.gravedad = a.proyectil_gravedad
			"salta":
				p.position.y = Luchador.SUELO_Y - a.proyectil_radio
				p.en_piso = true
		if a.proyectil_vida > 0:
			p.vida = a.proyectil_vida
		mundo.add_child(p)
		proyectiles.append(p)
		ultimo = p
	mundo.move_child(efectos, -1)
	if not Sonido.ataque(l.datos.nombre, a, "sale"):
		Sonido.tocar(a.sonido if a.id.begins_with("mezcla") else "proyectil")
	return ultimo


## Especial 1 de Adrian: Lore aparece adelante y hace lo suyo sola.
func invocar(l: Luchador, a: AttackData) -> void:
	var lo := Lore.new()
	lo.dueno = l
	lo.ataque = a
	lo.dir = l.mirando
	Sonido.tocar("humo")
	lo.position = Vector2(clampf(l.position.x + l.mirando * 90.0, LIMITE_IZQ, LIMITE_DER), Luchador.SUELO_Y)
	mundo.add_child(lo)
	invocaciones.append(lo)
	mundo.move_child(efectos, -1)


## Sobres de Lore: muy rápidos, solo se borran al pegar o al tocar un borde.
func lanzar_sobre(lo: Lore, a: AttackData, vel: Vector2) -> void:
	var p := Proyectil.new()
	p.dueno = lo.dueno
	p.ataque = a
	p.dir = lo.dir
	p.position = lo.position + Vector2(a.proyectil_origen.x * lo.dir, a.proyectil_origen.y)
	p.vel = vel
	p.limites = true
	mundo.add_child(p)
	proyectiles.append(p)
	mundo.move_child(efectos, -1)
	if a == lo.ataque.sub_ataque and vel.y == 0.0:  # salen los tres juntos: suena uno
		Sonido.ataque(lo.dueno.datos.nombre, a, "sale")


## Ulti de Adrian: un cartel que vuela corto hacia el rival.
func lanzar_cartel(l: Luchador, u: AttackData, i: int) -> void:
	var a := u.sub_ataque
	var p := Proyectil.new()
	p.dueno = l
	p.ataque = a
	p.dir = l.mirando
	var alturas := [-150.0, -105.0, -175.0, -125.0, -90.0, -160.0]
	p.position = l.position + Vector2(a.proyectil_origen.x * l.mirando, alturas[i % alturas.size()])
	p.vel = Vector2(a.proyectil_velocidad * l.mirando, 0.0)
	p.vida = u.cartel_vida
	p.texto = String(u.carteles[i])
	Sonido.ataque(l.datos.nombre, a, "sale")
	mundo.add_child(p)
	proyectiles.append(p)
	mundo.move_child(efectos, -1)


## Ulti de Katana: la línea cruza la pantalla a la altura y (del mundo) y
## después la imagen se parte un instante.
func cortar_pantalla(y: float, quien: Luchador) -> void:
	# Orden de dibujo: ..., rival, corte, el que corta, efectos.
	mundo.move_child(corte, -1)
	mundo.move_child(quien, -1)
	mundo.move_child(efectos, -1)
	corte_frames = CORTE_DURACION
	corte.visible = true
	(corte.material as ShaderMaterial).set_shader_parameter("corte_y", (y * ZOOM + mundo.position.y) / 720.0)
	Sonido.tocar("rayo")
	temblar(14, 8.0)


func _tick_corte() -> void:
	if corte_frames <= 0:
		return
	corte_frames -= 1
	var t := CORTE_DURACION - corte_frames  # frames desde el corte
	var mat := corte.material as ShaderMaterial
	# 0-6: la línea brilla; 6-16 se abre; 16-36 queda partida; 36-50 se vuelve a juntar.
	mat.set_shader_parameter("brillo", clampf(1.0 - (t - 6) / 10.0, 0.0, 1.0))
	var abre := clampf((t - 4) / 10.0, 0.0, 1.0) * clampf((CORTE_DURACION - t) / 14.0, 0.0, 1.0)
	mat.set_shader_parameter("desplaz", 0.035 * abre)
	if corte_frames == 0:
		corte.visible = false


func anunciar_ulti(l: Luchador) -> void:
	Sonido.tocar("ulti")
	super_freeze = 45
	ulti_de = l
	temblar(10, 5.0)


func _resolver_empuje() -> void:
	var a := luchadores[0]
	var b := luchadores[1]
	for l in luchadores:
		l.position.x = clampf(l.position.x, LIMITE_IZQ + 30.0, LIMITE_DER - 30.0)
	if a.estado == Luchador.Estado.KO or b.estado == Luchador.Estado.KO:
		return
	if absf(a.position.y - b.position.y) >= 150.0:
		return
	var dx := b.position.x - a.position.x
	var ancho := (a.ancho_empuje() + b.ancho_empuje()) / 2.0
	if absf(dx) >= ancho:
		return
	var s := signf(dx)
	if s == 0.0:
		s = float(a.mirando)
	var falta := ancho - absf(dx)
	if not a.en_suelo or not b.en_suelo:
		# Uno cayó encima del otro: el de arriba se resbala de a poco hacia el
		# costado y sigue cayendo (antes se corría de golpe y parecía un teleport).
		var arriba := a if a.position.y < b.position.y else b
		var abajo := arriba.rival
		var lado := signf(arriba.position.x - abajo.position.x)
		if lado == 0.0:
			lado = -float(arriba.mirando)
		arriba.position.x += lado * minf(falta, EMPUJE_AIRE_MAX)
	else:
		a.position.x -= s * falta / 2.0
		b.position.x += s * falta / 2.0
	# Si uno quedó contra la pared, empuja todo al otro.
	var min_x := LIMITE_IZQ + 30.0
	var max_x := LIMITE_DER - 30.0
	for l in luchadores:
		var otro := l.rival
		if l.position.x < min_x:
			otro.position.x += min_x - l.position.x
			l.position.x = min_x
		elif l.position.x > max_x:
			otro.position.x -= l.position.x - max_x
			l.position.x = max_x


# ------------------------------------------------------------------ efectos

func temblar(frames: int, fuerza: float) -> void:
	temblor_frames = maxi(temblor_frames, frames)
	temblor_fuerza = maxf(temblor_fuerza, fuerza)


## La cámara va al medio de los dos, sin pasarse de los bordes del fondo, y sube
## un poco cuando alguno salta.
func _mover_camara() -> void:
	var xa := luchadores[0].position.x
	var xb := luchadores[1].position.x
	var mitad := 640.0 / ZOOM
	if estado != EstadoPelea.ENTRADA:
		camara_x = lerpf(camara_x, (xa + xb) / 2.0, 0.2)
		# nunca dejar a ninguno afuera
		camara_x = clampf(camara_x, maxf(xa, xb) + 50.0 - mitad, minf(xa, xb) - 50.0 + mitad)
	camara_x = clampf(camara_x, mitad - 8.0, 1280.0 - mitad + 8.0)
	var alto_salto := Luchador.SUELO_Y - minf(luchadores[0].position.y, luchadores[1].position.y)
	camara_sube = lerpf(camara_sube, clampf(alto_salto - 60.0, 0.0, CAMARA_SUBE), 0.2)
	mundo.position = Vector2(640.0 - camara_x * ZOOM, PIES_PANTALLA + (camara_sube - Luchador.SUELO_Y) * ZOOM) + temblor


## La parte del mundo que se ve ahora (para que los textos no queden afuera).
func vista() -> Rect2:
	return Rect2(-mundo.position / ZOOM, Vector2(1280, 720) / ZOOM)


## Si se separan más de lo que entra en la pantalla, frena al que se alejó.
func _limitar_separacion(antes: Array[float]) -> void:
	var a := luchadores[0]
	var b := luchadores[1]
	var sobra := absf(b.position.x - a.position.x) - SEPARACION_MAX
	if sobra <= 0.0:
		return
	var s := signf(b.position.x - a.position.x)
	var alejo_a := maxf(0.0, (antes[0] - a.position.x) * s)
	var alejo_b := maxf(0.0, (b.position.x - antes[1]) * s)
	var total := alejo_a + alejo_b
	var parte_a := alejo_a / total if total > 0.0 else 0.5
	a.position.x += s * sobra * parte_a
	b.position.x -= s * sobra * (1.0 - parte_a)


func _tick_temblor() -> void:
	if temblor_frames > 0:
		temblor_frames -= 1
		temblor = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * temblor_fuerza
		if temblor_frames == 0:
			temblor_fuerza = 0.0
			temblor = Vector2.ZERO


# ------------------------------------------------------------------ pausa

func _tick_pausa() -> void:
	if viendo_controles:
		if PantallaControles.quiere_cerrar():
			viendo_controles = false
			controles.visible = false
			Sonido.tocar("menu_volver")
		return
	if Input.is_action_just_pressed("pausa"):
		pausado = false
		Sonido.tocar("menu_cerrar")
		return
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("p1_arriba"):
		opcion_pausa = posmod(opcion_pausa - 1, opciones_pausa.size())
		Sonido.tocar("menu_mover")
	if Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("p1_abajo"):
		opcion_pausa = posmod(opcion_pausa + 1, opciones_pausa.size())
		Sonido.tocar("menu_mover")
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("p1_pina"):
		Sonido.tocar("menu_elegir")
		match opciones_pausa[opcion_pausa]:
			"Continuar":
				pausado = false
			"Controles":
				viendo_controles = true
				controles.visible = true
				controles.queue_redraw()
			"Reiniciar pelea":
				pausado = false
				_empezar_partida()
			"Volver al menú", "Abandonar capítulo":
				pausado = false
				volver_al_menu.emit()
			"Salir de la partida":
				pausado = false
				saliendo = true
				volver_al_menu.emit()


# ------------------------------------------------------------------ online

## Fin de la partida: revancha. Offline con Enter; online tienen que aceptar
## los dos (A o Enter), y se lee de los botones que viajaron por la red.
func _quieren_revancha() -> bool:
	if not online:
		return Input.is_action_just_pressed("ui_accept")
	var cambio := false
	for i in 2:
		var inp := (luchadores[i].controlador as ControladorRed).actual
		if not revancha[i] and ("aceptar" in inp.presionados or "pina" in inp.presionados):
			revancha[i] = true
			cambio = true
	if cambio:
		Sonido.tocar("menu_elegir")
		if revancha[0] and revancha[1]:
			return true
		var quien := 1 if revancha[0] else 2
		var yo := Red.lado_local()
		if quien == yo:
			submensaje = "Esperando que %s acepte la revancha…    ·    Esc: menú" % nombre_jugador(3 - yo)
		else:
			submensaje = "¡%s quiere la revancha!  A o Enter: aceptar    ·    Esc: menú" % nombre_jugador(quien)
	return false


## Cada 60 frames las dos PCs comparan un resumen del estado. Si no coinciden,
## algo de la pelea no está dando igual en las dos (se avisa en pantalla).
func _chequear_sincronia() -> void:
	var f := sync.frame
	if f % 60 == 0:
		var datos := [tiempo, victorias[0], victorias[1], estado]
		for l in luchadores:
			datos.append_array([l.position, l.vida, l.medidor, l.estado])
		var h := hash(datos)
		_hashes[f] = h
		Red.enviar_hash(f, h)
	for k: int in _hashes.keys():
		if Red.hashes_rival.has(k):
			if Red.hashes_rival[k] != _hashes[k] and not desincronizado:
				desincronizado = true
				push_warning("Tecno Brawl LAN: las PCs se desincronizaron en el frame %d" % k)
			_hashes.erase(k)
			Red.hashes_rival.erase(k)


# ------------------------------------------------------------------ torre

## Fin de una pelea del Modo Torre: avisa una sola vez si ganó el J1.
func _terminar_torre() -> void:
	if _torre_avisada:
		return
	_torre_avisada = true
	var gano := victorias[0] >= ROUNDS_PARA_GANAR and victorias[1] < ROUNDS_PARA_GANAR
	Sonido.tocar("menu_elegir")
	torre_terminada.emit(gano)
