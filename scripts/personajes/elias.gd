class_name PersonajeElias
extends RefCounted
## Elias: el otro desarrollador web. Ex fisicoculturista, fanático de Boca.
## Pesado y pegador: el que más pega y aguanta, golpes rápidos pero camina lento,
## salta bajo y no tiene doble salto.
## Stats que da (1-10): Defensa 9 · Ataque 8 · Velocidad 4 · Rango 6.
##
## Sprites: personajes/Elias/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380)), sacadas de Elias2..5.jpeg. "proyectil" es la
## factura que cae y "caparazon" el caparazón girando.
## Las hitboxes están medidas sobre los dibujos (a escala 0.667).

const CARPETA := "res://personajes/Elias/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"especial_1", "especial_2", "proyectil", "ulti", "caparazon",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Elias"
	d.vida_maxima = 1800.0
	d.velocidad_movimiento = 0.6  # camina lento...
	d.velocidad_ataque = 1.0      # ...pero pega rápido
	d.fuerza_salto = 14.5         # salto bajo
	d.saltos_extra = 0
	d.escala_hurtbox = Vector2(1.5, 1.13)  # ancho y musculoso
	d.color_p1 = Color(0.12, 0.2, 0.55)  # camiseta azul
	d.color_p2 = Color(0.6, 0.22, 0.2)

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: golpes cortos, pesados y rápidos
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 85.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 3, "recovery": 9,
		"hitstun": 18, "blockstun": 11, "hitstop": 7,
		"hitbox": Rect2(55, -158, 63, 28), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 170.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 4, "recovery": 16,
		"hitstun": 28, "blockstun": 18, "hitstop": 12,
		"hitbox": Rect2(55, -160, 70, 34), "empuje": 14.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 110.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 5, "active": 4, "recovery": 11,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(45, -135, 60, 47), "empuje": 8.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 200.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 5, "recovery": 18,
		"hitstun": 32, "blockstun": 20, "hitstop": 13,
		"hitbox": Rect2(45, -138, 68, 52), "empuje": 11.0, "lanza": 8.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida", "pose": "patada_baja",
		"danio": 70.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 5, "active": 3, "recovery": 11,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(40, -40, 80, 38), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Martillazo en el aire", "pose": "pina_aire",
		"danio": 85.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 5, "recovery": 9,
		"hitstun": 18, "blockstun": 11, "hitstop": 7,
		"hitbox": Rect2(35, -100, 56, 42), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Pisotón en el aire", "pose": "patada_aire",
		"danio": 110.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 6, "recovery": 10,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(40, -50, 77, 45), "empuje": 8.0,
	})

	# --- 6 a 9: agarre, especiales y ulti (siempre con texto)
	# Lo revolea por arriba y lo deja del otro lado.
	_agregar(d, {
		"id": "agarre", "nombre": "Te mando al otro lado", "pose": "agarre",
		"dialogos": ["¡Vení acá, pelotudo!"],
		"danio": 130.0, "es_agarre": true, "cruza_lado": true,
		"startup": 4, "active": 4, "recovery": 20,
		"hitstun": 36, "hitstop": 10,
		"hitbox": Rect2(25, -160, 75, 45), "empuje": 10.0, "lanza": 8.0, "temblor": true,
	})
	# Teclea en la notebook y, un momento después, le cae una factura gigante
	# desde arriba donde estaba el rival (contra los que pelean de lejos).
	_agregar(d, {
		"id": "especial_1", "nombre": "Pidió CAE desde el sistema web", "pose": "lanzar",
		"dialogos": ["¡Pidió CAE desde el sistema web!"],
		"danio": 140.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"startup": 14, "active": 1, "recovery": 22,
		"hitstun": 24, "blockstun": 14, "hitstop": 9, "empuje": 6.0, "temblor": true,
		"es_proyectil": true, "proyectil_tipo": "cae", "proyectil_espera": 40,
		"proyectil_gravedad": 0.9, "proyectil_tamano": Vector2(100, 70),
		"cooldown": 150, "medidor_al_usar": 3.0,
	})
	# Modo tortuga: se mete en el caparazón y se desliza para adelante.
	# Aguanta un golpe sin frenarse y los proyectiles lo atraviesan.
	_agregar(d, {
		"id": "especial_2", "nombre": "Modo tortuga", "pose": "embestida",
		"dialogos": ["¡Modo tortuga!"],
		"danio": 110.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO, "agachado": true,
		"startup": 10, "active": 36, "recovery": 14,
		"hitstun": 22, "blockstun": 14, "hitstop": 8,
		"hitbox": Rect2(-30, -100, 110, 100), "empuje": 12.0,
		"dash_velocidad": 13.0, "armadura": 1, "inmune_proyectiles": true,
		"anim_activo": "caparazon",
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	# Ulti: dash cortito y combo piña, piña, patada, piña casi instantáneo, con el
	# daño de sus golpes normales. Si el primero conecta, el resto entra seguro.
	_agregar(d, {
		"id": "ulti", "nombre": "Boca, Boca, Boca", "pose": "ulti",
		"dialogos": ["¡BOCA, BOCA, BOOOOCA!"],
		"danio": 0.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 10, "active": 24, "recovery": 20,
		"hitstun": 22, "blockstun": 10, "hitstop": 5,
		"secuencia": ["pina", "pina", "patada", "pina"], "intervalo_golpes": 6,
		"dash_velocidad": 6.0, "temblor": true,
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> void:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
