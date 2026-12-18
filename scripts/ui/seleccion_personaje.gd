class_name SeleccionPersonaje
extends Control
## Pantalla de selección estilo Street Fighter: J1 a la izquierda, el bot a la
## derecha, las stats de los dos en el medio y la grilla de personajes abajo.
## Fila 1: el equipo de Tecnolar. Fila 2: Aleatorio y personajes futuros.
## Se elige en dos pasos: primero tu personaje y después el del bot (CPU).
## Esc en el segundo paso vuelve al primero.
## Tercer paso (contra la CPU): la dificultad (Práctica = bot quieto, Fácil,
## Intermedio, Difícil) con ← →. Esc vuelve a elegir el rival.
## Online (LAN): cada PC mueve solo su cursor y el del rival llega por la red.
## El que creó la sala es el J1 (izquierda) y el que se unió el J2 (derecha).
## Cuando los dos eligieron, el host da la orden de empezar.

signal elegido(datos_p1: CharacterData, datos_p2: CharacterData)
signal volver

const COLUMNAS := 10
const FILAS := 2
const ANCHO_SLOT := 63.0
const ALTO_SLOT := 84.0   # 3:4, como las fotos de icons/ (120x160)
const SEPARACION := 8.0
const Y_GRILLA := 522.0
const ESCALA_LUCHADOR := 1.45
const PISO_PREVIEW := 440.0
const X_P1 := 250.0
const X_BOT := 1030.0
const CENTRO := 640.0

const COLOR_P1 := Color(0.3, 0.6, 1.0)
const COLOR_BOT := Color(1.0, 0.35, 0.35)
const COLOR_CURSOR := Color(1.0, 0.85, 0.2)

const NOMBRES_STATS: Array[String] = ["ATAQUE", "DEFENSA", "RANGO", "VELOCIDAD"]

## Fila 1. Los que tienen CharacterData calculan sus stats con sus números
## reales (Ataque, Defensa, Rango, Velocidad); los que todavía no están hechos
## muestran "Próximamente..." ("stats" queda como referencia de diseño).
## "doble_salto": quiénes van a tener doble salto cuando se programen
## (en su CharacterData: saltos_extra = 1).
const EQUIPO := [
	{"id": "gonza", "nombre": "Gonza", "stats": [8, 7, 3, 5], "doble_salto": false},
	{"id": "franco", "nombre": "Franco", "stats": [5, 5, 5, 8], "doble_salto": true},
	{"id": "elias", "nombre": "Elias", "stats": [9, 8, 4, 2], "doble_salto": false},
	{"id": "ian", "nombre": "Ian", "stats": [3, 4, 10, 4], "doble_salto": true},
	{"id": "katana", "nombre": "Katana", "stats": [6, 6, 6, 5], "doble_salto": true},
	{"id": "psico", "nombre": "El Psico", "stats": [5, 5, 4, 9], "doble_salto": false},
	{"id": "fede", "nombre": "Fede", "stats": [4, 7, 7, 6], "doble_salto": true},
	{"id": "tizi", "nombre": "Tizi", "stats": [4, 4, 8, 5], "doble_salto": true},
	{"id": "mateo", "nombre": "Mateo", "stats": [6, 5, 7, 8], "doble_salto": true},
	{"id": "gabriel", "nombre": "Gabi", "stats": [6, 6, 6, 5], "doble_salto": false},
]

## Fila 2, después del Aleatorio: personajes futuros (bloqueados, con ícono de color).
const FUTUROS := [
	"Puff", "Bombardilo", "Linyera", "Wolverine", "Ojos Locos",
	"Falso Viernes", "increible", "delphi", "adrian",
]
## Nombre que se muestra en los que todavía no son jugables.
const NOMBRE_BLOQUEADO := "Próximamente"
## "adrian" en FUTUROS: el lugar de Adrian. Bloqueado ("???") hasta poner su
## código en Opciones > Códigos; en LAN queda bloqueado siempre.

## Cada slot es un Dictionary: nombre, icono (Texture2D o null), stats (Array),
## datos (CharacterData o null) y libre (bool). Si tiene "skins" (Array de
## CharacterData, la 0 es la normal), con Espacio se cambia de skin.
var slots: Array[Dictionary] = []
var cursor := 0
var cursor_bot := 1  # el cursor del bot (arranca en Aleatorio, ver _actualizar_bot)
## El personaje que se eligió (con Aleatorio es el que salió, no el slot del cursor).
var elegido_idx := 0
## Paso de la elección: 0 = el J1 elige el suyo, 1 = elige el del bot (CPU).
## Cuando los dos están elegidos, confirmado = true.
var fase := 0
## El personaje del bot que se eligió (con Aleatorio, el que salió).
var bot_idx := 1
## Skin que está mirando cada lado (se vuelve a 0 al mover el cursor) y la que
## quedó elegida.
var skin_p1 := 0
var skin_bot := 0
var elegido_skin := 0
var bot_skin := 0
var confirmado := false
var frames := 0
var frames_confirmado := 0
var aviso := ""
var aviso_frames := 0

