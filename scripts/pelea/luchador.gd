class_name Luchador
extends Node2D
## Un luchador. Recibe órdenes de un Controlador y avanza de a un frame
## cuando la Pelea llama a tick(). La posición es el punto entre los pies.

enum Estado { QUIETO, CAMINANDO, AGACHADO, SALTANDO, CARGANDO, ATACANDO, BLOQUEANDO, HITSTUN, BLOCKSTUN, KO }

const SUELO_Y := 600.0
const GRAVEDAD := 0.9
const VELOCIDAD_CAMINAR_BASE := 4.5
const FRAMES_BUFFER := 8
const ANCHO_EMPUJE := 60.0

const MEDIDOR_MAX := 100.0
const MEDIDOR_POR_PEGAR := 0.30     # por cada punto de daño hecho
const MEDIDOR_POR_RECIBIR := 0.15   # por cada punto de daño recibido
const MEDIDOR_POR_BLOQUEAR := 0.08  # por cada punto de daño bloqueado

var datos: CharacterData
var jugador := 1
var controlador: Controlador
var rival: Luchador
var pelea: Pelea

var vida := 0.0
var medidor := 0.0
var vel := Vector2.ZERO
var mirando := 1
var en_suelo := true
var estado: Estado = Estado.QUIETO
var frame_estado := 0
var input_habilitado := true
var inp := InputFrame.new()
var buffer := {}      # botón -> frames desde que se apretó
var cooldowns := {}   # id de especial -> frames restantes

var ataque_actual: AttackData
var f_startup := 0
var f_active := 0
var f_recovery := 0
var golpe_disponible := false
var golpes_restantes := 0
var frames_desde_golpe := 0
var boton_carga := ""
var stun := 0
var bloqueo_bajo := false
var flash := 0
var combo_recibido := 0


func configurar(d: CharacterData, j: int, c: Controlador) -> void:
	datos = d
	jugador = j
	controlador = c


func reiniciar(x: float, mirar: int) -> void:
	position = Vector2(x, SUELO_Y)
	vel = Vector2.ZERO
	vida = datos.vida_maxima
	en_suelo = true
	mirando = mirar
	scale.x = mirando
	estado = Estado.QUIETO
	frame_estado = 0
	buffer.clear()
	cooldowns = {"especial_1": 0, "especial_2": 0}
	ataque_actual = null
	golpe_disponible = false
	boton_carga = ""
	stun = 0
	flash = 0
	combo_recibido = 0
	queue_redraw()


# ------------------------------------------------------------------ input

func leer_input() -> void:
	if input_habilitado and controlador:
		inp = controlador.leer()
	else:
		inp = InputFrame.new()
	for b in inp.presionados:
		buffer[b] = 0


func _edad(boton: String) -> int:
	return buffer.get(boton, -1)


func _envejecer_buffer() -> void:
	for k in buffer.keys():
		buffer[k] += 1
		if buffer[k] > FRAMES_BUFFER:
			buffer.erase(k)


# ------------------------------------------------------------------ frame

func tick() -> void:
	frame_estado += 1
	if flash > 0:
		flash -= 1
	for k in cooldowns.keys():
		if cooldowns[k] > 0:
			cooldowns[k] -= 1

	match estado:
		Estado.KO:
			pass
		Estado.HITSTUN, Estado.BLOCKSTUN:
			if frame_estado >= stun and en_suelo:
				_volver_neutral()
		Estado.ATACANDO:
			_tick_ataque()
		Estado.CARGANDO:
			_tick_carga()
		Estado.SALTANDO:
			_tick_aire()
		_:
			_tick_neutral()

	_fisica()
	_envejecer_buffer()
	scale.x = mirando
	queue_redraw()


func _cambiar(e: Estado, forzar := false) -> void:
	if e != estado or forzar:
		estado = e
		frame_estado = 0


