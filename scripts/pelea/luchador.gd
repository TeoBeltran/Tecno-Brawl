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
## La barra de ulti carga un 50% más lento que antes (todo multiplicado por 2/3).
const MEDIDOR_POR_PEGAR := 0.20     # por cada punto de daño hecho (antes 0.30)
const MEDIDOR_POR_RECIBIR := 0.10   # por cada punto de daño recibido (antes 0.15)
const MEDIDOR_POR_BLOQUEAR := 0.053 # por cada punto de daño bloqueado (antes 0.08)
const MEDIDOR_POR_USAR := 0.667     # multiplica el medidor_al_usar de los especiales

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
## Gas del Psico: frames que le quedan, el ataque (caja y daño) y los frames
## seguidos que el rival lleva adentro.
var gas_frames := 0
## Frames seguidos cubriéndose (para la regla de los 2 segundos).
var frames_bloqueo := 0
const BLOQUEO_TAPA := 75.0         # lo máximo que tapa el bloqueo por golpe
const BLOQUEO_MAX := 120          # más de 2 s cubriéndose: la guardia falla
const BLOQUEO_FALLA_DANIO := 0.05 # se come el 5% de su vida máxima
const BLOQUEO_FALLA_LENTO := 240  # 4 s lento (moverse y pegar)
const BLOQUEO_FALLA_CD := 60      # +1 s de recarga a sus especiales
var gas_ataque: AttackData = null
var gas_contacto := 0
var frames_desde_golpe := 0
var boton_carga := ""
var stun := 0
var bloqueo_bajo := false
var flash := 0
var combo_recibido := 0
var saltos_restantes := 0
var festejando := false
var frames_festejo := 0
var frames_ko_suelo := 0
## Ralentización (por ejemplo, la cámara de Franco).
var lentitud_frames := 0
var lentitud_factor := 1.0
## Combo encadenado (ulti de Elias): golpe actual y si el primero conectó.
var sec_idx := -1
var sec_conecto := false
## Golpes que todavía aguanta sin frenarse (caparazón de Elias).
var armadura_restante := 0
## Frames (de física) de los últimos golpes que conectó, para dialogo_combo.
var golpes_recientes: Array[int] = []
## Corte Pendrive: frames que le quedan enchufado al rival (y el total, para la barrita).
var enchufe_frames := 0
var enchufe_total := 0
## Agarre en dos tiempos (Capitán Delphi): frames que le quedan reteniendo al
## rival, si el rival ya gastó su intento de escaparse y si ya terminó.
var agarre_frames := 0
var agarre_intento := false
var agarre_hecho := false
## Especial de música: qué falta (1 = bola, 2 = que la bola caiga, 3 = gallina),
## frames desde el paso anterior y la bola que está cayendo.
var mezcla_paso := 0
var mezcla_t := 0
var mezcla_bola: Proyectil = null
## "Drogado" (gallina): frames que le quedan con izquierda y derecha invertidas.
var invertido_frames := 0
## Frames hasta que el contragolpe del bloqueo puede volver a salir.
var contra_frames := 0
## Apretó bloqueo recién (no cuenta tenerlo apretado de antes).
var bloqueo_recien := false
var _bloqueo_antes := false
## Mr. Increíble: centro de la zona de la ulti, frames que le quedan al mordisco
## del bloqueo, daños recibidos hace poco ([frame, cuánto], para el rollback) y
## desde qué frame de la pelea puede volver a decir dialogo_golpe.
var zona_x := 0.0
var mordisco_frames := 0
const MORDISCO_DURA := 18
var proximo_dialogo_golpe := 0
## Mateo: cuál toca ahora en el especial que alterna, frame del relato de la ulti
## (0 = no está contando) y frames que le quedan tirado abajo del servidor.
var alterna_i := 0
var relato_t := 0
var derribado_frames := 0
const DERRIBADO_DURA := 60
## Ulti de Gabi: frames del relato en que llega la moto sola, se sube y arranca; a
## qué distancia del rival queda al chocar la caja, y si la chocó (para el dibujo).
const MOTO_LLEGA := 86
const MOTO_SUBE := 104
const MOTO_ARRANCA := 118
const MOTO_CHOCA_A := 165.0
var moto_choco := false
var _perdidas: Array = []
var _frame_vida := 0
var _vida_antes := 0.0
## Golpes de este ataque que ya tocaron al rival (pegaron o los bloqueó), y
## cuántos seguidos le bloquearon (para el bloqueo de las ultis).
var golpes_dados := 0
var bloqueos_seguidos := 0
## Mini dash con doble toque (Tizi): dirección y frames desde el último toque,
## dirección del frame anterior y frames que le quedan al dash.
var _toque_dir := 0
var _frames_toque := 99
var _dir_anterior := 0
var dash_frames := 0
const DASH_DOBLE_TOQUE_VENTANA := 12  # frames para el segundo toque
const DASH_DOBLE_TOQUE_FRAMES := 8    # cuánto dura el dash

## Transformación (ulti de Tizi): frames que le quedan transformado.
var transformado_frames := 0

## Qué animación de sprite usa cada "pose" de ataque.
const ANIM_DE_POSE := {
	"pina": "punch", "patada": "kick", "patada_baja": "low_kick",
	"pina_aire": "jump_punch", "patada_aire": "jump_kick", "agarre": "grab",
	"embestida": "especial_1", "lanzar": "especial_2", "ulti": "ulti",
}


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
	saltos_restantes = 0
	festejando = false
	frames_festejo = 0
	frames_ko_suelo = 0
	lentitud_frames = 0
	lentitud_factor = 1.0
	transformado_frames = 0
	gas_frames = 0
	frames_bloqueo = 0
	agarre_frames = 0
	agarre_hecho = false
	mezcla_paso = 0
	mezcla_bola = null
	invertido_frames = 0
	contra_frames = 0
	bloqueo_recien = false
	_bloqueo_antes = false
	mordisco_frames = 0
	_perdidas.clear()
	_vida_antes = vida
	proximo_dialogo_golpe = 0
	alterna_i = 0
	relato_t = 0
	derribado_frames = 0
	moto_choco = false
	queue_redraw()


## Entrada al combate: la Pelea lo lleva caminando hasta su lugar.
func entrar_caminando(x: float, llego: bool) -> void:
	position.x = x
	vel.x = 0.0 if llego else float(mirando)  # solo para que camine hacia adelante
	_cambiar(Estado.QUIETO if llego else Estado.CAMINANDO)
	frame_estado += 1
	_sonar_pasos()
	queue_redraw()


## Un paso bajito cada vez que apoya un pie.
func _sonar_pasos() -> void:
	if estado == Estado.CAMINANDO and frame_estado % 16 == 8:
		Sonido.tocar("paso")


## Pose de victoria (la Pelea la activa al ganador del round).
func festejar() -> void:
	festejando = true
	frames_festejo = 0


## Altura del cuerpo parado (para ubicar el globo de diálogo).
func alto() -> float:
	return 172.0 * datos.escala_hurtbox.y


func ancho_empuje() -> float:
	return ANCHO_EMPUJE * datos.escala_hurtbox.x


# ------------------------------------------------------------------ input

func leer_input() -> void:
	if input_habilitado and controlador:
		inp = controlador.leer()
	else:
		inp = InputFrame.new()
	if invertido_frames > 0:
		var izq := inp.izquierda
		inp.izquierda = inp.derecha
		inp.derecha = izq
	if inp.bloqueo and not _bloqueo_antes:
		bloqueo_recien = true
	_bloqueo_antes = inp.bloqueo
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
	if festejando:
		frames_festejo += 1
	if estado == Estado.KO and en_suelo:
		frames_ko_suelo += 1
	if transformado_frames > 0:
		transformado_frames -= 1
	if gas_frames > 0:
		_tick_gas()
	_frames_toque += 1
	_anotar_perdida()
	if mordisco_frames > 0:
		mordisco_frames -= 1
	if derribado_frames > 0:
		derribado_frames -= 1
	if invertido_frames > 0:
		invertido_frames -= 1
	if contra_frames > 0:
		contra_frames -= 1
	if lentitud_frames > 0:
		lentitud_frames -= 1
		if lentitud_frames == 0:
			lentitud_factor = 1.0
	for k in cooldowns.keys():
		if cooldowns[k] > 0:
			cooldowns[k] -= 1
	if estado == Estado.BLOQUEANDO or estado == Estado.BLOCKSTUN:
		frames_bloqueo += 1
		if frames_bloqueo > BLOQUEO_MAX:
			_falla_guardia()
	else:
		frames_bloqueo = 0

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
	_sonar_pasos()

	_fisica()
	_envejecer_buffer()
	_dir_anterior = int(inp.derecha) - int(inp.izquierda)
	scale.x = mirando
	queue_redraw()


func _cambiar(e: Estado, forzar := false) -> void:
	if e != estado or forzar:
		estado = e
		frame_estado = 0


func _volver_neutral() -> void:
	var venia_agachado := esta_agachado()
	ataque_actual = null
	golpe_disponible = false
	boton_carga = ""
	if en_suelo:
		_cambiar(Estado.QUIETO, true)
		_tick_neutral()  # así un botón guardado en el buffer sale en el primer frame libre
		if estado == Estado.AGACHADO and venia_agachado:
			frame_estado = 4  # ya estaba abajo: sin la animación de agacharse
	else:
		_cambiar(Estado.SALTANDO, true)