## Dificultad elegida: -1 = práctica (bot quieto), o ControladorBot.Nivel.
var dificultad := 0
## Se recuerda la última elegida mientras el juego está abierto.
static var ultima_dificultad := 0
const OPCIONES_DIFICULTAD := [-1, 0, 1, 2]

var online := false
## Modo Torre: solo se elige tu personaje (los rivales los pone la torre).
var modo_torre := false
var lado := 1   # online: 1 = sos el J1 (host), 2 = sos el J2
var listos: Array[bool] = [false, false]

var datos_silueta: CharacterData
var preview_p1: Luchador
var preview_bot: Luchador


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_armar_slots()

	# Los bloqueados se muestran como una silueta oscura.
	datos_silueta = CharacterData.new()
	datos_silueta.nombre = "???"
	datos_silueta.color_p1 = Color(0.17, 0.16, 0.24)
	datos_silueta.color_p2 = Color(0.17, 0.16, 0.24)

	preview_p1 = _crear_preview(1, X_P1)
	preview_bot = _crear_preview(2, X_BOT)
	dificultad = ultima_dificultad
	if modo_torre:
		preview_bot.get_parent().visible = false
	if online:
		lado = Red.lado_local()
		cursor_bot = 1  # el J2 arranca en Franco
		Red.cursor_rival.connect(_al_mover_rival)
		Red.eleccion_rival.connect(_al_elegir_rival)
		Red.empezar.connect(_al_empezar)
	_actualizar_previews()
	Sonido.musica("menu")
	Sonido.tocar("voz_elegi")


func _armar_slots() -> void:
	var jugables := {
		"gonza": PersonajeGonza.crear(), "franco": PersonajeFranco.crear(),
		"elias": PersonajeElias.crear(), "ian": PersonajeIan.crear(),
		"katana": PersonajeKatana.crear(), "tizi": PersonajeTizi.crear(), "fede": PersonajeFede.crear(),
		"psico": PersonajePsico.crear(), "mateo": PersonajeMateo.crear(),
	}
	var n_relleno := 0
	for e: Dictionary in EQUIPO:
		var s := {
			"nombre": e.nombre if jugables.has(e.id) else NOMBRE_BLOQUEADO, "icono": _icono(e.id),
			"stats": e.stats, "datos": null, "libre": false,
		}
		if jugables.has(e.id):
			s.datos = jugables[e.id]
			s.libre = true
			if e.id == "franco" and not online:
				s.skins = [s.datos, PersonajeFranco.crear(1)]  # Franco y FrancoB
			if e.id == "elias" and not online:
				s.skins = [s.datos, PersonajeElias.crear(1)]  # Elias y EliasB
		if s.icono == null:
			n_relleno += 1
			s.icono = _relleno(n_relleno)
		if e.id == "gabriel":  # se ve pero todavía no se puede elegir
			s.nombre = e.nombre
			s.vista = PersonajeGabi.crear()
		slots.append(s)
	# Fila 2: Aleatorio (elige uno de los jugables al azar) y los futuros.
	slots.append({
		"nombre": "Aleatorio", "icono": _textura("res://icons/generico.png"),
		"stats": [], "datos": null, "libre": true, "aleatorio": true,
	})
	for nombre: String in FUTUROS:
		n_relleno += 1
		if nombre == "adrian":
			if Opciones.desbloqueado("adrian") and not online:
				var ic := _icono("adrian")
				slots.append({
					"nombre": "Doris", "icono": ic if ic else _relleno(n_relleno),
					"stats": [], "datos": PersonajeAdrian.crear(), "libre": true,
				})
			else:
				slots.append({
					"nombre": "???", "icono": _relleno(n_relleno),
					"stats": [], "datos": null, "libre": false,
				})
			continue
		if nombre == "delphi" or nombre == "increible":
			var ic_d := _icono(nombre)
			var dat := Torre.crear_personaje(nombre)
			slots.append({
				"nombre": dat.nombre, "icono": ic_d if ic_d else _relleno(n_relleno),
				"stats": [], "datos": dat, "libre": true,
			})
			continue
		slots.append({
			"nombre": NOMBRE_BLOQUEADO, "icono": _relleno(n_relleno),
			"stats": [], "datos": null, "libre": false,
		})
	while slots.size() < COLUMNAS * FILAS:
		n_relleno += 1
		slots.append({
			"nombre": NOMBRE_BLOQUEADO, "icono": _relleno(n_relleno),
			"stats": [], "datos": null, "libre": false,
		})


