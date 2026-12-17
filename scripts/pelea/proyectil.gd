class_name Proyectil
extends Node2D
## Algo que se lanza. Lo mueve la Pelea con tick(). Tipos (AttackData.proyectil_tipo):
##   "recto"    va derecho (Bola Tecno, nota de Franco, teléfono de Gonza)
##   "arco"     sale con velocidad vertical y cae con gravedad (pollos de Ian)
##   "cae"      espera marcando el piso y cae desde arriba (factura de Elias)
##   "vehiculo" entra desde el borde de atrás y cruza la pantalla (moto de Ian)

var dueno: Luchador
var ataque: AttackData
var dir := 1
var vivo := true
var frame := 0
var vel := Vector2.ZERO
var gravedad := 0.0
var espera := 0
## La moto ya pegó: sigue de largo sin volver a pegar.
var ya_pego := false
## Frames que dura (-1 = hasta salir de la pantalla). Carteles de Adrian.
var vida := -1
## Se borra al tocar un borde de la pantalla, el piso o el techo (sobres de Lore).
var limites := false
## Si tiene texto se dibuja como un cartel (ulti de Adrian).
var texto := ""
## Número de tirada (los que salieron juntos comparten el número).
var tirada := 0


func esperando() -> bool:
	return espera > 0


func tick() -> void:
	frame += 1
	queue_redraw()
	if espera > 0:
		espera -= 1
		return
	position += vel
	vel.y += gravedad
	if vida > 0:
		vida -= 1
		if vida == 0:
			vivo = false
	if limites:
		var m := _tamano() / 2.0
		if position.x < -m.x or position.x > 1280.0 + m.x or position.y < 0.0 or position.y >= Luchador.SUELO_Y - m.y:
			vivo = false
	var tipo := ataque.proyectil_tipo
	if (tipo == "arco" or tipo == "cae") and position.y >= Luchador.SUELO_Y - _tamano().y / 2.0:
		vivo = false  # tocó el piso


func _tamano() -> Vector2:
	if ataque.proyectil_tamano != Vector2.ZERO:
		return ataque.proyectil_tamano
	var r := ataque.proyectil_radio
	return Vector2(r * 2.0, r * 2.0)


func caja() -> Rect2:
	var t := _tamano()
	var off := Vector2(ataque.proyectil_caja_offset.x * dir, ataque.proyectil_caja_offset.y)
	return Rect2(position + off - t / 2.0, t)


## Los que se pueden anular chocando con otro proyectil.
func choca_con_proyectiles() -> bool:
	return ataque.proyectil_tipo == "recto" or ataque.proyectil_tipo == "arco"


func _draw() -> void:
	# Factura esperando: marca en el piso donde va a caer.
	if espera > 0:
		var piso := Vector2(0, Luchador.SUELO_Y - position.y)
		var pulso := 0.5 + 0.5 * sin(frame * 0.4)
		draw_set_transform(piso, 0.0, Vector2(1.0, 0.25))
		draw_circle(Vector2.ZERO, 55.0, Color(1.0, 0.3, 0.2, 0.25 + 0.25 * pulso))
		draw_arc(Vector2.ZERO, 55.0, 0, TAU, 32, Color(1.0, 0.4, 0.3, 0.8), 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if not ataque.proyectil_visible_esperando:
			return
	if texto != "":
		_dibujar_cartel()
		return
	var tiras: Array = dueno.datos.sprites.get(ataque.proyectil_sprite, [])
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


## Cartel de la ulti de Adrian ("Sincro", "Actualizador", "SQL").
func _dibujar_cartel() -> void:
	var fuente := ThemeDB.fallback_font
	var tam := 22
	var medida := fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam)
	var w := medida.x + 24.0
	var h := 36.0
	var giro := sin(frame * 0.5) * 0.12
	draw_set_transform(Vector2.ZERO, giro, Vector2.ONE)
	for i in range(1, 3):  # estela
		draw_rect(Rect2(-w / 2.0 - dir * i * 14.0, -h / 2.0, w, h), Color(1.0, 0.55, 0.1, 0.18))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.55, 0.1)
	sb.border_color = Color(0.1, 0.05, 0.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	draw_style_box(sb, Rect2(-w / 2.0, -h / 2.0, w, h))
	draw_string(fuente, Vector2(-w / 2.0, medida.y / 2.0 - 4.0), texto, HORIZONTAL_ALIGNMENT_CENTER, w, tam, Color.WHITE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
