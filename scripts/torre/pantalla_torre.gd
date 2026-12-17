class_name PantallaTorre
extends Control
## Pantalla de un capítulo del Modo Historia (Torre.actual): los pisos de abajo hacia arriba, tu
## personaje a la izquierda y el próximo rival a la derecha.
## Sin spoilers: los pisos de arriba se ven como "???" y cada uno se revela
## recién cuando llegás (con un destello).
## Estados:
##   "normal"     → listo para pelear el piso actual.
##   "subio"      → recién ganó: el marcador sube un piso y después queda normal.
##   "perdio"     → menú Reintentar / Abandonar.
##   "completada" → ganó el último piso.

signal pelear
signal abandonar

## Los pisos se acomodan entre estas alturas (más pisos = más finitos).
const Y_ARRIBA := 140.0
const Y_ABAJO := 612.0
const PASO_MAX := 74.0
const X_CAJA := 440.0
const ANCHO_CAJA := 400.0
const X_JUGADOR := 200.0
const X_RIVAL := 1080.0
const PISO_PREVIEW := 560.0
const ESCALA_PREVIEW := 1.15
const CENTRO := 640.0
const COLOR_CURSOR := Color(1.0, 0.85, 0.2)
const COLOR_JEFE := Color(1.0, 0.3, 0.3)

var jugador: CharacterData
var piso := 0             # piso actual (0 = el de abajo)
var estado_inicial := "normal"
var rival_perdio := ""    # nombre del que te ganó (estado "perdio")

var estado := "normal"
var frames := 0
var marcador_y := 0.0     # posición del ícono "VOS" (anima al subir)
var menu_titulo := ""
var menu_opciones: Array[String] = []
var menu_idx := 0
var revelar_frames := 0   # destello del piso que se acaba de revelar
const REVELAR := 30

var preview_jugador: Luchador
var preview_rival: Luchador
var icono_jugador: Texture2D
var iconos: Array[Texture2D] = []
var nombres: Array[String] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Sonido.musica("menu")
	for p: Dictionary in Torre.pisos():
		iconos.append(Torre.icono(p.id))
		nombres.append(Torre.crear_personaje(p.id, int(p.get("skin", 0))).nombre.to_upper())
	icono_jugador = Torre.icono(_id_jugador())

	preview_jugador = _crear_preview(jugador, 1, X_JUGADOR)
	var i_rival := mini(piso, Torre.cantidad() - 1)
	preview_rival = _crear_preview(Torre.crear_rival(i_rival), 2, X_RIVAL)

	estado = estado_inicial
	marcador_y = _centro_piso(piso)
	match estado:
		"normal":
			revelar_frames = REVELAR  # primer piso: se revela al entrar
		"subio":
			marcador_y = _centro_piso(piso - 1)
			preview_jugador.festejar()
			preview_rival.get_parent().visible = false  # todavía no se sabe quién es
		"perdio":
			_abrir_menu("Perdiste contra %s" % rival_perdio.to_upper(), ["Reintentar", "Abandonar"])
		"completada":
			marcador_y = _centro_piso(Torre.cantidad() - 1)
			preview_jugador.festejar()
			preview_rival.visible = false
			Sonido.tocar("voz_ganaste")


## El id del personaje elegido (para el ícono): el nombre en minúscula.
func _id_jugador() -> String:
	return jugador.nombre.to_lower() if jugador else ""


func _crear_preview(d: CharacterData, j: int, x: float) -> Luchador:
	var soporte := Node2D.new()
	soporte.scale = Vector2(ESCALA_PREVIEW, ESCALA_PREVIEW)
	soporte.position = Vector2(x, PISO_PREVIEW - Luchador.SUELO_Y * ESCALA_PREVIEW)
	add_child(soporte)
	var l := Luchador.new()
	l.configurar(d, j, null)
	soporte.add_child(l)
	l.reiniciar(0.0, 1 if j == 1 else -1)
	return l


func _paso() -> float:
	return minf(PASO_MAX, (Y_ABAJO - Y_ARRIBA) / maxf(1.0, Torre.cantidad()))


func _alto() -> float:
	return _paso() - 12.0


## Base de la columna: con pocos pisos la torre queda centrada en vertical.
func _y_base() -> float:
	var total := Torre.cantidad() * _paso()
	return minf(Y_ABAJO, (Y_ARRIBA + Y_ABAJO) / 2.0 + total / 2.0)


## Borde de arriba del piso i (el 0 es el de abajo).
func _y_piso(i: int) -> float:
	return _y_base() - _alto() - i * _paso()


func _centro_piso(i: int) -> float:
	return _y_piso(i) + _alto() / 2.0