## Ícono de un personaje: icons/<id>.png (también acepta la primera en mayúscula).
func _icono(id: String) -> Texture2D:
	var t := _textura("res://icons/%s.png" % id)
	if t == null:
		t = _textura("res://icons/%s.png" % id.capitalize())
	return t


func _textura(ruta: String) -> Texture2D:
	if ResourceLoader.exists(ruta):
		return load(ruta) as Texture2D
	return null


## Colores de relleno (icons/bloqueado_01..08), en ciclo.
func _relleno(n: int) -> Texture2D:
	return _textura("res://icons/bloqueado_%02d.png" % ((n - 1) % 8 + 1))


func _crear_preview(j: int, x: float) -> Luchador:
	# El luchador se dibuja con los pies en SUELO_Y; lo metemos en un nodo
	# escalado y corrido para que quede del tamaño y en el lugar que queremos.
	var soporte := Node2D.new()
	soporte.scale = Vector2(ESCALA_LUCHADOR, ESCALA_LUCHADOR)
	soporte.position = Vector2(x, PISO_PREVIEW - Luchador.SUELO_Y * ESCALA_LUCHADOR)
	add_child(soporte)
	var l := Luchador.new()
	l.configurar(datos_silueta, j, null)
	soporte.add_child(l)
	l.reiniciar(0.0, 1 if j == 1 else -1)
	return l


## El bot es el siguiente personaje libre después del tuyo (en ronda):
## Gonza → Franco → Elias → Ian → Gonza.
func _actualizar_bot() -> void:
	# Mientras el J1 elige su personaje, el cursor del bot queda quieto en
	# Aleatorio; en el segundo paso arranca ahí y lo mueve el J1.
	if fase != 0 or online:
		return
	for i in slots.size():
		if slots[i].get("aleatorio", false):
			cursor_bot = i
			return


## Los datos del slot i con la skin dada (sin skins, los de siempre).
func _datos(i: int, skin: int) -> CharacterData:
	var sk: Array = slots[i].get("skins", [])
	if sk.is_empty():
		return slots[i].datos
	return sk[clampi(skin, 0, sk.size() - 1)]


## Índices de los personajes jugables (sin el Aleatorio).
func _jugables() -> Array:
	var res := []
	for i in slots.size():
		if slots[i].libre and not slots[i].get("aleatorio", false):
			res.append(i)
	return res


## El J1 se muestra con su dibujo solo si está libre; los bloqueados, en silueta.
func _actualizar_previews() -> void:
	_actualizar_bot()
	var s := slots[cursor]
	var d: CharacterData = _datos(cursor, skin_p1)
	preview_p1.datos = d if (d and s.libre) else s.get("vista", datos_silueta)
	if s.get("aleatorio", false):
		preview_p1.datos = slots[_jugables()[0]].datos  # después gira (ver _physics_process)
	preview_p1.frame_estado = 0
	var sb := slots[cursor_bot]
	var db: CharacterData = _datos(cursor_bot, skin_bot)
	preview_bot.datos = db if (db and sb.libre) else sb.get("vista", datos_silueta)
	if sb.get("aleatorio", false):
		preview_bot.datos = slots[_jugables()[0]].datos
	preview_bot.frame_estado = 0


# ------------------------------------------------------------------ loop

# Va en _physics_process (siempre 60 por segundo): con _process las animaciones
# dependen de los FPS y en un monitor rápido o sin V-Sync van aceleradas.
func _physics_process(_delta: float) -> void:
	frames += 1
	if aviso_frames > 0:
		aviso_frames -= 1
	# Las vistas previas no pelean: avanzamos su animación a mano.
	for l in [preview_p1, preview_bot]:
		l.frame_estado += 1
		if l.festejando:
			l.frames_festejo += 1
	# Aleatorio: la vista previa va pasando por todos los jugables (ruleta).
	if frames % 12 == 0:
		var js := _jugables()
		var ruleta: CharacterData = slots[js[int(frames / 12.0) % js.size()]].datos
		if not _lista(1) and slots[cursor].get("aleatorio", false):
			preview_p1.datos = ruleta
		if not _lista(2) and slots[cursor_bot].get("aleatorio", false):
			preview_bot.datos = ruleta
	preview_p1.queue_redraw()
	preview_bot.queue_redraw()
	queue_redraw()

	if confirmado:
		frames_confirmado += 1
		if frames_confirmado >= 70:
			set_physics_process(false)
			elegido.emit(_datos(elegido_idx, elegido_skin), _datos(bot_idx, bot_skin))
		return
	# Unos frames de gracia para que la tecla que abrió esta pantalla no elija sola.
	if frames > 8:
		if online:
			_leer_input_online()
		else:
			_leer_input()


## ¿Ya eligió el lado j (1 = izquierda, 2 = derecha)?
func _lista(j: int) -> bool:
	if online:
		return listos[j - 1]
	return fase >= 1 if j == 1 else (fase >= 2 or confirmado)


