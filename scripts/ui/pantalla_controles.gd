class_name PantallaControles
extends Control
## Tabla de controles del jugador 1. Se usa desde el menú principal y desde la pausa.
## Solo dibuja: quien la abre se encarga de cerrarla (ver quiere_cerrar()).

const FILAS := [
	["Moverse", "← →", "Cruceta / stick"],
	["Saltar  (en el aire: doble salto*)", "↑", "↑"],
	["Agacharse", "↓", "↓"],
	["Piña  (mantener = cargada)", "A", "X"],
	["Patada  (mantener = cargada)", "S", "A"],
	["Bloquear", "D", "RB"],
	["Golpe bajo  (agachado)", "↓ + A  o  ↓ + S", "↓ + X  o  ↓ + A"],
	["Bloqueo bajo", "↓ + D", "↓ + RB"],
	["Agarre", "A + S", "X + A"],
	["Especial 1", "Q", "Y"],
	["Especial 2", "W", "B"],
	["Ulti  (con la barra llena)", "E   (o Q + W)", "LB"],
	["Pausa", "Esc", "Start"],
	["Ver hitboxes", "F1", "—"],
]

const X_ACCION := 300.0
const X_TECLADO := 760.0
const X_JOYSTICK := 990.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


## True si en este frame se apretó algo para volver (Esc, Enter, A, Start).
static func quiere_cerrar() -> bool:
	for a: String in ["pausa", "ui_accept", "ui_cancel", "p1_pina"]:
		if Input.is_action_just_pressed(a):
			return true
	return false


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.02, 0.08, 0.92))
	var panel := Rect2(250, 30, 940, 665)
	draw_rect(panel, Color(0.08, 0.07, 0.16))
	draw_rect(panel, Color(0.6, 0.3, 1.0, 0.8), false, 3.0)
	_texto("CONTROLES", Vector2(640, 95), 44, Color(1.0, 0.85, 0.2), HORIZONTAL_ALIGNMENT_CENTER)

	var y := 145.0
	_texto("ACCIÓN", Vector2(X_ACCION, y), 18, Color(0.7, 0.6, 1.0))
	_texto("TECLADO", Vector2(X_TECLADO, y), 18, Color(0.7, 0.6, 1.0))
	_texto("JOYSTICK", Vector2(X_JOYSTICK, y), 18, Color(0.7, 0.6, 1.0))
	y += 12
	draw_line(Vector2(280, y), Vector2(1160, y), Color(0.6, 0.3, 1.0, 0.5), 2.0)
	for i in FILAS.size():
		var fila: Array = FILAS[i]
		if fila[0] == "Ver hitboxes" and not Debug.ACTIVO:
			continue
		y += 33
		if i % 2 == 0:
			draw_rect(Rect2(280, y - 23, 880, 31), Color(1, 1, 1, 0.04))
		_texto(fila[0], Vector2(X_ACCION, y), 20, Color.WHITE)
		_texto(fila[1], Vector2(X_TECLADO, y), 22, Color(0.45, 0.85, 1.0))
		_texto(fila[2], Vector2(X_JOYSTICK, y), 20, Color(0.85, 0.85, 0.9))

	_texto("* Solo algunos personajes tienen doble salto.", Vector2(300, 672), 16, Color(1, 1, 1, 0.55))
	_texto("Esc / Enter / A: volver", Vector2(1160, 672), 16, Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_RIGHT)


func _texto(t: String, pos: Vector2, tam: int, col: Color, alin := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var fuente := ThemeDB.fallback_font
	var ancho := 600.0
	var x := pos.x
	if alin == HORIZONTAL_ALIGNMENT_CENTER:
		x -= ancho / 2.0
	elif alin == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= ancho
	draw_string_outline(fuente, Vector2(x, pos.y), t, alin, ancho, tam, 4, Color(0, 0, 0, col.a))
	draw_string(fuente, Vector2(x, pos.y), t, alin, ancho, tam, col)
