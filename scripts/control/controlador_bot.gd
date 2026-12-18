class_name ControladorBot
extends Controlador
## IA de la CPU (pelea contra la máquina). "Aprieta botones" igual que un
## jugador: en cada frame mira la pelea y arma un InputFrame.
##
## Cómo piensa:
## - Ve al rival con atraso (tiempo de reacción): decide con lo que pasaba
##   unos frames antes, como una persona.
## - Defensa: si ve venir un golpe o un proyectil, tira un dado UNA vez por
##   ataque para ver si bloquea (y si adivina el bloqueo bajo).
## - Oportunidades: si el rival falla un golpe cerca (castigo) o le salta
##   encima (antiaéreo), a veces lo aprovecha.
## - Plan: cada tanto decide qué hacer (acercarse, pegar, especial, saltar,
##   esperar, alejarse) y lo ejecuta como una lista de pasos.
## La dificultad son solo los números de NIVELES. "Jefe" no se elige en la
## selección: es el del último piso del Modo Torre.

enum Nivel { FACIL, INTERMEDIO, DIFICIL, JEFE }
const NOMBRES: Array[String] = ["Fácil", "Intermedio", "Difícil", "Jefe"]

## reaccion: frames de atraso con que ve al rival (60 = 1 segundo).
## pensar_min/max: cada cuántos frames decide algo nuevo (más = más lento y pasivo).
## agresividad: chance de atacar/acercarse cuando decide (si no, espera o retrocede).
## bloqueo: chance de bloquear un ataque que ve venir.
## bloqueo_bajo: chance de bloquear agachado (el bloqueo bajo para los golpes bajos).
## castigo: chance de pegarte si fallás un golpe cerca.
## antiaereo: chance de recibirte con una piña si le saltás encima.
## combo: chance de encadenar otro golpe después del primero.
## especial / ulti: chance de usarlos cuando decide (si están disponibles).
## salto: chance de acercarse saltando.
## error: chance de pegar al aire, sin estar a distancia.
## carga / agarre: peso de los golpes cargados y del agarre entre los golpes.
## escape: chance de zafar del agarre del Capitán Delphi.
## esquivar: chance de saltar la moto de Ian (no se bloquea).
const NIVELES := [
	{  # FÁCIL: lento, ataca poco, casi no bloquea, se equivoca seguido.
		"reaccion": 26, "pensar_min": 30, "pensar_max": 65,
		"agresividad": 0.40, "bloqueo": 0.12, "bloqueo_bajo": 0.25,
		"castigo": 0.08, "antiaereo": 0.05, "combo": 0.0,
		"especial": 0.12, "ulti": 0.25, "salto": 0.06, "error": 0.25,
		"carga": 0.04, "agarre": 0.05, "esquivar": 0.10, "escape": 0.10,
	},
	{  # INTERMEDIO
		"reaccion": 17, "pensar_min": 16, "pensar_max": 40,
		"agresividad": 0.55, "bloqueo": 0.35, "bloqueo_bajo": 0.50,
		"castigo": 0.30, "antiaereo": 0.25, "combo": 0.25,
		"especial": 0.25, "ulti": 0.55, "salto": 0.10, "error": 0.12,
		"carga": 0.08, "agarre": 0.10, "esquivar": 0.35, "escape": 0.25,
	},
	{  # DIFÍCIL: el máximo, pero ganable. Reacciona como una persona atenta
		# (no perfecto), bloquea a veces y deja huecos entre ataques.
		"reaccion": 14, "pensar_min": 12, "pensar_max": 30,
		"agresividad": 0.62, "bloqueo": 0.45, "bloqueo_bajo": 0.65,
		"castigo": 0.40, "antiaereo": 0.35, "combo": 0.35,
		"especial": 0.32, "ulti": 0.75, "salto": 0.12, "error": 0.08,
		"carga": 0.10, "agarre": 0.12, "esquivar": 0.50, "escape": 0.40,
	},
	{  # JEFE (último piso de la torre): un poquito más que Difícil, sin pasarse.
		# Además la torre le da más vida (ver Torre.PISOS).
		"reaccion": 12, "pensar_min": 10, "pensar_max": 26,
		"agresividad": 0.66, "bloqueo": 0.50, "bloqueo_bajo": 0.70,
		"castigo": 0.45, "antiaereo": 0.40, "combo": 0.40,
		"especial": 0.36, "ulti": 0.85, "salto": 0.12, "error": 0.06,
		"carga": 0.12, "agarre": 0.14, "esquivar": 0.60, "escape": 0.45,
	},
]

