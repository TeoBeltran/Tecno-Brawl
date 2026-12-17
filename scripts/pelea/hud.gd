class_name Hud
extends Control
## Barras de vida, tiempo, rounds, barra de ulti, cooldowns, mensajes y pausa.

const ANCHO_BARRA := 500.0
const ALTO_BARRA := 26.0
const Y_BARRA := 34.0
const CENTRO := 640.0

var pelea: Pelea
var vida_mostrada: Array[float] = [1.0, 1.0]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if pelea == null or pelea.luchadores.size() < 2:
		return
	if pelea.super_freeze > 0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.5))
	for i in 2:
		_dibujar_jugador(i)
	_dibujar_tiempo()
	if not pelea.pausado:
		_dibujar_mensajes()
	if pelea.online:
		_texto("Esc: menú (la pelea no se pausa)    ·    F1: ver hitboxes", CENTRO, 708, 14, Color(1, 1, 1, 0.45), 3)
		_dibujar_estado_red()
	else:
		_texto("Esc: pausa    ·    F1: ver hitboxes", CENTRO, 708, 14, Color(1, 1, 1, 0.45), 3)
	if pelea.pausado and not pelea.viendo_controles:
		_dibujar_pausa()


## Online: avisos de la conexión.
func _dibujar_estado_red() -> void:
	if pelea.esperando_frames > 20:
		var p := 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.01)
		_texto("Esperando al rival…", CENTRO, 130, 26, Color(1, 1, 1, p), 6)
	if pelea.desincronizado:
		_texto("⚠ Las PCs se desincronizaron (¿tienen la misma versión?)", CENTRO, 108, 18, Color(1.0, 0.5, 0.3), 4)


func _dibujar_jugador(i: int) -> void:
	var l := pelea.luchadores[i]
	var izq := i == 0
	var pct := l.vida / l.datos.vida_maxima
	vida_mostrada[i] = move_toward(vida_mostrada[i], pct, 0.006) if vida_mostrada[i] > pct else pct

	# --- barra de vida (se vacía hacia el centro, como en Street Fighter)
	var x0 := CENTRO - 60.0 - ANCHO_BARRA if izq else CENTRO + 60.0
	var marco := Rect2(x0 - 3, Y_BARRA - 3, ANCHO_BARRA + 6, ALTO_BARRA + 6)
	draw_rect(marco, Color(0.05, 0.05, 0.08))
	draw_rect(Rect2(x0, Y_BARRA, ANCHO_BARRA, ALTO_BARRA), Color(0.35, 0.05, 0.08))
	draw_rect(_relleno(x0, vida_mostrada[i], izq, Y_BARRA, ALTO_BARRA), Color(1.0, 0.95, 0.9))
	var col_vida := Color(1.0, 0.82, 0.15) if pct > 0.3 else Color(1.0, 0.35, 0.15)
	draw_rect(_relleno(x0, pct, izq, Y_BARRA, ALTO_BARRA), col_vida)
	draw_rect(marco, Color(0.9, 0.9, 1.0, 0.8), false, 2.0)

	# --- nombre y rounds ganados
	var nombre := "%s · %s" % [pelea.nombre_jugador(l.jugador), l.datos.nombre.to_upper()]
	var x_nombre := x0 if izq else x0 + ANCHO_BARRA - 300.0
	var alin := HORIZONTAL_ALIGNMENT_LEFT if izq else HORIZONTAL_ALIGNMENT_RIGHT
	_texto_alineado(nombre, Vector2(x_nombre, Y_BARRA + ALTO_BARRA + 24), 300, alin, 20, Color.WHITE)
	for r in Pelea.ROUNDS_PARA_GANAR:
		var cx := (x0 + ANCHO_BARRA - 14.0 - r * 26.0) if izq else (x0 + 14.0 + r * 26.0)
		var gano := pelea.victorias[i] > r
		draw_circle(Vector2(cx, Y_BARRA + ALTO_BARRA + 16), 9.0, Color(0.05, 0.05, 0.08))
		draw_circle(Vector2(cx, Y_BARRA + ALTO_BARRA + 16), 7.0, Color(1.0, 0.85, 0.2) if gano else Color(0.3, 0.3, 0.35))

	# --- combo
	var combo := pelea.combos[i]
	if combo.frames > 0:
		var cx_combo := 200.0 if izq else 1080.0
		_texto("%d HITS" % combo.n, cx_combo, 150, 40, Color(1.0, 0.6, 0.2))

	# --- barra de ulti
	var ancho_med := 300.0
	var y_med := 660.0
	var xm := 40.0 if izq else 1280.0 - 40.0 - ancho_med
	var med := l.medidor / Luchador.MEDIDOR_MAX
	draw_rect(Rect2(xm - 2, y_med - 2, ancho_med + 4, 22), Color(0.05, 0.05, 0.08))
	draw_rect(Rect2(xm, y_med, ancho_med, 18), Color(0.12, 0.12, 0.2))
	var lleno := med >= 1.0
	var parpadeo := 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.012)
	var col_med := Color(0.3, 0.9, 1.0) if not lleno else Color(1.0, 0.85, 0.2, parpadeo)
	draw_rect(_relleno(xm, med, izq, y_med, 18, ancho_med), col_med)
	var texto_med := "¡ULTI LISTA! (E)" if lleno else "ULTI (E)"
	var x_tm := xm if izq else xm + ancho_med - 300.0
	_texto_alineado(texto_med, Vector2(x_tm, y_med - 8), 300, alin, 18, col_med if lleno else Color(0.7, 0.9, 1.0))

	# --- cooldowns de especiales
	var ids: Array[String] = ["especial_1", "especial_2"]
	for k in ids.size():
		var a := l.datos.ataque(ids[k])
		var restante: int = l.cooldowns.get(ids[k], 0)
		var bx := (xm + ancho_med + 14.0 + k * 52.0) if izq else (xm - 60.0 - k * 52.0)
		var caja := Rect2(bx, y_med - 22, 44, 40)
		draw_rect(caja, Color(0.1, 0.1, 0.16))
		if restante > 0 and a.cooldown > 0:
			var f := float(restante) / a.cooldown
			draw_rect(Rect2(bx, y_med - 22 + 40 * (1.0 - f), 44, 40 * f), Color(0.4, 0.4, 0.5, 0.8))
		var listo := restante <= 0
		draw_rect(caja, Color(0.3, 0.9, 1.0) if listo else Color(0.4, 0.4, 0.5), false, 2.0)
		_texto(["Q", "W"][k], bx + 22, y_med + 6, 18, Color.WHITE if listo else Color(0.6, 0.6, 0.7), 3)


