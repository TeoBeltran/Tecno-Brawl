class_name PersonajeFranco
extends RefCounted
## Franco: ex instalador y jefe de soporte, rockero. Pelea de lejos (zoner):
## todos sus golpes son con la guitarra (más alcance), tira notas musicales,
## ralentiza con la cámara y tiene doble salto.
## Stats que da (1-10): Defensa 5 · Ataque 5 · Velocidad 5 · Rango 7.
##
## Sprites: personajes/Franco/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380)), sacadas de Franco2..5.jpeg. "proyectil" es la
## nota musical y "rayo" el pedazo de rayo que se repite a lo largo de la ulti.
## Las hitboxes están medidas sobre los dibujos (a escala 0.667).

const CARPETA := "res://personajes/Franco/sprites/"
## Skins: carpeta de sprites de cada una (0 = la normal, 1 = FrancoB). Solo cambia
## el dibujo; ataques, stats y textos son los mismos.
const SKINS := ["res://personajes/Franco/sprites/", "res://personajes/FrancoB/sprites/"]
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"especial_1", "especial_2", "proyectil", "ulti", "rayo",
]


static func crear(skin := 0) -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Franco"
	d.vida_maxima = 1000.0
	d.velocidad_movimiento = 1.4
	d.velocidad_ataque = 1.0
	d.fuerza_salto = 17.0
	d.saltos_extra = 1  # doble salto
	d.multiplicador_danio = 1.1  # +10% de daño en todo
	d.dash_doble_toque = 11.0  # mini dash tocando dos veces ← o →
	d.escala_hurtbox = Vector2(1.1, 1.2)  # un poco más alto que el Genérico (galera incluida)
	d.color_p1 = Color(0.2, 0.2, 0.24)  # ropa negra
	d.color_p2 = Color(0.55, 0.2, 0.25)

	d.sprites = CharacterData.cargar_tiras(SKINS[clampi(skin, 0, SKINS.size() - 1)], ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: golpes básicos, todos con la guitarra (más alcance, menos daño)
	_agregar(d, {
		"id": "pina", "nombre": "Guitarrazo", "pose": "pina",
		"danio": 65.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 3, "recovery": 12,
		"hitstun": 16, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(55, -160, 106, 48), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Guitarrazo cargado", "pose": "pina",
		"danio": 130.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 7, "active": 4, "recovery": 20,
		"hitstun": 26, "blockstun": 16, "hitstop": 11,
		"hitbox": Rect2(55, -163, 116, 54), "empuje": 12.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Estocada de guitarra", "pose": "patada",
		"danio": 80.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 8, "active": 4, "recovery": 14,
		"hitstun": 18, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(50, -142, 104, 28), "empuje": 8.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Estocada cargada", "pose": "patada",
		"danio": 150.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 9, "active": 5, "recovery": 22,
		"hitstun": 30, "blockstun": 18, "hitstop": 11,
		"hitbox": Rect2(50, -145, 114, 34), "empuje": 10.0, "lanza": 8.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida de guitarra", "pose": "patada_baja",
		"danio": 55.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 7, "active": 3, "recovery": 14,
		"hitstun": 15, "blockstun": 10, "hitstop": 4,
		"hitbox": Rect2(40, -78, 76, 30), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Guitarrazo en el aire", "pose": "pina_aire",
		"danio": 65.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 5, "recovery": 10,
		"hitstun": 16, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(40, -80, 73, 55), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Estocada en el aire", "pose": "patada_aire",
		"danio": 80.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 6, "recovery": 10,
		"hitstun": 18, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(40, -70, 69, 32), "empuje": 8.0,
	})

	# --- 6 a 9: agarre, especiales y ulti (siempre con texto)
	_agregar(d, {
		"id": "agarre", "nombre": "Agarre", "pose": "agarre",
		"dialogos": ["¡Yo fui el mejor implementador!"],
		"danio": 120.0, "es_agarre": true,
		"startup": 5, "active": 3, "recovery": 24,
		"hitstun": 36, "hitstop": 8,
		"hitbox": Rect2(25, -165, 90, 60), "empuje": 13.0, "lanza": 10.0, "temblor": true,
	})
	_agregar(d, {
		"id": "especial_1", "nombre": "Riff de guitarra", "pose": "lanzar",
		"dialogos": ["¡Riff de guitarra!"],
		"danio": 90.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 12, "active": 1, "recovery": 20,
		"hitstun": 18, "blockstun": 12, "hitstop": 6, "empuje": 6.0,
		"es_proyectil": true, "proyectil_velocidad": 8.0, "proyectil_radio": 20.0,
		"proyectil_origen": Vector2(85, -150),
		"cooldown": 120, "medidor_al_usar": 3.0,
	})
	# La cámara: rango medio (más lejos que un golpe, más cerca que la nota).
	# Si pega, el rival queda a la mitad de velocidad 3 segundos.
	_agregar(d, {
		"id": "especial_2", "nombre": "La cámara", "pose": "lanzar",
		"dialogos": ["¡Sonreí!"], "sonido": "camara",
		"danio": 45.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 12, "active": 4, "recovery": 20,
		"hitstun": 20, "blockstun": 10, "hitstop": 8,
		"hitbox": Rect2(50, -200, 300, 110), "empuje": 3.0,
		"ralentiza_frames": 180, "ralentiza_factor": 0.5,
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	# Ulti: dice la frase, carga 1 segundo y sale el rayo de punta a punta.
	_agregar(d, {
		"id": "ulti", "nombre": "¡Néstor está vivo!", "pose": "ulti", "no_cancelable": true,
		"dialogos": ["¡NÉSTOR ESTÁ VIVOOO!"],
		"danio": 50.0, "chip": 0.25, "nivel": AttackData.Nivel.MEDIO,
		"startup": 60, "active": 24, "recovery": 26,
		"hitstun": 22, "blockstun": 10, "hitstop": 3,
		# A la altura de la cabeza: no se bloquea, se esquiva saltando o agachándose.
		"hitbox": Rect2(105, -165, 1400, 30), "empuje": 2.0,
		"golpes": 6, "intervalo_golpes": 4, "es_rayo": true, "temblor": true,
		"no_bloqueable": true,
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> void:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
