class_name Proyectil
extends Node2D
## Algo que se lanza. Lo mueve la Pelea con tick(). Tipos (AttackData.proyectil_tipo):
##   "recto"    va derecho (Bola Tecno, nota de Franco, teléfono de Gonza)
##   "arco"     sale con velocidad vertical y cae con gravedad (pollos de Ian)
##   "cae"      espera marcando el piso y cae desde arriba (factura de Elias)
##   "vehiculo" entra desde el borde de atrás y cruza la pantalla (moto de Ian)
##   "rueda"    cae en el medio y rueda hacia el rival (bola disco de Delphi)
##   "salta"    va por el piso y pega un saltito cada tanto (gallina de Delphi)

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
## Ya tocó el piso ("rueda", "salta" y las ventanas de la ulti de Delphi).
var en_piso := false
## JOIN de Mr. Increíble: la otra columna, si el primer golpe pegó (no lo
## bloquearon), si ya pegó el segundo y los frames que le quedan al desaparecer.
var pareja: Proyectil = null
var pego := false
var segundo := false
var _apagado := -1
const JOIN_APAGA := 20
var _rodado := 0.0
var _frames_piso := 0
const SALTITO_CADA := 34      # frames caminando entre saltito y saltito
const SALTITO_FUERZA := 6.5
const SALTITO_GRAVEDAD := 0.6
const VENTANA_QUEDA := 22     # frames que la ventana queda en el piso


func esperando() -> bool:
	return espera > 0


func tick() -> void:
	frame += 1
	queue_redraw()
	if espera > 0:
		espera -= 1
		return
	if ataque.proyectil_tipo == "join" or ataque.proyectil_tipo == "join_fija":
		_tick_join()
		return
	if ataque.proyectil_tipo == "rueda" or ataque.proyectil_tipo == "salta":
		_tick_por_el_piso()
		return
	if ataque.ventana_texto != "" and en_piso:
		_frames_piso += 1
		if _frames_piso >= VENTANA_QUEDA:
			vivo = false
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
	if ataque.ventana_texto != "":
		# La ventana se apoya en el piso un momento y desaparece; ahí ya no pega.
		if position.y >= Luchador.SUELO_Y - _tamano().y / 2.0:
			position.y = Luchador.SUELO_Y - _tamano().y / 2.0
			en_piso = true
			ya_pego = true
			vel = Vector2.ZERO
			Sonido.tocar("caida", 0.8)
			if dueno.pelea:
				dueno.pelea.temblar(6, 4.0)
	elif (tipo == "arco" or tipo == "cae") and position.y >= Luchador.SUELO_Y - _tamano().y / 2.0:
		vivo = false  # tocó el piso
		salpicar(true)


## Bola disco y gallina. proyectil_radio = distancia del centro al piso.
func _tick_por_el_piso() -> void:
	var piso := Luchador.SUELO_Y - ataque.proyectil_radio
	if not en_piso:
		position += vel
		vel.y += gravedad
		if position.y >= piso:
			position.y = piso
			vel.y = 0.0
			en_piso = true
			_frames_piso = 0
			if ataque.proyectil_tipo == "rueda":
				dir = 1 if dueno.rival.position.x >= dueno.position.x else -1
				vel.x = ataque.proyectil_velocidad * dir
				Sonido.tocar("caida")
		return
	position.x += vel.x
	_rodado += vel.x
	_frames_piso += 1
	if ataque.proyectil_tipo == "salta" and _frames_piso >= SALTITO_CADA:
		en_piso = false
		vel.y = -SALTITO_FUERZA
		gravedad = SALTITO_GRAVEDAD


## La columna que se mueve va hasta la otra; ahí las dos se juntan y desaparecen.
func _tick_join() -> void:
	if _apagado > 0:
		_apagado -= 1
		if _apagado == 0:
			vivo = false
		return
	if ataque.proyectil_tipo == "join_fija":
		return
	var tope := pareja.position.x - dir * _tamano().x
	position.x += vel.x
	if (tope - position.x) * dir <= 0.0:
		position.x = tope
		ya_pego = true
		apagar_join()


func apagar_join() -> void:
	for c: Proyectil in [self, pareja]:
		if c._apagado < 0:
			c._apagado = JOIN_APAGA


func _tamano() -> Vector2:
	if ataque.proyectil_tamano != Vector2.ZERO:
		return ataque.proyectil_tamano
	var r := ataque.proyectil_radio
	return Vector2(r * 2.0, r * 2.0)


func caja() -> Rect2:
	var t := _tamano()
	var off := Vector2(ataque.proyectil_caja_offset.x * dir, ataque.proyectil_caja_offset.y)
	return Rect2(position + off - t / 2.0, t)


