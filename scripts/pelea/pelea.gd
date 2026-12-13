class_name Pelea
extends Node2D
## Maneja una partida: rounds, tiempo, golpes, hitstop, ulti y pausa.

signal volver_al_menu

enum EstadoPelea { INTRO, PELEA, FIN_ROUND, FIN_PARTIDA }

const LIMITE_IZQ := 40.0
const LIMITE_DER := 1240.0
const ROUNDS_PARA_GANAR := 2
const TIEMPO_ROUND := 99
const OPCIONES_PAUSA: Array[String] = ["Continuar", "Reiniciar pelea", "Volver al menú"]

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

	efectos = CapaEfectos.new()
	efectos.pelea = self
	mundo.add_child(efectos)

	var capa := CanvasLayer.new()
	add_child(capa)
	hud = Hud.new()
	hud.pelea = self
	capa.add_child(hud)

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
			if frames_estado >= 85:
				_habilitar_input(true)
				_cambiar_estado(EstadoPelea.PELEA)
		EstadoPelea.PELEA:
			_tick_tiempo()
		EstadoPelea.FIN_ROUND:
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
	temblar(16, 10.0)
	hitstop = 30
	_terminar_round("K.O.")


func _terminar_round(texto: String) -> void:
	_habilitar_input(false)
	_cambiar_estado(EstadoPelea.FIN_ROUND)
	_mostrar_mensaje(texto, "", 120)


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
		return
	round_num += 1
	_empezar_round()


# ------------------------------------------------------------------ golpes

func _chequear_golpes() -> void:
	for atacante in luchadores:
		if not (atacante.en_activo() and atacante.golpe_disponible):
			continue
		var a := atacante.ataque_actual
		var defensor := atacante.rival
		if a.es_agarre and not defensor.puede_ser_agarrado():
			continue
		var hb := atacante.hitbox_mundo()
		for caja in defensor.hurtboxes():
			if hb.intersects(caja):
				atacante.golpe_conectado()
				_resolver_golpe(atacante, defensor, a, hb.intersection(caja).get_center(), atacante.mirando)
				break


func _chequear_proyectiles() -> void:
	# Dos proyectiles que chocan se anulan.
	for i in proyectiles.size():
		for j in range(i + 1, proyectiles.size()):
			var a := proyectiles[i]
			var b := proyectiles[j]
			if a.vivo and b.vivo and a.dueno != b.dueno and a.caja().intersects(b.caja()):
				a.vivo = false
				b.vivo = false
				efectos.texto("¡CHOQUE!", (a.position + b.position) / 2.0, Color.WHITE, 28)
	for p in proyectiles:
		if not p.vivo:
			continue
		var defensor := p.dueno.rival
		for caja in defensor.hurtboxes():
			if p.caja().intersects(caja):
				p.vivo = false
				_resolver_golpe(p.dueno, defensor, p.ataque, p.position, p.dir)
				break
		if p.position.x < -150.0 or p.position.x > 1430.0:
			p.vivo = false
	for p in proyectiles.duplicate():
		if not p.vivo:
			proyectiles.erase(p)
			p.queue_free()


func _resolver_golpe(atacante: Luchador, defensor: Luchador, a: AttackData, punto: Vector2, dir: int) -> void:
	if defensor.puede_bloquear(a):
		defensor.recibir_bloqueo(a, dir)
		hitstop = maxi(hitstop, maxi(3, a.hitstop - 2))
		efectos.texto("BLOQUEO", punto, Color(0.5, 0.8, 1.0), 26, 30)
		return

	var en_combo := defensor.estado == Luchador.Estado.HITSTUN
	defensor.combo_recibido = defensor.combo_recibido + 1 if en_combo else 1
	defensor.recibir_golpe(a, dir)
	if a.id != "ulti":
		atacante.medidor = minf(Luchador.MEDIDOR_MAX, atacante.medidor + a.danio * Luchador.MEDIDOR_POR_PEGAR)
	hitstop = maxi(hitstop, a.hitstop)
	if a.temblor:
		temblar(8, 6.0)

	var etiqueta := "¡AGARRE!" if a.es_agarre else "¡HIT!"
	if a.id.ends_with("_cargada"):
		etiqueta = "¡CARGADO!"
	efectos.texto(etiqueta, punto, Color(1.0, 0.9, 0.2), 34)
	efectos.texto("-%d" % int(a.danio), defensor.position + Vector2(0, -200), Color.WHITE, 22, 45)
	if defensor.combo_recibido >= 2:
		var c := combos[atacante.jugador - 1]
		c.n = defensor.combo_recibido
		c.frames = 90


func lanzar_proyectil(l: Luchador, a: AttackData) -> void:
	var p := Proyectil.new()
	p.dueno = l
	p.ataque = a
	p.dir = l.mirando
	p.position = l.position + Vector2(a.proyectil_origen.x * l.mirando, a.proyectil_origen.y)
	mundo.add_child(p)
	mundo.move_child(efectos, -1)
	proyectiles.append(p)


func anunciar_ulti(l: Luchador) -> void:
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
	if absf(dx) >= Luchador.ANCHO_EMPUJE:
		return
	var s := signf(dx)
	if s == 0.0:
		s = float(a.mirando)
	var falta := Luchador.ANCHO_EMPUJE - absf(dx)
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
	if Input.is_action_just_pressed("pausa"):
		pausado = false
		return
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("p1_arriba"):
		opcion_pausa = posmod(opcion_pausa - 1, OPCIONES_PAUSA.size())
	if Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("p1_abajo"):
		opcion_pausa = posmod(opcion_pausa + 1, OPCIONES_PAUSA.size())
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("p1_pina"):
		pausado = false
		match opcion_pausa:
			1:
				_empezar_partida()
			2:
				volver_al_menu.emit()
