class_name CapaEfectos
extends Node2D
## Textos flotantes ("¡HIT!", daño) y cajas de debug (F1).

var pelea: Pelea
var textos: Array[Dictionary] = []
var dialogos: Array[Dictionary] = []
## Zonas recién borradas por la ulti de Mr. Increíble: {x, ancho, vida}.
var borrados: Array[Dictionary] = []
const BORRADO_DURA := 26
## Mateo: polenta reventada {pos, tex, centro, escala, vida}, y los fogonazos de
## los golpes a oscuras de su ulti {pos, vida, grande}. oscuridad: 0 = luz, 1 = negro.
var manchas: Array[Dictionary] = []
var fogonazos: Array[Dictionary] = []
const FOGONAZO_DURA := 12
## Ventanas de conexión remota del TP de Gabi: {pos, vida}.
var ventanas_tp: Array[Dictionary] = []
const VENTANA_TP_DURA := 18
var oscuridad := 0.0
## El mundo se ve al doble (Pelea.ZOOM); los textos crecen menos, para que entren.
const ESCALA_TEXTO := 0.7
const ESCALA_GLOBO := 0.62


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
	for z in borrados:
		z.vida -= 1
	borrados = borrados.filter(func(z: Dictionary) -> bool: return z.vida > 0)
	for lista: Array in [manchas, fogonazos, ventanas_tp]:
		for m: Dictionary in lista:
			m.vida -= 1
	manchas = manchas.filter(func(m: Dictionary) -> bool: return m.vida > 0)
	fogonazos = fogonazos.filter(func(m: Dictionary) -> bool: return m.vida > 0)
	ventanas_tp = ventanas_tp.filter(func(m: Dictionary) -> bool: return m.vida > 0)
	var apagado := pelea.luchadores.any(func(l: Luchador) -> bool: return l.relato_t > 0 and not l.ataque_actual.relato_con_luz)
	oscuridad = move_toward(oscuridad, 1.0 if apagado else 0.0, 0.34 if apagado else 0.2)
	for d in textos:
		d.vida -= 1
		d.pos = d.pos + Vector2(0, -1.2)
	textos = textos.filter(func(d: Dictionary) -> bool: return d.vida > 0)
	queue_redraw()