## La polenta de Mateo revienta al pegar (frame 0) o queda el charco (frame 2).
func salpicar(piso: bool) -> void:
	var tiras: Array = dueno.datos.sprites.get(ataque.proyectil_salpica, [])
	if tiras.is_empty() or dueno.pelea == null:
		return
	if piso:
		Sonido.tocar("splat", 0.9, -4.0)
	var donde := Vector2(position.x, Luchador.SUELO_Y - 12.0) if piso else position
	dueno.pelea.efectos.manchas.append({"pos": donde, "tex": tiras[2 if piso else 0], "centro": dueno.datos.sprite_centro_proyectil, "escala": dueno.datos.sprite_escala, "vida": 40 if piso else 14})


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
	if ataque.ventana_texto != "":
		_dibujar_ventana()
		return
	if ataque.proyectil_tipo == "join" or ataque.proyectil_tipo == "join_fija":
		_dibujar_columna()
		return
	var tiras: Array = dueno.datos.sprites.get(ataque.proyectil_sprite, [])
	if ataque.proyectil_tipo == "rueda" and not tiras.is_empty():
		var eb := dueno.datos.sprite_escala
		draw_set_transform(Vector2.ZERO, _rodado / ataque.proyectil_radio, Vector2(eb, eb))
		draw_texture(tiras[0], -dueno.datos.sprite_centro_proyectil)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if ataque.proyectil_tipo == "salta" and not en_piso:
		var salto: Array = dueno.datos.sprites.get(ataque.proyectil_sprite + "_salto", [])
		if salto.size() >= 4:
			var es := dueno.datos.sprite_escala
			var i_s := 1 if vel.y < -3.0 else (2 if vel.y < 3.0 else 3)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(es * dir, es))
			draw_texture(salto[i_s], -dueno.datos.sprite_centro_proyectil)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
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


## Columna de una tabla (JOIN de Mr. Increíble): el encabezado "id" y sus filas.
func _dibujar_columna() -> void:
	var ancho := _tamano().x
	var alto := 130.0
	var sale := minf(1.0, frame / 6.0)  # crece desde el piso al aparecer
	var alfa := 1.0 if _apagado < 0 else float(_apagado) / JOIN_APAGA
	var piso := Luchador.SUELO_Y - position.y
	var fuente := ThemeDB.fallback_font
	var fila := alto * sale / 5.0
	var r := Rect2(-ancho / 2.0, piso - alto * sale, ancho, alto * sale)
	if ataque.proyectil_tipo == "join" and _apagado < 0:  # estela
		for i in range(1, 4):
			draw_rect(Rect2(r.position - Vector2(dir * i * 13.0, 0), r.size), Color(0.3, 0.6, 1.0, 0.16))
	draw_rect(r, Color(0.96, 0.97, 1.0, alfa))
	draw_rect(Rect2(r.position, Vector2(ancho, fila)), Color(0.13, 0.35, 0.75, alfa))
	for i in 5:
		var y := r.position.y + fila * i
		if i > 0:
			if i % 2 == 0:
				draw_rect(Rect2(r.position.x, y, ancho, fila), Color(0.82, 0.88, 0.98, alfa))
			draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color(0.35, 0.45, 0.65, alfa), 1.5)
		if sale >= 1.0:
			draw_string(fuente, Vector2(r.position.x, y + fila * 0.74), "id" if i == 0 else str(i),
				HORIZONTAL_ALIGNMENT_CENTER, ancho, 17, Color(1, 1, 1, alfa) if i == 0 else Color(0.1, 0.12, 0.2, alfa))
	draw_rect(r, Color(0.06, 0.12, 0.3, alfa), false, 3.0)


## Ventana de error de la ulti del Capitán Delphi.
func _dibujar_ventana() -> void:
	var t := _tamano()
	var k := t.y / 110.0  # la última es más grande
	var alfa := 1.0
	if en_piso:
		alfa = clampf(float(VENTANA_QUEDA - _frames_piso) / 10.0, 0.0, 1.0)
	var r := Rect2(-t / 2.0, t)
	var fuente := ThemeDB.fallback_font
	draw_rect(Rect2(r.position + Vector2(6, 6), r.size), Color(0, 0, 0, 0.35 * alfa))
	draw_rect(r, Color(0.83, 0.82, 0.78, alfa))
	draw_rect(Rect2(r.position, Vector2(t.x, 3)), Color(1, 1, 1, alfa))
	draw_rect(Rect2(r.position, Vector2(3, t.y)), Color(1, 1, 1, alfa))
	draw_rect(r, Color(0.1, 0.1, 0.12, alfa), false, 2.0)
	# barra de título con la X
	var alto_barra := 22.0 * k
	draw_rect(Rect2(r.position + Vector2(4, 4), Vector2(t.x - 8, alto_barra)), Color(0.05, 0.15, 0.55, alfa))
	var lado := alto_barra - 6.0
	var cx := Rect2(Vector2(r.end.x - 8 - lado, r.position.y + 7), Vector2(lado, lado))
	draw_rect(cx, Color(0.83, 0.82, 0.78, alfa))
	draw_line(cx.position + Vector2(4, 4), cx.end - Vector2(4, 4), Color(0, 0, 0, alfa), 2.0)
	draw_line(Vector2(cx.end.x - 4, cx.position.y + 4), Vector2(cx.position.x + 4, cx.end.y - 4), Color(0, 0, 0, alfa), 2.0)
	# círculo rojo con la X blanca
	var c := Vector2(r.position.x + 32.0 * k, r.position.y + alto_barra + (t.y - alto_barra) * 0.5)
	var rc := 17.0 * k
	draw_circle(c, rc, Color(0.85, 0.1, 0.1, alfa))
	var q := rc * 0.45
	draw_line(c + Vector2(-q, -q), c + Vector2(q, q), Color(1, 1, 1, alfa), 4.0 * k)
	draw_line(c + Vector2(q, -q), c + Vector2(-q, q), Color(1, 1, 1, alfa), 4.0 * k)
	# texto
	var tam := int(19.0 * k)
	var x0 := c.x + rc + 10.0 * k
	draw_string(fuente, Vector2(x0, c.y + tam * 0.35), ataque.ventana_texto, HORIZONTAL_ALIGNMENT_CENTER, r.end.x - x0 - 8.0, tam, Color(0.05, 0.05, 0.05, alfa))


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