## Distancia extra que se suma al alcance de los golpes (mitad del cuerpo del rival).
const CUERPO := 30.0

var yo: Luchador
var nivel: int = Nivel.INTERMEDIO
var p: Dictionary
var rng := RandomNumberGenerator.new()

var _historial: Array[Dictionary] = []  # lo que vio del rival, frame a frame
var _plan: Array[Dictionary] = []       # pasos a ejecutar
var _paso_nuevo := true
var _pensar := 30
var _frame := 0
# Defensa: el dado se tira una vez por amenaza.
var _amenaza_antes := false
var _va_a_bloquear := false
var _adivina_bajo := false
var _proyectiles := {}  # id del proyectil -> {frame, bloquea, esquiva}
# Oportunidades: una sola tirada por cada hueco del rival.
var _castigo_tirado := false
## Cuántos frames antes del "End!" se va a escapar (-1 = sin tirar, 0 = no se escapa).
var _frame_escape := -1
var _antiaereo_tirado := false


func _init(n: int = Nivel.INTERMEDIO) -> void:
	nivel = clampi(n, 0, NIVELES.size() - 1)
	p = NIVELES[nivel]
	rng.randomize()


func reiniciar() -> void:
	_historial.clear()
	_poner([])
	_proyectiles.clear()
	_pensar = rng.randi_range(p.pensar_min, p.pensar_max)
	_amenaza_antes = false


# ------------------------------------------------------------------ frame

func leer() -> InputFrame:
	var f := InputFrame.new()
	if yo == null or yo.rival == null or yo.pelea == null:
		return f
	_frame += 1
	_registrar()
	var r := _visto()
	if yo.rival.agarre_frames <= 0:
		_frame_escape = -1

	# Golpeado o caído: se olvida del plan y piensa de nuevo enseguida.
	if yo.estado in [Luchador.Estado.HITSTUN, Luchador.Estado.KO]:
		_escapar_agarre(f)
		_poner([])
		_pensar = mini(_pensar, rng.randi_range(4, p.pensar_min))
		return f

	if _defensa(r, f):
		return f
	if _plan.is_empty():
		_oportunidades(r)
	if _plan.is_empty():
		_pensar -= 1
		if _pensar <= 0 and _libre():
			_decidir(r)
			_pensar = rng.randi_range(p.pensar_min, p.pensar_max)
	if not _plan.is_empty():
		_ejecutar(f)
	return f


## Agarre del Capitán Delphi: un dado por agarre para ver si se escapa; si le
## sale, aprieta bloqueo adentro de la ventana.
func _escapar_agarre(f: InputFrame) -> void:
	var quedan := yo.rival.agarre_frames
	if quedan <= 0 or yo.rival.ataque_actual.agarre_ventana <= 0:
		return
	if _frame_escape == -1:
		var ventana := yo.rival.ataque_actual.agarre_ventana
		_frame_escape = rng.randi_range(3, ventana - 2) if rng.randf() < p.escape else 0
	f.bloqueo = _frame_escape > 0 and quedan == _frame_escape


## Guarda cómo está el rival ahora; el bot decide con lo de hace "reaccion" frames.
func _registrar() -> void:
	var rv := yo.rival
	var atacando := rv.estado == Luchador.Estado.ATACANDO
	_historial.append({
		"x": rv.position.x, "y": rv.position.y, "en_suelo": rv.en_suelo,
		"vel_x": rv.vel.x,
		"ataque": rv.ataque_actual if atacando else null,
		"recuperando": atacando and rv.frame_estado > rv.f_startup + rv.f_active,
		"cargando": rv.estado == Luchador.Estado.CARGANDO,
		"vulnerable": rv.estado in [Luchador.Estado.QUIETO, Luchador.Estado.CAMINANDO, Luchador.Estado.AGACHADO],
	})
	while _historial.size() > p.reaccion + 1:
		_historial.pop_front()