func _volver_neutral() -> void:
	ataque_actual = null
	golpe_disponible = false
	boton_carga = ""
	if en_suelo:
		_cambiar(Estado.QUIETO, true)
		_tick_neutral()  # así un botón guardado en el buffer sale en el primer frame libre
	else:
		_cambiar(Estado.SALTANDO, true)


func _vel_caminar() -> float:
	return VELOCIDAD_CAMINAR_BASE * datos.velocidad_movimiento


func _mirar_al_rival() -> void:
	if rival and absf(rival.position.x - position.x) > 2.0:
		mirando = 1 if rival.position.x > position.x else -1


func _tick_neutral() -> void:
	if not en_suelo:
		_cambiar(Estado.SALTANDO)
		return
	_mirar_al_rival()
	if _intentar_acciones(false):
		return

	var dir_x := int(inp.derecha) - int(inp.izquierda)
	if inp.bloqueo:
		bloqueo_bajo = inp.abajo
		vel.x = 0.0
		_cambiar(Estado.BLOQUEANDO)
		return
	if inp.abajo:
		vel.x = 0.0
		_cambiar(Estado.AGACHADO)
		return
	if inp.arriba:
		vel.y = -datos.fuerza_salto
		vel.x = dir_x * _vel_caminar() * 1.1
		en_suelo = false
		_cambiar(Estado.SALTANDO, true)
		return
	if dir_x != 0:
		var hacia_atras := dir_x != mirando
		vel.x = dir_x * _vel_caminar() * (0.8 if hacia_atras else 1.0)
		_cambiar(Estado.CAMINANDO)
	else:
		vel.x = 0.0
		_cambiar(Estado.QUIETO)


func _tick_aire() -> void:
	if en_suelo:
		_volver_neutral()
		return
	_intentar_acciones(true)


## Revisa el buffer y arranca la acción que corresponda. Devuelve true si arrancó algo.
func _intentar_acciones(en_aire: bool) -> bool:
	# Especiales y ulti (solo en el suelo). Se esperan 2 frames por si se aprietan
	# los dos especiales juntos (= ulti).
	var e1 := _edad("especial_1")
	var e2 := _edad("especial_2")
	if not en_aire and (e1 >= 0 or e2 >= 0):
		if e1 >= 0 and e2 >= 0 and medidor >= MEDIDOR_MAX:
			buffer.erase("especial_1")
			buffer.erase("especial_2")
			medidor = 0.0
			_iniciar_ataque(datos.ataque("ulti"))
			if pelea:
				pelea.anunciar_ulti(self)
			return true
		if e1 >= 2 or (e1 >= 0 and e2 >= 0):
			buffer.erase("especial_1")
			if cooldowns.get("especial_1", 0) <= 0:
				_iniciar_ataque(datos.ataque("especial_1"))
				return true
		elif e2 >= 2:
			buffer.erase("especial_2")
			if cooldowns.get("especial_2", 0) <= 0:
				_iniciar_ataque(datos.ataque("especial_2"))
				return true

	# Piña, patada y agarre (piña + patada).
	var ep := _edad("pina")
	var ek := _edad("patada")
	if ep < 0 and ek < 0:
		return false
	if ep >= 0 and ek >= 0 and not en_aire:
		buffer.erase("pina")
		buffer.erase("patada")
		_iniciar_ataque(datos.ataque("agarre"))
		return true
	if en_aire:
		var id := "pina" if ep >= 0 else "patada"
		buffer.erase(id)
		_iniciar_ataque(datos.ataque(id))
		return true
	if ek >= 0 and inp.abajo:
		buffer.erase("patada")
		_iniciar_ataque(datos.ataque("patada_baja"))
		return true
	boton_carga = "pina" if ep >= 0 else "patada"
	buffer.erase(boton_carga)
	vel.x = 0.0
	_cambiar(Estado.CARGANDO, true)
	return true


