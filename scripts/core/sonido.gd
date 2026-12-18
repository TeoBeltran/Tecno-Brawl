extends Node
## Sonidos del juego (autoload "Sonido"). Uso: Sonido.tocar("impacto").
##
## Para cambiar qué suena en cada momento, editá la tabla SONIDOS: cada nombre
## tiene una lista de archivos y se elige uno al azar (así no suena siempre igual).
## Los de "res://sound/Audio/" son del pack de Kenney (CC0); los de
## "res://sonidos/" son propios del juego.
##
## Música de fondo: Sonido.musica("menu") / Sonido.musica("pelea"). Son loops
## propios del juego (res://musica/), suenan bajito (VOLUMEN_MUSICA).
##
## Qué suena en cada ataque de cada personaje: sonidos_ataques.gd. Lo que no está
## en esa tabla usa lo del ataque: AttackData.sonido (al lanzarlo) y
## AttackData.sonido_impacto (al pegar). Si están vacíos, usa los genéricos.

const K := "res://sound/Audio/"
const P := "res://sonidos/"

const SONIDOS := {
	# --- pelea
	"golpe_aire": [P + "golpe_aire_1.wav", P + "golpe_aire_2.wav", P + "golpe_aire_3.wav"],
	"golpe_fuerte_aire": [P + "golpe_fuerte_aire_1.wav", P + "golpe_fuerte_aire_2.wav"],
	"impacto": [K + "impactPunch_medium_000.ogg", K + "impactPunch_medium_001.ogg", K + "impactPunch_medium_002.ogg", K + "impactPunch_medium_003.ogg", K + "impactPunch_medium_004.ogg"],
	"impacto_fuerte": [K + "impactPunch_heavy_000.ogg", K + "impactPunch_heavy_001.ogg", K + "impactPunch_heavy_002.ogg", K + "impactPunch_heavy_003.ogg", K + "impactPunch_heavy_004.ogg"],
	"bloqueo": [K + "impactSoft_heavy_000.ogg", K + "impactSoft_heavy_001.ogg", K + "impactSoft_heavy_002.ogg", K + "impactSoft_heavy_003.ogg", K + "impactSoft_heavy_004.ogg"],
	"agarre": [K + "impactSoft_medium_000.ogg", K + "impactSoft_medium_001.ogg", K + "impactSoft_medium_002.ogg"],
	"especial": [K + "maximize_006.ogg", K + "maximize_007.ogg"],
	"proyectil": [K + "glitch_002.ogg", K + "glitch_003.ogg"],
	"ulti": [K + "maximize_004.ogg"],
	"rayo": [K + "maximize_005.ogg"],
	"motor": [P + "motor.wav"],
	"llamarada": [P + "llamarada.wav"],
	"apagon": [P + "apagon.wav"],
	"derrumbe": [P + "derrumbe.wav"],
	"bip": [P + "bip.wav"],
	"ladridos": [P + "ladridos.wav"],
	# Propios de cada ataque (quién usa cuál: sonidos_ataques.gd).
	"cachetada": [P + "cachetada.wav"],
	"chancletazo": [P + "chancletazo.wav"],
	"guitarrazo": [P + "guitarrazo.wav"],
	"riff": [P + "riff.wav"],
	"solo": [P + "solo.wav"],
	"nota": [P + "nota.wav"],
	"teclazo": [P + "teclazo.wav"],
	"teclado": [P + "teclado.wav"],
	"monitor": [P + "monitor.wav"],
	"casco": [P + "casco.wav"],
	"lanza": [P + "lanza.wav"],
	"escudo": [P + "escudo.wav"],
	"choque": [P + "choque.wav"],
	"columnas": [P + "columnas.wav"],
	"pesas": [P + "pesas.wav"],
	"panzazo": [P + "panzazo.wav"],
	"libro": [P + "libro.wav"],
	"crujido": [P + "crujido.wav"],
	"mordida": [P + "mordida.wav"],
	"splat": [P + "splat.wav"],
	"dentellada": [P + "dentellada.wav"],
	"gas": [P + "gas.wav"],
	"tos": [P + "tos.wav"],
	"telefono": [P + "telefono.wav"],
	"usb": [P + "usb.wav"],
	"reinicio": [P + "reinicio.wav"],
	"balanza": [P + "balanza.wav"],
	"conexion": [P + "conexion.wav"],
	"error_ventana": [P + "error_ventana.wav"],
	"rebobinar": [P + "rebobinar.wav"],
	"borrado": [P + "borrado.wav"],
	"soplido": [P + "soplido.wav"],
	"lata": [P + "lata.wav"],
	"energia": [P + "energia.wav"],
	"explosion": [P + "explosion.wav"],
	"aura": [P + "aura.wav"],
	"caparazon": [P + "caparazon.wav"],
	"moto_pasa": [P + "moto_pasa.wav"],
	"aire_frio": [P + "aire_frio.wav"],
	"hielo": [P + "hielo.wav"],
	"espada": [P + "espada.wav"],
	"corte": [P + "corte.wav"],
	"latigo": [P + "latigo.wav"],
	"humo": [P + "humo.wav"],
	"papel": [P + "papel.wav"],
	"quemado": [P + "quemado.wav"],
	"corrida": [P + "corrida.wav"],
	"marcha": [P + "marcha.wav"],
	"hee_hee": [P + "hee_hee.wav"],
	"cosquillas": [P + "cosquillas.wav"],
	"campana": [P + "campana.wav"],
	"impacto_patada": [K + "impactPunch_medium_000.ogg", K + "impactPunch_medium_001.ogg", K + "impactPunch_medium_002.ogg", K + "impactPunch_medium_003.ogg", K + "impactPunch_medium_004.ogg"],
	"error_cartel": [K + "error_003.ogg", K + "error_005.ogg", K + "error_007.ogg"],
	"chasquido": [K + "click_004.ogg", K + "click_005.ogg"],
	"vidrio": [K + "impactGlass_heavy_000.ogg", K + "impactGlass_heavy_001.ogg", K + "impactGlass_heavy_003.ogg"],
	"paso": [K + "footstep_concrete_000.ogg", K + "footstep_concrete_001.ogg", K + "footstep_concrete_002.ogg", K + "footstep_concrete_003.ogg", K + "footstep_concrete_004.ogg"],
	"vinilo": [P + "vinilo.wav"],
	"bola_disco": [P + "bola_disco.wav"],
	"gallina": [P + "gallina.wav"],
	"camara": [K + "switch_003.ogg", K + "switch_004.ogg"],
	"salto": [K + "footstep_carpet_000.ogg", K + "footstep_carpet_001.ogg", K + "footstep_carpet_002.ogg"],
	"aterrizaje": [K + "footstep_concrete_000.ogg", K + "footstep_concrete_001.ogg", K + "footstep_concrete_002.ogg"],
	"caida": [K + "impactPlank_medium_000.ogg", K + "impactPlank_medium_001.ogg"],
	"ko": [K + "impactPunch_heavy_004.ogg"],
	# --- voces del anunciador
	"voz_round_1": [K + "round_1.ogg"],
	"voz_round_2": [K + "round_2.ogg"],
	"voz_round_3": [K + "round_3.ogg"],
	"voz_round_final": [K + "final_round.ogg"],
	"voz_pelea": [K + "fight.ogg"],
	"voz_tiempo": [K + "time.ogg"],
	"voz_combo": [K + "combo.ogg"],
	"voz_ganaste": [K + "you_win.ogg"],
	"voz_perdiste": [K + "you_lose.ogg"],
	"voz_empate": [K + "it's_a_tie.ogg"],
	"voz_elegi": [K + "choose_your_character.ogg"],
	"voz_listo": [K + "ready.ogg"],
	"voz_jugador_1": [K + "player_1.ogg"],
	"voz_jugador_2": [K + "player_2.ogg"],
	"voz_ganador": [K + "winner.ogg"],
	"voz_perfecto": [K + "flawless_victory.ogg"],
	"voz_empate_round": [K + "tie.ogg"],
	# --- menús
	"menu_mover": [K + "tick_002.ogg"],
	"menu_elegir": [K + "confirmation_001.ogg"],
	"menu_volver": [K + "back_001.ogg"],
	"menu_error": [K + "error_004.ogg"],
	"menu_abrir": [K + "open_001.ogg"],
	"menu_cerrar": [K + "close_001.ogg"],
}