func _draw() -> void:
	var fuente := ThemeDB.fallback_font
	for m in manchas:
		var e: float = m.escala
		draw_set_transform(m.pos, 0.0, Vector2(e, e))
		draw_texture(m.tex, -m.centro, Color(1, 1, 1, clampf(m.vida / 8.0, 0.0, 1.0)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for l in pelea.luchadores:
		if l.derribado_frames > 0:
			_dibujar_servidor(l)
	if oscuridad > 0.0:
		_dibujar_apagon()
	for f in fogonazos:
		if f.luz:
			_dibujar_fogonazo(f)
	for v in ventanas_tp:
		_dibujar_ventana_tp(v)
	for l in pelea.luchadores:
		if l.estado == Luchador.Estado.ATACANDO and l.ataque_actual and l.ataque_actual.zona_ancho > 0.0 and l.frame_estado <= l.f_startup:
			_dibujar_zona(l, fuente)
	for z in borrados:
		_dibujar_borrado(z)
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
		draw_set_transform(d.pos, 0.0, Vector2(ESCALA_TEXTO, ESCALA_TEXTO))
		var pos := Vector2(-200, 0)
		var col: Color = d.col
		draw_string_outline(fuente, pos, d.t, HORIZONTAL_ALIGNMENT_CENTER, 400, tam, 8, Color(0, 0, 0, alfa))
		draw_string(fuente, pos, d.t, HORIZONTAL_ALIGNMENT_CENTER, 400, tam, Color(col, alfa))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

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


## Ulti de Mateo: pantalla negra; solo se ven su cara con la luz del celular, los
## ojos del otro y el fogonazo de cada golpe.
func _dibujar_apagon() -> void:
	draw_rect(pelea.vista().grow(60.0), Color(0.01, 0.01, 0.03, oscuridad))
	for l in pelea.luchadores:
		if l.relato_t <= 0 or l.ataque_actual.relato_con_luz:
			continue
		var tira: Array = l.datos.sprites.get("storytime", [])
		if tira.size() >= 4:
			# Mueve la boca mientras dice la frase; cara seria en los silencios.
			var a := l.ataque_actual
			var cara := 0
			for i in a.relato.size():
				if l.relato_t >= int(a.relato_dice[i]) and l.relato_t < int(a.relato_en[i]) - 22:
					cara = i + 1 if int(l.relato_t / 6.0) % 3 != 2 else 0
			var e := l.datos.sprite_escala
			draw_set_transform(l.position, 0.0, Vector2(e * l.mirando, e))
			draw_texture(tira[cara], -l.datos.sprite_pies, Color(1, 1, 1, oscuridad))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if l.rival.relato_t <= 0:
			_dibujar_ojos(l.rival, l)
	for f in fogonazos:
		_dibujar_fogonazo(f)


## El TP de Gabi: una ventana en el lugar de donde se va y otra donde aparece.
func manchas_tp(pos: Vector2) -> void:
	ventanas_tp.append({"pos": pos, "vida": VENTANA_TP_DURA})


func _dibujar_ventana_tp(v: Dictionary) -> void:
	var q := float(v.vida) / VENTANA_TP_DURA
	var t := Vector2(130.0, 205.0) * Vector2(1.0, minf(1.0, q * 1.6))
	var r := Rect2(v.pos - Vector2(t.x / 2.0, 100.0 + t.y / 2.0), t)
	draw_rect(r, Color(0.15, 0.5, 1.0, 0.35 * q))
	draw_rect(Rect2(r.position, Vector2(t.x, minf(16.0, t.y))), Color(0.1, 0.35, 0.8, q))
	draw_rect(r, Color(0.8, 0.92, 1.0, q), false, 3.0)


func _dibujar_ojos(r: Luchador, narrador: Luchador) -> void:
	var golpes := narrador.golpes_dados
	var t := narrador.relato_t
	# Cada golpe le corre los ojos de lugar.
	var corre: Vector2 = [Vector2.ZERO, Vector2(20, 26), Vector2(-24, 8), Vector2.ZERO][clampi(golpes, 0, 3)]
	var c := r.position + Vector2(0, -r.alto() + 8.0) + corre
	var cerrados := t % 46 < 5
	for lado: float in [-1.0, 1.0]:
		var o := c + Vector2(lado * 10.0, lado * 4.0 * (golpes % 2))
		if cerrados:
			draw_line(o + Vector2(-6, 0), o + Vector2(6, 0), Color(1, 1, 1, oscuridad), 2.0)
			continue
		draw_set_transform(o, 0.0, Vector2(0.8, 1.0 + 0.15 * golpes))
		draw_circle(Vector2.ZERO, 8.0, Color(1, 1, 1, oscuridad))
		draw_circle(Vector2(sin(t * 0.12) * 3.0, 0), 3.2, Color(0.02, 0.02, 0.05, oscuridad))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _dibujar_fogonazo(f: Dictionary) -> void:
	var q := float(f.vida) / FOGONAZO_DURA
	var radio := (120.0 if f.grande else 70.0) * (1.15 - q * 0.35)
	for capa: Array in [[1.0, Color(1.0, 0.55, 0.1, q)], [0.68, Color(1.0, 0.9, 0.3, q)], [0.36, Color(1, 1, 1, q)]]:
		var puntos := PackedVector2Array()
		for i in 18:
			var largo: float = radio * capa[0] * (1.0 if i % 2 == 0 else 0.55) * (1.0 + 0.18 * sin(i * 2.3))
			puntos.append(f.pos + Vector2.from_angle(TAU * i / 18.0) * largo)
		draw_colored_polygon(puntos, capa[1])


## El servidor roto encima del que quedó tirado.
func _dibujar_servidor(l: Luchador) -> void:
	var tira: Array = l.rival.datos.sprites.get("servidor", [])
	if tira.size() < 4:
		return
	var e := l.rival.datos.sprite_escala
	var alfa := clampf(l.derribado_frames / 10.0, 0.0, 1.0)
	draw_set_transform(l.position + Vector2(0, -16), 0.0, Vector2(e, e))
	draw_texture(tira[int(l.derribado_frames / 8.0) % 4], -l.rival.datos.sprite_pies, Color(1, 1, 1, alfa))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Ulti de Mr. Increíble: la selección azul y la consulta que va escribiendo.
func _dibujar_zona(l: Luchador, fuente: Font) -> void:
	var ancho := l.ataque_actual.zona_ancho
	var r := Rect2(l.zona_x - ancho / 2.0, -60.0, ancho, Luchador.SUELO_Y + 60.0)
	draw_rect(r, Color(0.15, 0.45, 1.0, 0.30))
	# borde punteado que camina
	var corre := fmod(l.frame_estado * 1.5, 24.0)
	for x: float in [r.position.x, r.end.x]:
		var y := r.position.y - 24.0 + corre
		while y < r.end.y:
			draw_line(Vector2(x, maxf(y, r.position.y)), Vector2(x, minf(y + 13.0, r.end.y)), Color(0.75, 0.9, 1.0), 3.0)
			y += 24.0
	draw_line(Vector2(r.position.x, r.end.y), r.end, Color(0.75, 0.9, 1.0), 3.0)
	var consulta := "DELETE FROM rival"
	var n := clampi(int(float(l.frame_estado) / (l.f_startup * 0.7) * consulta.length()), 0, consulta.length())
	# La consulta va arriba, siempre adentro de lo que muestra la cámara.
	var v := pelea.vista()
	var k := ESCALA_GLOBO
	var cx := clampf(l.zona_x, v.position.x + 150.0 * k, v.end.x - 150.0 * k)
	draw_set_transform(Vector2(cx, v.position.y + 62.0), 0.0, Vector2(k, k))
	var caja := Rect2(-145.0, 0.0, 290.0, 44.0)
	draw_rect(caja, Color(0.03, 0.09, 0.05, 0.95))
	draw_rect(caja, Color(0.3, 0.95, 0.45), false, 2.0)
	var cursor := "_" if int(l.frame_estado / 8.0) % 2 == 0 else ""
	draw_string(fuente, caja.position + Vector2(16, 30), consulta.substr(0, n) + cursor, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.4, 1.0, 0.55))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## La zona se borra: un destello blanco que se deshace en cuadraditos.
func _dibujar_borrado(z: Dictionary) -> void:
	var t := 1.0 - float(z.vida) / BORRADO_DURA
	var lado := 22.0
	var x: float = z.x - z.ancho / 2.0
	while x < z.x + z.ancho / 2.0:
		var y := -60.0
		while y < Luchador.SUELO_Y:
			var azar := fposmod(sin(x * 12.9 + y * 78.2) * 43758.5, 1.0)
			if azar > t:
				draw_rect(Rect2(x, y - t * t * 60.0 * azar, lado, lado), Color(1, 1, 1, 0.9 * (1.0 - t)))
			y += lado
		x += lado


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
	# Se dibuja achicado alrededor de la punta, sin salirse de la cámara.
	var k := ESCALA_GLOBO
	var v := pelea.vista()
	var origen: Vector2 = l.position + Vector2(0, -l.alto() - 14)
	origen.y = maxf(origen.y, v.position.y + 78.0)
	draw_set_transform(origen, 0.0, Vector2(k, k))
	var punta := Vector2.ZERO
	var w := (medida.x + 28) * escala
	var h := (medida.y + 14) * escala
	var cx := clampf(0.0, (v.position.x - origen.x) / k + w / 2.0 + 8.0, (v.end.x - origen.x) / k - w / 2.0 - 8.0)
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
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