func _apreto(a: String, b: String) -> bool:
	# Espacio también es "ui_accept" en Godot, pero acá cambia la skin: no elige.
	if b == "ui_accept" and Input.is_physical_key_pressed(KEY_SPACE):
		return Input.is_action_just_pressed(a)
	return Input.is_action_just_pressed(a) or Input.is_action_just_pressed(b)


func _leer_input() -> void:
	if Input.is_action_just_pressed("pausa"):
		Sonido.tocar("menu_volver")
		if fase == 2:
			# Vuelve a elegir el rival.
			fase = 1
			preview_bot.festejando = false
			_actualizar_previews()
			return
		if fase == 1:
			# Vuelve a elegir el propio.
			fase = 0
			preview_p1.festejando = false
			aviso_frames = 0
			_actualizar_previews()
			return
		set_physics_process(false)
		volver.emit()
		return

	if fase == 2:
		_leer_dificultad()
		return

	var dx := 0
	var dy := 0
	if _apreto("p1_izquierda", "ui_left"):
		dx -= 1
	if _apreto("p1_derecha", "ui_right"):
		dx += 1
	if _apreto("p1_arriba", "ui_up"):
		dy -= 1
	if _apreto("p1_abajo", "ui_down"):
		dy += 1
	if dx != 0 or dy != 0:
		var actual := cursor if fase == 0 else cursor_bot
		var col := posmod(actual % COLUMNAS + dx, COLUMNAS)
		var fila := posmod(actual / COLUMNAS + dy, FILAS)
		if fase == 0:
			cursor = fila * COLUMNAS + col
			skin_p1 = 0
		else:
			cursor_bot = fila * COLUMNAS + col
			skin_bot = 0
		aviso_frames = 0
		Sonido.tocar("menu_mover")
		_actualizar_previews()

	# Espacio: cambia la skin del personaje que se está mirando (si tiene).
	if Input.is_action_just_pressed("ui_select"):
		var i_s := cursor if fase == 0 else cursor_bot
		var sk: Array = slots[i_s].get("skins", [])
		if sk.size() > 1:
			if fase == 0:
				skin_p1 = (skin_p1 + 1) % sk.size()
			else:
				skin_bot = (skin_bot + 1) % sk.size()
			Sonido.tocar("menu_mover")
			_actualizar_previews()

	if _apreto("p1_pina", "ui_accept"):
		var i := cursor if fase == 0 else cursor_bot
		if not slots[i].libre:
			aviso = "PRÓXIMAMENTE"
			aviso_frames = 50
			Sonido.tocar("menu_error")
			return
		var idx := i
		if slots[i].get("aleatorio", false):
			idx = _jugables().pick_random()
		Sonido.tocar("menu_elegir")
		Sonido.tocar("voz_listo")  # "Ready": personaje elegido
		if fase == 0:
			# Primer paso: el tuyo. Ahora se elige el del bot.
			elegido_idx = idx
			elegido_skin = skin_p1 if idx == i else 0
			preview_p1.datos = _datos(idx, elegido_skin)
			preview_p1.festejar()  # pose de victoria al elegirlo
			fase = 1
			if modo_torre:
				confirmado = true  # en la torre no se elige rival
		else:
			bot_idx = idx
			bot_skin = skin_bot if idx == i else 0
			preview_bot.datos = _datos(idx, bot_skin)
			preview_bot.festejar()
			fase = 2  # falta la dificultad


## Tercer paso: ← → cambia la dificultad, A o Enter arranca.
func _leer_dificultad() -> void:
	var i := OPCIONES_DIFICULTAD.find(dificultad)
	if _apreto("p1_izquierda", "ui_left"):
		i = posmod(i - 1, OPCIONES_DIFICULTAD.size())
		Sonido.tocar("menu_mover")
	if _apreto("p1_derecha", "ui_right"):
		i = posmod(i + 1, OPCIONES_DIFICULTAD.size())
		Sonido.tocar("menu_mover")
	dificultad = OPCIONES_DIFICULTAD[i]
	if _apreto("p1_pina", "ui_accept"):
		ultima_dificultad = dificultad
		Sonido.tocar("menu_elegir")
		confirmado = true


func _nombre_dificultad(d: int) -> String:
	return "PRÁCTICA (QUIETO)" if d < 0 else ControladorBot.NOMBRES[d].to_upper()


# ------------------------------------------------------------------ online (LAN)

func _mi_cursor() -> int:
	return cursor if lado == 1 else cursor_bot


