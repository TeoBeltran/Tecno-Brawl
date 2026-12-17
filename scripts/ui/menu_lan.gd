class_name MenuLan
extends Control
## Menú "JUGAR EN LAN": crear una sala, buscar las salas de la red o conectarse
## escribiendo la IP. Cuando las dos PCs quedan conectadas emite "conectado"
## (Main pasa a la selección de personaje online).

signal conectado
signal volver

enum Pantalla { INICIO, CREAR, ESPERANDO, BUSCAR, IP, CONECTANDO }

## Se recuerdan mientras el juego está abierto.
static var ultimo_nombre := ""
static var ultima_ip := ""

var pantalla: Pantalla = Pantalla.INICIO
## Mensaje para mostrar al entrar (por ejemplo "El rival se desconectó.").
var aviso_inicial := ""

var caja: VBoxContainer
var aviso: Label
var lista_salas: VBoxContainer
var boton_ip: Button
var campo: LineEdit
var lbl_puntos: Label
var listo := false  # para que el foco inicial no haga sonido
var frames := 0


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
	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", 14)
	centro.add_child(raiz)

	var titulo := _label("JUGAR EN LAN", 64, Color(1.0, 0.85, 0.2), raiz)
	titulo.add_theme_color_override("font_outline_color", Color(0.5, 0.15, 0.6))
	titulo.add_theme_constant_override("outline_size", 12)

	aviso = _label("", 20, Color(1.0, 0.45, 0.4), raiz)
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.custom_minimum_size = Vector2(700, 0)

	caja = VBoxContainer.new()
	caja.add_theme_constant_override("separation", 14)
	raiz.add_child(caja)

	var ayuda := _label("↑ ↓ elegir  ·  Enter o A aceptar  ·  Esc volver", 17, Color(1, 1, 1, 0.6), raiz)
	ayuda.custom_minimum_size = Vector2(0, 40)
	ayuda.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM

	Red.conectado.connect(_al_conectar)
	Red.fallo.connect(_al_fallar)
	Red.salas_cambiaron.connect(_actualizar_salas)

	_mostrar(Pantalla.INICIO)
	if aviso_inicial != "":
		_avisar(aviso_inicial)


func _exit_tree() -> void:
	Red.parar_busqueda()


# ------------------------------------------------------------------ pantallas

