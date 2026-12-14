class_name Pelea
extends Node2D
## Maneja una partida: rounds, tiempo, golpes, hitstop, ulti y pausa.

signal volver_al_menu

enum EstadoPelea { INTRO, PELEA, FIN_ROUND, FIN_PARTIDA }

const LIMITE_IZQ := 40.0
const LIMITE_DER := 1240.0
const ROUNDS_PARA_GANAR := 2
const TIEMPO_ROUND := 99
const OPCIONES_PAUSA: Array[String] = ["Continuar", "Controles", "Reiniciar pelea", "Volver al menú"]

## Personajes elegidos en la selección. Si vienen vacíos, se usa el Genérico.
var datos_p1: CharacterData
var datos_p2: CharacterData

var mundo: Node2D
var efectos: CapaEfectos
var hud: Hud
var luchadores: Array[Luchador] = []
var proyectiles: Array[Proyectil] = []

var estado: EstadoPelea = EstadoPelea.INTRO
var frames_estado := 0
var round_num := 1
var victorias: Array[int] = [0, 0]
var tiempo := TIEMPO_ROUND
var frames_tiempo := 0

var hitstop := 0
## Quién ganó el round que terminó: 1, 2 o 0 (empate). Para el anunciador.
var ganador_round := 0
var super_freeze := 0
var ulti_de: Luchador
var temblor_frames := 0
var temblor_fuerza := 0.0

var mensaje := ""
var submensaje := ""
var mensaje_frames := 0
var combos: Array[Dictionary] = [{"n": 0, "frames": 0}, {"n": 0, "frames": 0}]

var pausado := false
var opcion_pausa := 0
var controles: PantallaControles
var viendo_controles := false
var mostrar_cajas := false


func _ready() -> void:
	mundo = Node2D.new()
	add_child(mundo)
	mundo.add_child(Escenario.new())

	if datos_p1 == null:
		datos_p1 = PersonajeGenerico.crear()
	if datos_p2 == null:
		datos_p2 = PersonajeGenerico.crear()
	var p1 := Luchador.new()
	p1.configurar(datos_p1, 1, ControladorJugador.new(1))
	var p2 := Luchador.new()
	# Para jugar 2 jugadores alcanza con cambiar esto por ControladorJugador.new(2).
	p2.configurar(datos_p2, 2, ControladorBotQuieto.new())
	p1.rival = p2
	p2.rival = p1
	p1.pelea = self
	p2.pelea = self
	mundo.add_child(p2)
	mundo.add_child(p1)
	luchadores.append(p1)
	luchadores.append(p2)

	Sonido.musica("pelea")
	efectos = CapaEfectos.new()
	efectos.pelea = self
	mundo.add_child(efectos)

	var capa := CanvasLayer.new()
	add_child(capa)
	hud = Hud.new()
	hud.pelea = self
	capa.add_child(hud)
	controles = PantallaControles.new()
	controles.visible = false
	capa.add_child(controles)

	_empezar_partida()


func nombre_jugador(j: int) -> String:
	if j == 1:
		return "J1"
	return "BOT" if luchadores[1].controlador is ControladorBotQuieto else "J2"


# ------------------------------------------------------------------ flujo

func _empezar_partida() -> void:
	victorias[0] = 0
	victorias[1] = 0
	round_num = 1
	for l in luchadores:
		l.medidor = 0.0
	_empezar_round()


func _empezar_round() -> void:
	luchadores[0].reiniciar(420.0, 1)
	luchadores[1].reiniciar(860.0, -1)
	for p in proyectiles:
		p.queue_free()
	proyectiles.clear()
	tiempo = TIEMPO_ROUND
	frames_tiempo = 0
	hitstop = 0
	super_freeze = 0
	for c in combos:
		c.n = 0
		c.frames = 0
	_habilitar_input(false)
	_cambiar_estado(EstadoPelea.INTRO)
	var ultimo := victorias[0] == ROUNDS_PARA_GANAR - 1 and victorias[1] == ROUNDS_PARA_GANAR - 1
	_mostrar_mensaje("ROUND FINAL" if ultimo else "ROUND %d" % round_num, "", 65)
	Sonido.tocar("voz_round_final" if ultimo else "voz_round_%d" % clampi(round_num, 1, 3))


func _cambiar_estado(e: EstadoPelea) -> void:
	estado = e
	frames_estado = 0


func _habilitar_input(si: bool) -> void:
	for l in luchadores:
		l.input_habilitado = si