func _vel_caminar() -> float:
	return VELOCIDAD_CAMINAR_BASE * vel_movimiento() * lentitud_factor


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
	# Mini dash: dos toques rápidos hacia el mismo lado (solo algunos personajes).
	if datos.dash_doble_toque > 0.0:
		if dash_frames > 0:
			dash_frames -= 1
			_cambiar(Estado.CAMINANDO)
			return
		if dir_x != 0 and dir_x != _dir_anterior:
			if dir_x == _toque_dir and _frames_toque <= DASH_DOBLE_TOQUE_VENTANA and not inp.bloqueo and not inp.abajo:
				_toque_dir = 0
				dash_frames = DASH_DOBLE_TOQUE_FRAMES
				vel.x = dir_x * datos.dash_doble_toque * lentitud_factor
				Sonido.tocar("golpe_aire", 1.3, -8.0)
				_cambiar(Estado.CAMINANDO)
				return
			_toque_dir = dir_x
			_frames_toque = 0
	if inp.bloqueo:
		bloqueo_bajo = inp.abajo
		vel.x = 0.0
		_cambiar(Estado.BLOQUEANDO)
		return
	if inp.abajo:
		vel.x = 0.0
		var ya_abajo := estado == Estado.BLOQUEANDO and bloqueo_bajo
		_cambiar(Estado.AGACHADO)
		if ya_abajo:
			frame_estado = 4  # soltó el bloqueo bajo: ya estaba agachado
		return
	if inp.arriba:
		vel.y = -datos.fuerza_salto
		vel.x = dir_x * _vel_caminar() * 1.1
		en_suelo = false
		saltos_restantes = datos.saltos_extra
		Sonido.tocar("salto")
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
	# Doble salto: solo algunos personajes, y es más cortito que el normal.
	if inp.arriba_presionado and saltos_restantes > 0:
		saltos_restantes -= 1
		var dir_x := int(inp.derecha) - int(inp.izquierda)
		var fuerza := datos.fuerza_doble_salto if datos.fuerza_doble_salto > 0.0 else datos.fuerza_salto * 0.7
		vel.y = -fuerza
		vel.x = dir_x * _vel_caminar() * 1.1
		Sonido.tocar("salto", 1.25)
		_cambiar(Estado.SALTANDO, true)
		return
	_intentar_acciones(true)


## Revisa el buffer y arranca la acción que corresponda. Devuelve true si arrancó algo.
func _intentar_acciones(en_aire: bool) -> bool:
	# Especiales y ulti (solo en el suelo). Se esperan 2 frames por si se aprietan
	# los dos especiales juntos (= ulti).
	var e1 := _edad("especial_1")
	var e2 := _edad("especial_2")
	# Ulti: con su botón (E) o con los dos especiales juntos. Solo con la barra llena.
	if not en_aire and _edad("ulti") >= 0:
		buffer.erase("ulti")
		if medidor >= MEDIDOR_MAX:
			_lanzar_ulti()
			return true
	if not en_aire and (e1 >= 0 or e2 >= 0):
		if e1 >= 0 and e2 >= 0 and medidor >= MEDIDOR_MAX:
			buffer.erase("especial_1")
			buffer.erase("especial_2")
			_lanzar_ulti()
			return true
		if e1 >= 2 or (e1 >= 0 and e2 >= 0):
			buffer.erase("especial_1")
			if cooldowns.get("especial_1", 0) <= 0:
				_iniciar_ataque(_ataque("especial_1"))
				return true
		elif e2 >= 2:
			buffer.erase("especial_2")
			if cooldowns.get("especial_2", 0) <= 0:
				_iniciar_ataque(_ataque("especial_2"))
				return true

	# Piña, patada y agarre (piña + patada).
	var ep := _edad("pina")
	var ek := _edad("patada")
	if ep < 0 and ek < 0:
		return false
	if ep >= 0 and ek >= 0 and not en_aire:
		buffer.erase("pina")
		buffer.erase("patada")
		_iniciar_ataque(_ataque("agarre"))
		return true
	if en_aire:
		var id := "pina" if ep >= 0 else "patada"
		buffer.erase(id)
		# Si el personaje tiene versión aérea (pina_aire / patada_aire), usa esa.
		var aereo := _ataque(id + "_aire")
		_iniciar_ataque(aereo if aereo else _ataque(id))
		return true
	# Agachado, piña o patada hacen el golpe bajo: así no se para de golpe.
	if inp.abajo:
		buffer.erase("pina")
		buffer.erase("patada")
		_iniciar_ataque(_ataque("patada_baja"))
		return true
	boton_carga = "pina" if ep >= 0 else "patada"
	buffer.erase(boton_carga)
	vel.x = 0.0
	_cambiar(Estado.CARGANDO, true)
	return true


func _lanzar_ulti() -> void:
	medidor = 0.0
	_iniciar_ataque(_ataque("ulti"))
	if pelea:
		pelea.anunciar_ulti(self)


func _tick_carga() -> void:
	vel.x = 0.0
	_mirar_al_rival()
	var otro := "patada" if boton_carga == "pina" else "pina"
	if frame_estado <= 4 and _edad(otro) >= 0:
		buffer.erase(otro)
		_iniciar_ataque(_ataque("agarre"))
		return
	var sostenido := inp.pina if boton_carga == "pina" else inp.patada
	if not sostenido or frame_estado >= datos.frames_carga_max:
		var cargado := frame_estado >= datos.frames_umbral_carga
		_iniciar_ataque(_ataque(boton_carga + ("_cargada" if cargado else "")))


func carga_lista() -> bool:
	return estado == Estado.CARGANDO and frame_estado >= datos.frames_umbral_carga


func _iniciar_ataque(a: AttackData) -> void:
	if a == null:
		return
	ataque_actual = a
	var va := vel_ataque() * lentitud_factor
	f_startup = maxi(1, roundi(a.startup / va))
	f_active = maxi(1, roundi(a.active / va))
	f_recovery = maxi(1, roundi(a.recovery / va))
	golpe_disponible = false
	golpes_restantes = a.golpes
	frames_desde_golpe = 0
	boton_carga = ""
	sec_idx = -1
	sec_conecto = false
	golpes_dados = 0
	bloqueos_seguidos = 0
	armadura_restante = a.armadura
	agarre_frames = 0
	mezcla_paso = 0
	relato_t = 0
	moto_choco = false
	if a.zona_ancho > 0.0 and rival:
		zona_x = rival.position.x
	if a.ralentiza_al_usar and rival:
		rival.aplicar_lentitud(a.ralentiza_frames, a.ralentiza_factor)
	sumar_medidor(a.medidor_al_usar * MEDIDOR_POR_USAR)
	if a.cooldown > 0 and a.mezcla.is_empty():  # el de música arranca al final
		cooldowns[a.id] = a.cooldown
	if en_suelo and a.dash_velocidad == 0.0:
		vel.x = 0.0
	_sonido_al_lanzar(a)
	if not a.dialogos.is_empty() and pelea and not a.dialogo_al_activar:
		var extra := 45 if a.id == "ulti" else 0  # la ulti congela la pantalla
		var frase := String(a.dialogos.pick_random())
		if a.dialogo_segun_lado:
			frase = String(a.dialogos[0 if mirando < 0 else 1])
		pelea.efectos.dialogo(self, frase, 80 + extra)
	_cambiar(Estado.ATACANDO, true)


## Sonido al lanzar: el propio del ataque o el genérico según el tipo.
## (El de la ulti suena en Pelea.anunciar_ulti y el del proyectil al salir.)
func _sonido_al_lanzar(a: AttackData) -> void:
	if Sonido.ataque(datos.nombre, a, "arranca"):
		return
	if a.sonido != "":
		Sonido.tocar(a.sonido)
	elif a.id == "ulti" or (a.es_proyectil and a.mezcla.is_empty() and a.join.is_empty()):
		return
	elif a.id.begins_with("especial"):
		Sonido.tocar("especial")
	elif a.id.ends_with("_cargada") or a.es_agarre:
		Sonido.tocar("golpe_fuerte_aire")
	else:
		Sonido.tocar("golpe_aire")


func en_activo() -> bool:
	return estado == Estado.ATACANDO and frame_estado > f_startup and frame_estado <= f_startup + f_active


