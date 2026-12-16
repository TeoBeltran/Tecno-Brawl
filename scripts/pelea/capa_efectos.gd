class_name CapaEfectos
extends Node2D
## Textos flotantes ("¡HIT!", daño) y cajas de debug (F1).

var pelea: Pelea
var textos: Array[Dictionary] = []
var dialogos: Array[Dictionary] = []


func texto(t: String, pos: Vector2, col: Color, tam: int, duracion := 40) -> void:
	textos.append({"t": t, "pos": pos, "col": col, "tam": tam, "vida": duracion, "max": duracion})


## Globo de diálogo arriba de la cabeza del luchador (lo sigue mientras dura).
func dialogo(l: Node2D, t: String, duracion := 80) -> void:
	dialogos = dialogos.filter(func(d: Dictionary) -> bool: return d.l != l)
	dialogos.append({"l": l, "t": t, "vida": duracion, "max": duracion})


func tick() -> void:
	for d in dialogos:
		d.vida -= 1
	dialogos = dialogos.filter(func(d: Dictionary) -> bool: return d.vida > 0)
	for d in textos:
		d.vida -= 1
		d.pos = d.pos + Vector2(0, -1.2)
	textos = textos.filter(func(d: Dictionary) -> bool: return d.vida > 0)
	queue_redraw()


func _draw() -> void:
	var fuente := ThemeDB.fallback_font
	# Transformación (ulti de Tizi): segundos que le quedan, arriba de la cabeza.
	for l in pelea.luchadores:
		if l.transformado():
			var seg := ceili(l.transformado_frames / 60.0)
			var p_t := l.position + Vector2(0, -l.alto() - 70)
			draw_string(fuente, p_t + Vector2(-60, 0), "⚡ %d" % seg, HORIZONTAL_ALIGNMENT_CENTER, 120, 26, Color(1.0, 0.85, 0.25))
	# Corte Pendrive: barrita de "Copiando…" arriba del rival enchufado.
	for l in pelea.luchadores:
		if l.enchufe_frames > 0 and l.rival:
			var p := 1.0 - float(l.enchufe_frames) / maxf(1.0, l.enchufe_total)
			var centro := l.rival.position + Vector2(0, -l.rival.alto() - 30)
			var caja := Rect2(centro.x - 70, centro.y - 10, 140, 18)
			draw_rect(caja.grow(3), Color(0.1, 0.1, 0.15, 0.9))
			draw_rect(Rect2(caja.position, Vector2(caja.size.x * p, caja.size.y)), Color(0.25, 0.75, 1.0))
			draw_string(fuente, caja.position + Vector2(0, -8), "Copiando… %d%%" % int(p * 100.0), HORIZONTAL_ALIGNMENT_CENTER, caja.size.x, 18, Color.WHITE)
	for d in textos:
		var alfa := clampf(float(d.vida) / float(d.max) * 2.0, 0.0, 1.0)
		var escala := 1.0 + maxf(0.0, (float(d.vida) - d.max + 6) / 6.0) * 0.5
		var tam := int(d.tam * escala)
		var pos: Vector2 = d.pos - Vector2(200, 0)
		var col: Color = d.col
		draw_string_outline(fuente, pos, d.t, HORIZONTAL_ALIGNMENT_CENTER, 400, tam, 8, Color(0, 0, 0, alfa))
		draw_string(fuente, pos, d.t, HORIZONTAL_ALIGNMENT_CENTER, 400, tam, Color(col, alfa))

	# La ulti no se anuncia con cartel: se ve solo el diálogo del personaje.
	for d in dialogos:
		_dibujar_globo(d)

	if pelea and pelea.mostrar_cajas:
		for l in pelea.luchadores:
			for c in l.hurtboxes():
				draw_rect(c, Color(0.2, 1.0, 0.3, 0.25))
				draw_rect(c, Color(0.2, 1.0, 0.3), false, 2.0)
			if l.en_activo() and not l.ataque_actual.es_proyectil:
				var h := l.hitbox_mundo()
				draw_rect(h, Color(1.0, 0.1, 0.1, 0.35))
				draw_rect(h, Color(1.0, 0.1, 0.1), false, 2.0)
			var ae := l.ancho_empuje()
			var empuje := Rect2(l.position.x - ae / 2.0, l.position.y - 150, ae, 150)
			draw_rect(empuje, Color(0.3, 0.6, 1.0), false, 1.0)
		for p in pelea.proyectiles:
			draw_rect(p.caja(), Color(1.0, 0.1, 0.1), false, 2.0)


func _dibujar_globo(d: Dictionary) -> void:
	var l = d.l  # un Luchador o Lore (los dos tienen alto())
	if not is_instance_valid(l):
		return
	var fuente := ThemeDB.fallback_font
	var tam := 22
	var t: String = d.t
	var medida := fuente.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam)
	# aparece con un pequeño "pop" y se desvanece al final
	var edad: int = d.max - d.vida
	var escala := minf(1.0, 0.6 + edad * 0.08)
	var alfa := clampf(d.vida / 12.0, 0.0, 1.0)
	var punta: Vector2 = l.position + Vector2(0, -l.alto() - 22)
	var w := (medida.x + 28) * escala
	var h := (medida.y + 14) * escala
	var cx := clampf(punta.x, w / 2.0 + 8, 1272 - w / 2.0)
	var caja := Rect2(cx - w / 2.0, punta.y - 14 - h, w, h)
	var borde := Color(0.05, 0.05, 0.08, alfa)
	var fondo := Color(1, 1, 1, alfa)
	draw_colored_polygon(PackedVector2Array([punta + Vector2(-10, -16), punta + Vector2(10, -16), punta]), borde)
	var sb := StyleBoxFlat.new()
	sb.bg_color = fondo
	sb.border_color = borde
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	draw_style_box(sb, caja)
	draw_colored_polygon(PackedVector2Array([punta + Vector2(-6, -17), punta + Vector2(6, -17), punta + Vector2(0, -6)]), fondo)
	if escala >= 1.0:
		draw_string(fuente, Vector2(caja.position.x, caja.position.y + h / 2.0 + medida.y * 0.32), t,
			HORIZONTAL_ALIGNMENT_CENTER, w, tam, Color(0.05, 0.05, 0.08, alfa))