func _visto() -> Dictionary:
	return _historial[0]


## Puede arrancar algo nuevo (no está pegando, bloqueando ni en el aire).
func _libre() -> bool:
	return yo.en_suelo and yo.estado in [Luchador.Estado.QUIETO, Luchador.Estado.CAMINANDO, Luchador.Estado.AGACHADO, Luchador.Estado.BLOQUEANDO]


func _dist(r: Dictionary) -> float:
	return absf(float(r.x) - yo.position.x)


## Hasta dónde llega un ataque desde el centro del que lo tira.
func _alcance(a: AttackData) -> float:
	if a == null:
		return 0.0
	if a.es_proyectil or a.es_rayo or a.corte_pantalla or a.invoca != "":
		return 2000.0  # (invoca: Lore de Adrian, que tira sobres)
	if a.teletransporte:
		return Pelea.SEPARACION_MAX
	var al := a.hitbox.position.x + a.hitbox.size.x
	if a.dash_velocidad != 0.0:
		al += absf(a.dash_velocidad) * (a.startup + a.active) * 0.7
	return al


# ------------------------------------------------------------------ defensa

func _defensa(r: Dictionary, f: InputFrame) -> bool:
	var amenaza := false
	var es_bajo := false
	var a: AttackData = r.ataque
	if a and not r.recuperando and not a.es_proyectil and _dist(r) <= _alcance(a) + CUERPO + 15.0:
		amenaza = true
		es_bajo = a.nivel == AttackData.Nivel.BAJO
	elif r.cargando and _dist(r) < 180.0:
		amenaza = true

	# Proyectiles del rival que vienen hacia él (también con atraso).
	if _proyectiles.size() > 40:
		_proyectiles.clear()
	for pr: Proyectil in yo.pelea.proyectiles:
		if pr.dueno != yo.rival or not pr.vivo or pr.ya_pego:
			continue
		var dx := yo.position.x - pr.position.x
		var viene := signf(dx) == float(pr.dir) or absf(dx) < 70.0
		if not viene or absf(dx) > 280.0:
			continue
		var id := pr.get_instance_id()
		if not _proyectiles.has(id):
			_proyectiles[id] = {
				"frame": _frame, "bloquea": rng.randf() < p.bloqueo,
				"esquiva": rng.randf() < p.esquivar,
			}
		var info: Dictionary = _proyectiles[id]
		if _frame - int(info.frame) < p.reaccion:
			continue
		if pr.ataque.proyectil_tipo == "vehiculo":
			# La moto no se bloquea: solo saltándola.
			if info.esquiva and _libre() and absf(dx) < 220.0:
				_poner([{"n": 1, "arriba": true}])
				info.esquiva = false
			continue
		if info.bloquea:
			amenaza = true

	if not amenaza:
		_amenaza_antes = false
		return false
	if not _amenaza_antes:
		_va_a_bloquear = rng.randf() < p.bloqueo
		_adivina_bajo = rng.randf() < p.bloqueo_bajo
	_amenaza_antes = true
	if not _va_a_bloquear:
		return false
	if not (yo.en_suelo and yo.estado in [Luchador.Estado.QUIETO, Luchador.Estado.CAMINANDO, Luchador.Estado.AGACHADO, Luchador.Estado.BLOQUEANDO, Luchador.Estado.BLOCKSTUN]):
		return false
	# El bloqueo agachado para todo; el parado no para los golpes bajos.
	_poner([])
	f.bloqueo = true
	f.abajo = _adivina_bajo or (es_bajo and rng.randf() < 0.1)
	return true


# ------------------------------------------------------------------ oportunidades