func _tick_ataque() -> void:
	var a := ataque_actual
	# Enchufado (Corte Pendrive): el ataque queda congelado en el cabezazo y el
	# rival trabado adelante hasta que lo expulsa.
	if enchufe_frames > 0:
		frame_estado -= 1
		vel.x = 0.0
		enchufe_frames -= 1
		if rival:
			rival.position.x = position.x + mirando * 62.0
			rival.stun = rival.frame_estado + 6
		if enchufe_frames == 0:
			_expulsar()
		return
	if agarre_frames > 0:
		_tick_agarre()
		return
	if mezcla_paso > 0:
		_tick_mezcla()
		return
	if relato_t > 0:
		_tick_relato()
		return
	var f := frame_estado
	# "¡Por Delphi!": terminó el dash (o pegó) y salen enseguida los lanzazos.
	if a.encadena != "" and f > f_startup + f_active:
		vel.x = 0.0
		_iniciar_ataque(_ataque(a.encadena))
		return
	# Con anim_activo (caparazón, moonwalk) se desliza recién cuando arranca el loop.
	# Los combos encadenados (ulti de Elias) también esperan a terminar la pausa.
	var desde := f_startup if (a.anim_activo != "" or a.dialogo_al_activar or a.secuencia.size() > 0) else 0
	if a.dash_velocidad != 0.0 and f > desde and f <= f_startup + f_active:
		vel.x = a.dash_velocidad * mirando * vel_movimiento()
	elif en_suelo:
		vel.x = move_toward(vel.x, 0.0, 1.5)

	# Moonwalk de Ian: el rival queda lento mientras dure (y ralentiza_frames después).
	if a.ralentiza_al_usar and rival and f <= f_startup + f_active:
		rival.lentitud_frames = maxi(rival.lentitud_frames, a.ralentiza_frames)
		rival.lentitud_factor = a.ralentiza_factor

	if a.teletransporte and f == maxi(1, f_startup - a.tp_antes):
		_teletransportar(a)
		if ataque_actual != a:
			return

	if a.rollback_frames > 0:
		if f == f_startup + 5:
			golpe_disponible = false  # solo pega al salir
		if f == f_startup + f_active + maxi(1, roundi(f_recovery * 0.35)):
			_hacer_rollback(a)

	if f == f_startup + 1 and a.zona_ancho > 0.0 and pelea:
		pelea.borrar_zona(self, a)

	if f == f_startup + 1 and a.transforma:
		transformar()

	if f == f_startup + 1 and not a.es_proyectil:  # (los proyectiles suenan en Pelea.lanzar_proyectil)
		Sonido.ataque(datos.nombre, a, "sale")

	if f == f_startup + 1 and a.dialogo_activo != "" and pelea:
		pelea.efectos.dialogo(self, a.dialogo_activo, 80)

	if f == f_startup + 1 and a.corte_pantalla and pelea:
		pelea.cortar_pantalla(position.y - 148.0, self)  # la línea va a la altura del pecho

	if f == f_startup + 1 and a.dialogo_al_activar and not a.dialogos.is_empty() and pelea:
		pelea.efectos.dialogo(self, String(a.dialogos.pick_random()), 110)

	if f == f_startup + 1 and a.es_rayo:
		Sonido.tocar("rayo")
		if pelea:
			pelea.temblar(f_active, 7.0)
	if a.secuencia.size() > 0:
		# Combo encadenado: un golpe nuevo cada intervalo_golpes frames.
		if en_activo():
			var i := clampi(int((f - f_startup - 1) / maxf(1.0, a.intervalo_golpes)), 0, a.secuencia.size() - 1)
			if i != sec_idx:
				sec_idx = i
				golpe_disponible = true
				Sonido.tocar("golpe_aire")
	elif f == f_startup + 1:
		if not a.mezcla.is_empty():
			if pelea:
				pelea.lanzar_proyectil(self, a.mezcla[0])  # el vinilo
				mezcla_paso = 1
				mezcla_t = 0
		elif not a.join.is_empty():
			if pelea:
				pelea.lanzar_join(self, a)
		elif not a.relato.is_empty():
			_empezar_relato()
		elif a.es_proyectil:
			if pelea:
				if a.alterna.is_empty():
					pelea.lanzar_proyectil(self, a)
				else:
					pelea.lanzar_proyectil(self, a.alterna[alterna_i % a.alterna.size()])
					alterna_i += 1
		elif a.invoca != "":
			if pelea:
				pelea.invocar(self, a)
		elif a.gas_frames > 0:
			gas_frames = a.gas_frames
			gas_ataque = a
			gas_contacto = 0
		else:
			golpe_disponible = true
	elif en_activo() and not golpe_disponible and golpes_restantes > 0 and a.intervalo_golpes > 0:
		frames_desde_golpe += 1
		if frames_desde_golpe >= a.intervalo_golpes:
			golpe_disponible = true

	# Ulti de Adrian: los carteles salen de a uno mientras dura la ráfaga.
	if a.carteles.size() > 0 and en_activo() and pelea:
		var k := f - f_startup - 1
		var iv := maxi(1, a.intervalo_carteles)
		if k % iv == 0 and k / iv < a.carteles.size():
			pelea.lanzar_cartel(self, a, k / iv)

	# Ulti del Capitán Delphi: las ventanas de error caen de a una.
	if a.ventanas.size() > 0 and en_activo() and pelea:
		var kv := f - f_startup - 1
		var ivv := maxi(1, a.intervalo_ventanas)
		if kv % ivv == 0 and kv / ivv < a.ventanas.size():
			pelea.lanzar_proyectil(self, a.ventanas[kv / ivv])

	# Lanzazos: un silbido por cada uno (el primero suena al arrancar).
	if a.anim_por_golpe and en_activo() and f > f_startup + 1 and (f - f_startup - 1) % maxi(1, a.intervalo_golpes) == 0:
		Sonido.tocar("golpe_aire")

	if f > f_startup + f_active:
		golpe_disponible = false
	if f >= f_startup + f_active + f_recovery:
		_volver_neutral()


## La Pelea avisa que este ataque conectó (golpe o bloqueo).
func golpe_conectado() -> void:
	golpe_disponible = false
	golpes_restantes -= 1
	golpes_dados += 1
	frames_desde_golpe = 0
	if ataque_actual and ataque_actual.corta_al_pegar and en_activo():
		frame_estado = f_startup + f_active  # salta a la recuperación
		vel.x = 0.0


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
			Sonido.tocar("aterrizaje")
			_volver_neutral()
		Estado.KO:
			vel.x *= 0.5
			Sonido.tocar("caida", 0.8)
		Estado.HITSTUN:
			vel.x *= 0.6
			Sonido.tocar("caida")


# ------------------------------------------------------------------ recibir

## Ataque por id: si está transformado y ese ataque cambia, el transformado.
func _ataque(id: String) -> AttackData:
	if transformado_frames > 0 and datos.ataques_transformado.has(id):
		return datos.ataques_transformado[id]
	return datos.ataque(id)


## Suma a la barra de ulti. Con el multiplicador del personaje (carga_ulti) y
## nada mientras está transformado (la ulti de Tizi no carga la barra).
func sumar_medidor(x: float) -> void:
	if transformado():
		return
	medidor = minf(MEDIDOR_MAX, medidor + x * datos.carga_ulti)


func transformado() -> bool:
	return transformado_frames > 0


func vel_ataque() -> float:
	return datos.velocidad_ataque + (datos.transformacion_vel if transformado() else 0.0)


func vel_movimiento() -> float:
	return datos.velocidad_movimiento + (datos.transformacion_vel if transformado() else 0.0)


## Ulti de Tizi: recupera vida (sin pasar el máximo), reinicia los cooldowns y
## queda transformado transformacion_frames frames de pelea.
func transformar() -> void:
	var antes := vida
	vida = minf(datos.vida_maxima, vida + datos.transformacion_cura)
	transformado_frames = datos.transformacion_frames
	for k in cooldowns.keys():
		cooldowns[k] = 0
	if pelea:
		if vida > antes:
			pelea.efectos.texto("+%d" % int(vida - antes), position + Vector2(0, -alto() - 40), Color(0.5, 1.0, 0.5), 30, 60)
		pelea.temblar(10, 6.0)


## Estela detrás del personaje (Monster Rush de Fede): aparece al arrancar el
## dash y se va desvaneciendo (cuadros 0 a 3 de la tira).
func _dibujar_estela() -> void:
	if estado != Estado.ATACANDO or ataque_actual == null or ataque_actual.estela == "":
		return
	var t := frame_estado - f_startup
	if t <= 0:
		return
	var tiras: Array = datos.sprites.get(ataque_actual.estela, [])
	if tiras.is_empty():
		return
	var idx := 0 if t <= f_active else clampi(1 + int((t - f_active) / 5.0), 1, 3)
	if idx >= tiras.size():
		return
	var k := ataque_actual.estela_escala
	var e := datos.sprite_escala * k
	draw_set_transform(Vector2(-130.0 * k, -80.0), 0.0, Vector2(e, e))
	draw_texture(tiras[idx], -datos.sprite_centro_proyectil)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Gas del Psico: cada 60 frames que el rival pasa adentro, le saca gas_danio.
func _tick_gas() -> void:
	gas_frames -= 1
	if rival == null or rival.estado == Estado.KO or estado == Estado.KO:
		gas_frames = 0 if estado == Estado.KO else gas_frames
		return
	var caja := a_mundo(gas_ataque.hitbox)
	var adentro := false
	for c in rival.hurtboxes():
		if caja.intersects(c):
			adentro = true
			break
	if not adentro:
		return
	gas_contacto += 1
	if gas_contacto % 60 == 0:
		rival.vida = maxf(0.0, rival.vida - rival.dano_real(gas_ataque.gas_danio * datos.multiplicador_danio))
		rival.flash = 6
		Sonido.tocar("tos")
		if pelea:
			pelea.efectos.texto("-%d" % int(gas_ataque.gas_danio * datos.multiplicador_danio), rival.position + Vector2(0, -200), Color(0.6, 1.0, 0.3), 22, 45)
		if rival.vida <= 0.0:
			rival.recibir_golpe(gas_ataque, mirando)  # cae noqueado


## La nube de gas, encima del personaje y un poco transparente.
func _dibujar_gas() -> void:
	if gas_frames <= 0:
		return
	var tiras: Array = datos.sprites.get("gas", [])
	if tiras.is_empty():
		return
	var alfa := clampf(gas_frames / 30.0, 0.0, 1.0) * 0.7
	var e := datos.sprite_escala
	draw_set_transform(Vector2(0, -110), 0.0, Vector2(e, e))
	draw_texture(tiras[int(gas_frames / 8.0) % tiras.size()], -datos.sprite_centro_proyectil, Color(1, 1, 1, alfa))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Guarda cuánta vida perdió en este frame (para el rollback).