func _relleno(x0: float, pct: float, izq: bool, y: float, alto: float, ancho := ANCHO_BARRA) -> Rect2:
	var w := ancho * clampf(pct, 0.0, 1.0)
	if izq:
		return Rect2(x0 + ancho - w, y, w, alto)
	return Rect2(x0, y, w, alto)


func _dibujar_tiempo() -> void:
	var caja := Rect2(CENTRO - 44, 18, 88, 64)
	draw_rect(caja, Color(0.05, 0.05, 0.08))
	draw_rect(caja, Color(0.9, 0.9, 1.0, 0.8), false, 2.0)
	var col := Color.WHITE if pelea.tiempo > 10 else Color(1.0, 0.35, 0.2)
	_texto("%02d" % pelea.tiempo, CENTRO, 68, 46, col)


func _dibujar_mensajes() -> void:
	if pelea.mensaje_frames <= 0 or pelea.mensaje == "":
		return
	_texto(pelea.mensaje, CENTRO, 330, 96, Color(1.0, 0.85, 0.2), 12)
	if pelea.submensaje != "":
		_texto(pelea.submensaje, CENTRO, 400, 28, Color.WHITE)


func _dibujar_pausa() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.6))
	_texto("MENÚ" if pelea.online else "PAUSA", CENTRO, 250, 72, Color.WHITE, 10)
	if pelea.online:
		_texto("La pelea sigue: tu luchador no se mueve mientras este menú está abierto", CENTRO, 290, 18, Color(1.0, 0.75, 0.5), 4)
	for k in pelea.opciones_pausa.size():
		var elegida := k == pelea.opcion_pausa
		var t := (">  %s  <" if elegida else "%s") % pelea.opciones_pausa[k]
		_texto(t, CENTRO, 330 + k * 56, 34, Color(1.0, 0.85, 0.2) if elegida else Color(0.8, 0.8, 0.85))
	_texto("↑ ↓ para elegir · Enter o A para aceptar · Esc para volver", CENTRO, 580, 18, Color(1, 1, 1, 0.6), 3)


func _texto(t: String, cx: float, y: float, tam: int, col: Color, borde := 6) -> void:
	_texto_alineado(t, Vector2(cx - 500, y), 1000, HORIZONTAL_ALIGNMENT_CENTER, tam, col, borde)


func _texto_alineado(t: String, pos: Vector2, ancho: float, alin: HorizontalAlignment, tam: int, col: Color, borde := 5) -> void:
	var fuente := ThemeDB.fallback_font
	draw_string_outline(fuente, pos, t, alin, ancho, tam, borde, Color(0, 0, 0, col.a))
	draw_string(fuente, pos, t, alin, ancho, tam, col)
