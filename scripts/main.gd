extends Node
## Escena raíz: cambia entre el menú, el menú LAN, la selección de personaje y la pelea.
## Entre pantallas hace una transición: fundido a negro, un título sobre la
## pantalla oscura y fundido de vuelta a la pantalla nueva.

const FUNDIDO_SALIDA := 0.25  # segundos hasta quedar en negro
const TITULO := 0.65          # segundos con el título en pantalla
const FUNDIDO_ENTRADA := 0.25 # segundos hasta ver la pantalla nueva

var actual: Node
var en_transicion := false
## Si piden otra pantalla en medio de una transición, queda en cola: [nodo, título, sub].
var cola: Array = []
## True en las pantallas conectadas a otra PC (selección y pelea LAN).
var en_online := false
## Modo Torre: tu personaje y el piso en el que vas.
var torre_jugador: CharacterData
var torre_piso := 0

var capa: CanvasLayer
var negro: ColorRect
var titulo: Label
var subtitulo: Label


func _ready() -> void:
	_armar_transicion()
	Opciones.aplicar()  # sonido, volumen y pantalla completa guardados
	Red.desconectado.connect(_al_desconectarse)
	# Al abrir el juego el menú aparece directo, sin transición.
	var menu := _nuevo_menu()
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
		# Queda para cuando termine la transición actual (la última gana).
		if not cola.is_empty():
			(cola[0] as Node).free()
		cola = [nodo, t, sub]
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
	tw.tween_callback(func() -> void:
		en_transicion = false
		if not cola.is_empty():
			var c := cola
			cola = []
			_cambiar_a(c[0], c[1], c[2]))


func _nuevo_menu() -> MenuPrincipal:
	var menu := MenuPrincipal.new()
	menu.jugar.connect(ir_a_seleccion)
	menu.lan.connect(ir_a_menu_lan)
	menu.torre.connect(ir_a_historia)
	menu.opciones.connect(ir_a_opciones)
	return menu


func ir_a_opciones() -> void:
	var m := MenuOpciones.new()
	m.volver.connect(ir_al_menu)
	_cambiar_a(m, "OPCIONES")


func ir_al_menu() -> void:
	en_online = false
	_cambiar_a(_nuevo_menu(), "TECNO BRAWL 2")  # volviendo de la selección o de la pelea


func ir_a_seleccion() -> void:
	var sel := SeleccionPersonaje.new()
	sel.elegido.connect(func(d1: CharacterData, d2: CharacterData) -> void:
		ir_a_pelea(d1, d2, sel.dificultad))
	sel.volver.connect(ir_al_menu)
	_cambiar_a(sel, "SELECCIÓN DE PERSONAJE")


func ir_a_pelea(datos_p1: CharacterData, datos_p2: CharacterData, dificultad := -1) -> void:
	var pelea := Pelea.new()
	pelea.datos_p1 = datos_p1
	pelea.datos_p2 = datos_p2
	pelea.dificultad = dificultad
	pelea.volver_al_menu.connect(ir_al_menu)
	_cambiar_a(pelea, "%s  VS  %s" % [datos_p1.nombre.to_upper(), datos_p2.nombre.to_upper()], "¡A pelear!")


# ------------------------------------------------------------------ LAN

func ir_a_menu_lan(aviso := "") -> void:
	en_online = false
	var m := MenuLan.new()
	m.aviso_inicial = aviso
	m.conectado.connect(ir_a_seleccion_online)
	m.volver.connect(ir_al_menu)
	_cambiar_a(m, "JUGAR EN LAN", aviso)


func ir_a_seleccion_online() -> void:
	en_online = true
	var sel := SeleccionPersonaje.new()
	sel.online = true
	sel.elegido.connect(ir_a_pelea_online)
	sel.volver.connect(_salir_de_online)
	_cambiar_a(sel, "SELECCIÓN DE PERSONAJE", "%s  vs  %s" % [Red.nombre_jugador(1), Red.nombre_jugador(2)])


