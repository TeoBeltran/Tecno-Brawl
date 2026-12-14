extends Node
## Registra los controles de los dos jugadores al arrancar el juego.
## Se hace por código para que el proyecto funcione sin configurar nada a mano.
## Todas las acciones tienen prefijo por jugador (p1_..., p2_...), así sumar
## multijugador local es solo cambiar el controlador del segundo luchador.

## J1: flechas para moverse y la mano izquierda en Q W E / A S D.
##   A piña · S patada · D bloqueo · Q especial 1 · W especial 2 · E ulti
## J2: provisorio (se rediseña cuando haya 2 jugadores): I J K L + numpad.
const TECLAS := {
	1: {
		"izquierda": KEY_LEFT, "derecha": KEY_RIGHT, "arriba": KEY_UP, "abajo": KEY_DOWN,
		"pina": KEY_A, "patada": KEY_S, "bloqueo": KEY_D,
		"especial_1": KEY_Q, "especial_2": KEY_W, "ulti": KEY_E,
	},
	2: {
		"izquierda": KEY_J, "derecha": KEY_L, "arriba": KEY_I, "abajo": KEY_K,
		"pina": KEY_KP_1, "patada": KEY_KP_2, "bloqueo": KEY_KP_3,
		"especial_1": KEY_KP_4, "especial_2": KEY_KP_5, "ulti": KEY_KP_6,
	},
}

## Joystick (disposición Xbox). El joystick 0 es del jugador 1 y el 1 del jugador 2.
const BOTONES_JOYSTICK := {
	"izquierda": JOY_BUTTON_DPAD_LEFT, "derecha": JOY_BUTTON_DPAD_RIGHT,
	"arriba": JOY_BUTTON_DPAD_UP, "abajo": JOY_BUTTON_DPAD_DOWN,
	"pina": JOY_BUTTON_X, "patada": JOY_BUTTON_A, "bloqueo": JOY_BUTTON_RIGHT_SHOULDER,
	"especial_1": JOY_BUTTON_Y, "especial_2": JOY_BUTTON_B, "ulti": JOY_BUTTON_LEFT_SHOULDER,
}

const EJES_JOYSTICK := {
	"izquierda": [JOY_AXIS_LEFT_X, -1.0], "derecha": [JOY_AXIS_LEFT_X, 1.0],
	"arriba": [JOY_AXIS_LEFT_Y, -1.0], "abajo": [JOY_AXIS_LEFT_Y, 1.0],
}


func _ready() -> void:
	for jugador: int in TECLAS:
		var teclas: Dictionary = TECLAS[jugador]
		for accion: String in teclas:
			var nombre := "p%d_%s" % [jugador, accion]
			_crear_accion(nombre)
			var tecla := InputEventKey.new()
			tecla.physical_keycode = teclas[accion]
			InputMap.action_add_event(nombre, tecla)

			var boton := InputEventJoypadButton.new()
			boton.device = jugador - 1
			boton.button_index = BOTONES_JOYSTICK[accion]
			InputMap.action_add_event(nombre, boton)

			if EJES_JOYSTICK.has(accion):
				var eje := InputEventJoypadMotion.new()
				eje.device = jugador - 1
				eje.axis = EJES_JOYSTICK[accion][0]
				eje.axis_value = EJES_JOYSTICK[accion][1]
				InputMap.action_add_event(nombre, eje)

	_crear_accion("pausa")
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	InputMap.action_add_event("pausa", esc)
	var start := InputEventJoypadButton.new()
	start.device = -1
	start.button_index = JOY_BUTTON_START
	InputMap.action_add_event("pausa", start)

	_crear_accion("debug_cajas")
	var f1 := InputEventKey.new()
	f1.physical_keycode = KEY_F1
	InputMap.action_add_event("debug_cajas", f1)


func _crear_accion(nombre: String) -> void:
	if not InputMap.has_action(nombre):
		InputMap.add_action(nombre, 0.4)