func _abrir_menu(titulo: String, opciones: Array[String]) -> void:
	menu_titulo = titulo
	menu_opciones = opciones
	menu_idx = 0


# ------------------------------------------------------------------ loop

func _physics_process(_delta: float) -> void:
	frames += 1
	if revelar_frames > 0:
		revelar_frames -= 1
	for l in [preview_jugador, preview_rival]:
		l.frame_estado += 1
		if l.festejando:
			l.frames_festejo += 1
		l.queue_redraw()

	if estado == "subio":
		# Espera un toque y sube el marcador al piso nuevo.
		if frames > 25:
			var destino := _centro_piso(piso)
			marcador_y = move_toward(marcador_y, destino, 3.0)
			if is_equal_approx(marcador_y, destino):
				Sonido.tocar("menu_elegir")
				estado = "normal"
				revelar_frames = REVELAR
				preview_rival.get_parent().visible = true
				preview_jugador.festejando = false
				preview_jugador.frame_estado = 0
		queue_redraw()
		return

	queue_redraw()
	if frames > 8:  # para que la tecla que abrió la pantalla no haga nada
		_leer_input()


func _apreto(a: String, b: String) -> bool:
	return Input.is_action_just_pressed(a) or Input.is_action_just_pressed(b)


func _leer_input() -> void:
	if not menu_opciones.is_empty():
		_leer_menu()
		return
	match estado:
		"normal":
			if _apreto("p1_pina", "ui_accept"):
				Sonido.tocar("menu_elegir")
				set_physics_process(false)
				pelear.emit()
			elif Input.is_action_just_pressed("pausa"):
				Sonido.tocar("menu_abrir")
				_abrir_menu("¿Abandonar la torre?", ["Seguir", "Abandonar"])
		"completada":
			if _apreto("p1_pina", "ui_accept") or Input.is_action_just_pressed("pausa"):
				Sonido.tocar("menu_elegir")
				set_physics_process(false)
				abandonar.emit()


func _leer_menu() -> void:
	var d := 0
	if _apreto("p1_izquierda", "ui_left") or _apreto("p1_arriba", "ui_up"):
		d = -1
	if _apreto("p1_derecha", "ui_right") or _apreto("p1_abajo", "ui_down"):
		d = 1
	if d != 0:
		menu_idx = posmod(menu_idx + d, menu_opciones.size())
		Sonido.tocar("menu_mover")
	if Input.is_action_just_pressed("pausa") and estado == "normal":
		Sonido.tocar("menu_cerrar")
		menu_opciones = []
		return
	if _apreto("p1_pina", "ui_accept"):
		var op := menu_opciones[menu_idx]
		Sonido.tocar("menu_elegir")
		menu_opciones = []
		match op:
			"Reintentar":
				estado = "normal"
				set_physics_process(false)
				pelear.emit()
			"Abandonar":
				set_physics_process(false)
				abandonar.emit()


# ------------------------------------------------------------------ dibujo

func _draw() -> void:
	_dibujar_fondo()
	_texto(Torre.nombre().to_upper(), CENTRO, 62, 46, COLOR_CURSOR, 10)
	var sub := "¡COMPLETADA!" if estado == "completada" else "COMBATE %d DE %d" % [mini(piso + 1, Torre.cantidad()), Torre.cantidad()]
	_texto(sub, CENTRO, 100, 22, Color(0.8, 0.7, 1.0), 5)

	for i in Torre.cantidad():
		_dibujar_piso(i)
	_dibujar_marcador()

	# Tu personaje y el próximo rival
	_texto("VOS", X_JUGADOR, 160, 40, Color(0.3, 0.6, 1.0), 8)
	if jugador:
		_texto(jugador.nombre.to_upper(), X_JUGADOR, 600, 30, Color.WHITE, 8)
	if estado != "completada" and estado != "subio" and piso < Torre.cantidad():
		var jefe := Torre.es_jefe(piso)
		var cabecera := "JEFE FINAL" if jefe else ("COMBATE FINAL" if Torre.es_ultimo(piso) and Torre.cantidad() > 1 else "PRÓXIMO RIVAL")
		_texto(cabecera, X_RIVAL, 160, 28 if cabecera != "PRÓXIMO RIVAL" else 26, COLOR_JEFE if cabecera != "PRÓXIMO RIVAL" else Color(1.0, 0.5, 0.5), 8)
		_texto(preview_rival.datos.nombre.to_upper(), X_RIVAL, 600, 30, Color.WHITE, 8)
		var dp := Torre.piso(piso)
		if dp.has("por"):
			_texto("(por %s)" % String(dp.por).to_upper(), X_RIVAL, 630, 20, Color(1.0, 0.75, 0.5), 5)
		if dp.has("nota"):
			_dibujar_nota(String(dp.nota))

	if estado == "completada":
		var p := 0.85 + 0.15 * sin(frames * 0.12)
		draw_rect(Rect2(0, 318, 1280, 130), Color(0.03, 0.02, 0.08, 0.88))
		draw_line(Vector2(0, 318), Vector2(1280, 318), Color(COLOR_CURSOR, 0.7), 3.0)
		draw_line(Vector2(0, 448), Vector2(1280, 448), Color(COLOR_CURSOR, 0.7), 3.0)
		var cap := Torre.capitulo()
		_texto(String(cap.get("fin_titulo", "¡COMPLETADO!")), CENTRO, 392, 62, Color(COLOR_CURSOR, p), 12)
		var fin := String(cap.get("fin_texto", ""))
		if "%s" in fin:
			fin = fin % (jugador.nombre if jugador else "")
		_texto(fin, CENTRO, 432, 24, Color.WHITE, 6)

	if not menu_opciones.is_empty():
		_dibujar_menu()

	var ayuda := "A o Enter: ¡a pelear!   ·   Esc: abandonar"
	if estado == "completada":
		ayuda = "A o Enter: volver al Modo Historia"
	elif not menu_opciones.is_empty():
		ayuda = "← →: elegir   ·   A o Enter: aceptar"
	elif estado == "subio":
		ayuda = ""
	_texto(ayuda, CENTRO, 708, 16, Color(1, 1, 1, 0.6), 3)