func _mostrar(p: Pantalla) -> void:
	pantalla = p
	listo = false
	_avisar("")
	for c in caja.get_children():
		caja.remove_child(c)
		c.queue_free()
	lista_salas = null
	campo = null
	lbl_puntos = null
	boton_ip = null
	if p != Pantalla.BUSCAR:
		Red.parar_busqueda()

	var foco: Control
	match p:
		Pantalla.INICIO:
			_label("Jugá contra otra PC conectada a la misma red (Wi-Fi o cable).", 20, Color(0.8, 0.7, 1.0), caja)
			foco = _boton("CREAR SALA", func() -> void: _ir(Pantalla.CREAR))
			_boton("BUSCAR SALAS", func() -> void: _ir(Pantalla.BUSCAR))
			_boton("CONECTAR POR IP", func() -> void: _ir(Pantalla.IP))
			_boton("VOLVER", _volver_al_menu)

		Pantalla.CREAR:
			_label("Nombre de la sala", 22, Color.WHITE, caja)
			var nombre := ultimo_nombre if ultimo_nombre != "" else "Sala de %s" % Red.nombre_local
			campo = _campo(nombre, 24)
			campo.text_submitted.connect(func(_t: String) -> void: _crear())
			foco = campo
			_boton("CREAR", _crear)
			_boton("VOLVER", func() -> void: _ir(Pantalla.INICIO))

		Pantalla.ESPERANDO:
			_label(Red.nombre_sala, 36, Color(1.0, 0.85, 0.2), caja)
			lbl_puntos = _label("Esperando rival", 28, Color.WHITE, caja)
			var ips := Red.ips_locales()
			var txt_ip := "Tu IP: %s" % ("  ·  ".join(ips) if ips.size() > 0 else "(no se encontró)")
			_label(txt_ip, 24, Color(0.45, 0.85, 1.0), caja)
			_label("Si la sala no le aparece a la otra PC, que entre a \"Conectar por IP\" y escriba esta IP.", 17, Color(1, 1, 1, 0.65), caja)
			foco = _boton("CANCELAR", func() -> void:
				Red.salir()
				_ir(Pantalla.INICIO, "menu_volver"))

		Pantalla.BUSCAR:
			_label("SALAS EN TU RED", 26, Color.WHITE, caja)
			lista_salas = VBoxContainer.new()
			lista_salas.add_theme_constant_override("separation", 10)
			lista_salas.custom_minimum_size = Vector2(0, 150)
			caja.add_child(lista_salas)
			boton_ip = _boton("CONECTAR POR IP", func() -> void: _ir(Pantalla.IP))
			_boton("VOLVER", func() -> void: _ir(Pantalla.INICIO, "menu_volver"))
			foco = boton_ip
			if not Red.empezar_busqueda():
				_avisar("No se pueden buscar salas en esta PC (¿hay otro Tecno Brawl abierto?). Probá conectar por IP.")
			_actualizar_salas()

		Pantalla.IP:
			_label("IP de la PC que creó la sala", 22, Color.WHITE, caja)
			campo = _campo(ultima_ip if ultima_ip != "" else _prefijo_red(), 15)
			campo.placeholder_text = "por ejemplo 192.168.0.15"
			campo.text_submitted.connect(func(_t: String) -> void: _conectar_ip())
			foco = campo
			_boton("CONECTAR", _conectar_ip)
			_boton("VOLVER", func() -> void: _ir(Pantalla.INICIO, "menu_volver"))

		Pantalla.CONECTANDO:
			lbl_puntos = _label("Conectando", 30, Color.WHITE, caja)
			foco = _boton("CANCELAR", func() -> void:
				Red.salir()
				_ir(Pantalla.INICIO, "menu_volver"))

	if foco:
		foco.grab_focus.call_deferred()
		if foco is LineEdit:
			_cursor_al_final.call_deferred(foco)
	set_deferred("listo", true)


func _ir(p: Pantalla, sonido := "menu_elegir") -> void:
	Sonido.tocar(sonido)
	_mostrar(p)


func _cursor_al_final(c: LineEdit) -> void:
	if is_instance_valid(c):
		c.caret_column = c.text.length()


## "192.168.0." a partir de la IP de esta PC (así solo hay que completar el final).
func _prefijo_red() -> String:
	var ips := Red.ips_locales()
	if ips.is_empty():
		return ""
	var partes := ips[0].split(".")
	return "%s.%s.%s." % [partes[0], partes[1], partes[2]]


func _actualizar_salas() -> void:
	if lista_salas == null:
		return
	var foco := get_viewport().gui_get_focus_owner()
	var ip_con_foco := ""
	if foco and foco.get_parent() == lista_salas and foco.has_meta("ip"):
		ip_con_foco = foco.get_meta("ip")
	for c in lista_salas.get_children():
		lista_salas.remove_child(c)
		c.queue_free()

	if Red.salas.is_empty():
		_label("Buscando salas…", 22, Color(1, 1, 1, 0.55), lista_salas)
		if ip_con_foco != "" and boton_ip:
			boton_ip.grab_focus.call_deferred()
		return
	var primero: Button
	for ip: String in Red.salas:
		var s: Dictionary = Red.salas[ip]
		var texto := "%s     %s" % [s.nombre, ip]
		if s.version != Red.VERSION:
			texto += "   (otra versión)"
		var puerto: int = s.puerto
		var b := _boton(texto, func() -> void: _unirse(ip, puerto), lista_salas)
		b.set_meta("ip", ip)
		b.custom_minimum_size = Vector2(560, 56)
		if primero == null:
			primero = b
		if ip == ip_con_foco:
			b.grab_focus.call_deferred()
	# Si no había nada con foco en la lista, apenas aparece una sala queda elegida.
	if ip_con_foco == "" and (foco == null or foco == boton_ip):
		listo = false
		primero.grab_focus.call_deferred()
		set_deferred("listo", true)


