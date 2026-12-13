extends Node
## Escena raíz: cambia entre el menú, la selección de personaje y la pelea.

var actual: Node


func _ready() -> void:
	ir_al_menu()


func _cambiar_a(nodo: Node) -> void:
	if actual:
		actual.queue_free()
	actual = nodo
	add_child(nodo)


func ir_al_menu() -> void:
	var menu := MenuPrincipal.new()
	menu.jugar.connect(ir_a_seleccion)
	_cambiar_a(menu)


func ir_a_seleccion() -> void:
	var sel := SeleccionPersonaje.new()
	sel.elegido.connect(ir_a_pelea)
	sel.volver.connect(ir_al_menu)
	_cambiar_a(sel)


func ir_a_pelea(datos_p1: CharacterData, datos_p2: CharacterData) -> void:
	var pelea := Pelea.new()
	pelea.datos_p1 = datos_p1
	pelea.datos_p2 = datos_p2
	pelea.volver_al_menu.connect(ir_al_menu)
	_cambiar_a(pelea)
