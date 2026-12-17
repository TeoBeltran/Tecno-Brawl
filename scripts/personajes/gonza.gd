class_name PersonajeGonza
extends RefCounted
## Gonza: ejecutivo de cuentas. Tanque y agarrador: mucha vida, pega fuerte,
## lento, salta bajo y no tiene doble salto. Su mejor arma es el agarre.
## Stats que da (1-10): Defensa 8 · Ataque 7 · Velocidad 3 · Rango 5.
##
## Sprites: personajes/Gonza/sprites/<animación>.png, tiras de 4 frames de
## 560x400 cada uno, con los pies en (280, 380) y 300 px de alto parado.
## Las hitboxes están medidas sobre esos dibujos (a escala 0.667).

const CARPETA := "res://personajes/Gonza/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"especial_1", "especial_2", "proyectil", "ulti",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Gonza"
	d.vida_maxima = 1600.0
	d.velocidad_movimiento = 0.8
	d.velocidad_ataque = 0.8
	d.fuerza_salto = 14.0  # más bajo que el resto (el normal es 17)
	d.saltos_extra = 0
	d.cura_al_bloquear = 50.0     # sin doble salto
	d.escala_hurtbox = Vector2(1.4, 1.16)  # más ancho y alto que el Genérico
	d.color_p1 = Color(0.12, 0.45, 0.36)  # el buzo verde
	d.color_p2 = Color(0.6, 0.22, 0.2)

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667  # 300 px del dibujo = 200 px en la pelea
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: golpes básicos
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 65.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 3, "recovery": 9,
		"hitstun": 18, "blockstun": 11, "hitstop": 7,
		"hitbox": Rect2(45, -160, 67, 26), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 130.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 4, "recovery": 16,
		"hitstun": 28, "blockstun": 18, "hitstop": 12,
		"hitbox": Rect2(45, -162, 77, 30), "empuje": 14.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 85.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 4, "recovery": 12,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(45, -150, 67, 46), "empuje": 8.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 155.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 7, "active": 5, "recovery": 20,
		"hitstun": 32, "blockstun": 20, "hitstop": 13,
		"hitbox": Rect2(45, -152, 77, 50), "empuje": 11.0, "lanza": 8.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Patada baja", "pose": "patada_baja",
		"danio": 50.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 5, "active": 3, "recovery": 12,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(40, -40, 57, 40), "empuje": 6.0,
	})
	# Versiones en el aire de la piña y la patada (mismo daño, otro dibujo y caja).
	_agregar(d, {
		"id": "pina_aire", "nombre": "Piña en el aire", "pose": "pina_aire",
		"danio": 65.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 5, "recovery": 9,
		"hitstun": 18, "blockstun": 11, "hitstop": 7,
		"hitbox": Rect2(35, -125, 45, 34), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 85.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 6, "recovery": 10,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(40, -45, 62, 40), "empuje": 8.0,
	})

	# --- 6 a 9: agarre, especiales y ulti (siempre con texto)
	_agregar(d, {
		"id": "agarre", "nombre": "Te hago cosquillas", "pose": "agarre",
		"dialogos": ["¡Te hago cosquillas!"],
		"danio": 155.0, "es_agarre": true,
		"startup": 4, "active": 4, "recovery": 20,
		"hitstun": 40, "hitstop": 12,
		"hitbox": Rect2(30, -135, 55, 40), "empuje": 15.0, "lanza": 11.0, "temblor": true,
	})
	_agregar(d, {
		"id": "especial_1", "nombre": "Te acoso", "pose": "embestida",
		"dialogos": ["¡Te acoso!"],
		"danio": 110.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 8, "active": 12, "recovery": 18,
		"hitstun": 24, "blockstun": 16, "hitstop": 10,
		"hitbox": Rect2(20, -165, 70, 90), "empuje": 15.0,
		"dash_velocidad": 6.5, "cooldown": 120, "medidor_al_usar": 3.0, "temblor": true,
	})
	_agregar(d, {
		"id": "especial_2", "nombre": "Te paso un pedido", "pose": "lanzar",
		"dialogos": ["¡Te paso un pedido!", "¿Estás para una urgencia?"],
		"danio": 75.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 10, "active": 1, "recovery": 18,
		"hitstun": 20, "blockstun": 12, "hitstop": 7, "empuje": 7.0,
		"es_proyectil": true, "proyectil_velocidad": 6.0, "proyectil_radio": 24.0,
		"proyectil_origen": Vector2(100, -172),
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	_agregar(d, {
		"id": "ulti", "nombre": "¿Ya pidieron comida?", "pose": "ulti",
		"dialogos": ["¿Ya pidieron comida?"],
		"danio": 86.0,  # +15% "chip": 0.25, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 30, "recovery": 24,
		"hitstun": 24, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(30, -158, 68, 45), "empuje": 3.0,
		"golpes": 4, "intervalo_golpes": 7, "dash_velocidad": 10.0, "temblor": true,
		# Bloqueo: el 1er golpe entra al 75% y los demás al 100%; no se puede cortar.
		"chip_por_golpe": [0.75, 1.0],
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> void:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