func _physics_process(_delta: float) -> void:
	frames += 1
	if lbl_puntos and frames % 20 == 0:
		var base := "Esperando rival" if pantalla == Pantalla.ESPERANDO else "Conectando"
		lbl_puntos.text = base + ".".repeat((frames / 20) % 4)


# ------------------------------------------------------------------ acciones

func _crear() -> void:
	ultimo_nombre = campo.text.strip_edges()
	if Red.crear_sala(ultimo_nombre):
		_ir(Pantalla.ESPERANDO)


func _conectar_ip() -> void:
	var ip := campo.text.strip_edges()
	if not ip.is_valid_ip_address():
		Sonido.tocar("menu_error")
		_avisar("Esa IP no es válida (ejemplo: 192.168.0.15).")
		return
	ultima_ip = ip
	_ir(Pantalla.CONECTANDO)
	Red.unirse(ip)


func _unirse(ip: String, puerto: int) -> void:
	_ir(Pantalla.CONECTANDO)
	Red.unirse(ip, puerto)


func _volver_al_menu() -> void:
	Sonido.tocar("menu_volver")
	Red.salir()
	set_process_unhandled_input(false)
	set_process_input(false)
	volver.emit()


func _al_conectar() -> void:
	Sonido.tocar("menu_elegir")
	_mostrar(Pantalla.CONECTANDO)
	lbl_puntos.text = "¡Conectado con %s!" % Red.nombre_rival
	lbl_puntos = null
	set_process_unhandled_input(false)
	set_process_input(false)
	conectado.emit()


func _al_fallar(motivo: String) -> void:
	Sonido.tocar("menu_error")
	var volver_a := Pantalla.IP if pantalla == Pantalla.CONECTANDO and ultima_ip != "" else Pantalla.INICIO
	_mostrar(volver_a)
	_avisar(motivo)


func _avisar(t: String) -> void:
	aviso.text = t
	aviso.visible = t != ""


# ------------------------------------------------------------------ teclas

func _input(event: InputEvent) -> void:
	# Esc vuelve un paso (aunque se esté escribiendo en un campo).
	if not (event.is_action_pressed("pausa") or event.is_action_pressed("ui_cancel")):
		return
	get_viewport().set_input_as_handled()
	match pantalla:
		Pantalla.INICIO:
			_volver_al_menu()
		Pantalla.ESPERANDO, Pantalla.CONECTANDO:
			Red.salir()
			_ir(Pantalla.INICIO, "menu_volver")
		_:
			_ir(Pantalla.INICIO, "menu_volver")


func _unhandled_input(event: InputEvent) -> void:
	# La tecla de piña del J1 (A) también acepta (cuando no se está escribiendo).
	if event.is_action_pressed("p1_pina"):
		var foco := get_viewport().gui_get_focus_owner()
		if foco is Button:
			(foco as Button).pressed.emit()


# ------------------------------------------------------------------ armado

func _label(texto: String, tam: int, col: Color, padre: Container) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", col)
	padre.add_child(l)
	return l


func _boton(texto: String, accion: Callable, padre: Container = null) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(420, 58)
	b.add_theme_font_size_override("font_size", 24)
	b.focus_entered.connect(func() -> void:
		if listo:
			Sonido.tocar("menu_mover"))
	b.pressed.connect(accion)
	(padre if padre else caja).add_child(b)
	return b


func _campo(texto: String, max_largo: int) -> LineEdit:
	var c := LineEdit.new()
	c.text = texto
	c.max_length = max_largo
	c.alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.custom_minimum_size = Vector2(420, 56)
	c.add_theme_font_size_override("font_size", 26)
	caja.add_child(c)
	return c
