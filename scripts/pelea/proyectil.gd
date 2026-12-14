class_name Proyectil
extends Node2D
## Algo que se lanza (por ejemplo la Bola Tecno). Lo mueve la Pelea con tick().

var dueno: Luchador
var ataque: AttackData
var dir := 1
var vivo := true
var frame := 0


func tick() -> void:
	position.x += ataque.proyectil_velocidad * dir
	frame += 1
	queue_redraw()


func caja() -> Rect2:
	var r := ataque.proyectil_radio
	return Rect2(position - Vector2(r, r), Vector2(r * 2.0, r * 2.0))


func _draw() -> void:
	var tiras: Array = dueno.datos.sprites.get("proyectil", [])
	if not tiras.is_empty():
		var tex := tiras[int(frame / 5.0) % tiras.size()] as Texture2D
		var e := dueno.datos.sprite_escala
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(e * dir, e))  # mira para donde va
		draw_texture(tex, -dueno.datos.sprite_centro_proyectil)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var c := dueno.datos.color_p1 if dueno.jugador == 1 else dueno.datos.color_p2
	var r := ataque.proyectil_radio
	var pulso := sin(frame * 0.6) * 3.0
	# estela
	for i in range(1, 4):
		draw_circle(Vector2(-dir * i * 14.0, 0), r * (1.0 - i * 0.22), Color(c, 0.25))
	draw_circle(Vector2.ZERO, r + 6.0 + pulso, Color(c, 0.35))
	draw_circle(Vector2.ZERO, r, c.lightened(0.3))
	draw_circle(Vector2.ZERO, r * 0.5, Color.WHITE)