func _mostrar_mensaje(t: String, sub := "", frames := 90) -> void:
	mensaje = t
	submensaje = sub
	mensaje_frames = frames


# ------------------------------------------------------------------ loop

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_cajas"):
		mostrar_cajas = not mostrar_cajas
		efectos.queue_redraw()

	if pausado:
		_tick_pausa()
		hud.queue_redraw()
		return
	if Input.is_action_just_pressed("pausa"):
		if estado == EstadoPelea.FIN_PARTIDA:
			volver_al_menu.emit()
		else:
			pausado = true
			opcion_pausa = 0
			Sonido.tocar("menu_abrir")
			hud.queue_redraw()
		return

	efectos.tick()
	_tick_temblor()
	if mensaje_frames > 0:
		mensaje_frames -= 1
	for c in combos:
		if c.frames > 0:
			c.frames -= 1

	for l in luchadores:
		l.leer_input()

	if super_freeze > 0:
		super_freeze -= 1
		hud.queue_redraw()
		return
	if hitstop > 0:
		hitstop -= 1
		hud.queue_redraw()
		return

	frames_estado += 1
	match estado:
		EstadoPelea.INTRO:
			if frames_estado == 70:
				_mostrar_mensaje("¡PELEA!", "", 40)
				Sonido.tocar("voz_pelea")
			if frames_estado >= 85:
				_habilitar_input(true)
				_cambiar_estado(EstadoPelea.PELEA)
		EstadoPelea.PELEA:
			_tick_tiempo()
		EstadoPelea.FIN_ROUND:
			if frames_estado == 45:
				_anunciar_ganador_round()
			if frames_estado >= 150:
				_siguiente_round()
		EstadoPelea.FIN_PARTIDA:
			if Input.is_action_just_pressed("ui_accept"):
				_empezar_partida()
				return

	_tick_combate()
	hud.queue_redraw()


func _tick_combate() -> void:
	for l in luchadores:
		l.tick()
	for p in proyectiles:
		p.tick()
	_chequear_golpes()
	_chequear_proyectiles()
	_resolver_empuje()
	_chequear_ko()


func _tick_tiempo() -> void:
	frames_tiempo += 1
	if frames_tiempo < 60:
		return
	frames_tiempo = 0
	tiempo -= 1
	if tiempo > 0:
		return
	tiempo = 0
	var p1 := luchadores[0]
	var p2 := luchadores[1]
	var pct1 := p1.vida / p1.datos.vida_maxima
	var pct2 := p2.vida / p2.datos.vida_maxima
	if pct1 >= pct2:
		victorias[0] += 1
	if pct2 >= pct1:
		victorias[1] += 1
	ganador_round = 0
	if pct1 > pct2:
		p1.festejar()
		ganador_round = 1
	elif pct2 > pct1:
		p2.festejar()
		ganador_round = 2
	Sonido.tocar("voz_tiempo")
	_terminar_round("¡TIEMPO!")


func _chequear_ko() -> void:
	if estado != EstadoPelea.PELEA:
		return
	var ko1 := luchadores[0].vida <= 0.0
	var ko2 := luchadores[1].vida <= 0.0
	if not ko1 and not ko2:
		return
	if ko2:
		victorias[0] += 1
	if ko1:
		victorias[1] += 1
	ganador_round = 0
	if ko2 and not ko1:
		luchadores[0].festejar()
		ganador_round = 1
	elif ko1 and not ko2:
		luchadores[1].festejar()
		ganador_round = 2
	temblar(16, 10.0)
	hitstop = 30
	Sonido.tocar("ko", 0.8)
	_terminar_round("K.O.")


func _terminar_round(texto: String) -> void:
	_habilitar_input(false)
	_cambiar_estado(EstadoPelea.FIN_ROUND)
	_mostrar_mensaje(texto, "", 120)


## El anunciador dice quién ganó el round ("Player 1... Winner!").
## Si ganó sin recibir daño: "Flawless victory!".
func _anunciar_ganador_round() -> void:
	if ganador_round == 0:
		Sonido.tocar("voz_empate_round")
		return
	var g := luchadores[ganador_round - 1]
	if g.vida >= g.datos.vida_maxima:
		Sonido.tocar("voz_perfecto")
	else:
		Sonido.secuencia(["voz_jugador_%d" % ganador_round, "voz_ganador"])