func _leer_input_online() -> void:
	var yo := lado - 1
	if Input.is_action_just_pressed("pausa"):
		Sonido.tocar("menu_volver")
		if listos[yo]:
			# Vuelve a elegir (si el host todavía no arrancó la pelea).
			listos[yo] = false
			_vista(lado).festejando = false
			_actualizar_preview(lado)
			Red.enviar_eleccion(-1)
			return
		set_physics_process(false)
		volver.emit()
		return
	if listos[yo]:
		return

	var dx := 0
	var dy := 0
	if _apreto("p1_izquierda", "ui_left"):
		dx -= 1
	if _apreto("p1_derecha", "ui_right"):
		dx += 1
	if _apreto("p1_arriba", "ui_up"):
		dy -= 1
	if _apreto("p1_abajo", "ui_down"):
		dy += 1
	if dx != 0 or dy != 0:
		var actual := _mi_cursor()
		var col := posmod(actual % COLUMNAS + dx, COLUMNAS)
		var fila := posmod(actual / COLUMNAS + dy, FILAS)
		_poner_cursor(lado, fila * COLUMNAS + col)
		aviso_frames = 0
		Sonido.tocar("menu_mover")
		Red.enviar_cursor(_mi_cursor())

	if _apreto("p1_pina", "ui_accept"):
		var i := _mi_cursor()
		if not slots[i].libre:
			aviso = "PRÓXIMAMENTE"
			aviso_frames = 50
			Sonido.tocar("menu_error")
			return
		var idx := i
		if slots[i].get("aleatorio", false):
			idx = _jugables().pick_random()  # sale acá y se le manda al rival ya resuelto
		Sonido.tocar("menu_elegir")
		Sonido.tocar("voz_listo")
		_marcar_listo(lado, idx)
		Red.enviar_eleccion(idx)
		_chequear_inicio()


func _poner_cursor(j: int, i: int) -> void:
	if j == 1:
		cursor = i
	else:
		cursor_bot = i
	_actualizar_preview(j)


func _vista(j: int) -> Luchador:
	return preview_p1 if j == 1 else preview_bot


## Vista previa de un solo lado (online cada lado se mueve por separado).
func _actualizar_preview(j: int) -> void:
	var s := slots[cursor if j == 1 else cursor_bot]
	var d: CharacterData = s.datos
	var v := _vista(j)
	v.datos = d if (d and s.libre) else s.get("vista", datos_silueta)
	if s.get("aleatorio", false):
		v.datos = slots[_jugables()[0]].datos
	v.frame_estado = 0


func _marcar_listo(j: int, idx: int) -> void:
	listos[j - 1] = true
	if j == 1:
		elegido_idx = idx
	else:
		bot_idx = idx
	var v := _vista(j)
	v.datos = slots[idx].datos
	v.festejar()


func _al_mover_rival(i: int) -> void:
	if confirmado or i < 0 or i >= slots.size():
		return
	_poner_cursor(3 - lado, i)


func _al_elegir_rival(idx: int) -> void:
	if confirmado:
		return
	var j := 3 - lado
	if idx < 0:
		listos[j - 1] = false
		_vista(j).festejando = false
		_actualizar_preview(j)
		return
	Sonido.tocar("voz_listo")
	_marcar_listo(j, idx)
	_chequear_inicio()


## El host decide cuándo arrancar (así las dos PCs arrancan con lo mismo).
func _chequear_inicio() -> void:
	if Red.es_host and listos[0] and listos[1] and not confirmado:
		Red.enviar_empezar(elegido_idx, bot_idx)
		_al_empezar(elegido_idx, bot_idx)


func _al_empezar(idx_j1: int, idx_j2: int) -> void:
	if confirmado:
		return
	for j in [1, 2]:
		var idx: int = idx_j1 if j == 1 else idx_j2
		if not listos[j - 1] or (elegido_idx if j == 1 else bot_idx) != idx:
			_marcar_listo(j, idx)
	confirmado = true
	frames_confirmado = 0


func _nombre_lado(j: int) -> String:
	var n := Red.nombre_jugador(j)
	return "%s (vos)" % n if j == lado else n


func _dibujar_estado_online() -> void:
	if confirmado:
		_texto("¡A PELEAR!", CENTRO, 470, 30, COLOR_CURSOR, 8)
		return
	var p := 0.6 + 0.4 * sin(frames * 0.15)
	var rival := 3 - lado
	if not listos[rival - 1]:
		_texto("ELIGIENDO…", X_P1 if rival == 1 else X_BOT, 512, 20, Color(1, 1, 1, p), 6)
	if listos[lado - 1] and not listos[rival - 1]:
		_texto("Esperando al rival…", CENTRO, 470, 24, Color(1, 1, 1, p), 6)


