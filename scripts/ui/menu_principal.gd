class_name MenuPrincipal
extends Control
## Menú principal: Jugar (1P vs bot quieto) y Salir.

signal jugar


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
	sub.text = "beta 1"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color(0.8, 0.7, 1.0))
	caja.add_child(sub)

	caja.add_child(_espacio(20))
	var boton_jugar := _boton("JUGAR  (1P vs Bot)")
	boton_jugar.pressed.connect(func() -> void: jugar.emit())
	caja.add_child(boton_jugar)
	var boton_salir := _boton("SALIR")
	boton_salir.pressed.connect(func() -> void: get_tree().quit())
	caja.add_child(boton_salir)
	caja.add_child(_espacio(20))

	var ayuda := Label.new()
	ayuda.text = "J1:  A/D moverse  ·  W saltar  ·  S agacharse  ·  H bloquear\nF piña  ·  G patada  (mantener = cargado)  ·  F+G agarre\nR especial 1  ·  T especial 2  ·  R+T ulti (con la barra llena)\nS+G patada baja  ·  S+H bloqueo bajo"
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ayuda.add_theme_font_size_override("font_size", 17)
	ayuda.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	caja.add_child(ayuda)

	boton_jugar.grab_focus.call_deferred()


func _boton(texto: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(380, 60)
	b.add_theme_font_size_override("font_size", 26)
	return b


func _espacio(alto: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, alto)
	return c


func _unhandled_input(event: InputEvent) -> void:
	# Enter también funciona con la tecla de piña del J1.
	if event.is_action_pressed("p1_pina"):
		var foco := get_viewport().gui_get_focus_owner()
		if foco is Button:
			(foco as Button).pressed.emit()