func _siguiente_round() -> void:
	var gana1 := victorias[0] >= ROUNDS_PARA_GANAR
	var gana2 := victorias[1] >= ROUNDS_PARA_GANAR
	if gana1 or gana2:
		_cambiar_estado(EstadoPelea.FIN_PARTIDA)
		var titulo := "¡EMPATE!"
		if gana1 and not gana2:
			titulo = "¡GANA %s!" % nombre_jugador(1)
		elif gana2 and not gana1:
			titulo = "¡GANA %s!" % nombre_jugador(2)
		_mostrar_mensaje(titulo, "Enter: revancha    ·    Esc: menú", 999999)
		# Desde el punto de vista del J1
		if gana1 and not gana2:
			Sonido.tocar("voz_ganaste")
		elif gana2 and not gana1:
			Sonido.tocar("voz_perdiste")
		else:
			Sonido.tocar("voz_empate")
		return
	round_num += 1
	_empezar_round()


# ------------------------------------------------------------------ golpes

func _chequear_golpes() -> void:
	for atacante in luchadores:
		if not (atacante.en_activo() and atacante.golpe_disponible):
			continue
		var a := atacante.ataque_golpe()  # en un combo, el golpe que toca ahora
		var defensor := atacante.rival
		if a.es_agarre and not defensor.puede_ser_agarrado():
			continue
		var hb := atacante.hitbox_mundo()
		if not hb.has_area():
			continue  # ataques que no pegan (moonwalk)
		# Combo (ulti de Elias): si el primer golpe conectó, el resto entra seguro.
		if atacante.ataque_actual.secuencia.size() > 0 and atacante.sec_conecto and defensor.estado != Luchador.Estado.KO:
			defensor.position.x = atacante.position.x + atacante.mirando * 75.0
			atacante.golpe_conectado()
			_resolver_golpe(atacante, defensor, a, defensor.position + Vector2(0, -120), atacante.mirando)
			continue
		for caja in defensor.hurtboxes():
			if hb.intersects(caja):
				atacante.golpe_conectado()
				var pego := _resolver_golpe(atacante, defensor, a, hb.intersection(caja).get_center(), atacante.mirando)
				if pego and atacante.ataque_actual.secuencia.size() > 0:
					atacante.sec_conecto = true
				break


func _chequear_proyectiles() -> void:
	# Dos proyectiles que chocan se anulan.
	for i in proyectiles.size():
		for j in range(i + 1, proyectiles.size()):
			var a := proyectiles[i]
			var b := proyectiles[j]
			if not (a.choca_con_proyectiles() and b.choca_con_proyectiles()):
				continue
			if a.vivo and b.vivo and a.dueno != b.dueno and a.caja().intersects(b.caja()):
				a.vivo = false
				b.vivo = false
				efectos.texto("¡CHOQUE!", (a.position + b.position) / 2.0, Color.WHITE, 28)
	for p in proyectiles:
		if not p.vivo or p.esperando() or p.ya_pego:
			if p.position.x < -450.0 or p.position.x > 1730.0:
				p.vivo = false
			continue
		var defensor := p.dueno.rival
		# Caparazón de Elias: los proyectiles lo atraviesan.
		if defensor.estado == Luchador.Estado.ATACANDO and defensor.ataque_actual and defensor.ataque_actual.inmune_proyectiles:
			continue
		for caja in defensor.hurtboxes():
			if p.caja().intersects(caja):
				if p.ataque.proyectil_tipo == "vehiculo":
					p.ya_pego = true  # la moto sigue de largo
				else:
					p.vivo = false
				_resolver_golpe(p.dueno, defensor, p.ataque, p.position, p.dir)
				break
		if p.position.x < -450.0 or p.position.x > 1730.0:
			p.vivo = false
	for p in proyectiles.duplicate():
		if not p.vivo:
			proyectiles.erase(p)
			p.queue_free()


