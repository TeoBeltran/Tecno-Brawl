class_name ControladorJugador
extends Controlador
## Lee las acciones p1_* o p2_* del Input Map.

const BOTONES: Array[String] = ["pina", "patada", "especial_1", "especial_2", "ulti"]

var prefijo := "p1_"


func _init(jugador: int) -> void:
	prefijo = "p%d_" % jugador


func leer() -> InputFrame:
	var f := InputFrame.new()
	f.izquierda = Input.is_action_pressed(prefijo + "izquierda")
	f.derecha = Input.is_action_pressed(prefijo + "derecha")
	f.arriba = Input.is_action_pressed(prefijo + "arriba")
	f.abajo = Input.is_action_pressed(prefijo + "abajo")
	f.arriba_presionado = Input.is_action_just_pressed(prefijo + "arriba")
	f.bloqueo = Input.is_action_pressed(prefijo + "bloqueo")
	f.pina = Input.is_action_pressed(prefijo + "pina")
	f.patada = Input.is_action_pressed(prefijo + "patada")
	for b in BOTONES:
		if Input.is_action_just_pressed(prefijo + b):
			f.presionados.append(b)
	return f
