class_name SeleccionPersonaje
extends Control
## Pantalla de selección estilo Street Fighter: J1 a la izquierda, el bot a la
## derecha, las stats de los dos en el medio y la grilla de personajes abajo.
## Por ahora solo el Genérico está libre; el resto se ve pero está bloqueado.

signal elegido(datos_p1: CharacterData, datos_p2: CharacterData)
signal volver

const COLUMNAS := 10
const FILAS := 2
const TAM_SLOT := 72.0
const SEPARACION := 8.0
const Y_GRILLA := 520.0
const ESCALA_LUCHADOR := 1.45
const PISO_PREVIEW := 440.0
const X_P1 := 250.0
const X_BOT := 1030.0
const CENTRO := 640.0

const COLOR_P1 := Color(0.3, 0.6, 1.0)
const COLOR_BOT := Color(1.0, 0.35, 0.35)
const COLOR_CURSOR := Color(1.0, 0.85, 0.2)

## CharacterData o null (bloqueado). El índice es el lugar en la grilla.
var roster: Array = []
var cursor := 0
var cursor_bot := 0
var confirmado := false
var frames := 0
var frames_confirmado := 0
var aviso := ""
var aviso_frames := 0

var datos_silueta: CharacterData
var preview_p1: Luchador
var preview_bot: Luchador


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	roster.resize(COLUMNAS * FILAS)  # todo null = bloqueado
	roster[0] = PersonajeGenerico.crear()

	# Los bloqueados se muestran como una silueta oscura.
	datos_silueta = CharacterData.new()
	datos_silueta.nombre = "???"
	datos_silueta.color_p1 = Color(0.17, 0.16, 0.24)
	datos_silueta.color_p2 = Color(0.17, 0.16, 0.24)

	preview_p1 = _crear_preview(1, X_P1)
	preview_bot = _crear_preview(2, X_BOT)
	_actualizar_previews()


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


func _datos(i: int) -> CharacterData:
	return roster[i] as CharacterData


func _actualizar_previews() -> void:
	var d := _datos(cursor)
	preview_p1.datos = d if d else datos_silueta
	var db := _datos(cursor_bot)
	preview_bot.datos = db if db else datos_silueta


# ------------------------------------------------------------------ loop

func _process(_delta: float) -> void:
	frames += 1
	if aviso_frames > 0:
		aviso_frames -= 1
	preview_p1.queue_redraw()
	preview_bot.queue_redraw()
	queue_redraw()

	if confirmado:
		frames_confirmado += 1
		preview_p1.frame_estado += 1
		if frames_confirmado >= 55:
			set_process(false)
			elegido.emit(_datos(cursor), _datos(cursor_bot))
		return
	# Unos frames de gracia para que la tecla que abrió esta pantalla no elija sola.
	if frames > 8:
		_leer_input()


func _apreto(a: String, b: String) -> bool:
	return Input.is_action_just_pressed(a) or Input.is_action_just_pressed(b)


func _leer_input() -> void:
	if Input.is_action_just_pressed("pausa"):
		set_process(false)
		volver.emit()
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
		var col := posmod(cursor % COLUMNAS + dx, COLUMNAS)
		var fila := posmod(cursor / COLUMNAS + dy, FILAS)
		cursor = fila * COLUMNAS + col
		aviso_frames = 0
		_actualizar_previews()

	if _apreto("p1_pina", "ui_accept"):
		if _datos(cursor) == null:
			aviso = "BLOQUEADO"
			aviso_frames = 50
		else:
			confirmado = true
			# Pose de "cargando" con aura dorada como festejo.
			preview_p1.estado = Luchador.Estado.CARGANDO
			preview_p1.boton_carga = "pina"
			preview_p1.frame_estado = preview_p1.datos.frames_umbral_carga


# ------------------------------------------------------------------ dibujo

