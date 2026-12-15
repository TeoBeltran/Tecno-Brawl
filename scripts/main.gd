extends Node
## Escena raíz: cambia entre el menú, la selección de personaje y la pelea.
## Entre pantallas hace una transición: fundido a negro, un título sobre la
## pantalla oscura y fundido de vuelta a la pantalla nueva.

const FUNDIDO_SALIDA := 0.25  # segundos hasta quedar en negro
const TITULO := 0.65          # segundos con el título en pantalla
const FUNDIDO_ENTRADA := 0.25 # segundos hasta ver la pantalla nueva

var actual: Node
var en_transicion := false

var capa: CanvasLayer
var negro: ColorRect
var titulo: Label
var subtitulo: Label


func _ready() -> void:
	_armar_transicion()
	# Al abrir el juego el menú aparece directo, sin transición.
	var menu := MenuPrincipal.new()
	menu.jugar.connect(ir_a_seleccion)
	actual = menu
	add_child(menu)


func _armar_transicion() -> void:
	capa = CanvasLayer.new()
	capa.layer = 100  # arriba de todo, también del HUD
	add_child(capa)
	negro = ColorRect.new()
	negro.color = Color.BLACK
	negro.size = Vector2(1280, 720)
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	negro.modulate.a = 0.0
	capa.add_child(negro)
	titulo = _label(64, Color(1.0, 0.85, 0.25), 300)
	subtitulo = _label(26, Color(0.8, 0.8, 0.9), 390)


func _label(tam: int, col: Color, y: float) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, y)
	l.size = Vector2(1280, 80)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	l.modulate.a = 0.0
	capa.add_child(l)
	return l


## Fundido a negro → título → fundido a la pantalla nueva. La pantalla nueva
## arranca pausada y recién empieza a andar cuando se ve (así la pelea no
## arranca su cuenta mientras está todo negro).
func _cambiar_a(nodo: Node, t: String, sub := "") -> void:
	if en_transicion:
		nodo.free()
		return
	en_transicion = true
	if actual:
		actual.process_mode = Node.PROCESS_MODE_DISABLED  # no recibe más teclas
	titulo.text = t
	subtitulo.text = sub

	var tw := create_tween()
	if actual:
		tw.tween_property(negro, "modulate:a", 1.0, FUNDIDO_SALIDA).from(0.0)
	else:
		negro.modulate.a = 1.0  # al abrir el juego ya arranca en negro
	tw.tween_callback(func() -> void:
		if actual:
			actual.queue_free()
		actual = nodo
		nodo.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(nodo))
	tw.tween_property(titulo, "modulate:a", 1.0, 0.15)
	tw.parallel().tween_property(subtitulo, "modulate:a", 1.0, 0.15)
	tw.tween_interval(maxf(0.0, TITULO - 0.3))
	tw.tween_property(titulo, "modulate:a", 0.0, 0.15)
	tw.parallel().tween_property(subtitulo, "modulate:a", 0.0, 0.15)
	tw.tween_callback(func() -> void: nodo.process_mode = Node.PROCESS_MODE_INHERIT)
	tw.tween_property(negro, "modulate:a", 0.0, FUNDIDO_ENTRADA)
	tw.tween_callback(func() -> void: en_transicion = false)


func ir_al_menu() -> void:
	var menu := MenuPrincipal.new()
	menu.jugar.connect(ir_a_seleccion)
	_cambiar_a(menu, "TECNO BRAWL 2")  # volviendo de la selección o de la pelea


func ir_a_seleccion() -> void:
	var sel := SeleccionPersonaje.new()
	sel.elegido.connect(ir_a_pelea)
	sel.volver.connect(ir_al_menu)
	_cambiar_a(sel, "SELECCIÓN DE PERSONAJE")


func ir_a_pelea(datos_p1: CharacterData, datos_p2: CharacterData) -> void:
	var pelea := Pelea.new()
	pelea.datos_p1 = datos_p1
	pelea.datos_p2 = datos_p2
	pelea.volver_al_menu.connect(ir_al_menu)
	_cambiar_a(pelea, "%s  VS  %s" % [datos_p1.nombre.to_upper(), datos_p2.nombre.to_upper()], "¡A pelear!")