## Devuelve true si el golpe pegó (no fue bloqueado ni aguantado con armadura).
func _resolver_golpe(atacante: Luchador, defensor: Luchador, a: AttackData, punto: Vector2, dir: int) -> bool:
	if defensor.puede_bloquear(a):
		defensor.recibir_bloqueo(a, dir)
		Sonido.tocar("bloqueo")
		hitstop = maxi(hitstop, maxi(3, a.hitstop - 2))
		efectos.texto("BLOQUEO", punto, Color(0.5, 0.8, 1.0), 26, 30)
		return false
	# Armadura (caparazón de Elias): recibe el daño pero no se frena.
	if defensor.aguantar_golpe(a):
		Sonido.tocar("bloqueo", 0.8)
		hitstop = maxi(hitstop, 4)
		efectos.texto("¡AGUANTA!", punto, Color(0.6, 1.0, 0.6), 28, 35)
		return false
	# Agarre que cruza (Elias): el rival cae del otro lado y sale despedido para allá.
	if a.cruza_lado:
		defensor.position.x = atacante.position.x - atacante.mirando * 85.0
		dir = -atacante.mirando
	# Agarre que atrae (Ian): lo trae hasta quedar pegado adelante.
	if a.atrae:
		defensor.position.x = atacante.position.x + atacante.mirando * 70.0

	var en_combo := defensor.estado == Luchador.Estado.HITSTUN
	defensor.combo_recibido = defensor.combo_recibido + 1 if en_combo else 1
	a = _escalar_combo(atacante, a, defensor.combo_recibido)
	defensor.recibir_golpe(a, dir)
	if atacante.ataque_actual == null or atacante.ataque_actual.id != "ulti":
		atacante.medidor = minf(Luchador.MEDIDOR_MAX, atacante.medidor + a.danio * Luchador.MEDIDOR_POR_PEGAR)
	hitstop = maxi(hitstop, a.hitstop)
	if a.temblor:
		temblar(8, 6.0)
	if a.sonido_impacto != "":
		Sonido.tocar(a.sonido_impacto)
	elif a.temblor or a.es_agarre or a.id.ends_with("_cargada"):
		Sonido.tocar("impacto_fuerte")
	else:
		Sonido.tocar("impacto")

	var etiqueta := "¡AGARRE!" if a.es_agarre else "¡HIT!"
	if a.id.ends_with("_cargada"):
		etiqueta = "¡CARGADO!"
	efectos.texto(etiqueta, punto, Color(1.0, 0.9, 0.2), 34)
	efectos.texto("-%d" % int(a.danio), defensor.position + Vector2(0, -200), Color.WHITE, 22, 45)
	if defensor.combo_recibido >= 2:
		var c := combos[atacante.jugador - 1]
		c.n = defensor.combo_recibido
		c.frames = 90
		if c.n == 3:
			Sonido.tocar("voz_combo")
	_chequear_dialogo_combo(atacante)
	return true


## 3 golpes que conectan en menos de 2 segundos: el personaje dice su frase de
## combo (Ian: "¡Soy Ian del Abastecedor!"). Después vuelve a contar de cero.
const COMBO_DIALOGO_FRAMES := 120


func _chequear_dialogo_combo(l: Luchador) -> void:
	if l.datos.dialogo_combo == "":
		return
	var ahora := Engine.get_physics_frames()
	l.golpes_recientes.append(ahora)
	while not l.golpes_recientes.is_empty() and ahora - l.golpes_recientes[0] > COMBO_DIALOGO_FRAMES:
		l.golpes_recientes.pop_front()
	if l.golpes_recientes.size() >= 3:
		l.golpes_recientes.clear()
		efectos.dialogo(l, l.datos.dialogo_combo, 90)


## Escalado de combos (para que no se pueda ganar spameando un golpe rápido):
## cada golpe seguido dentro del mismo combo hace menos daño, deja menos tiempo
## aturdido y empuja más lejos. Al 3er o 4to golpe el aturdimiento ya es más
## corto que el golpe siguiente y el rival puede bloquear o escaparse.
## No se aplica a la ulti ni a los ataques de varios golpes (rayo, ráfagas).
const COMBO_BAJA_DANIO := 0.10      # -10% de daño por golpe (mínimo 50%)
const COMBO_BAJA_STUN := 0.18       # -18% de aturdimiento por golpe (mínimo 35%)
const COMBO_SUBE_EMPUJE := 0.35     # +35% de empuje por golpe


func _escalar_combo(atacante: Luchador, a: AttackData, n: int) -> AttackData:
	if n <= 1:
		return a
	var actual := atacante.ataque_actual
	if actual and (actual.id == "ulti" or actual.golpes > 1 or actual.secuencia.size() > 0):
		return a
	var b := a.duplicate() as AttackData
	var k := float(n - 1)
	b.danio = roundf(a.danio * maxf(0.5, 1.0 - COMBO_BAJA_DANIO * k))
	b.hitstun = maxi(4, roundi(a.hitstun * maxf(0.35, 1.0 - COMBO_BAJA_STUN * k)))
	b.empuje = a.empuje * (1.0 + COMBO_SUBE_EMPUJE * k)
	return b


