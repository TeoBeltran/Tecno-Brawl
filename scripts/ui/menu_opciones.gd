class_name MenuOpciones
extends Control
## Opciones: sonido sí/no, volumen y códigos.
## ↑ ↓ elegir · ← → cambiar · Enter aceptar · Esc volver.

signal volver

var botones: Array[Button] = []
var b_sonido: Button
var b_volumen: Button
var b_codigos: Button
var listo := false

## Ventanita de códigos.
var panel_codigos: PanelContainer
var entrada: LineEdit
var mensaje: Label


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
	titulo.text = "OPCIONES"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 64)
	titulo.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	titulo.add_theme_color_override("font_outline_color", Color(0.5, 0.15, 0.6))
	titulo.add_theme_constant_override("outline_size", 12)
	caja.add_child(titulo)
	caja.add_child(_espacio(16))

	b_sonido = _boton(caja)
	b_sonido.pressed.connect(func() -> void: _cambiar(b_sonido, 1))
	b_volumen = _boton(caja)
	b_volumen.pressed.connect(func() -> void: _cambiar(b_volumen, 1))
	b_codigos = _boton(caja)
	b_codigos.text = "CÓDIGOS"
	b_codigos.pressed.connect(_abrir_codigos)
	var b_volver := _boton(caja)
	b_volver.text = "VOLVER"
	b_volver.pressed.connect(_volver)
	caja.add_child(_espacio(10))

	var ayuda := Label.new()
	ayuda.text = "↑ ↓ elegir  ·  ← → cambiar  ·  Enter aceptar  ·  Esc volver"
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ayuda.add_theme_font_size_override("font_size", 17)
	ayuda.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	caja.add_child(ayuda)

	_armar_codigos()
	_actualizar()
	b_sonido.grab_focus.call_deferred()
	set_deferred("listo", true)


func _boton(caja: Container) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(460, 60)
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


func _actualizar() -> void:
	b_sonido.text = "SONIDO:  %s" % ("SÍ" if Opciones.sonido() else "NO")
	b_volumen.text = "VOLUMEN:  ◀ %d%% ▶" % Opciones.volumen()


## dir: +1 / -1 (Enter cuenta como +1; el volumen da la vuelta al pasar de 100).
func _cambiar(b: Button, dir: int) -> void:
	if b == b_sonido:
		Opciones.set_sonido(not Opciones.sonido())
	elif b == b_volumen:
		var v := Opciones.volumen() + dir * 10
		if v > 100:
			v = 0
		elif v < 0:
			v = 100
		Opciones.set_volumen(v)
	else:
		return
	_actualizar()
	Sonido.tocar("menu_elegir")


func _volver() -> void:
	Sonido.tocar("menu_volver")
	volver.emit()


func _unhandled_input(event: InputEvent) -> void:
	if panel_codigos.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
			_cerrar_codigos()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
		_volver()
		get_viewport().set_input_as_handled()
		return
	var foco := get_viewport().gui_get_focus_owner()
	if not (foco is Button):
		return
	if event.is_action_pressed("ui_left"):
		_cambiar(foco as Button, -1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_cambiar(foco as Button, 1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("p1_pina"):  # la A del J1 también acepta
		(foco as Button).pressed.emit()


# ------------------------------------------------------------------ códigos

func _armar_codigos() -> void:
	panel_codigos = PanelContainer.new()
	panel_codigos.custom_minimum_size = Vector2(520, 0)
	panel_codigos.position = Vector2(380, 230)
	panel_codigos.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.08, 0.2)
	sb.border_color = Color(1.0, 0.85, 0.2)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(24)
	panel_codigos.add_theme_stylebox_override("panel", sb)
	add_child(panel_codigos)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	panel_codigos.add_child(caja)

	var t := Label.new()
	t.text = "CÓDIGOS"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 36)
	t.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	caja.add_child(t)

	entrada = LineEdit.new()
	entrada.placeholder_text = "Escribí el código"
	entrada.alignment = HORIZONTAL_ALIGNMENT_CENTER
	entrada.max_length = 12
	entrada.custom_minimum_size = Vector2(0, 56)
	entrada.add_theme_font_size_override("font_size", 30)
	entrada.text_submitted.connect(_probar)
	caja.add_child(entrada)

	mensaje = Label.new()
	mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mensaje.add_theme_font_size_override("font_size", 22)
	caja.add_child(mensaje)

	var ayuda := Label.new()
	ayuda.text = "Enter probar  ·  Esc volver"
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ayuda.add_theme_font_size_override("font_size", 16)
	ayuda.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	caja.add_child(ayuda)


func _abrir_codigos() -> void:
	Sonido.tocar("menu_abrir")
	entrada.text = ""
	mensaje.text = ""
	panel_codigos.visible = true
	entrada.grab_focus.call_deferred()


func _cerrar_codigos() -> void:
	Sonido.tocar("menu_cerrar")
	panel_codigos.visible = false
	b_codigos.grab_focus.call_deferred()


func _probar(texto: String) -> void:
	var que := Opciones.probar_codigo(texto)
	match que:
		"adrian":
			mensaje.text = "¡Doris desbloqueado!"
			mensaje.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
			Sonido.tocar("menu_elegir")
		_:
			mensaje.text = "Código incorrecto"
			mensaje.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
			Sonido.tocar("menu_error")
	entrada.text = ""
	entrada.grab_focus.call_deferred()