func _anotar_perdida() -> void:
	_frame_vida += 1
	if vida < _vida_antes:
		_perdidas.append([_frame_vida, _vida_antes - vida])
	_vida_antes = vida


## Daño recibido en los últimos n frames.
func perdida_reciente(n: int) -> float:
	var total := 0.0
	while not _perdidas.is_empty() and _frame_vida - int(_perdidas[0][0]) > n:
		_perdidas.pop_front()
	for x: Array in _perdidas:
		total += float(x[1])
	return total


## "Hagamos un rollback": recupera el daño de los últimos segundos.
func _hacer_rollback(a: AttackData) -> void:
	var cura := minf(minf(perdida_reciente(a.rollback_frames), a.rollback_tope), datos.vida_maxima - vida)
	_perdidas.clear()
	Sonido.tocar("menu_elegir")
	if cura <= 0.0:
		return
	vida += cura
	if pelea:
		pelea.efectos.texto("+%d" % int(cura), position + Vector2(0, -alto() - 40), Color(0.5, 1.0, 0.5), 30, 60)


## Corta el ataque y pasa a la recuperación (ulti de Elias bloqueada 2 veces).
func cortar_ataque() -> void:
	if estado != Estado.ATACANDO:
		return
	frame_estado = maxi(frame_estado, f_startup + f_active)
	golpe_disponible = false
	golpes_restantes = 0
	vel.x = 0.0


## Corte Pendrive: arranca el enchufe (lo llama la Pelea cuando el golpe pega).
func empezar_enchufe(frames: int) -> void:
	enchufe_frames = frames
	enchufe_total = frames
	frame_estado = f_startup + 2  # queda en el cuadro del cabezazo
	vel.x = 0.0
	Sonido.tocar("menu_elegir")


## "Begin...": lo agarró (lo llama la Pelea). Lo retiene agarre_espera frames.
func empezar_agarre(a: AttackData) -> void:
	agarre_frames = a.agarre_espera
	agarre_intento = false
	agarre_hecho = false
	vel.x = 0.0
	if rival:
		rival.bloqueo_recien = false


func _tick_agarre() -> void:
	var a := ataque_actual
	frame_estado -= 1  # el ataque queda congelado mientras lo retiene
	vel.x = 0.0
	if rival == null or rival.estado == Estado.KO:
		agarre_frames = 0
		return
	rival.position.x = position.x + mirando * (ancho_empuje() + rival.ancho_empuje()) / 2.0
	rival.vel = Vector2.ZERO
	rival.stun = rival.frame_estado + 6
	agarre_frames -= 1
	if a.agarre_flash > 0 and agarre_frames == a.agarre_flash:
		Sonido.tocar("camara")
	if rival.bloqueo_recien and not agarre_intento:
		agarre_intento = true  # un solo intento: si se apuró, lo perdió
		if agarre_frames < a.agarre_ventana:
			_soltar_agarre()
			rival.stun = 0  # queda libre ya
			Sonido.tocar("bloqueo")
			aplicar_lentitud(a.agarre_lento, 0.5)
			return
	if agarre_frames == 0:
		if pelea:
			if not a.sub_ataque.dialogos.is_empty():
				pelea.efectos.dialogo(self, String(a.sub_ataque.dialogos[0]), 80)
			pelea.golpe_de_agarre(self, a.sub_ataque)
		_soltar_agarre()


func _soltar_agarre() -> void:
	agarre_frames = 0
	agarre_hecho = true
	frame_estado = f_startup + f_active  # pasa a la recuperación


## "¡Escuchá este temón!": ya salió el vinilo; faltan la bola y la gallina.
func _tick_mezcla() -> void:
	var a := ataque_actual
	frame_estado -= 1  # queda en el lugar hasta que sale la gallina
	vel.x = 0.0
	mezcla_t += 1
	match mezcla_paso:
		1:
			if mezcla_t >= a.mezcla_espera_1:
				mezcla_bola = pelea.lanzar_proyectil(self, a.mezcla[1])
				mezcla_paso = 2
				mezcla_t = 0
		2:
			if not is_instance_valid(mezcla_bola) or mezcla_bola.en_piso:
				mezcla_bola = null
				mezcla_paso = 3
				mezcla_t = 0
		3:
			if mezcla_t >= a.mezcla_espera_2:
				pelea.lanzar_proyectil(self, a.mezcla[2])
				mezcla_paso = 0
				cooldowns[a.id] = a.cooldown
				frame_estado = f_startup + f_active  # pasa a la recuperación


## Ulti de Mateo: si el rival está en el piso y cerca, entra en la historia y se
## corta la luz. Si está lejos o en el aire, zafó.
func _empezar_relato() -> void:
	var a := ataque_actual
	moto_choco = false
	if rival and rival.en_suelo and rival.estado != Estado.KO and absf(rival.position.x - position.x) <= a.relato_alcance:
		relato_t = 1
		rival.atrapar()
		Sonido.tocar("menu_abrir" if a.relato_con_luz else "apagon")
	else:
		# le erró: se queda filmando menos tiempo que cuando le sale
		frame_estado += maxi(0, f_recovery - 34)


func _tick_relato() -> void:
	var a := ataque_actual
	frame_estado -= 1  # el ataque queda congelado mientras cuenta
	vel.x = 0.0
	relato_t += 1
	if a.relato_con_luz and relato_t == MOTO_LLEGA:
		Sonido.tocar("motor")
	if rival.estado == Estado.HITSTUN:
		rival.vel.x = 0.0
		rival.stun = rival.frame_estado + 6
	if pelea == null:
		return
	for i in a.relato.size():
		if relato_t == int(a.relato_dice[i]):
			if a.relato_con_luz:
				pelea.efectos.texto(String(a.relato[i].dialogos[0]), rival.position + Vector2(0, -rival.alto() - 5), Color(1.0, 0.3, 0.25), 32, int(a.relato_en[i]) - relato_t)
			else:
				pelea.efectos.dialogo(self, String(a.relato[i].dialogos[0]), int(a.relato_en[i]) - relato_t - 8)
		if relato_t == int(a.relato_en[i]):
			var ultimo: bool = i == a.relato.size() - 1
			pelea.golpe_de_relato(self, a.relato[i], i, ultimo)
			if ultimo or rival.estado == Estado.KO:
				_terminar_relato(ultimo)
				return


## Vuelve la luz: el rival quedó tirado abajo del servidor y él sigue filmando.
func _terminar_relato(completo: bool) -> void:
	relato_t = 0
	if completo and ataque_actual.relato_con_luz:
		# Gabi quedó arriba de la moto, al lado de la caja rota.
		moto_choco = true
		if absf(rival.position.x - position.x) > MOTO_CHOCA_A:
			position.x = rival.position.x - mirando * MOTO_CHOCA_A
	if rival.estado == Estado.HITSTUN or rival.estado == Estado.KO:
		rival.derribar()
	if ataque_actual.relato_remate != "":
		pelea.efectos.dialogo(self, ataque_actual.relato_remate, 75)


## "Bastión teamviewer": aparece detrás del rival, o lejos si va para atrás.
func _teletransportar(a: AttackData) -> void:
	var min_x := Pelea.LIMITE_IZQ + 30.0
	var max_x := Pelea.LIMITE_DER - 30.0
	var atras := inp.izquierda if mirando == 1 else inp.derecha
	if rival == null:
		return
	if pelea:
		pelea.efectos.manchas_tp(position)
	Sonido.tocar("conexion")
	if atras:
		position.x = clampf(position.x - mirando * a.tp_escape, min_x, max_x)
		frame_estado = f_startup + f_active  # sin golpe: pasa a la recuperación
	else:
		var lejos := (ancho_empuje() + rival.ancho_empuje()) / 2.0 + 8.0
		var x := rival.position.x + mirando * lejos
		if x < min_x or x > max_x:
			x = rival.position.x - mirando * lejos  # contra la pared no hay lugar atrás
		position.x = x
		_mirar_al_rival()
	if pelea:
		pelea.efectos.manchas_tp(position)


## Queda quieto adentro del relato de Mateo. Una ulti (o algo que no se puede
## cancelar) sigue su curso igual.
func atrapar() -> void:
	if estado == Estado.ATACANDO and ataque_actual and (ataque_actual.id == "ulti" or ataque_actual.no_cancelable):
		return
	if estado == Estado.ATACANDO and ataque_actual and not ataque_actual.mezcla.is_empty() and cooldowns.get(ataque_actual.id, 0) <= 0:
		cooldowns[ataque_actual.id] = ataque_actual.cooldown
	mezcla_paso = 0
	agarre_frames = 0
	enchufe_frames = 0
	dash_frames = 0
	ataque_actual = null
	golpe_disponible = false
	boton_carga = ""
	vel = Vector2.ZERO
	stun = 6
	_cambiar(Estado.HITSTUN, true)


## Tirado en el piso, sin volar (vale también si lo noquearon).
func derribar() -> void:
	derribado_frames = DERRIBADO_DURA
	vel = Vector2.ZERO
	position.y = SUELO_Y
	en_suelo = true
	if estado == Estado.HITSTUN:
		stun = frame_estado + DERRIBADO_DURA + 8