func _dibujar_cursores_online(pulso: float) -> void:
	for j in [1, 2]:
		var r := _rect_slot(cursor if j == 1 else cursor_bot)
		var col := COLOR_P1 if j == 1 else COLOR_BOT
		if j == lado:
			col = COLOR_CURSOR
		if _lista(j):
			draw_rect(r.grow(2), Color.WHITE, false, 3.0)
		else:
			draw_rect(r.grow(5 if j == lado else 3), Color(col, pulso if j == lado else 0.9), false, 4.0)
		if j == 1:
			_etiqueta(Vector2(r.get_center().x, r.position.y - 14), "1P", COLOR_P1)
		else:
			_etiqueta(Vector2(r.get_center().x, r.end.y - 10), "2P", COLOR_BOT)


# ------------------------------------------------------------------ dibujo

func _draw() -> void:
	_dibujar_fondo()
	_texto("ELEGÍ TU LUCHADOR", CENTRO, 60, 42, Color.WHITE, 10)

	if online:
		_texto_alineado("J1", Vector2(40, 140), 200, HORIZONTAL_ALIGNMENT_LEFT, 56, COLOR_P1, 10)
		_texto_alineado("J2", Vector2(1040, 140), 200, HORIZONTAL_ALIGNMENT_RIGHT, 56, COLOR_BOT, 10)
		_texto_alineado(_nombre_lado(1), Vector2(40, 176), 400, HORIZONTAL_ALIGNMENT_LEFT, 20, Color.WHITE, 5)
		_texto_alineado(_nombre_lado(2), Vector2(840, 176), 400, HORIZONTAL_ALIGNMENT_RIGHT, 20, Color.WHITE, 5)
	else:
		_texto_alineado("1P", Vector2(40, 140), 200, HORIZONTAL_ALIGNMENT_LEFT, 56, COLOR_P1, 10)
		_texto_alineado("TORRE" if modo_torre else "BOT", Vector2(1040, 140), 200, HORIZONTAL_ALIGNMENT_RIGHT, 56, COLOR_BOT, 10)
		if modo_torre:
			_dibujar_lista_torre()

	# Aura al confirmar (se dibuja detrás del personaje)
	var pulso_aura := 0.5 + 0.5 * sin(frames * 0.4)
	if _lista(1):
		draw_circle(Vector2(X_P1, PISO_PREVIEW - 150), 150.0 + pulso_aura * 12.0, Color(1.0, 0.85, 0.2, 0.25 + 0.15 * pulso_aura))
	if _lista(2):
		draw_circle(Vector2(X_BOT, PISO_PREVIEW - 150), 150.0 + pulso_aura * 12.0, Color(1.0, 0.85, 0.2, 0.25 + 0.15 * pulso_aura))

	# Nombres debajo de cada personaje
	var s1 := slots[elegido_idx if _lista(1) else cursor]
	var sb := slots[bot_idx if _lista(2) else cursor_bot]
	_texto(String(s1.nombre).to_upper(), X_P1, 488, 34, Color.WHITE, 8)
	if not modo_torre:
		_texto(String(sb.nombre).to_upper(), X_BOT, 488, 34, Color.WHITE, 8)
	# Skin (si el personaje tiene más de una)
	var n1: int = s1.get("skins", []).size()
	if n1 > 1:
		_texto("SKIN %d/%d  (Espacio)" % [(elegido_skin if _lista(1) else skin_p1) + 1, n1], X_P1, 452, 16, COLOR_CURSOR, 4)
	var nb: int = sb.get("skins", []).size()
	if nb > 1 and not modo_torre:
		_texto("SKIN %d/%d  (Espacio)" % [(bot_skin if _lista(2) else skin_bot) + 1, nb], X_BOT, 452, 16, COLOR_CURSOR, 4)

	_texto("VS", CENTRO, 150, 64, COLOR_CURSOR, 12)
	_dibujar_stats(s1, sb)

	for i in COLUMNAS * FILAS:
		_dibujar_slot(i, _rect_slot(i))
	_dibujar_cursores()

	if aviso_frames > 0:
		var alfa := clampf(aviso_frames / 15.0, 0.0, 1.0)
		var x_aviso := (X_P1 if lado == 1 else X_BOT) if online else (X_P1 if fase == 0 else X_BOT)
		_texto(aviso, x_aviso, 138, 38, Color(1.0, 0.35, 0.3, alfa), 10)
	if _lista(1):
		_texto("¡LISTO!", X_P1, 140, 48, COLOR_CURSOR, 12)
	if _lista(2) and not modo_torre:
		_texto("¡LISTO!", X_BOT, 140, 48, COLOR_CURSOR, 12)
	if online:
		_dibujar_estado_online()
	else:
		_dibujar_dificultad()
	if not online and not confirmado and fase == 1:
		var p := 0.6 + 0.4 * sin(frames * 0.15)
		_texto("ELEGÍ EL RIVAL (CPU)", X_BOT, 512, 20, Color(1.0, 0.75, 0.75, p), 6)

	var ayuda := "Flechas: mover   ·   A o Enter: elegir   ·   Esc: volver"
	if online:
		ayuda = "Flechas: mover   ·   A o Enter: elegir   ·   Esc: salir de la sala"
		if listos[lado - 1] and not confirmado:
			ayuda = "Esc: cambiar tu personaje"
	elif fase == 1:
		ayuda = "Flechas: mover   ·   A o Enter: elegir rival   ·   Esc: cambiar tu personaje"
	elif fase == 2:
		ayuda = "← →: dificultad   ·   A o Enter: ¡a pelear!   ·   Esc: cambiar el rival"
	_texto(ayuda, CENTRO, 714, 15, Color(1, 1, 1, 0.55), 3)