func _draw() -> void:
	_dibujar_fondo()
	_texto("ELEGÍ TU LUCHADOR", CENTRO, 60, 42, Color.WHITE, 10)

	# Etiquetas de cada lado
	_texto_alineado("1P", Vector2(40, 140), 200, HORIZONTAL_ALIGNMENT_LEFT, 56, COLOR_P1, 10)
	_texto_alineado("BOT", Vector2(1040, 140), 200, HORIZONTAL_ALIGNMENT_RIGHT, 56, COLOR_BOT, 10)

	# Nombres debajo de cada personaje
	var d1 := _datos(cursor)
	var db := _datos(cursor_bot)
	_texto(d1.nombre.to_upper() if d1 else "???", X_P1, 488, 34, Color.WHITE, 8)
	if d1 == null:
		_texto("BLOQUEADO", X_P1, 512, 18, Color(1, 1, 1, 0.5), 4)
	_texto(db.nombre.to_upper() if db else "???", X_BOT, 488, 34, Color.WHITE, 8)

	# VS y stats en el medio
	_texto("VS", CENTRO, 150, 64, COLOR_CURSOR, 12)
	_dibujar_stats(d1, db)

	# Grilla
	for i in COLUMNAS * FILAS:
		_dibujar_slot(i, _rect_slot(i))
	_dibujar_cursores()

	if aviso_frames > 0:
		var alfa := clampf(aviso_frames / 15.0, 0.0, 1.0)
		_texto(aviso, X_P1, 182, 38, Color(1.0, 0.35, 0.3, alfa), 10)
	if confirmado:
		_texto("¡LISTO!", X_P1, 182, 48, COLOR_CURSOR, 12)

	_texto("A/D/W/S o flechas: mover   ·   F o Enter: elegir   ·   Esc: volver", CENTRO, 710, 16, Color(1, 1, 1, 0.55), 3)


func _dibujar_fondo() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.06, 0.05, 0.12))
	for x in range(0, 1281, 80):
		draw_line(Vector2(x, 0), Vector2(x, 720), Color(0.6, 0.3, 1.0, 0.06), 2.0)
	for y in range(0, 721, 60):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.6, 0.3, 1.0, 0.06), 2.0)
	# paneles inclinados de cada jugador
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 92), Vector2(480, 92), Vector2(420, 500), Vector2(0, 500)]), Color(0.15, 0.3, 0.75, 0.35))
	draw_colored_polygon(PackedVector2Array([
		Vector2(1280, 92), Vector2(800, 92), Vector2(860, 500), Vector2(1280, 500)]), Color(0.8, 0.18, 0.22, 0.35))
	draw_line(Vector2(480, 92), Vector2(420, 500), Color(COLOR_P1, 0.8), 3.0)
	draw_line(Vector2(800, 92), Vector2(860, 500), Color(COLOR_BOT, 0.8), 3.0)
	# franja de la grilla
	draw_rect(Rect2(0, Y_GRILLA - 22, 1280, FILAS * (TAM_SLOT + SEPARACION) + 30), Color(0, 0, 0, 0.35))


## Stats en escala 1-10: J1 crece hacia la izquierda, el bot hacia la derecha.
func _dibujar_stats(d1: CharacterData, db: CharacterData) -> void:
	var nombres: Array[String] = ["DEFENSA", "ATAQUE", "VELOCIDAD"]
	for k in nombres.size():
		var y := 225.0 + k * 70.0
		_texto(nombres[k], CENTRO, y, 20, Color.WHITE, 5)
		var v1 := _stat(d1, k)
		var vb := _stat(db, k)
		for s in 10:
			var r1 := Rect2(CENTRO - 8.0 - (s + 1) * 15.0, y + 10, 12, 18)
			var rb := Rect2(CENTRO + 8.0 + s * 15.0 + 3.0, y + 10, 12, 18)
			draw_rect(r1, COLOR_P1 if v1 >= 0 and s < roundi(v1) else Color(0.18, 0.18, 0.25))
			draw_rect(rb, COLOR_BOT if vb >= 0 and s < roundi(vb) else Color(0.18, 0.18, 0.25))
		_texto("?" if v1 < 0 else str(roundi(v1)), CENTRO - 180, y + 27, 22, COLOR_P1, 5)
		_texto("?" if vb < 0 else str(roundi(vb)), CENTRO + 180, y + 27, 22, COLOR_BOT, 5)