func _oportunidades(r: Dictionary) -> void:
	if not _libre():
		return
	var d := _dist(r)
	var pina := yo.datos.ataque("pina")
	# Castigo: el rival falló un golpe cerca y está terminando la animación.
	if r.recuperando:
		if not _castigo_tirado:
			_castigo_tirado = true
			if d <= _alcance(pina) + CUERPO and rng.randf() < p.castigo:
				_plan_golpe("pina" if rng.randf() < 0.6 else "patada")
				return
	else:
		_castigo_tirado = false
	# Antiaéreo: el rival viene saltando hacia él.
	if not r.en_suelo:
		if not _antiaereo_tirado and d < 170.0 and signf(float(r.vel_x)) == signf(yo.position.x - float(r.x)):
			_antiaereo_tirado = true
			if rng.randf() < p.antiaereo:
				_poner([{"n": rng.randi_range(2, 6)}])
				_plan_golpe("pina", true)
	else:
		_antiaereo_tirado = false


# ------------------------------------------------------------------ decidir

func _decidir(r: Dictionary) -> void:
	var d := _dist(r)
	var al_pina := _alcance(yo.datos.ataque("pina")) + CUERPO

	# Ulti con la barra llena.
	var u := yo.datos.ataque("ulti")
	# Las ultis que no pegan (la transformación de Tizi) se usan a cualquier distancia.
	var sin_golpe := u != null and (u.transforma or (not u.hitbox.has_area() and not u.es_proyectil))
	if u and yo.medidor >= Luchador.MEDIDOR_MAX and rng.randf() < p.ulti and (sin_golpe or d <= _alcance(u) + CUERPO):
		_poner([{"n": 1, "pres": ["ulti"]}, {"n": 20}])
		return

	# Especiales (si no están en cooldown y tienen sentido a esta distancia).
	if rng.randf() < p.especial:
		var ids := ["especial_1", "especial_2"]
		if rng.randf() < 0.5:
			ids.reverse()
		for id: String in ids:
			var a := yo.datos.ataque(id)
			if a == null or yo.cooldowns.get(id, 0) > 0:
				continue
			if a.rollback_frames > 0:
				# El rollback solo sirve si hace poco le pegaron fuerte.
				if yo.perdida_reciente(a.rollback_frames) >= 60.0:
					_poner([{"n": 1, "pres": [id]}, {"n": 12}])
					return
				continue
			var de_lejos := a.es_proyectil or a.es_rayo or a.invoca != ""
			if (de_lejos and d > 200.0) or (not de_lejos and d <= _alcance(a) + CUERPO):
				_poner([{"n": 1, "pres": [id]}, {"n": 12}])
				return

	var t := rng.randf()
	if d > al_pina + 10.0:
		# Lejos: acercarse (caminando o saltando), esperar o pegar al aire.
		if t < p.error:
			_plan_golpe("pina" if rng.randf() < 0.5 else "patada")
		elif t < p.error + p.salto:
			_plan_salto(1)
		elif t < p.error + p.salto + p.agresividad:
			_poner([{"n": rng.randi_range(20, 60), "mover": 1, "hasta": al_pina - 10.0}])
		elif rng.randf() < 0.35 and not _contra_la_pared():
			_poner([{"n": rng.randi_range(8, 20), "mover": -1}])
		else:
			_poner([{"n": rng.randi_range(8, 25)}])
	else:
		# Cerca: pegar, alejarse un poco, esperar o quedarse bloqueando.
		if t < p.agresividad:
			_plan_ataque_cerca(r)
		elif t < p.agresividad + 0.15 and not _contra_la_pared():
			_poner([{"n": rng.randi_range(10, 25), "mover": -1}])
		elif rng.randf() < p.bloqueo * 0.5:
			_poner([{"n": rng.randi_range(15, 35), "bloqueo": true, "abajo": rng.randf() < p.bloqueo_bajo}])
		else:
			_poner([{"n": rng.randi_range(6, 18)}])


