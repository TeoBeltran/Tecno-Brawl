class_name PersonajeGabi
extends RefCounted
## Gabi (id "gabriel"): técnico de balanzas y cajas de supermercado. Se basa más en
## las habilidades. Sin doble salto.
##
## Sprites: personajes/Gabi/sprites/<animación>.png, de Gabi2..6.jpeg. Tiras de 4
## frames de 560x400 (pies en (280, 380), 300 px parado), menos "moto", "caja" y
## "explosion", que son de 700x400.
##   moto: 0 andando, 1 en una rueda, 2 parado con el pulgar, 3 la moto sola.
##   caja: 0 anda, 1 trabada, 2 y 3 rota.   perros_quietos: 0-1 muerden, 2-3 sentados.

const CARPETA := "res://personajes/Gabi/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"casco", "arrastre", "notebook", "ulti", "perros", "perros_quietos", "balanza",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Gabi"
	d.vida_maxima = 1200.0
	d.velocidad_movimiento = 1.0
	d.velocidad_ataque = 1.0
	d.fuerza_salto = 16.0
	d.saltos_extra = 0  # sin doble salto
	d.dialogo_combo = "Ya está, probá ahora"
	d.escala_hurtbox = Vector2(1.15, 1.08)
	d.color_p1 = Color(0.95, 0.94, 0.9)  # camisa
	d.color_p2 = Color(0.2, 0.32, 0.5)  # jean
	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprites.merge(CharacterData.cargar_tiras(CARPETA, ["moto", "caja", "explosion"], 700, 400))
	d.sprite_pies = Vector2(280, 380)
	d.sprite_centro_proyectil = Vector2(280, 200)
	d.sprite_escala = 0.667

	# --- 1 a 5. Los cargados son el cascazo.
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 70.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 3, "recovery": 9,
		"hitstun": 19, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(25, -160, 83, 32), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 90.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 4, "recovery": 11,
		"hitstun": 21, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(25, -132, 85, 44), "empuje": 7.0,
	})
	for id: String in ["pina_cargada", "patada_cargada"]:
		_agregar(d, {
			"id": id, "nombre": "Cascazo", "pose": "pina", "anim": "casco",
			"danio": 140.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
			"startup": 9, "active": 5, "recovery": 20,
			"hitstun": 30, "blockstun": 18, "hitstop": 11,
			"hitbox": Rect2(25, -175, 85, 75), "empuje": 11.0, "lanza": 7.0, "temblor": true,
		})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Patada baja", "pose": "patada_baja",
		"danio": 55.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 6, "active": 4, "recovery": 10,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(20, -45, 84, 40), "empuje": 5.0,
	})

	_agregar(d, {
		"id": "pina_aire", "nombre": "Piña en el aire", "pose": "pina_aire",
		"danio": 70.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 8, "recovery": 11,
		"hitstun": 17, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(20, -162, 88, 46), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 85.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 7, "active": 9, "recovery": 12,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(15, -115, 100, 65), "empuje": 6.0,
	})

	# --- 6 a 9
	# Agarre: lo sube a la balanza, se tilda y lo empuja.
	var ag := _agregar(d, {
		"id": "agarre", "nombre": "La balanza", "pose": "agarre",
		"dialogos": ["Se tildó la balanza"],
		"danio": 30.0, "es_agarre": true, "atrae": true,
		"startup": 6, "active": 4, "recovery": 24,
		"hitstun": 30, "hitstop": 4, "empuje": 0.0,
		"hitbox": Rect2(15, -160, 75, 105),
		"agarre_espera": 44, "balanza": true, "sonido_impacto": "agarre",
	})
	ag.sub_ataque = _nuevo({
		"id": "agarre", "nombre": "Empujón de la balanza", "danio": 95.0, "es_agarre": true, "sin_escalado": true,
		"hitstun": 34, "hitstop": 8, "empuje": 14.0, "lanza": 7.0, "temblor": true,
	})
	# Especial 1: los dos perros lo llevan a la rastra; muerden una vez cada uno.
	_agregar(d, {
		"id": "especial_1", "nombre": "Paseo de perros", "pose": "embestida", "perros": true,
		"anim": "arrastre", "anim_activo": "arrastre", "sonido": "ladridos",
		"dialogos": ["¡Paren, paren, paren!"],
		"danio": 45.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 22, "recovery": 12,
		"hitstun": 22, "blockstun": 14, "hitstop": 5, "empuje": 8.0,
		"hitbox": Rect2(40, -62, 165, 58), "dash_velocidad": 8.0,
		"golpes": 2, "intervalo_golpes": 8, "stat_suma_golpes": true,
		"cooldown": 120, "medidor_al_usar": 3.0,
	})
	# Especial 2: TP detrás del rival con un cascazo (o lejos, yendo para atrás).
	_agregar(d, {
		"id": "especial_2", "nombre": "TP", "pose": "pina", "anim": "casco",
		"dialogos": ["Bastión teamviewer"],
		"danio": 86.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 20, "active": 4, "recovery": 13,
		"hitstun": 24, "blockstun": 14, "hitstop": 7, "empuje": 8.0,
		"hitbox": Rect2(10, -175, 95, 90),
		"teletransporte": true, "tp_antes": 10, "tp_escape": 280.0,
		"cooldown": 150, "medidor_al_usar": 3.0,
	})
	# Ulti: la caja lo escanea tres veces, se traba y explota.
	var u := _agregar(d, {
		"id": "ulti", "nombre": "La caja trabada", "pose": "ulti", "anim": "ulti",
		"dialogos": ["¿Otra vez se trabó la caja?"],
		"sin_dialogo_combo": true, "danio": 300.0,
		"startup": 22, "active": 2, "recovery": 70,
		"hitbox": Rect2(0, -172, 280, 172),  # solo para que la CPU sepa hasta dónde llega
		"relato_alcance": 280.0, "relato_con_luz": true,
	})
	u.relato_dice = [-1, -1, -1, 84]
	u.relato_en = [26, 48, 70, 152]
	for i in 3:
		u.relato.append(_nuevo({"id": "ulti", "danio": 45.0, "hitstun": 40, "hitstop": 4, "empuje": 0.0,
			"sin_escalado": true, "etiqueta": "¡BIP!", "sonido_impacto": "bip"}))
	u.relato.append(_nuevo({"id": "ulti", "danio": 165.0, "hitstun": 60, "hitstop": 14, "empuje": 0.0,
		"sin_escalado": true, "etiqueta": "¡CRASH!", "dialogos": ["LLAME AL TÉCNICO"],
		"temblor": true, "sonido_impacto": "derrumbe"}))
	return d


static func _nuevo(props: Dictionary) -> AttackData:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	return a


static func _agregar(d: CharacterData, props: Dictionary) -> AttackData:
	var a := _nuevo(props)
	d.ataques[a.id] = a
	return a