## Ajuste de volumen por sonido (en dB). 0 = como viene el archivo.
const VOLUMEN := {
	"golpe_aire": -6.0, "golpe_fuerte_aire": -4.0,
	"salto": -8.0, "aterrizaje": -6.0, "menu_mover": -6.0,
	"especial": -4.0, "proyectil": -4.0,
	"paso": -15.0, "telefono": -7.0, "balanza": -6.0, "reinicio": -4.0, "usb": -4.0,
	"riff": -3.0, "solo": -4.0, "energia": -3.0, "aura": -4.0, "aire_frio": -5.0,
	"rebobinar": -5.0, "caparazon": -4.0, "conexion": -5.0, "error_ventana": -3.0,
	"cosquillas": -4.0, "hee_hee": -2.0, "campana": -4.0, "teclado": -2.0, "gas": -2.0,
}

## Los que suenan más graves (< 1) o más agudos (> 1) que el archivo.
const TONO := {"impacto_patada": 0.84}

## Los que no cambian de tono al azar (voces y menús).
const SIN_VARIACION := ["voz_", "menu_"]

const CANALES := 16

const MUSICA := {
	"menu": "res://musica/menu.ogg",
	"pelea": "res://musica/pelea.ogg",
}
const VOLUMEN_MUSICA := -14.0  # bajito, de fondo