## Modo Torre: en el lado derecho, solo cuántos pisos hay (sin spoilers).
func _dibujar_lista_torre() -> void:
	_texto("¿Quién te espera arriba?", X_BOT, 280, 22, Color(1.0, 0.75, 0.75), 5)
	var pulso := 0.4 + 0.3 * sin(frames * 0.1)
	_texto("?", X_BOT, 410, 110, Color(1, 1, 1, pulso), 10)


## Selector de dificultad (contra la CPU), entre las stats y la grilla.
func _dibujar_dificultad() -> void:
	if modo_torre or (fase < 2 and not confirmado):
		return
	var activo := fase == 2 and not confirmado
	var caja := Rect2(CENTRO - 190, 448, 380, 44)
	draw_rect(caja, Color(0.05, 0.04, 0.1, 0.85))
	draw_rect(caja, Color(COLOR_CURSOR, 0.9 if activo else 0.4), false, 2.0)
	var p := 0.6 + 0.4 * sin(frames * 0.2) if activo else 1.0
	var t := _nombre_dificultad(dificultad)
	if activo:
		t = "◀  %s  ▶" % t
	_texto("DIFICULTAD", CENTRO, 440, 16, Color(1, 1, 1, 0.7), 4)
	var col := COLOR_CURSOR
	match dificultad:
		-1:
			col = Color(0.7, 0.7, 0.8)
		0:
			col = Color(0.45, 0.95, 0.5)
		2:
			col = Color(1.0, 0.45, 0.35)
	_texto(t, CENTRO, 480, 26, Color(col, p), 6)


func _dibujar_fondo() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.06, 0.05, 0.12))
	for x in range(0, 1281, 80):
		draw_line(Vector2(x, 0), Vector2(x, 720), Color(0.6, 0.3, 1.0, 0.06), 2.0)
	for y in range(0, 721, 60):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.6, 0.3, 1.0, 0.06), 2.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 92), Vector2(480, 92), Vector2(420, 500), Vector2(0, 500)]), Color(0.15, 0.3, 0.75, 0.35))
	draw_colored_polygon(PackedVector2Array([
		Vector2(1280, 92), Vector2(800, 92), Vector2(860, 500), Vector2(1280, 500)]), Color(0.8, 0.18, 0.22, 0.35))
	draw_line(Vector2(480, 92), Vector2(420, 500), Color(COLOR_P1, 0.8), 3.0)
	draw_line(Vector2(800, 92), Vector2(860, 500), Color(COLOR_BOT, 0.8), 3.0)
	draw_rect(Rect2(0, Y_GRILLA - 22, 1280, FILAS * (ALTO_SLOT + SEPARACION) + 30), Color(0, 0, 0, 0.35))


## Stats en escala 1-10: J1 crece hacia la izquierda, el bot hacia la derecha.
func _dibujar_stats(s1: Dictionary, sb: Dictionary) -> void:
	# Los que todavía no están hechos no muestran stats: solo "Próximamente...".
	if not s1.libre or not sb.libre:
		_texto("Próximamente...", CENTRO, 330, 34, Color(1, 1, 1, 0.8), 8)
		return
	for k in NOMBRES_STATS.size():
		var y := 205.0 + k * 58.0
		_texto(NOMBRES_STATS[k], CENTRO, y, 20, Color.WHITE, 5)
		var v1 := _stat(s1, k)
		var vb := _stat(sb, k)
		for s in 10:
			var r1 := Rect2(CENTRO - 8.0 - (s + 1) * 15.0, y + 10, 12, 18)
			var rb := Rect2(CENTRO + 8.0 + s * 15.0 + 3.0, y + 10, 12, 18)
			draw_rect(r1, COLOR_P1 if v1 >= 0 and s < roundi(v1) else Color(0.18, 0.18, 0.25))
			if not modo_torre:  # en la torre no hay un rival elegido
				draw_rect(rb, COLOR_BOT if vb >= 0 and s < roundi(vb) else Color(0.18, 0.18, 0.25))
		_texto("?" if v1 < 0 else str(roundi(v1)), CENTRO - 180, y + 27, 22, COLOR_P1, 5)
		if not modo_torre:
			_texto("?" if vb < 0 else str(roundi(vb)), CENTRO + 180, y + 27, 22, COLOR_BOT, 5)


