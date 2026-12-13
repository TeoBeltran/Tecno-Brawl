class_name CapaEfectos
extends Node2D
## Textos flotantes ("¡HIT!", daño) y cajas de debug (F1).

var pelea: Pelea
var textos: Array[Dictionary] = []


func texto(t: String, pos: Vector2, col: Color, tam: int, duracion := 40) -> void:
	textos.append({"t": t, "pos": pos, "col": col, "tam": tam, "vida": duracion, "max": duracion})


func tick() -> void:
	for d in textos:
		d.vida -= 1
		d.pos = d.pos + Vector2(0, -1.2)
	textos = textos.filter(func(d: Dictionary) -> bool: return d.vida > 0)
	queue_redraw()


func _draw() -> void:
	var fuente := ThemeDB.fallback_font
	for d in textos:
		var alfa := clampf(float(d.vida) / float(d.max) * 2.0, 0.0, 1.0)
		var escala := 1.0 + maxf(0.0, (float(d.vida) - d.max + 6) / 6.0) * 0.5
		var tam := int(d.tam * escala)
		var pos: Vector2 = d.pos - Vector2(200, 0)
		var col: Color = d.col
		draw_string_outline(fuente, pos, d.t, HORIZONTAL_ALIGNMENT_CENTER, 400, tam, 8, Color(0, 0, 0, alfa))
		draw_string(fuente, pos, d.t, HORIZONTAL_ALIGNMENT_CENTER, 400, tam, Color(col, alfa))

	if pelea and pelea.mostrar_cajas:
		for l in pelea.luchadores:
			for c in l.hurtboxes():
				draw_rect(c, Color(0.2, 1.0, 0.3, 0.25))
				draw_rect(c, Color(0.2, 1.0, 0.3), false, 2.0)
			if l.en_activo() and not l.ataque_actual.es_proyectil:
				var h := l.hitbox_mundo()
				draw_rect(h, Color(1.0, 0.1, 0.1, 0.35))
				draw_rect(h, Color(1.0, 0.1, 0.1), false, 2.0)
			var empuje := Rect2(l.position.x - Luchador.ANCHO_EMPUJE / 2.0, l.position.y - 150, Luchador.ANCHO_EMPUJE, 150)
			draw_rect(empuje, Color(0.3, 0.6, 1.0), false, 1.0)
		for p in pelea.proyectiles:
			draw_rect(p.caja(), Color(1.0, 0.1, 0.1), false, 2.0)
