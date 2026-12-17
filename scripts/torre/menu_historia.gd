class_name MenuHistoria
extends Control
## Modo Historia: los capítulos en fila. Los bloqueados se ven pero sin nombre
## (solo un candado). Se desbloquean en orden al completar el anterior; los que
## todavía no existen dicen en qué versión llegan.

signal elegido(indice: int)
signal volver

const ANCHO_CARTA := 250.0
const ALTO_CARTA := 330.0
const SEPARACION := 30.0
const Y_CARTA := 170.0
const CENTRO := 640.0
const COLOR_CURSOR := Color(1.0, 0.85, 0.2)

static var ultimo_cursor := 0

var cursor := 0
var frames := 0
var aviso := ""
var aviso_frames := 0
var temblor := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sonido.musica("menu")
	cursor = ultimo_cursor
	if not Torre.desbloqueado(cursor):
		cursor = 0


func _physics_process(_delta: float) -> void:
	frames += 1
	if aviso_frames > 0:
		aviso_frames -= 1
	if temblor > 0:
		temblor -= 1
	queue_redraw()
	if frames > 8:
		_leer_input()


func _apreto(a: String, b: String) -> bool:
	return Input.is_action_just_pressed(a) or Input.is_action_just_pressed(b)


func _leer_input() -> void:
	var n := Torre.CAPITULOS.size()
	if _apreto("p1_izquierda", "ui_left"):
		cursor = posmod(cursor - 1, n)
		aviso_frames = 0
		Sonido.tocar("menu_mover")
	if _apreto("p1_derecha", "ui_right"):
		cursor = posmod(cursor + 1, n)
		aviso_frames = 0
		Sonido.tocar("menu_mover")
	if Input.is_action_just_pressed("pausa"):
		Sonido.tocar("menu_volver")
		set_physics_process(false)
		volver.emit()
		return
	if _apreto("p1_pina", "ui_accept"):
		if Torre.desbloqueado(cursor):
			Sonido.tocar("menu_elegir")
			ultimo_cursor = cursor
			set_physics_process(false)
			elegido.emit(cursor)
		else:
			Sonido.tocar("menu_error")
			aviso = _texto_bloqueo(cursor)
			aviso_frames = 90
			temblor = 12


## Por qué está bloqueado (sin decir qué es).
func _texto_bloqueo(i: int) -> String:
	var c: Dictionary = Torre.CAPITULOS[i]
	if c.pisos.is_empty():
		return "Disponible en la versión %s" % c.get("version", "1.0")
	return "Completá el capítulo anterior para desbloquearlo"


# ------------------------------------------------------------------ dibujo

func _draw() -> void:
	_dibujar_fondo()
	_texto("MODO HISTORIA", CENTRO, 80, 56, COLOR_CURSOR, 12)
	_texto("Elegí un capítulo", CENTRO, 122, 22, Color(0.8, 0.7, 1.0), 5)

	var n := Torre.CAPITULOS.size()
	var total := n * ANCHO_CARTA + (n - 1) * SEPARACION
	var x0 := (1280.0 - total) / 2.0
	for i in n:
		var r := Rect2(x0 + i * (ANCHO_CARTA + SEPARACION), Y_CARTA, ANCHO_CARTA, ALTO_CARTA)
		if i == cursor and temblor > 0:
			r.position.x += sin(temblor * 2.2) * 6.0
		_dibujar_carta(i, r)

	if aviso_frames > 0:
		var alfa := clampf(aviso_frames / 20.0, 0.0, 1.0)
		_texto(aviso, CENTRO, 570, 24, Color(1.0, 0.45, 0.4, alfa), 6)
	_texto("← →: elegir   ·   A o Enter: jugar   ·   Esc: volver", CENTRO, 708, 16, Color(1, 1, 1, 0.6), 3)


func _dibujar_carta(i: int, r: Rect2) -> void:
	var c: Dictionary = Torre.CAPITULOS[i]
	var libre := Torre.desbloqueado(i)
	var elegida := i == cursor

	draw_rect(r, Color(0.1, 0.08, 0.2) if libre else Color(0.06, 0.05, 0.1))

	if libre:
		# Nombre (en dos líneas si hace falta) y cantidad de peleas.
		var palabras := String(c.nombre).to_upper().split(" ")
		var lineas: Array[String] = []
		var linea := ""
		for p in palabras:
			if linea != "" and (linea + " " + p).length() > 12:
				lineas.append(linea)
				linea = p
			else:
				linea = p if linea == "" else linea + " " + p
		lineas.append(linea)
		var y := r.get_center().y + 12 - (lineas.size() - 1) * 21
		for l in lineas:
			_texto(l, r.get_center().x, y, 34, Color.WHITE, 8)
			y += 42
	else:
		_candado(r.get_center() + Vector2(0, -5))

	var borde := Color(0.6, 0.3, 1.0, 0.7) if libre else Color(0.35, 0.35, 0.45, 0.6)
	draw_rect(r, borde, false, 2.0)
	if elegida:
		var pulso := 0.6 + 0.4 * sin(frames * 0.15)
		draw_rect(r.grow(6), Color(COLOR_CURSOR, pulso), false, 4.0)


func _candado(c: Vector2) -> void:
	var col := Color(0.75, 0.68, 0.5)
	draw_arc(c + Vector2(0, -22), 24.0, PI, TAU, 24, col, 9.0)
	draw_line(c + Vector2(-24, -22), c + Vector2(-24, -5), col, 9.0)
	draw_line(c + Vector2(24, -22), c + Vector2(24, -5), col, 9.0)
	draw_rect(Rect2(c + Vector2(-38, -8), Vector2(76, 60)), col)
	draw_circle(c + Vector2(0, 16), 8.0, Color(0.1, 0.1, 0.12))
	draw_rect(Rect2(c + Vector2(-3, 16), Vector2(6, 18)), Color(0.1, 0.1, 0.12))


func _dibujar_fondo() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.06, 0.05, 0.12))
	for x in range(0, 1281, 80):
		draw_line(Vector2(x, 0), Vector2(x, 720), Color(0.6, 0.3, 1.0, 0.06), 2.0)
	for y in range(0, 721, 60):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.6, 0.3, 1.0, 0.06), 2.0)


func _texto(t: String, cx: float, y: float, tam: int, col: Color, borde := 6) -> void:
	var fuente := ThemeDB.fallback_font
	var pos := Vector2(cx - 500, y)
	if borde > 0:
		draw_string_outline(fuente, pos, t, HORIZONTAL_ALIGNMENT_CENTER, 1000, tam, borde, Color(0, 0, 0, col.a))
	draw_string(fuente, pos, t, HORIZONTAL_ALIGNMENT_CENTER, 1000, tam, col)