var _cache := {}
var _canales: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _musica: AudioStreamPlayer
var _musica_actual := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in CANALES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_canales.append(p)
	_musica = AudioStreamPlayer.new()
	add_child(_musica)


## Cambia la música de fondo (con fundido). Si ya está sonando esa, no hace nada.
func musica(nombre: String) -> void:
	if nombre == _musica_actual:
		return
	_musica_actual = nombre
	var ruta: String = MUSICA.get(nombre, "")
	if ruta == "" or not ResourceLoader.exists(ruta):
		_musica.stop()
		return
	var stream: AudioStream = load(ruta)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	_musica.stream = stream
	_musica.volume_db = -40.0
	_musica.play()
	create_tween().tween_property(_musica, "volume_db", VOLUMEN_MUSICA, 1.2)


func detener_musica() -> void:
	_musica_actual = ""
	_musica.stop()


## Toca varios sonidos uno detrás del otro (ej. "Player 1" + "Winner").
func secuencia(nombres: Array, pausa := 0.08) -> void:
	for n: String in nombres:
		var dur := tocar(n)
		await get_tree().create_timer(dur + pausa).timeout


## Toca un sonido. tono < 1 = más grave, > 1 = más agudo. Devuelve cuánto dura.
func tocar(nombre: String, tono := 1.0, volumen_db := 0.0) -> float:
	var lista := _streams(nombre)
	if lista.is_empty():
		return 0.0
	var p := _canal_libre()
	p.stream = lista.pick_random()
	p.volume_db = volumen_db + float(VOLUMEN.get(nombre, 0.0))
	var variacion := 0.0
	if not (nombre.begins_with(SIN_VARIACION[0]) or nombre.begins_with(SIN_VARIACION[1])):
		variacion = 0.06
	p.pitch_scale = tono * float(TONO.get(nombre, 1.0)) * randf_range(1.0 - variacion, 1.0 + variacion)
	p.play()
	return p.stream.get_length() / p.pitch_scale


## Sonido propio de un ataque, según la tabla de sonidos_ataques.gd. momento:
## "arranca", "sale" o "pega". Devuelve false si no tiene (se usa el genérico).
func ataque(personaje: String, a: AttackData, momento: String) -> bool:
	var nombre := SonidosAtaques.buscar(personaje, a, momento)
	if nombre == "":
		return false
	tocar(nombre)
	return true


func _streams(nombre: String) -> Array:
	if _cache.has(nombre):
		return _cache[nombre]
	var res: Array = []
	for ruta: String in SONIDOS.get(nombre, []):
		if ResourceLoader.exists(ruta):
			res.append(load(ruta))
	_cache[nombre] = res
	return res


func _canal_libre() -> AudioStreamPlayer:
	for i in CANALES:
		var p := _canales[(_siguiente + i) % CANALES]
		if not p.playing:
			_siguiente = (_siguiente + i + 1) % CANALES
			return p
	# Si están todos sonando, pisa el más viejo.
	var p := _canales[_siguiente]
	_siguiente = (_siguiente + 1) % CANALES
	return p