func lanzar_proyectil(l: Luchador, a: AttackData) -> void:
	for i in maxi(1, a.proyectil_cantidad):
		var p := Proyectil.new()
		p.dueno = l
		p.ataque = a
		p.dir = l.mirando
		p.position = l.position + Vector2(a.proyectil_origen.x * l.mirando, a.proyectil_origen.y)
		p.vel = Vector2(a.proyectil_velocidad * l.mirando, 0.0)
		match a.proyectil_tipo:
			"arco":
				if i < a.proyectil_vy.size():
					p.vel.y = float(a.proyectil_vy[i])
				p.gravedad = a.proyectil_gravedad
			"cae":
				# Cae desde arriba justo donde está el rival ahora.
				p.position = Vector2(l.rival.position.x, -80.0)
				p.vel = Vector2(0.0, 4.0)
				p.gravedad = a.proyectil_gravedad
				p.espera = a.proyectil_espera
			"vehiculo":
				# Entra desde el borde de atrás y cruza toda la pantalla.
				var x0 := LIMITE_IZQ - 250.0 if l.mirando == 1 else LIMITE_DER + 250.0
				p.position = Vector2(x0, Luchador.SUELO_Y + a.proyectil_origen.y)
		mundo.add_child(p)
		proyectiles.append(p)
	mundo.move_child(efectos, -1)
	Sonido.tocar("proyectil")


func anunciar_ulti(l: Luchador) -> void:
	Sonido.tocar("ulti")
	super_freeze = 45
	ulti_de = l
	temblar(10, 5.0)


func _resolver_empuje() -> void:
	var a := luchadores[0]
	var b := luchadores[1]
	for l in luchadores:
		l.position.x = clampf(l.position.x, LIMITE_IZQ + 30.0, LIMITE_DER - 30.0)
	if a.estado == Luchador.Estado.KO or b.estado == Luchador.Estado.KO:
		return
	if absf(a.position.y - b.position.y) >= 150.0:
		return
	var dx := b.position.x - a.position.x
	var ancho := (a.ancho_empuje() + b.ancho_empuje()) / 2.0
	if absf(dx) >= ancho:
		return
	var s := signf(dx)
	if s == 0.0:
		s = float(a.mirando)
	var falta := ancho - absf(dx)
	a.position.x -= s * falta / 2.0
	b.position.x += s * falta / 2.0
	# Si uno quedó contra la pared, empuja todo al otro.
	var min_x := LIMITE_IZQ + 30.0
	var max_x := LIMITE_DER - 30.0
	for l in luchadores:
		var otro := l.rival
		if l.position.x < min_x:
			otro.position.x += min_x - l.position.x
			l.position.x = min_x
		elif l.position.x > max_x:
			otro.position.x -= l.position.x - max_x
			l.position.x = max_x


# ------------------------------------------------------------------ efectos

func temblar(frames: int, fuerza: float) -> void:
	temblor_frames = maxi(temblor_frames, frames)
	temblor_fuerza = maxf(temblor_fuerza, fuerza)


func _tick_temblor() -> void:
	if temblor_frames > 0:
		temblor_frames -= 1
		mundo.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * temblor_fuerza
		if temblor_frames == 0:
			temblor_fuerza = 0.0
			mundo.position = Vector2.ZERO


# ------------------------------------------------------------------ pausa

func _tick_pausa() -> void:
	if viendo_controles:
		if PantallaControles.quiere_cerrar():
			viendo_controles = false
			controles.visible = false
			Sonido.tocar("menu_volver")
		return
	if Input.is_action_just_pressed("pausa"):
		pausado = false
		Sonido.tocar("menu_cerrar")
		return
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("p1_arriba"):
		opcion_pausa = posmod(opcion_pausa - 1, OPCIONES_PAUSA.size())
		Sonido.tocar("menu_mover")
	if Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("p1_abajo"):
		opcion_pausa = posmod(opcion_pausa + 1, OPCIONES_PAUSA.size())
		Sonido.tocar("menu_mover")
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("p1_pina"):
		Sonido.tocar("menu_elegir")
		match opcion_pausa:
			0:
				pausado = false
			1:
				viendo_controles = true
				controles.visible = true
				controles.queue_redraw()
			2:
				pausado = false
				_empezar_partida()
			3:
				pausado = false
				volver_al_menu.emit()