func _tick_carga() -> void:
	vel.x = 0.0
	_mirar_al_rival()
	var otro := "patada" if boton_carga == "pina" else "pina"
	if frame_estado <= 4 and _edad(otro) >= 0:
		buffer.erase(otro)
		_iniciar_ataque(datos.ataque("agarre"))
		return
	var sostenido := inp.pina if boton_carga == "pina" else inp.patada
	if not sostenido or frame_estado >= datos.frames_carga_max:
		var cargado := frame_estado >= datos.frames_umbral_carga
		_iniciar_ataque(datos.ataque(boton_carga + ("_cargada" if cargado else "")))


func carga_lista() -> bool:
	return estado == Estado.CARGANDO and frame_estado >= datos.frames_umbral_carga


func _iniciar_ataque(a: AttackData) -> void:
	if a == null:
		return
	ataque_actual = a
	var va := datos.velocidad_ataque
	f_startup = maxi(1, roundi(a.startup / va))
	f_active = maxi(1, roundi(a.active / va))
	f_recovery = maxi(1, roundi(a.recovery / va))
	golpe_disponible = false
	golpes_restantes = a.golpes
	frames_desde_golpe = 0
	boton_carga = ""
	medidor = minf(MEDIDOR_MAX, medidor + a.medidor_al_usar)
	if a.cooldown > 0:
		cooldowns[a.id] = a.cooldown
	if en_suelo and a.dash_velocidad == 0.0:
		vel.x = 0.0
	_cambiar(Estado.ATACANDO, true)


func en_activo() -> bool:
	return estado == Estado.ATACANDO and frame_estado > f_startup and frame_estado <= f_startup + f_active


func _tick_ataque() -> void:
	var a := ataque_actual
	var f := frame_estado
	if a.dash_velocidad != 0.0 and f <= f_startup + f_active:
		vel.x = a.dash_velocidad * mirando * datos.velocidad_movimiento
	elif en_suelo:
		vel.x = move_toward(vel.x, 0.0, 1.5)

	if f == f_startup + 1:
		if a.es_proyectil:
			if pelea:
				pelea.lanzar_proyectil(self, a)
		else:
			golpe_disponible = true
	elif en_activo() and not golpe_disponible and golpes_restantes > 0 and a.intervalo_golpes > 0:
		frames_desde_golpe += 1
		if frames_desde_golpe >= a.intervalo_golpes:
			golpe_disponible = true

	if f > f_startup + f_active:
		golpe_disponible = false
	if f >= f_startup + f_active + f_recovery:
		_volver_neutral()


## La Pelea avisa que este ataque conectó (golpe o bloqueo).
func golpe_conectado() -> void:
	golpe_disponible = false
	golpes_restantes -= 1
	frames_desde_golpe = 0


# ------------------------------------------------------------------ física

func _fisica() -> void:
	if not en_suelo:
		vel.y += GRAVEDAD
	position += vel
	if position.y >= SUELO_Y:
		position.y = SUELO_Y
		if not en_suelo:
			en_suelo = true
			vel.y = 0.0
			_aterrizar()
	if en_suelo and (estado == Estado.HITSTUN or estado == Estado.BLOCKSTUN or estado == Estado.KO):
		vel.x = move_toward(vel.x, 0.0, 0.5)


func _aterrizar() -> void:
	match estado:
		Estado.SALTANDO, Estado.ATACANDO:
			vel.x = 0.0
			_volver_neutral()
		Estado.KO:
			vel.x *= 0.5
		Estado.HITSTUN:
			vel.x *= 0.6


# ------------------------------------------------------------------ recibir

