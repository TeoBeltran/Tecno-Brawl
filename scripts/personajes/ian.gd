class_name PersonajeIan
extends RefCounted
## Ian: flaquito, gamer, adicto a pedir comida. El más rápido y el que menos
## aguanta: golpes livianos y rapidísimos, doble salto.
## Stats que da (1-10): Defensa 3 · Ataque 4 · Velocidad 8 · Rango 6.
##
## Sprites: personajes/Ian/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380)), sacadas de Ian2..6.jpeg. "proyectil" es el
## pollo al spiedo, "moonwalk" el paso de Michael Jackson y "moto" la moto
## del delivery (Ian6.jpeg). La piña es con el teclado.

const CARPETA := "res://personajes/Ian/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"especial_1", "especial_2", "proyectil", "moonwalk", "ulti", "moto",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Ian"
	d.vida_maxima = 1000.0
	d.empuja_al_bloquear = true  # al bloquear empuja al rival (sin daño)
	d.velocidad_movimiento = 1.6
	d.velocidad_ataque = 1.8
	d.fuerza_salto = 16.5
	d.saltos_extra = 1  # doble salto
	d.dash_doble_toque = 11.0  # mini dash tocando dos veces ← o →
	d.dialogo_combo = "¡Soy Ian del Abastecedor!"  # al meter 3 golpes en menos de 2 s
	d.escala_hurtbox = Vector2(0.9, 1.1)  # flaquito
	d.color_p1 = Color(0.2, 0.2, 0.22)
	d.color_p2 = Color(0.85, 0.25, 0.3)

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: livianos y rápidos
	_agregar(d, {
		"id": "pina", "nombre": "Teclazo", "pose": "pina",
		"danio": 52.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 3, "recovery": 8,
		"hitstun": 17, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(60, -143, 82, 28), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Teclazo cargado", "pose": "pina",
		"danio": 90.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 4, "recovery": 14,
		"hitstun": 26, "blockstun": 16, "hitstop": 10,
		"hitbox": Rect2(60, -146, 90, 34), "empuje": 12.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 72.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 5, "active": 3, "recovery": 10,
		"hitstun": 19, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(50, -119, 77, 38), "empuje": 7.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 105.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 4, "recovery": 16,
		"hitstun": 30, "blockstun": 18, "hitstop": 11,
		"hitbox": Rect2(50, -122, 84, 44), "empuje": 10.0, "lanza": 7.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida", "pose": "patada_baja",
		"danio": 40.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 4, "active": 3, "recovery": 9,
		"hitstun": 15, "blockstun": 9, "hitstop": 4,
		"hitbox": Rect2(45, -45, 65, 43), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Teclazo en el aire", "pose": "pina_aire",
		"danio": 40.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 5, "recovery": 8,
		"hitstun": 17, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(45, -88, 64, 37), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 55.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 6, "recovery": 9,
		"hitstun": 19, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(40, -75, 68, 60), "empuje": 7.0,
	})

	# --- 6 a 9: agarre, especiales y ulti (siempre con texto)
	# Lo agarra de un poco más lejos y lo trae hasta pegado (sin empujarlo).
	_agregar(d, {
		"id": "agarre", "nombre": "Compré medialunas", "pose": "agarre",
		"dialogos": ["¡Vení que compré medialunas!"],
		"danio": 75.0, "es_agarre": true, "atrae": true,
		"startup": 4, "active": 4, "recovery": 18,
		"hitstun": 32, "hitstop": 8,
		"hitbox": Rect2(25, -165, 110, 52), "empuje": 0.0, "temblor": true,
	})
	# Tira 3 pollos al spiedo en abanico que caen en arco.
	_agregar(d, {
		"id": "especial_1", "nombre": "Hay pollos por todos lados", "pose": "lanzar",
		"dialogos": ["¡Hay pollos por todos lados!"],
		"danio": 52.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"startup": 10, "active": 1, "recovery": 18,
		"hitstun": 18, "blockstun": 10, "hitstop": 5, "empuje": 5.0,
		"bonus_varios_golpes": 0.33,
		"es_proyectil": true, "proyectil_tipo": "arco", "proyectil_cantidad": 3,
		"proyectil_velocidad": 7.5, "proyectil_vy": [-6.0, -9.5, -13.0],
		"proyectil_gravedad": 0.45, "proyectil_origen": Vector2(70, -150),
		"proyectil_tamano": Vector2(50, 40),
		"cooldown": 120, "medidor_al_usar": 3.0,
	})
	# Michael Jackson: se da vuelta, se pone la chaqueta y avanza hacia el rival
	# haciendo el moonwalk (de espaldas); si lo toca, le pega una vez (40).
	# Mientras dura, el rival queda lento a la mitad (y medio segundo más).
	_agregar(d, {
		"id": "especial_2", "nombre": "Hee hee", "pose": "embestida",
		"dialogos": ["¡Hee hee!"],
		"danio": 48.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"hitstun": 18, "blockstun": 10, "hitstop": 5, "empuje": 8.0,
		"hitbox": Rect2(0, -170, 55, 165),  # el cuerpo de espaldas: pega una vez
		"startup": 16, "active": 140, "recovery": 12,
		"dash_velocidad": 3.42, "anim_activo": "moonwalk", "anim_activo_de_espaldas": true,
		"corta_al_pegar": true,  # si le pega, el moonwalk termina ahí
		"ralentiza_al_usar": true, "ralentiza_frames": 30, "ralentiza_factor": 0.5,
		"sonido": "especial",
		"cooldown": 300, "medidor_al_usar": 3.0,
	})
	# Ulti: pide con el celular y la moto del delivery cruza toda la pantalla.
	_agregar(d, {
		"id": "ulti", "nombre": "Pedido en camino", "pose": "ulti", "no_cancelable": true,
		"dialogos": ["¡Pedido en camino!"],
		"danio": 280.0, "chip": 0.15, "nivel": AttackData.Nivel.MEDIO,
		"startup": 30, "active": 1, "recovery": 30,
		"hitstun": 40, "blockstun": 20, "hitstop": 14, "empuje": 14.0, "lanza": 12.0,
		"temblor": true,
		"es_proyectil": true, "proyectil_tipo": "vehiculo", "proyectil_sprite": "moto",
		"proyectil_velocidad": 22.0, "proyectil_origen": Vector2(0, -120),
		# Pega a la altura de las ruedas y el motor: no se bloquea, solo se esquiva saltando.
		"proyectil_tamano": Vector2(200, 75), "proyectil_caja_offset": Vector2(0, 73),
		"no_bloqueable": true,
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> void:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
