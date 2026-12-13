class_name Escenario
extends Node2D
## Fondo provisorio dibujado por código.

func _draw() -> void:
	var suelo := Luchador.SUELO_Y
	# cielo en franjas
	var franjas := 12
	for i in franjas:
		var t := float(i) / franjas
		var col := Color(0.07, 0.06, 0.16).lerp(Color(0.32, 0.14, 0.38), t)
		draw_rect(Rect2(-100, -100 + i * (suelo + 100) / franjas, 1480, (suelo + 100) / franjas + 1), col)
	# grilla tecno de fondo
	for x in range(-100, 1400, 80):
		draw_line(Vector2(x, 120), Vector2(x, suelo), Color(0.6, 0.3, 1.0, 0.08), 2.0)
	for y in range(120, int(suelo), 60):
		draw_line(Vector2(-100, y), Vector2(1400, y), Color(0.6, 0.3, 1.0, 0.08), 2.0)
	# luna
	draw_circle(Vector2(1040, 150), 60.0, Color(1.0, 0.85, 0.6, 0.18))
	draw_circle(Vector2(1040, 150), 42.0, Color(1.0, 0.9, 0.7, 0.35))
	# piso
	draw_rect(Rect2(-100, suelo, 1480, 300), Color(0.14, 0.11, 0.18))
	draw_line(Vector2(-100, suelo), Vector2(1400, suelo), Color(0.9, 0.4, 1.0, 0.8), 4.0)
	for x in range(-100, 1400, 90):
		draw_line(Vector2(x, suelo), Vector2(640 + (x - 640) * 1.8, 720), Color(0.9, 0.4, 1.0, 0.15), 2.0)