func _plan_ataque_cerca(r: Dictionary) -> void:
	# Pesos de cada golpe. El agarre solo si el rival se puede agarrar.
	var opciones := {
		"pina": 34.0, "patada": 26.0, "baja": 20.0,
		"cargada": p.carga * 100.0,
		"agarre": p.agarre * 100.0 if r.vulnerable else 0.0,
	}
	var total := 0.0
	for k: String in opciones:
		total += float(opciones[k])
	var x := rng.randf() * total
	var elegido := "pina"
	for k: String in opciones:
		x -= float(opciones[k])
		if x <= 0.0:
			elegido = k
			break
	match elegido:
		"baja":
			_poner([{"n": 3, "abajo": true, "pres": ["pina" if rng.randf() < 0.5 else "patada"]}])
		"agarre":
			_poner([{"n": 1, "pres": ["pina", "patada"], "pina": true, "patada": true}])
		"cargada":
			var boton := "pina" if rng.randf() < 0.5 else "patada"
			_poner([{"n": yo.datos.frames_umbral_carga + rng.randi_range(2, 10), "pres": [boton], boton: true}])
		_:
			_plan_golpe(elegido)
			return
	_quizas_combo(elegido)


## Un golpe rápido: apretar y soltar.
func _plan_golpe(boton: String, agregar := false) -> void:
	var pasos: Array[Dictionary] = [{"n": 1, "pres": [boton], boton: true}]
	if agregar:
		_plan.append_array(pasos)
	else:
		_poner(pasos)
	_quizas_combo(boton)


## A veces encadena otro golpe: lo aprieta cerca del final del primero (queda
## guardado en el buffer y sale apenas termina).
func _quizas_combo(primero: String) -> void:
	if rng.randf() >= p.combo:
		return
	var id := primero
	if primero == "baja":
		id = "patada_baja"
	elif primero == "cargada" or primero == "agarre":
		return
	var a := yo.datos.ataque(id)
	if a == null:
		return
	var va := yo.datos.velocidad_ataque
	var total := roundi((a.startup + a.active + a.recovery) / va)
	var siguiente := "pina" if rng.randf() < 0.6 else "patada"
	_plan.append({"n": maxi(1, total - 4)})
	_plan.append({"n": 1, "pres": [siguiente], siguiente: true})


## Salto hacia adelante y, a veces, un golpe en el aire.
func _plan_salto(dir: int) -> void:
	_poner([{"n": 1, "arriba": true, "mover": dir}, {"n": rng.randi_range(8, 16), "mover": dir}])
	if rng.randf() < 0.6:
		var boton := "patada" if rng.randf() < 0.6 else "pina"
		_plan.append({"n": 1, "pres": [boton], boton: true})
	_plan.append({"n": 20})


## Reemplaza el plan (el primer paso nuevo vuelve a apretar sus botones).
func _poner(pasos: Array) -> void:
	_plan.clear()
	for x: Dictionary in pasos:
		_plan.append(x)
	_paso_nuevo = true


func _contra_la_pared() -> bool:
	var atras := yo.position.x - yo.mirando * 120.0
	return atras < Pelea.LIMITE_IZQ + 40.0 or atras > Pelea.LIMITE_DER - 40.0


# ------------------------------------------------------------------ ejecutar

## Un paso: {n: frames, pres: [botones recién apretados], mover: 1 hacia el rival
## / -1 alejándose, arriba, abajo, bloqueo, pina, patada (mantenidos), hasta: corta
## el paso cuando ya está a esa distancia}.
func _ejecutar(f: InputFrame) -> void:
	var paso: Dictionary = _plan[0]
	var mover: int = paso.get("mover", 0)
	if mover != 0:
		var hacia := 1 if yo.rival.position.x > yo.position.x else -1
		var dir := hacia * mover
		f.derecha = dir > 0
		f.izquierda = dir < 0
	f.arriba = paso.get("arriba", false)
	f.arriba_presionado = f.arriba and _paso_nuevo
	f.abajo = paso.get("abajo", false)
	f.bloqueo = paso.get("bloqueo", false)
	f.pina = paso.get("pina", false)
	f.patada = paso.get("patada", false)
	if _paso_nuevo:
		for b: String in paso.get("pres", []):
			f.presionados.append(b)
	_paso_nuevo = false

	paso.n = int(paso.n) - 1
	var llego: bool = paso.has("hasta") and absf(yo.rival.position.x - yo.position.x) <= float(paso.hasta)
	if paso.n <= 0 or llego:
		_plan.pop_front()
		_paso_nuevo = true