## Fin del enchufe: lo expulsa para adelante y le roba barra de ulti.
func _expulsar() -> void:
	var a := ataque_actual
	if rival and rival.estado != Estado.KO:
		rival.vel = Vector2(mirando * 15.0, -6.0)
		rival.en_suelo = false
		rival.stun = rival.frame_estado + 22
		var robado := minf(a.roba_medidor, rival.medidor)
		rival.medidor -= robado
		medidor = minf(MEDIDOR_MAX, medidor + robado)
	if pelea:
		pelea.efectos.dialogo(self, "Expulsado de forma segura", 80)
		Sonido.tocar("impacto_fuerte")
	frame_estado = f_startup + f_active  # pasa a la recuperación


## En un combo encadenado, el ataque del golpe que toca ahora; si no, el ataque actual.
func ataque_golpe() -> AttackData:
	if ataque_actual and ataque_actual.secuencia.size() > 0 and sec_idx >= 0:
		var sub := _ataque(String(ataque_actual.secuencia[sec_idx]))
		if sub:
			return sub
	return ataque_actual


func aplicar_lentitud(frames: int, factor: float) -> void:
	lentitud_frames = frames
	lentitud_factor = factor
	if pelea:
		pelea.efectos.texto("¡LENTO!", position + Vector2(0, -alto() - 50), Color(0.75, 0.55, 1.0), 26, 50)


## Se cubrió más de 2 segundos seguidos: la guardia falla. Se come el 5% de su
## vida máxima, queda lento 4 s (moverse y pegar), sus especiales tardan 1 s más
## y queda aturdido un momento.
func _falla_guardia() -> void:
	frames_bloqueo = 0
	vida = maxf(0.0, vida - datos.vida_maxima * BLOQUEO_FALLA_DANIO)
	aplicar_lentitud(BLOQUEO_FALLA_LENTO, 0.7)
	for id: String in ["especial_1", "especial_2"]:
		cooldowns[id] = int(cooldowns.get(id, 0)) + BLOQUEO_FALLA_CD
	flash = 10
	if pelea:
		pelea.efectos.texto("¡GUARDIA FALLÓ!", position + Vector2(0, -alto() - 60), Color(1.0, 0.45, 0.3), 28, 60)
		pelea.efectos.texto("-%d" % int(datos.vida_maxima * BLOQUEO_FALLA_DANIO), position + Vector2(0, -200), Color.WHITE, 22, 45)
	Sonido.tocar("impacto_fuerte")
	if vida <= 0.0:
		_cambiar(Estado.KO, true)
		return
	stun = 30
	_cambiar(Estado.HITSTUN, true)


## Daño que recibe de verdad: en Modo Super Pachoncito (Tizi) la mitad.
func dano_real(x: float) -> float:
	return x * 0.5 if transformado() else x


## Armadura: si está en un ataque con armadura, recibe el daño sin frenarse.
## Ninguna ulti se puede cortar (vale para todos los personajes): mientras la hace
## recibe el daño pero sigue. Solo se corta si ese golpe lo deja sin vida.
func aguantar_golpe(a: AttackData) -> bool:
	if estado == Estado.ATACANDO and ataque_actual and (ataque_actual.id == "ulti" or ataque_actual.no_cancelable) and vida - dano_real(a.danio) > 0.0:
		vida -= dano_real(a.danio)
		sumar_medidor(a.danio * MEDIDOR_POR_RECIBIR)
		flash = 6
		return true
	if estado != Estado.ATACANDO or armadura_restante <= 0 or a.es_agarre:
		return false
	armadura_restante -= 1
	vida = maxf(1.0, vida - dano_real(a.danio))
	sumar_medidor(a.danio * MEDIDOR_POR_RECIBIR)
	flash = 6
	return true


func recibir_golpe(a: AttackData, dir: int) -> void:
	vida = maxf(0.0, vida - dano_real(a.danio))
	sumar_medidor(a.danio * MEDIDOR_POR_RECIBIR)
	flash = 8
	# Le cortaron el especial de música: no sale lo que faltaba y empieza a recargar.
	if estado == Estado.ATACANDO and ataque_actual and not ataque_actual.mezcla.is_empty() and cooldowns.get(ataque_actual.id, 0) <= 0:
		cooldowns[ataque_actual.id] = ataque_actual.cooldown
	mezcla_paso = 0
	agarre_frames = 0
	relato_t = 0
	derribado_frames = 0
	ataque_actual = null
	golpe_disponible = false
	boton_carga = ""
	mirando = -dir
	enchufe_frames = 0
	if vida <= 0.0:
		transformado_frames = 0  # si lo noquean en modo Super Pachoncito, cae con su ropa
		_cambiar(Estado.KO, true)
		vel = Vector2(dir * 9.0, -13.0)
		en_suelo = false
		return
	stun = a.hitstun
	vel.x = dir * a.empuje
	if a.ralentiza_frames > 0 and not a.ralentiza_al_usar:
		aplicar_lentitud(a.ralentiza_frames, a.ralentiza_factor)
	if a.invierte_frames > 0:
		invertido_frames = a.invierte_frames
	if a.lanza > 0.0:
		vel.y = -a.lanza
		en_suelo = false
	_cambiar(Estado.HITSTUN, true)


func recibir_bloqueo(a: AttackData, dir: int) -> void:
	if vida > 1.0:
		vida = maxf(1.0, vida - dano_real(a.danio * a.chip))  # el chip nunca mata
	# El bloqueo tapa como máximo 75 de daño: el resto entra igual.
	var exceso := dano_real(maxf(0.0, a.danio - BLOQUEO_TAPA))
	if exceso > 0.0:
		vida = maxf(0.0, vida - exceso)
		if pelea:
			pelea.efectos.texto("-%d" % int(exceso), position + Vector2(0, -200), Color.WHITE, 22, 45)
		if vida <= 0.0:
			_cambiar(Estado.KO, true)
			vel = Vector2(dir * 9.0, -13.0)
			en_suelo = false
			return
	# Gonza, Elias y Doris recuperan vida al bloquear.
	if datos.cura_al_bloquear > 0.0 and vida < datos.vida_maxima:
		var antes := vida
		vida = minf(datos.vida_maxima, vida + datos.cura_al_bloquear)
		if pelea:
			pelea.efectos.texto("+%d" % int(vida - antes), position + Vector2(0, -alto() - 40), Color(0.5, 1.0, 0.5), 24, 45)
	sumar_medidor(a.danio * MEDIDOR_POR_BLOQUEAR)
	if datos.contra_al_bloquear > 0.0 or datos.empuja_al_bloquear:
		if contra_frames <= 0 and not (datos.contra_solo_cuerpo and (a.es_proyectil or a.invoca != "")):
			contra_frames = datos.contra_cada
			_contra_al_bloquear()
	stun = a.blockstun
	vel.x = dir * a.empuje * 0.7
	_cambiar(Estado.BLOCKSTUN, true)


## Ian y Tizi: al bloquear, el rival sale empujado lejos (Tizi además le hace daño).
func _contra_al_bloquear() -> void:
	if rival == null or rival.estado == Estado.KO:
		return
	var c := AttackData.new()
	c.id = "contra"
	c.danio = datos.contra_al_bloquear
	c.hitstun = 14
	c.empuje = datos.contra_empuje
	var lejos := 1 if rival.position.x >= position.x else -1
	if pelea:
		if datos.contra_dialogo != "":
			pelea.efectos.dialogo(self, datos.contra_dialogo, 80)
		else:
			pelea.efectos.texto("¡CONTRA!", rival.position + Vector2(0, -rival.alto() - 30), Color(1.0, 0.6, 0.2), 26, 40)
		if c.danio > 0.0:
			pelea.efectos.texto("-%d" % int(rival.dano_real(c.danio)), rival.position + Vector2(0, -200), Color.WHITE, 22, 45)
	if datos.contra_anim != "":
		mordisco_frames = MORDISCO_DURA
		Sonido.tocar("mordida")
	else:
		Sonido.tocar("impacto")
	if datos.contra_cura > 0.0 and vida < datos.vida_maxima:
		var antes := vida
		vida = minf(datos.vida_maxima, vida + datos.contra_cura)
		if pelea:
			pelea.efectos.texto("+%d" % int(vida - antes), position + Vector2(0, -alto() - 40), Color(0.5, 1.0, 0.5), 24, 45)
	if not rival.aguantar_golpe(c):
		rival.recibir_golpe(c, lejos)
	if datos.lento_al_bloquear > 0 and rival.estado != Estado.KO:
		rival.aplicar_lentitud(datos.lento_al_bloquear, 0.7)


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
	var esc := datos.escala_hurtbox
	for i in locales.size():
		locales[i] = Rect2(locales[i].position * esc, locales[i].size * esc)
	# Ataques que cambian el cuerpo (el auto de Tizi): esa caja reemplaza al cuerpo.
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.hurtbox_ataque.has_area():
		locales = [ataque_actual.hurtbox_ataque]
	if estado == Estado.ATACANDO and ataque_actual and not ataque_actual.es_proyectil and frame_estado > f_startup:
		var h := ataque_golpe().hitbox
		if h.has_area() and not ataque_actual.corte_pantalla and not ataque_actual.auto_fuego and not ataque_actual.perros and ataque_actual.relato.is_empty():
			locales.append(Rect2(h.position.x, h.position.y + 4, h.size.x * 0.8, maxf(h.size.y - 8, 6)))
	for c in locales:
		res.append(a_mundo(c))
	return res


