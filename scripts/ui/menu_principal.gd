class_name MenuPrincipal
extends Control
## Menú principal: Jugar (1P vs CPU), Modo Historia, Jugar en LAN, Controles,
## Opciones y Salir.

signal jugar
signal torre
signal lan
signal opciones

var botones: Array[Button] = []
var controles: PantallaControles
var boton_controles: Button
var listo := false  # para que el foco inicial no haga sonido
var frame_abierto := -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sonido.musica("menu")

	var fondo := ColorRect.new()
	fondo.color = Color(0.07, 0.06, 0.14)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 18)
	centro.add_child(caja)

	var titulo := Label.new()
	titulo.text = "TECNO BRAWL 2"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 84)
	titulo.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	titulo.add_theme_color_override("font_outline_color", Color(0.5, 0.15, 0.6))
	titulo.add_theme_constant_override("outline_size", 14)
	caja.add_child(titulo)

	var sub := Label.new()
	sub.text = "Versión 1.2"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.8, 0.7, 1.0))
	caja.add_child(sub)

	caja.add_child(_espacio(20))
	var b_jugar := _boton("JUGAR  (1P vs CPU)", caja)
	b_jugar.pressed.connect(func() -> void:
		Sonido.tocar("menu_elegir")
		jugar.emit())
	var b_torre := _boton("MODO HISTORIA", caja)
	b_torre.pressed.connect(func() -> void:
		Sonido.tocar("menu_elegir")
		torre.emit())
	var b_lan := _boton("JUGAR EN LAN", caja)
	b_lan.pressed.connect(func() -> void:
		Sonido.tocar("menu_elegir")
		lan.emit())
	boton_controles = _boton("CONTROLES", caja)
	boton_controles.pressed.connect(_abrir_controles)
	var b_opciones := _boton("OPCIONES", caja)
	b_opciones.pressed.connect(func() -> void:
		Sonido.tocar("menu_elegir")
		opciones.emit())
	var b_salir := _boton("SALIR", caja)
	b_salir.pressed.connect(func() -> void: get_tree().quit())
	caja.add_child(_espacio(10))

	var ayuda := Label.new()
	ayuda.text = "↑ ↓ elegir  ·  Enter o A aceptar"
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ayuda.add_theme_font_size_override("font_size", 17)
	ayuda.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	caja.add_child(ayuda)

	controles = PantallaControles.new()
	controles.visible = false
	add_child(controles)

	b_jugar.grab_focus.call_deferred()
	set_deferred("listo", true)


func _boton(texto: String, caja: Container) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(380, 60)
	b.add_theme_font_size_override("font_size", 26)
	b.focus_entered.connect(func() -> void:
		if listo:
			Sonido.tocar("menu_mover"))
	caja.add_child(b)
	botones.append(b)
	return b


func _espacio(alto: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, alto)
	return c


func _abrir_controles() -> void:
	Sonido.tocar("menu_elegir")
	controles.visible = true
	controles.queue_redraw()
	frame_abierto = Engine.get_process_frames()
	# Sin foco, Enter no vuelve a apretar un botón mientras se ven los controles.
	get_viewport().gui_release_focus()
	set_process(true)


func _process(_delta: float) -> void:
	# (la misma tecla que la abrió no la cierra en el mismo frame)
	if controles.visible and Engine.get_process_frames() > frame_abierto and PantallaControles.quiere_cerrar():
		controles.visible = false
		Sonido.tocar("menu_volver")
		boton_controles.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if controles.visible:
		return
	# La tecla de piña del J1 (A) también acepta.
	if event.is_action_pressed("p1_pina"):
		var foco := get_viewport().gui_get_focus_owner()
		if foco is Button:
			(foco as Button).pressed.emit()