## Devuelve -1 si el personaje está bloqueado (se muestra "?").
func _stat(d: CharacterData, k: int) -> float:
	if d == null:
		return -1.0
	match k:
		0:
			return d.stat_defensa()
		1:
			return d.stat_ataque()
	return d.stat_velocidad()


func _rect_slot(i: int) -> Rect2:
	var ancho_total := COLUMNAS * TAM_SLOT + (COLUMNAS - 1) * SEPARACION
	var x0 := (1280.0 - ancho_total) / 2.0
	var col := i % COLUMNAS
	var fila := i / COLUMNAS
	return Rect2(x0 + col * (TAM_SLOT + SEPARACION), Y_GRILLA + fila * (TAM_SLOT + SEPARACION), TAM_SLOT, TAM_SLOT)


func _dibujar_slot(i: int, r: Rect2) -> void:
	var d := _datos(i)
	var centro := r.get_center()
	draw_rect(r, Color(0.05, 0.05, 0.08))
	if d:
		draw_rect(r.grow(-3), Color(0.14, 0.22, 0.45))
		_icono(centro, d.color_p1, false)
	else:
		draw_rect(r.grow(-3), Color(0.09, 0.09, 0.13))
		_icono(centro, Color(0.2, 0.2, 0.27), true)
		_candado(centro + Vector2(22, 22))
	draw_rect(r, Color(0.5, 0.5, 0.65, 0.8), false, 2.0)


## Iconito: busto del personaje (hombros, cabeza, vincha y ojo).
func _icono(c: Vector2, col: Color, bloqueado: bool) -> void:
	draw_rect(Rect2(c + Vector2(-22, 14), Vector2(44, 19)), col.darkened(0.15))
	draw_circle(c + Vector2(-12, 16), 10.0, col.darkened(0.15))
	draw_circle(c + Vector2(12, 16), 10.0, col.darkened(0.15))
	draw_circle(c + Vector2(0, -6), 16.0, col)
	if bloqueado:
		_texto("?", c.x, c.y + 3, 24, Color(1, 1, 1, 0.35), 0)
	else:
		draw_line(c + Vector2(-15, -14), c + Vector2(15, -14), Color(1, 1, 1, 0.9), 4.0)
		draw_rect(Rect2(c + Vector2(4, -8), Vector2(8, 4)), Color(0.1, 0.1, 0.15))


func _candado(p: Vector2) -> void:
	var col := Color(0.75, 0.7, 0.55)
	draw_arc(p + Vector2(0, -4), 5.0, PI, TAU, 10, col, 2.5)
	draw_rect(Rect2(p + Vector2(-7, -4), Vector2(14, 11)), col)
	draw_circle(p + Vector2(0, 1), 1.8, Color(0.1, 0.1, 0.12))


func _dibujar_cursores() -> void:
	var pulso := 0.6 + 0.4 * sin(frames * 0.15)
	# Bot (fijo por ahora)
	var rb := _rect_slot(cursor_bot)
	draw_rect(rb.grow(2), Color(COLOR_BOT, 0.9), false, 3.0)
	_etiqueta(Vector2(rb.get_center().x, rb.end.y - 10), "CPU", COLOR_BOT)
	# J1
	var r1 := _rect_slot(cursor)
	var col := COLOR_CURSOR if not confirmado else Color.WHITE
	draw_rect(r1.grow(5), Color(col, pulso), false, 4.0)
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