func hitbox_mundo() -> Rect2:
	return a_mundo(ataque_golpe().hitbox)


# ------------------------------------------------------------------ dibujo
# Se dibuja siempre mirando a la derecha; scale.x = mirando lo espeja.

func _color() -> Color:
	if flash > 0 and flash % 2 == 0:
		return Color.WHITE
	var c := datos.color_p1 if jugador == 1 else datos.color_p2
	if lentitud_frames > 0:
		c = c.lerp(Color(0.6, 0.4, 1.0), 0.45)
	if transformado():
		c = c.lerp(Color(1.0, 0.85, 0.25), 0.55)
	return c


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
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.id == "ulti" and not moto_choco and not (ataque_actual.relato_con_luz and relato_t >= MOTO_LLEGA):
		draw_circle(Vector2(0, -90), 85.0, Color(1.0, 0.9, 0.3, 0.25))
	if transformado():
		_dibujar_aura_dorada()
	_dibujar_estela()  # detrás del personaje

	if not datos.sprites.is_empty():
		_dibujar_sprite()
		_dibujar_gas()
		_dibujar_extras()
		return

	var p := _pose()
	if estado == Estado.KO and en_suelo:
		draw_set_transform(Vector2(0, -22), -PI / 2.0, Vector2.ONE)
	_dibujar_figura(p, c, oscuro)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_dibujar_extras()


## Aura dorada estilo súper saiyajin mientras está transformado.
func _dibujar_aura_dorada() -> void:
	var t := frame_estado + transformado_frames
	var alto_c := alto()
	for i in 9:
		var fase := t * 0.25 + i * 0.7
		var x := (i - 4) * 14.0 + sin(fase) * 5.0
		var llama := 40.0 + 25.0 * (0.5 + 0.5 * sin(fase * 1.7))
		var base := Vector2(x, -8)
		var punta := Vector2(x * 0.7, -alto_c - llama)
		draw_colored_polygon(PackedVector2Array([base + Vector2(-16, 0), punta, base + Vector2(16, 0)]), Color(1.0, 0.85, 0.2, 0.22))
	var pulso := 0.5 + 0.5 * sin(t * 0.3)
	draw_set_transform(Vector2(0, -alto_c / 2.0), 0.0, Vector2(0.75, 1.15))
	draw_circle(Vector2.ZERO, alto_c * 0.55 + pulso * 6.0, Color(1.0, 0.9, 0.35, 0.18))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Cosas que se dibujan encima del personaje: carga y rayo de la ulti, y el