func recibir_golpe(a: AttackData, dir: int) -> void:
	vida = maxf(0.0, vida - a.danio)
	medidor = minf(MEDIDOR_MAX, medidor + a.danio * MEDIDOR_POR_RECIBIR)
	flash = 8
	ataque_actual = null
	golpe_disponible = false
	boton_carga = ""
	mirando = -dir
	if vida <= 0.0:
		_cambiar(Estado.KO, true)
		vel = Vector2(dir * 9.0, -13.0)
		en_suelo = false
		return
	stun = a.hitstun
	vel.x = dir * a.empuje
	if a.lanza > 0.0:
		vel.y = -a.lanza
		en_suelo = false
	_cambiar(Estado.HITSTUN, true)


func recibir_bloqueo(a: AttackData, dir: int) -> void:
	if vida > 1.0:
		vida = maxf(1.0, vida - a.danio * a.chip)  # el chip nunca mata
	medidor = minf(MEDIDOR_MAX, medidor + a.danio * MEDIDOR_POR_BLOQUEAR)
	stun = a.blockstun
	vel.x = dir * a.empuje * 0.7
	_cambiar(Estado.BLOCKSTUN, true)


func puede_bloquear(a: AttackData) -> bool:
	if a.es_agarre or not en_suelo:
		return false
	if estado != Estado.BLOQUEANDO and estado != Estado.BLOCKSTUN:
		return false
	if estado == Estado.BLOCKSTUN:
		bloqueo_bajo = inp.abajo
	if a.nivel == AttackData.Nivel.BAJO:
		return bloqueo_bajo
	return true


func puede_ser_agarrado() -> bool:
	return en_suelo and estado != Estado.HITSTUN and estado != Estado.BLOCKSTUN and estado != Estado.KO


func esta_agachado() -> bool:
	if estado == Estado.AGACHADO:
		return true
	if (estado == Estado.BLOQUEANDO or estado == Estado.BLOCKSTUN) and bloqueo_bajo:
		return true
	return estado == Estado.ATACANDO and ataque_actual != null and ataque_actual.agachado


# ------------------------------------------------------------------ cajas

## Pasa una caja relativa (mirando a la derecha) a coordenadas del mundo.
func a_mundo(r: Rect2) -> Rect2:
	if mirando == 1:
		return Rect2(position + r.position, r.size)
	return Rect2(Vector2(position.x - r.position.x - r.size.x, position.y + r.position.y), r.size)


func hurtboxes() -> Array[Rect2]:
	var res: Array[Rect2] = []
	if estado == Estado.KO:
		return res
	var locales: Array[Rect2] = []
	if esta_agachado():
		locales.append(Rect2(-22, -108, 44, 36))  # cabeza
		locales.append(Rect2(-34, -72, 68, 42))   # torso
		locales.append(Rect2(-36, -30, 72, 30))   # piernas
	else:
		locales.append(Rect2(-22, -172, 44, 42))
		locales.append(Rect2(-32, -130, 64, 66))
		locales.append(Rect2(-30, -64, 60, 64))
	# La extremidad estirada también se puede golpear (para castigar golpes que fallan).
	if estado == Estado.ATACANDO and ataque_actual and not ataque_actual.es_proyectil and frame_estado > f_startup:
		var h := ataque_actual.hitbox
		locales.append(Rect2(h.position.x, h.position.y + 4, h.size.x * 0.8, maxf(h.size.y - 8, 6)))
	for c in locales:
		res.append(a_mundo(c))
	return res


func hitbox_mundo() -> Rect2:
	return a_mundo(ataque_actual.hitbox)


# ------------------------------------------------------------------ dibujo
# Se dibuja siempre mirando a la derecha; scale.x = mirando lo espeja.

func _color() -> Color:
	if flash > 0 and flash % 2 == 0:
		return Color.WHITE
	return datos.color_p1 if jugador == 1 else datos.color_p2


