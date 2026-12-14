class_name PersonajeGenerico
extends RefCounted
## Personaje genérico para testear. Para balancear, cambiá los números de acá.

static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Genérico"
	d.vida_maxima = 1000.0
	d.velocidad_movimiento = 1.0
	d.velocidad_ataque = 1.0
	d.fuerza_salto = 17.0

	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 50.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 3, "recovery": 10,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(25, -150, 80, 24), "empuje": 4.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 110.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 4, "recovery": 20,
		"hitstun": 26, "blockstun": 16, "hitstop": 10,
		"hitbox": Rect2(25, -152, 100, 30), "empuje": 11.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 70.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 8, "active": 4, "recovery": 14,
		"hitstun": 18, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(25, -92, 95, 28), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 140.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 9, "active": 5, "recovery": 24,
		"hitstun": 30, "blockstun": 18, "hitstop": 11,
		"hitbox": Rect2(25, -96, 115, 34), "empuje": 9.0, "lanza": 9.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Patada baja", "pose": "patada_baja",
		"danio": 45.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 7, "active": 3, "recovery": 14,
		"hitstun": 15, "blockstun": 10, "hitstop": 4,
		"hitbox": Rect2(20, -28, 100, 24), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "agarre", "nombre": "Agarre", "pose": "agarre",
		"danio": 120.0, "es_agarre": true, "dialogos": ["¡Te tengo!"],
		"startup": 5, "active": 3, "recovery": 26,
		"hitstun": 36, "hitstop": 8,
		"hitbox": Rect2(15, -145, 60, 110), "empuje": 13.0, "lanza": 10.0, "temblor": true,
	})
	_agregar(d, {
		"id": "especial_1", "nombre": "Embestida", "pose": "embestida", "dialogos": ["¡Embestida!"],
		"danio": 90.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 10, "active": 12, "recovery": 22,
		"hitstun": 22, "blockstun": 14, "hitstop": 8,
		"hitbox": Rect2(10, -140, 70, 110), "empuje": 12.0,
		"dash_velocidad": 11.0, "cooldown": 120, "medidor_al_usar": 3.0,
	})
	_agregar(d, {
		"id": "especial_2", "nombre": "Bola Tecno", "pose": "lanzar", "dialogos": ["¡Bola Tecno!"],
		"danio": 70.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 14, "active": 1, "recovery": 24,
		"hitstun": 18, "blockstun": 12, "hitstop": 6, "empuje": 6.0,
		"es_proyectil": true, "proyectil_velocidad": 9.0, "proyectil_radio": 22.0,
		"proyectil_origen": Vector2(55, -112),
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	_agregar(d, {
		"id": "ulti", "nombre": "Ráfaga Tecno", "pose": "ulti", "dialogos": ["¡Ráfaga Tecno!"],
		"danio": 60.0, "chip": 0.25, "nivel": AttackData.Nivel.MEDIO,
		"startup": 8, "active": 36, "recovery": 30,
		"hitstun": 22, "blockstun": 10, "hitstop": 4,
		"hitbox": Rect2(10, -155, 85, 135), "empuje": 2.5,
		"golpes": 5, "intervalo_golpes": 6, "dash_velocidad": 8.0, "temblor": true,
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> void:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