func ir_a_pelea_online(datos_p1: CharacterData, datos_p2: CharacterData) -> void:
	var pelea := Pelea.new()
	pelea.online = true
	pelea.datos_p1 = datos_p1
	pelea.datos_p2 = datos_p2
	pelea.volver_al_menu.connect(_salir_de_online)
	_cambiar_a(pelea, "%s  VS  %s" % [datos_p1.nombre.to_upper(), datos_p2.nombre.to_upper()],
		"%s  vs  %s" % [Red.nombre_jugador(1), Red.nombre_jugador(2)])


## Salir a propósito (Esc en la selección o "Salir de la partida" en la pelea).
func _salir_de_online() -> void:
	Red.salir()
	ir_a_menu_lan()


## El rival se fue o se cortó la red.
func _al_desconectarse(motivo: String) -> void:
	if en_online:
		ir_a_menu_lan(motivo)


# ------------------------------------------------------------------ Modo Historia

## Elegir capítulo (Entrevista, Torre Office Park, ...).
func ir_a_historia() -> void:
	var m := MenuHistoria.new()
	m.elegido.connect(func(i: int) -> void:
		Torre.actual = i
		ir_a_torre_seleccion())
	m.volver.connect(ir_al_menu)
	_cambiar_a(m, "MODO HISTORIA")


func ir_a_torre_seleccion() -> void:
	var sel := SeleccionPersonaje.new()
	sel.modo_torre = true
	sel.elegido.connect(func(d1: CharacterData, _d2: CharacterData) -> void:
		torre_jugador = d1
		torre_piso = 0
		ir_a_torre())
	sel.volver.connect(ir_a_historia)
	_cambiar_a(sel, Torre.nombre().to_upper(), "Elegí tu luchador")


## estado: "normal", "subio" (recién ganó), "perdio" o "completada".
func ir_a_torre(estado := "normal", rival := "") -> void:
	var t := PantallaTorre.new()
	t.jugador = torre_jugador
	t.piso = torre_piso
	t.estado_inicial = estado
	t.rival_perdio = rival
	t.pelear.connect(ir_a_pelea_torre)
	t.abandonar.connect(ir_a_historia)
	var titulo := Torre.nombre().to_upper()
	var sub := "Combate %d de %d" % [mini(torre_piso + 1, Torre.cantidad()), Torre.cantidad()]
	if estado == "completada":
		titulo = String(Torre.capitulo().get("fin_titulo", titulo))
		sub = ""
	elif estado == "perdio":
		sub = "Perdiste en el combate %d" % (torre_piso + 1)
	_cambiar_a(t, titulo, sub)


func ir_a_pelea_torre() -> void:
	var rival := Torre.crear_rival(torre_piso)
	var pelea := Pelea.new()
	pelea.datos_p1 = torre_jugador
	pelea.datos_p2 = rival
	pelea.dificultad = Torre.nivel(torre_piso)
	pelea.modo_torre = true
	pelea.fondo = Torre.fondo(torre_piso)
	pelea.torre_terminada.connect(func(gano: bool) -> void:
		if not gano:
			ir_a_torre("perdio", rival.nombre)
			return
		torre_piso += 1
		if torre_piso >= Torre.cantidad():
			Torre.marcar_completado(Torre.capitulo().id)
			var premio := String(Torre.capitulo().get("desbloquea", ""))
			if premio != "":
				Opciones.desbloquear(premio)
			ir_a_torre("completada")
		else:
			ir_a_torre("subio"))
	pelea.volver_al_menu.connect(ir_a_historia)
	var titulo := "COMBATE FINAL" if Torre.es_ultimo(torre_piso) and Torre.cantidad() > 1 else "COMBATE %d" % (torre_piso + 1)
	_cambiar_a(pelea, titulo, "%s  VS  %s" % [torre_jugador.nombre.to_upper(), rival.nombre.to_upper()])