func _dibujar_fondo() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.06, 0.05, 0.12))
	for x in range(0, 1281, 80):
		draw_line(Vector2(x, 0), Vector2(x, 720), Color(0.6, 0.3, 1.0, 0.06), 2.0)
	for y in range(0, 721, 60):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(0.6, 0.3, 1.0, 0.06), 2.0)
	# Columna de la torre
	var arriba := _y_piso(Torre.cantidad() - 1) - 20.0
	var alto_total := _y_base() + 20.0 - arriba
	draw_rect(Rect2(X_CAJA - 20, arriba, ANCHO_CAJA + 40, alto_total), Color(0.1, 0.08, 0.2, 0.8))
	draw_rect(Rect2(X_CAJA - 20, arriba, ANCHO_CAJA + 40, alto_total), Color(0.6, 0.3, 1.0, 0.5), false, 2.0)


## ¿Este piso todavía no se puede ver? (los de arriba, y el nuevo mientras subís)
func _oculto(i: int) -> bool:
	if estado == "completada" or Debug.ACTIVO:
		return false
	return i > piso or (i == piso and estado == "subio")


func _dibujar_piso(i: int) -> void:
	var p: Dictionary = Torre.piso(i)
	var r := Rect2(X_CAJA, _y_piso(i), ANCHO_CAJA, _alto())
	var r_foto := Rect2(r.position + Vector2(6, 4), Vector2((r.size.y - 8) * 0.74, r.size.y - 8))
	var x_texto := r_foto.end.x + 12.0
	var y_texto := r.position.y + r.size.y / 2.0 + 9.0
	var ganado := i < piso or estado == "completada"
	var actual := i == piso and estado != "completada"
	_texto(str(i + 1), X_CAJA - 40, y_texto, 26, Color(1, 1, 1, 0.5), 4)
	if _oculto(i):
		draw_rect(r, Color(0.06, 0.05, 0.11))
		draw_rect(r_foto, Color(0.14, 0.12, 0.22))
		_texto("?", r_foto.get_center().x, r_foto.get_center().y + 11, 30, Color(1, 1, 1, 0.35), 4)
		_texto_alineado("???", Vector2(x_texto, y_texto), 200, HORIZONTAL_ALIGNMENT_LEFT, 26, Color(1, 1, 1, 0.35), 5)
		draw_rect(r, Color(0.4, 0.4, 0.55, 0.6), false, 2.0)
		return
	var jefe := Torre.es_jefe(i)

	draw_rect(r, Color(0.25, 0.06, 0.08) if jefe else Color(0.08, 0.07, 0.15))
	# Ícono del rival
	if iconos[i]:
		draw_texture_rect(iconos[i], r_foto, false)
	else:
		draw_rect(r_foto, Color(0.2, 0.2, 0.3))
	var nombre_piso := nombres[i]
	if p.has("por"):
		nombre_piso += "  (por %s)" % String(p.por).to_upper()
	_texto_alineado(nombre_piso, Vector2(x_texto, y_texto), 260, HORIZONTAL_ALIGNMENT_LEFT, 26 if not p.has("por") else 20, Color.WHITE, 5)
	# La dificultad es interna: solo se ve en modo debug.
	if Debug.ACTIVO:
		var dif: String = ["FÁCIL", "INTERMEDIO", "DIFÍCIL", "JEFE"][clampi(int(p.nivel), 0, 3)]
		if p.has("vida"):
			dif += " · vida x%.2f" % float(p.vida)
		if int(p.get("skin", 0)) > 0:
			dif += " · skin %d" % (int(p.skin) + 1)
		_texto_alineado("[DEBUG] " + dif, Vector2(r.end.x - 308, r.position.y + 14), 300, HORIZONTAL_ALIGNMENT_RIGHT, 12, Color(0.5, 1.0, 1.0), 3)
	var etiqueta := "✓ GANADO" if ganado else ("¡A PELEAR!" if actual else "")
	var col_et := Color(0.45, 0.95, 0.5) if ganado else COLOR_CURSOR
	_texto_alineado(etiqueta, Vector2(r.end.x - 170, y_texto - 2), 160, HORIZONTAL_ALIGNMENT_RIGHT, 18, col_et, 4)
	if ganado:
		draw_rect(r, Color(0, 0, 0, 0.35))
	var borde := COLOR_JEFE if jefe else Color(0.5, 0.5, 0.65, 0.8)
	if actual:
		var pulso := 0.6 + 0.4 * sin(frames * 0.15)
		draw_rect(r.grow(4), Color(COLOR_CURSOR, pulso), false, 4.0)
	draw_rect(r, borde, false, 2.0)
	if actual and revelar_frames > 0:
		draw_rect(r.grow(2), Color(1, 1, 1, float(revelar_frames) / REVELAR * 0.8))