func _draw() -> void:
	if datos == null:
		return
	var c := _color()
	var oscuro := c.darkened(0.45)

	# sombra en el piso
	var altura := SUELO_Y - position.y
	draw_set_transform(Vector2(0, altura), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, 42.0, Color(0, 0, 0, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# aura al cargar
	if estado == Estado.CARGANDO:
		var lista := carga_lista()
		var pulso := 0.5 + 0.5 * sin(frame_estado * 0.5)
		var col_aura := Color(1.0, 0.85, 0.2, 0.25 + 0.2 * pulso) if lista else Color(1, 1, 1, 0.12 + 0.08 * pulso)
		draw_circle(Vector2(0, -90), 70.0 + pulso * 8.0, col_aura)
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.id == "ulti":
		draw_circle(Vector2(0, -90), 85.0, Color(1.0, 0.9, 0.3, 0.25))

	var p := _pose()
	if estado == Estado.KO and en_suelo:
		draw_set_transform(Vector2(0, -22), -PI / 2.0, Vector2.ONE)
	_dibujar_figura(p, c, oscuro)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Devuelve los puntos del cuerpo según el estado. Todo relativo a los pies, mirando a la derecha.
func _pose() -> Dictionary:
	var p := {
		"cadera": Vector2(0, -66), "hombro": Vector2(0, -128), "cabeza": Vector2(2, -152),
		"pie_atras": Vector2(-22, 0), "pie_adelante": Vector2(22, 0),
		"mano_atras": Vector2(14, -118), "mano_adelante": Vector2(30, -128),
	}
	var respiro := sin(Time.get_ticks_msec() * 0.005) * 2.0
	match estado:
		Estado.QUIETO:
			p.cadera = p.cadera + Vector2(0, respiro * 0.5)
			p.hombro = p.hombro + Vector2(0, respiro)
			p.cabeza = p.cabeza + Vector2(0, respiro)
		Estado.CAMINANDO:
			var paso := sin(frame_estado * 0.3) * 14.0
			p.pie_atras = p.pie_atras - Vector2(paso, 0)
			p.pie_adelante = p.pie_adelante + Vector2(paso, 0)
		Estado.AGACHADO:
			_pose_agachado(p)
		Estado.SALTANDO:
			p.pie_atras = Vector2(-16, -28)
			p.pie_adelante = Vector2(20, -24)
		Estado.BLOQUEANDO, Estado.BLOCKSTUN:
			if bloqueo_bajo:
				_pose_agachado(p)
				p.mano_atras = Vector2(22, -104)
				p.mano_adelante = Vector2(26, -84)
			else:
				p.hombro = Vector2(-4, -126)
				p.cabeza = Vector2(-2, -150)
				p.mano_atras = Vector2(18, -152)
				p.mano_adelante = Vector2(24, -132)
		Estado.CARGANDO:
			p.hombro = Vector2(-10, -124)
			p.cabeza = Vector2(-10, -148)
			p.pie_atras = Vector2(-30, 0)
			if boton_carga == "pina":
				p.mano_adelante = Vector2(-34, -120)
			else:
				p.pie_adelante = Vector2(10, -40)
		Estado.HITSTUN:
			p.hombro = Vector2(-16, -122)
			p.cabeza = Vector2(-24, -144)
			p.mano_atras = Vector2(-34, -140)
			p.mano_adelante = Vector2(8, -96)
		Estado.KO:
			p.hombro = Vector2(-16, -122)
			p.cabeza = Vector2(-24, -144)
			p.mano_atras = Vector2(-40, -150)
			p.mano_adelante = Vector2(-20, -100)
		Estado.ATACANDO:
			_pose_ataque(p)
	return p


func _pose_agachado(p: Dictionary) -> void:
	p.cadera = Vector2(0, -40)
	p.hombro = Vector2(6, -90)
	p.cabeza = Vector2(10, -112)
	p.pie_atras = Vector2(-30, 0)
	p.pie_adelante = Vector2(28, 0)
	p.mano_atras = Vector2(18, -84)
	p.mano_adelante = Vector2(34, -92)


func _pose_ataque(p: Dictionary) -> void:
	var a := ataque_actual
	var en_startup := frame_estado <= f_startup
	var h := a.hitbox
	var punta := Vector2(h.position.x + h.size.x - 8, h.position.y + h.size.y / 2.0)
	match a.pose:
		"pina":
			if en_startup:
				p.mano_adelante = Vector2(-8, -124)
			else:
				p.hombro = Vector2(10, -128)
				p.cabeza = Vector2(12, -152)
				p.mano_adelante = punta
		"patada":
			p.hombro = Vector2(-12, -124)
			p.cabeza = Vector2(-14, -148)
			p.pie_atras = Vector2(-10, 0)
			p.pie_adelante = Vector2(20, -50) if en_startup else punta
		"patada_baja":
			_pose_agachado(p)
			p.pie_adelante = Vector2(20, -10) if en_startup else Vector2(punta.x, -12)
		"agarre":
			p.hombro = Vector2(8, -126)
			p.mano_atras = Vector2(52, -116)
			p.mano_adelante = Vector2(58, -100)
		"embestida":
			p.hombro = Vector2(24, -112)
			p.cabeza = Vector2(32, -132)
			p.mano_atras = Vector2(46, -112)
			p.mano_adelante = Vector2(50, -98)
			p.pie_atras = Vector2(-40, 0)
			p.pie_adelante = Vector2(30, 0)
		"lanzar":
			if en_startup:
				p.hombro = Vector2(-10, -124)
				p.mano_atras = Vector2(-36, -110)
				p.mano_adelante = Vector2(-30, -100)
			else:
				p.hombro = Vector2(12, -124)
				p.mano_atras = Vector2(56, -116)
				p.mano_adelante = Vector2(54, -104)
		"ulti":
			p.hombro = Vector2(14, -122)
			p.cabeza = Vector2(18, -146)
			var alterna := int(frame_estado / 3.0) % 2 == 0
			p.mano_adelante = Vector2(78, -130) if alterna else Vector2(30, -110)
			p.mano_atras = Vector2(30, -120) if alterna else Vector2(78, -100)
			p.pie_atras = Vector2(-36, 0)


func _dibujar_figura(p: Dictionary, c: Color, oscuro: Color) -> void:
	var cadera: Vector2 = p.cadera
	var hombro: Vector2 = p.hombro
	var cabeza: Vector2 = p.cabeza
	# extremidades de atrás (más oscuras, detrás del cuerpo)
	_extremidad(cadera + Vector2(-8, 0), p.pie_atras, 16.0, oscuro, true)
	_extremidad(hombro + Vector2(-6, 6), p.mano_atras, 13.0, oscuro, false)
	# torso
	draw_line(cadera, hombro, c, 46.0)
	draw_circle(hombro, 23.0, c)
	draw_circle(cadera, 23.0, c)
	draw_line(cadera + Vector2(-22, -4), cadera + Vector2(22, -4), oscuro, 8.0)  # cinturón
	# cabeza
	draw_circle(cabeza, 21.0, c)
	draw_line(cabeza + Vector2(-20, -10), cabeza + Vector2(20, -10), Color(1, 1, 1, 0.9), 5.0)  # vincha
	draw_rect(Rect2(cabeza + Vector2(7, -4), Vector2(11, 5)), Color(0.1, 0.1, 0.15))  # ojo
	# extremidades de adelante
	_extremidad(cadera + Vector2(8, 0), p.pie_adelante, 16.0, c, true)
	_extremidad(hombro + Vector2(6, 6), p.mano_adelante, 13.0, c, false)


func _extremidad(desde: Vector2, hasta: Vector2, grosor: float, c: Color, es_pierna: bool) -> void:
	draw_line(desde, hasta, c, grosor)
	draw_circle(desde, grosor / 2.0, c)
	if es_pierna:
		draw_rect(Rect2(hasta + Vector2(-9, -7), Vector2(24, 12)), c.darkened(0.25))
	else:
		draw_circle(hasta, 10.0, c.lightened(0.15))