## Devuelve -1 si no hay stats (se muestra "?").
func _stat(s: Dictionary, k: int) -> float:
	var d: CharacterData = s.datos
	if d:
		match k:
			0:
				return d.stat_ataque()
			1:
				return d.stat_defensa()
			2:
				return d.stat_rango()
		return d.stat_velocidad()
	return -1.0


func _rect_slot(i: int) -> Rect2:
	var ancho_total := COLUMNAS * ANCHO_SLOT + (COLUMNAS - 1) * SEPARACION
	var x0 := (1280.0 - ancho_total) / 2.0
	var col := i % COLUMNAS
	var fila := i / COLUMNAS
	return Rect2(x0 + col * (ANCHO_SLOT + SEPARACION), Y_GRILLA + fila * (ALTO_SLOT + SEPARACION), ANCHO_SLOT, ALTO_SLOT)


func _dibujar_slot(i: int, r: Rect2) -> void:
	var s := slots[i]
	var tex: Texture2D = s.icono
	draw_rect(r, Color(0.05, 0.05, 0.08))
	var adentro := r.grow(-3)
	if tex:
		var tinte := Color.WHITE if s.libre else Color(0.42, 0.42, 0.48)
		draw_texture_rect(tex, adentro, false, tinte)
	else:
		draw_rect(adentro, Color(0.09, 0.09, 0.13))
	if s.nombre == "???":
		_texto("?", r.get_center().x, r.get_center().y + 10, 28, Color(1, 1, 1, 0.45), 4)
	if s.get("aleatorio", false):
		draw_rect(adentro, Color(0, 0, 0, 0.35))
		_texto("?", r.get_center().x, r.get_center().y + 16, 46, Color(1.0, 0.85, 0.25), 6)
	if not s.libre:
		_candado(r.end - Vector2(12, 12))
	draw_rect(r, Color(0.5, 0.5, 0.65, 0.8), false, 2.0)


func _candado(p: Vector2) -> void:
	var col := Color(0.85, 0.78, 0.55)
	draw_arc(p + Vector2(0, -4), 5.0, PI, TAU, 10, col, 2.5)
	draw_rect(Rect2(p + Vector2(-7, -4), Vector2(14, 11)), col)
	draw_circle(p + Vector2(0, 1), 1.8, Color(0.1, 0.1, 0.12))


func _dibujar_cursores() -> void:
	var pulso := 0.6 + 0.4 * sin(frames * 0.15)
	if online:
		_dibujar_cursores_online(pulso)
		return
	if modo_torre:
		var rt := _rect_slot(cursor)
		if fase == 0:
			draw_rect(rt.grow(5), Color(COLOR_CURSOR, pulso), false, 4.0)
		else:
			draw_rect(rt.grow(2), Color.WHITE, false, 3.0)
		_etiqueta(Vector2(rt.get_center().x, rt.position.y - 14), "1P", COLOR_P1)
		return
	# El cursor que se está moviendo parpadea; el otro queda fijo.
	var rb := _rect_slot(cursor_bot)
	if fase == 1:
		draw_rect(rb.grow(5), Color(COLOR_BOT, pulso), false, 4.0)
	else:
		draw_rect(rb.grow(2), Color(COLOR_BOT, 0.9), false, 3.0)
	_etiqueta(Vector2(rb.get_center().x, rb.end.y - 10), "CPU", COLOR_BOT)
	var r1 := _rect_slot(cursor)
	if fase == 0:
		draw_rect(r1.grow(5), Color(COLOR_CURSOR, pulso), false, 4.0)
	else:
		draw_rect(r1.grow(2), Color.WHITE, false, 3.0)
	_etiqueta(Vector2(r1.get_center().x, r1.position.y - 14), "1P", COLOR_P1)


func _etiqueta(c: Vector2, t: String, col: Color) -> void:
	draw_rect(Rect2(c - Vector2(20, 10), Vector2(40, 20)), col)
	_texto(t, c.x, c.y + 6, 16, Color.WHITE, 3)


func _texto(t: String, cx: float, y: float, tam: int, col: Color, borde := 6) -> void:
	_texto_alineado(t, Vector2(cx - 500, y), 1000, HORIZONTAL_ALIGNMENT_CENTER, tam, col, borde)


func _texto_alineado(t: String, pos: Vector2, ancho: float, alin: HorizontalAlignment, tam: int, col: Color, borde := 5) -> void:
	var fuente := ThemeDB.fallback_font
	if borde > 0:
		draw_string_outline(fuente, pos, t, alin, ancho, tam, borde, Color(0, 0, 0, col.a))
	draw_string(fuente, pos, t, alin, ancho, tam, col)