## Cartelito debajo del rival (por ejemplo, quién reemplaza a quién).
func _dibujar_nota(t: String) -> void:
	var caja := Rect2(X_RIVAL - 180, 642, 360, 70)
	draw_rect(caja, Color(0.05, 0.04, 0.1, 0.9))
	draw_rect(caja, Color(1.0, 0.75, 0.5, 0.7), false, 2.0)
	var fuente := ThemeDB.fallback_font
	draw_multiline_string(fuente, caja.position + Vector2(10, 22), t, HORIZONTAL_ALIGNMENT_CENTER, caja.size.x - 20, 15, 3, Color.WHITE)


## Tu ícono al costado del piso en el que estás.
func _dibujar_marcador() -> void:
	var c := Vector2(X_CAJA - 95, marcador_y)
	var h := minf(54.0, _alto() - 4.0)
	var r := Rect2(c - Vector2(h * 0.37, h / 2.0), Vector2(h * 0.74, h))
	draw_rect(r.grow(3), Color(0.3, 0.6, 1.0))
	if icono_jugador:
		draw_texture_rect(icono_jugador, r, false)
	else:
		draw_rect(r, Color(0.2, 0.3, 0.6))
	# Flechita hacia la torre
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(28, -8), c + Vector2(40, 0), c + Vector2(28, 8)]), Color(0.3, 0.6, 1.0))


func _dibujar_menu() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.55))
	var caja := Rect2(CENTRO - 260, 270, 520, 170)
	draw_rect(caja, Color(0.08, 0.07, 0.16))
	draw_rect(caja, Color(0.6, 0.3, 1.0, 0.9), false, 3.0)
	_texto(menu_titulo, CENTRO, 320, 30, Color.WHITE, 6)
	var n := menu_opciones.size()
	for k in n:
		var x := CENTRO + (k - (n - 1) / 2.0) * 250.0
		var elegida := k == menu_idx
		var t := ("> %s <" if elegida else "%s") % menu_opciones[k].to_upper()
		_texto(t, x, 400, 24, COLOR_CURSOR if elegida else Color(0.8, 0.8, 0.85), 5)


func _color_nivel(n: int) -> Color:
	match n:
		0:
			return Color(0.45, 0.95, 0.5)
		1:
			return COLOR_CURSOR
		2:
			return Color(1.0, 0.55, 0.3)
	return COLOR_JEFE


func _texto(t: String, cx: float, y: float, tam: int, col: Color, borde := 6) -> void:
	_texto_alineado(t, Vector2(cx - 500, y), 1000, HORIZONTAL_ALIGNMENT_CENTER, tam, col, borde)


func _texto_alineado(t: String, pos: Vector2, ancho: float, alin: HorizontalAlignment, tam: int, col: Color, borde := 5) -> void:
	var fuente := ThemeDB.fallback_font
	if borde > 0:
		draw_string_outline(fuente, pos, t, alin, ancho, tam, borde, Color(0, 0, 0, col.a))
	draw_string(fuente, pos, t, alin, ancho, tam, col)