## relojito cuando está ralentizado.
func _dibujar_extras() -> void:
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.es_rayo:
		var h := ataque_actual.hitbox
		var boca := Vector2(h.position.x, h.position.y + h.size.y / 2.0)
		if frame_estado <= f_startup:
			# cargando: una bola de energía que crece
			var t := float(frame_estado) / maxf(1.0, f_startup)
			var pulso := 0.5 + 0.5 * sin(frame_estado * 0.6)
			draw_circle(boca, 8.0 + 26.0 * t + pulso * 4.0, Color(1.0, 0.85, 0.3, 0.35))
			draw_circle(boca, 4.0 + 12.0 * t, Color(1.0, 1.0, 0.85, 0.9))
		elif en_activo():
			_dibujar_rayo(h)
	# Flash de cámara (ataques que ralentizan): un destello en la zona que pega.
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.ralentiza_frames > 0 and not ataque_actual.ralentiza_al_usar and en_activo():
		var hb := ataque_actual.hitbox
		var c := hb.get_center()
		var t := float(frame_estado - f_startup) / maxf(1.0, f_active)
		draw_set_transform(c, 0.0, Vector2(1.0, 0.7))
		draw_circle(Vector2.ZERO, hb.size.x * 0.55 * (0.6 + t * 0.4), Color(1, 1, 1, 0.35 * (1.0 - t * 0.5)))
		draw_circle(Vector2.ZERO, hb.size.x * 0.25, Color(1, 1, 1, 0.85 * (1.0 - t * 0.6)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.perros:
		_dibujar_perros()
	# Flash de la selfie (agarre de Mateo).
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.agarre_flash > 0 and agarre_frames > 0 and agarre_frames <= ataque_actual.agarre_flash:
		var q := float(agarre_frames) / ataque_actual.agarre_flash
		draw_circle(Vector2(66, -172), 95.0 * (1.2 - q * 0.4), Color(1, 1, 1, 0.45 * q))
		draw_circle(Vector2(66, -172), 34.0 * q, Color(1, 1, 1, 0.95 * q))
	if lentitud_frames > 0:
		var c := Vector2(0, -alto() - 18)
		draw_circle(c, 11.0, Color(0.25, 0.15, 0.45))
		draw_arc(c, 11.0, 0, TAU, 24, Color(0.8, 0.6, 1.0), 2.5)
		var vuelta := float(lentitud_frames) / 60.0 * TAU
		draw_line(c, c + Vector2(0, -7), Color.WHITE, 2.0)
		draw_line(c, c + Vector2(sin(vuelta), -cos(vuelta)) * 8.0, Color.WHITE, 2.0)


## El rayo de la ulti: a lo largo de toda la hitbox. Si el personaje tiene la
## tira "rayo", la repite; si no, lo dibuja con rectángulos de luz.
func _dibujar_rayo(h: Rect2) -> void:
	var pulso := 0.85 + 0.15 * sin(frame_estado * 1.3)
	var centro_y := h.position.y + h.size.y / 2.0
	var tiras: Array = datos.sprites.get("rayo", [])
	if not tiras.is_empty():
		var tex := tiras[int(frame_estado / 3.0) % tiras.size()] as Texture2D
		var e := datos.sprite_escala
		var ancho := tex.get_width() * e
		var alto_t := tex.get_height() * e * pulso
		var x := h.position.x
		while x < h.position.x + h.size.x:
			draw_texture_rect(tex, Rect2(x, centro_y - alto_t / 2.0, ancho, alto_t), false)
			x += ancho
		return
	var alto_r := h.size.y * pulso
	draw_rect(Rect2(h.position.x, centro_y - alto_r * 0.75, h.size.x, alto_r * 1.5), Color(1.0, 0.75, 0.2, 0.25))
	draw_rect(Rect2(h.position.x, centro_y - alto_r / 2.0, h.size.x, alto_r), Color(1.0, 0.85, 0.35, 0.75))
	draw_rect(Rect2(h.position.x, centro_y - alto_r * 0.2, h.size.x, alto_r * 0.4), Color(1.0, 1.0, 0.9, 1.0))


## Frame i de una animación; si el personaje no la tiene, usa "idle".
func _frame(nombre: String, i := 0) -> Texture2D:
	var lista: Array = datos.sprites.get(nombre, [])
	if transformado() and datos.sprites_transformado.has(nombre):
		lista = datos.sprites_transformado[nombre]
	if lista.is_empty():
		lista = datos.sprites.get("idle", [])
	if lista.is_empty():
		return null
	return lista[i % lista.size()] as Texture2D


## Dibuja el personaje con sus sprites (4 frames por animación).
func _dibujar_sprite() -> void:
	if estado == Estado.ATACANDO and ataque_actual and ataque_actual.auto_fuego:
		_dibujar_auto()
		return
	if _dibujar_moto_de_gabi():
		return
	var apoyo := _dibujar_apoyo()  # la caja o la balanza de Gabi, detrás del que está arriba
	var espejar := false  # dibujar de espaldas (moonwalk)
	var anim := "idle"
	var idx := int(frame_estado / 10.0) % 4
	var tinte := Color.WHITE
	if transformado() and not datos.sprites_transformado.has("idle"):
		tinte = Color(1.0, 0.9, 0.55)  # sin sprites de traje: tinte dorado
	match estado:
		Estado.QUIETO:
			if festejando:
				anim = "victory"
				idx = mini(3, int(frames_festejo / 14.0))
		Estado.CAMINANDO:
			anim = "walk"
			idx = int(frame_estado / 8.0) % 4
			if vel.x * mirando < 0.0:  # caminando para atrás: la caminata al revés
				idx = 3 - idx
		Estado.SALTANDO:
			anim = "jump"
			if frame_estado <= 3 and vel.y < 0.0:
				idx = 0
			elif vel.y < -5.0:
				idx = 1
			elif vel.y > 0.0 and position.y > SUELO_Y - 45.0:
				idx = 3
			else:
				idx = 2
		Estado.AGACHADO:
			anim = "crouch"
			idx = 0 if frame_estado < 4 else 1 + int(frame_estado / 12.0) % 3
		Estado.BLOQUEANDO, Estado.BLOCKSTUN:
			anim = "block"
			var golpeado := 1 if estado == Estado.BLOCKSTUN else 0
			idx = (2 if bloqueo_bajo else 0) + golpeado
		Estado.CARGANDO:
			anim = "kick" if boton_carga == "patada" else "punch"
			idx = 0
			# Con el golpe ya cargado, la preparación del cargado (el monitor).
			var ac := datos.ataque(boton_carga + "_cargada")
			if ac and ac.anim != "" and carga_lista():
				anim = ac.anim
		Estado.HITSTUN:
			anim = "hit"
			idx = clampi(int(float(frame_estado) / maxf(1.0, stun) * 4.0), 0, 3)
		Estado.KO:
			anim = "ko"
			if not en_suelo:
				idx = 0 if vel.y < 0.0 else 1
			else:
				idx = 2 if frames_ko_suelo < 10 else 3
		Estado.ATACANDO:
			anim = _anim_de_ataque()
			idx = _frame_ataque(anim)
			var at := ataque_actual
			if at and at.teletransporte and frame_estado < f_startup - at.tp_antes and datos.sprites.has("notebook"):
				anim = "notebook"  # se conecta antes del TP
				idx = 0 if frame_estado < (f_startup - at.tp_antes) * 0.6 else 1
			if at and at.anim_activo != "" and en_activo():
				espejar = at.anim_activo_de_espaldas
			if at and at.anim_activo != "":
				# Preparación: la tira del ataque hacia adelante; activo: la tira que
				# se repite (caparazón, moonwalk); recuperación: la tira al revés.
				var f := frame_estado
				if f <= f_startup:
					idx = clampi(int(float(f) / maxf(1.0, f_startup) * 4.0), 0, 3)
				elif f <= f_startup + f_active:
					anim = at.anim_activo
					idx = int((f - f_startup) / 6.0) % 4
				elif at.anim_recuperacion != "":
					anim = at.anim_recuperacion
					idx = clampi(int(float(f - f_startup - f_active) / maxf(1.0, f_recovery) * 4.0), 0, 3)
				else:
					idx = clampi(3 - int(float(f - f_startup - f_active) / maxf(1.0, f_recovery) * 4.0), 0, 3)
			elif at and at.secuencia.size() > 0 and en_activo() and sec_idx >= 0:
				# Combo encadenado: cada golpe con su propio dibujo.
				var sub := ataque_golpe()
				anim = ANIM_DE_POSE.get(sub.pose, "punch")
				var t := (frame_estado - f_startup - 1) % maxi(1, at.intervalo_golpes)
				idx = 1 if t < at.intervalo_golpes / 2.0 else 2
			# Golpe bajo: la preparación con la pose de agachado, así no "se para".
			if at and at.agachado and at.anim_activo == "" and frame_estado <= f_startup:
				anim = "crouch"
				idx = 1
	# Contragolpe del bloqueo con dibujo propio (el mordisco de Mr. Increíble).
	if mordisco_frames > 0 and estado in [Estado.BLOCKSTUN, Estado.BLOQUEANDO, Estado.QUIETO, Estado.AGACHADO]:
		anim = datos.contra_anim
		idx = clampi(int(float(MORDISCO_DURA - mordisco_frames) / MORDISCO_DURA * 4.0), 0, 3)
	if derribado_frames > 0 and estado == Estado.HITSTUN:
		anim = "ko"
		idx = 3
	if apoyo.y < -60.0:  # acostado en la cinta de la caja
		anim = "ko"
		idx = 3
	if lentitud_frames > 0:
		tinte = Color(0.75, 0.6, 1.0)
	if invertido_frames > 0:  # drogado: cambia de color todo el tiempo
		tinte = Color.from_hsv(fmod(invertido_frames * 0.03, 1.0), 0.5, 1.0)
	if flash > 0 and flash % 2 == 0:
		tinte = Color(1.0, 0.45, 0.45)
	var tex := _frame(anim, idx)
	if tex == null:
		return
	var e := datos.sprite_escala * float(datos.escala_anim.get(anim, 1.0))
	draw_set_transform(apoyo, 0.0, Vector2(-e if espejar else e, e))
	draw_texture(tex, -datos.sprite_pies, tinte)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_dibujar_encima(apoyo)


## Tira de "sprites" de quien sea, apoyada en el piso, con su propio tamaño.
func _dibujar_tira(d: CharacterData, nombre: String, i: int, pos: Vector2, ancla: Vector2, tinte := Color.WHITE, k := 1.0) -> void:
	var lista: Array = d.sprites.get(nombre, [])
	if lista.is_empty():
		return
	var e := d.sprite_escala * k
	draw_set_transform(pos, 0.0, Vector2(e, e))
	draw_texture(lista[i % lista.size()] as Texture2D, -ancla, tinte)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


const ANCLA_MOTO := Vector2(355, 380)    # el que maneja queda en x 0
const ANCLA_CAJA := Vector2(350, 395)
const ANCLA_SUELTO := Vector2(280, 380)  # balanza y perros

## Gabi arriba de la moto (final de la ulti y victoria). Devuelve true si ya lo
## dibujó entero; si la moto está sola, la dibuja atrás y él sale como siempre.
func _dibujar_moto_de_gabi() -> bool:
	if not datos.sprites.has("moto"):
		return false
	if estado == Estado.QUIETO and festejando:
		if frames_festejo < 72:
			return false
		var llega := clampf((frames_festejo - 72) / 22.0, 0.0, 1.0)
		if llega < 1.0:
			_dibujar_tira(datos, "moto", 3, Vector2(-420.0 * pow(1.0 - llega, 2.0), 0), ANCLA_MOTO)
			return false
		_dibujar_tira(datos, "moto", 2, Vector2.ZERO, ANCLA_MOTO)
		_dibujar_tira(datos, "perros_quietos", 2 + int(frames_festejo / 10.0) % 2, Vector2(185, 4), ANCLA_SUELTO)
		return true
	if estado != Estado.ATACANDO or ataque_actual == null or not ataque_actual.relato_con_luz:
		return false
	var tinte := Color(1.0, 0.45, 0.45) if flash > 0 and flash % 2 == 0 else Color.WHITE
	if relato_t >= MOTO_LLEGA:
		if relato_t < MOTO_SUBE:
			var q := 1.0 - float(relato_t - MOTO_LLEGA) / (MOTO_SUBE - MOTO_LLEGA)
			_dibujar_tira(datos, "moto", 3, Vector2(-420.0 * q * q, 0), ANCLA_MOTO)
			return false
		if relato_t < MOTO_ARRANCA:
			_dibujar_tira(datos, "moto", 0, Vector2((relato_t % 4) / 2.0, 0), ANCLA_MOTO, tinte)
			return true
		var fin := float(ataque_actual.relato_en.back())
		var r := clampf((relato_t - MOTO_ARRANCA) / maxf(1.0, fin - MOTO_ARRANCA), 0.0, 1.0)
		var hasta := maxf(0.0, absf(rival.position.x - position.x) - MOTO_CHOCA_A)
		# toma carrera para atrás y sale en una rueda
		_dibujar_tira(datos, "moto", 0 if r < 0.35 else 1, Vector2(-190.0 * sin(minf(r, 0.5) * PI) * (1.0 if r < 0.5 else 1.0 - pow((r - 0.5) * 2.0, 2.0)) + hasta * r * r, 0), ANCLA_MOTO, tinte)
		return true
	if moto_choco and frame_estado > f_startup:
		var t := frame_estado - f_startup - f_active
		if t < f_recovery - 18:
			_dibujar_tira(datos, "moto", 1 if t < 12 else 2, Vector2.ZERO, ANCLA_MOTO, tinte)
			return true
		_dibujar_tira(datos, "moto", 3, Vector2(-30, 0), ANCLA_MOTO, Color(1, 1, 1, clampf((f_recovery - t) / 18.0, 0.0, 1.0)))
	return false


## Si Gabi lo tiene en la caja o en la balanza, la dibuja y devuelve cuánto hay que
## subir el dibujo para que quede arriba.
func _dibujar_apoyo() -> Vector2:
	if rival == null or not rival.datos or not rival.datos.sprites.has("caja"):
		return Vector2.ZERO
	var a := rival.ataque_actual if rival.estado == Estado.ATACANDO else null
	if derribado_frames > 0:
		_dibujar_tira(rival.datos, "caja", 2, Vector2(0, 2), ANCLA_CAJA, Color(1, 1, 1, clampf(derribado_frames / 10.0, 0.0, 1.0)))
		return Vector2.ZERO
	if a and a.relato_con_luz and rival.relato_t > 0:
		var t := rival.relato_t
		var trabada := t >= int(a.relato_dice.back())
		var cae := maxf(0.0, 9.0 - t) * 30.0
		var tiembla := sin(t * 2.5) * 2.0 if trabada else 0.0
		_dibujar_tira(rival.datos, "caja", 1 if trabada else 0, Vector2(tiembla, 2.0 - cae), ANCLA_CAJA)
		if estado == Estado.HITSTUN and t >= 9:  # la cinta lo va llevando hacia el lector
			return Vector2(lerpf(-70.0, 5.0, clampf(t / float(a.relato_en[2]), 0.0, 1.0)) + tiembla, -72.0)
	elif a and a.balanza and rival.agarre_frames > 0:
		_dibujar_tira(rival.datos, "balanza", 0, Vector2(0, 4), ANCLA_SUELTO)
		return Vector2(0, -36.0)
	return Vector2.ZERO


## Lo de Gabi que va por encima del que está en la caja o la balanza.
func _dibujar_encima(apoyo: Vector2) -> void:
	if rival == null or not rival.datos or not rival.datos.sprites.has("caja"):
		return
	var a := rival.ataque_actual if rival.estado == Estado.ATACANDO else null
	if apoyo.y < -60.0 and a:
		for en: int in a.relato_en.slice(0, 3):  # el láser del lector en cada ¡BIP!
			var pasaron := rival.relato_t - en
			if pasaron >= -2 and pasaron < 10:
				draw_rect(Rect2(-95.0 + pasaron * 16.0, -135, 5, 68), Color(1.0, 0.1, 0.1, 0.9))
				draw_rect(Rect2(-101.0 + pasaron * 16.0, -135, 17, 68), Color(1.0, 0.2, 0.2, 0.3))
	elif apoyo.y < 0.0 and rival.agarre_frames <= 12:  # la etiqueta del precio en la frente
		var frente := Vector2(2, apoyo.y - alto() + 14.0)
		draw_rect(Rect2(frente - Vector2(13, 8), Vector2(26, 16)), Color(0.1, 0.1, 0.12))
		draw_rect(Rect2(frente - Vector2(11, 6), Vector2(22, 12)), Color.WHITE)
		for i in 5:
			draw_rect(Rect2(frente + Vector2(-8 + i * 4, -4), Vector2(2, 8)), Color(0.1, 0.1, 0.12))
	var edad := DERRIBADO_DURA - derribado_frames
	if derribado_frames > 0 and edad < 34:  # vuelan las monedas y los tickets
		var q := edad / 34.0
		for i in 2:
			_dibujar_tira(rival.datos, "explosion", i, Vector2((i * 2 - 1) * 35.0 * q, -120.0 - 70.0 * sin(q * PI * 0.8) + 60.0 * q * q), Vector2(350, 200), Color(1, 1, 1, clampf((1.0 - q) * 2.5, 0.0, 1.0)), 0.45 + 1.0 * sqrt(q))


## Los dos perros del paseo, con las correas desde las manos de Gabi.
func _dibujar_perros() -> void:
	var f := frame_estado
	var x := lerpf(75.0, 138.0, clampf(float(f) / maxf(1.0, f_startup), 0.0, 1.0))
	var tira := "perros"
	var i := int(f / 3.0) % 4
	var collares := [Vector2(7, -31), Vector2(53, -33)]
	if f > f_startup + f_active:
		tira = "perros_quietos"
		i = 2 + int(f / 6.0) % 2
		collares = [Vector2(-15, -40), Vector2(48, -40)]
	elif golpes_dados > 0 and frames_desde_golpe < 8:
		tira = "perros_quietos"
		i = int(frames_desde_golpe / 4.0) % 2
		collares = [Vector2(10, -40), Vector2(52, -44)]
	var mano := Vector2(58, -128)
	for c: Vector2 in collares:
		var hasta := c + Vector2(x, 0)
		var medio := (mano + hasta) / 2.0 + Vector2(0, 8)
		draw_polyline(PackedVector2Array([mano, mano.lerp(medio, 0.5) + Vector2(0, 2), medio, medio.lerp(hasta, 0.5), hasta]), Color(0.45, 0.08, 0.08), 2.5)
	_dibujar_tira(datos, tira, i, Vector2(x, 0), ANCLA_SUELTO)


## Escupefuego de Mateo: el auto entra de culo desde atrás, acelera y larga la
## llamarada. La cola queda siempre en el mismo lugar, donde empieza la hitbox.
const AUTO_COLA := Vector2(500, 380)  # cola y ruedas, en píxeles de la tira "auto"
func _dibujar_auto() -> void:
	var autos: Array = datos.sprites.get("auto", [])
	var llamas: Array = datos.sprites.get("llama", [])
	if autos.size() < 4 or llamas.size() < 4:
		return
	var f := frame_estado
	var h := ataque_actual.hitbox
	var e := datos.sprite_escala
	var entra := clampf(1.0 - float(f) / maxf(1.0, f_startup * 0.4), 0.0, 1.0)
	var sale := clampf((float(f - f_startup - f_active) / maxf(1.0, f_recovery) - 0.5) * 2.0, 0.0, 1.0)
	var idx := 0
	if f > f_startup * 0.4:
		idx = 1 if f <= f_startup * 0.7 else 2
	if en_activo():
		idx = 3 if int(f / 2.0) % 2 == 0 else 2
	elif f > f_startup + f_active:
		idx = 1 if sale <= 0.0 else 0
	var tinte := Color.WHITE
	if lentitud_frames > 0:
		tinte = Color(0.75, 0.6, 1.0)
	if flash > 0 and flash % 2 == 0:
		tinte = Color(1.0, 0.45, 0.45)
	var corre := -260.0 * entra * entra - 320.0 * sale * sale
	draw_set_transform(Vector2(h.position.x + corre, 0), 0.0, Vector2(e, e))
	draw_texture(autos[idx], -AUTO_COLA, tinte)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if en_activo():
		var t := f - f_startup
		var i := 0 if t <= 2 else (1 if t <= 4 else 2 + int(t / 3.0) % 2)
		if f_active - t < 4:
			i = 1
		var tex := llamas[i] as Texture2D
		var k := h.size.x / tex.get_width()
		var y := -22.0 - 14.0 * k  # la boca del caño
		draw_texture_rect(tex, Rect2(h.position.x - 4.0, y - tex.get_height() * k / 2.0, h.size.x, tex.get_height() * k), false)


## Especiales y ulti usan su propia tira (especial_1, especial_2, ulti);
## el resto, la de su pose (pina -> punch, patada -> kick, ...).
func _anim_de_ataque() -> String:
	if ataque_actual == null:
		return "punch"
	var id := ataque_actual.id
	if ataque_actual.anim != "":
		return ataque_actual.anim if datos.sprites.has(ataque_actual.anim) else ataque_actual.anim_respaldo
	if id.begins_with("especial") or id == "ulti":
		return id
	return ANIM_DE_POSE.get(ataque_actual.pose, "punch")


## Qué frame (0-3) de la animación del ataque corresponde a este momento.
## Preparación = 0, golpe = 1 y 2, recuperación = 3 (con algunos casos especiales).
func _frame_ataque(anim: String) -> int:
	var f := frame_estado
	var fin_activo := f_startup + f_active
	var a := ataque_actual
	# Agarre de Delphi: 1 = lo tiene, 2 = levanta el escudo (ahí se puede escapar),
	# 3 = lo empuja.
	if a.agarre_espera > 0:
		if agarre_frames > 0:
			return 2 if agarre_frames <= maxi(a.agarre_ventana, maxi(a.agarre_flash, 14 if a.balanza else 0)) else 1
		if agarre_hecho:
			return 3
		return 0 if f <= fin_activo else 1
	# Storytime: 0 a 2 = filmándose, 3 = el pulgar para arriba del remate.
	if not a.relato.is_empty():
		return 3 if f > fin_activo + 12 and golpes_dados > 0 else 0
	# Música de Delphi: 0 = tira el vinilo, 1 = señala arriba, 2 = suelta la gallina.
	if not a.mezcla.is_empty():
		if f <= f_startup:
			return 3
		if mezcla_paso == 1 and mezcla_t < a.mezcla_espera_1 - 12:
			return 0
		if mezcla_paso == 1 or mezcla_paso == 2 or (mezcla_paso == 3 and mezcla_t < a.mezcla_espera_2 - 7):
			return 1
		return 2 if f - fin_activo < f_recovery * 0.6 else 3
	# Rollback: 0 = empuja y salta, 1 = se desliza, 2 = toca el teclado, 3 = listo.
	if a.rollback_frames > 0:
		if f <= fin_activo:
			return 0 if f <= f_startup + 5 else 1
		return 2 if f - fin_activo < f_recovery * 0.75 else 3
	# DELETE sin WHERE: 0 = escribe, 1 = aprieta Enter, 2 = se da cuenta, 3 = se agarra la cabeza.
	if a.zona_ancho > 0.0:
		if f <= f_startup:
			return 0 if f <= f_startup * 0.75 else 1
		return 2 if f <= fin_activo else 3
	# Lanzazos encadenados: el brazo va y vuelve en cada uno.
	if a.anim_por_golpe:
		if f <= f_startup:
			return 0
		if f > fin_activo:
			return 3
		return 2 if (f - f_startup - 1) % maxi(1, a.intervalo_golpes) < a.intervalo_golpes * 0.6 else 0
	# Rayo (ulti de Franco): 0-1 cargando, 2-3 disparando, después vuelve a 0.
	if a.es_rayo:
		if f <= f_startup:
			return 0 if f <= f_startup / 2.0 else 1
		if f <= fin_activo:
			return 2 + int((f - f_startup) / 3.0) % 2
		return 0
	# Ataques con tira propia (Paquetazo de Elias, especiales de Katana):
	# 0 = preparación, 1 = dash o carga, 2 = golpe (todo el activo), 3 = recuperación.
	if a.anim_prepara_en_3 and anim == a.anim:
		if f <= f_startup:
			return mini(2, int(f * 3.0 / maxf(1.0, f_startup)))
		return 3
	if a.anim != "" and anim == a.anim:
		if f <= f_startup:
			return 0 if f <= f_startup / 2.0 else 1
		return 2 if f <= fin_activo else 3
	# Lanzamientos (proyectiles y la cámara): preparación en 2 tiempos y el
	# frame del lanzamiento queda un rato más.
	var lanza := anim == "especial_2" or a.es_proyectil
	if f <= f_startup:
		if lanza and f > f_startup / 2.0:
			return 1
		return 0
	if f <= fin_activo:
		if lanza:
			return 2
		if anim == "ulti":
			return 1 + int((f - f_startup) / 4.0) % 2  # ráfaga de piñas
		return 1 if (f - f_startup) <= f_active / 2.0 else 2
	var r := f - fin_activo
	if anim == "grab" and r < f_recovery / 2.0:
		return 2  # levantando
	if lanza and r < f_recovery * 0.4:
		return 2
	return 3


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
