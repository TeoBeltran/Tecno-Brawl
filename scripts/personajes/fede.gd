class_name PersonajeFede
extends RefCounted
## Fede: le encanta la Monster, juega a la PC y va al gimnasio. Pelado, flaco
## pero musculoso. Rápido y pega fuerte: agresivo de media distancia, golpes
## con un poco más de alcance (brazos largos), cargadas pesadas. Doble salto y
## mini dash con doble toque.
## Stats (hoja Stats): Defensa 5 · Ataque 7 · Vel Golpe 7 · Vel Mov 6 ·
## Rango Golpe 6 · Rango Esp 6.
##
## Sprites: personajes/Fede/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380)), de Fede2..6.jpeg. "peluca" es ponerse la
## peluca y dispararla, "peluca_vuela" el proyectil, "rush" tomar la lata,
## "rush_dash" salir disparado, "rush_fin" frenar y "estela" la estela verde.
## De Fede6.jpeg: "ulti_monster" (latas, tomar, cargar, lanzar) y
## "rasenshuriken" el proyectil de la ulti.

const CARPETA := "res://personajes/Fede/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"peluca", "peluca_vuela", "rush", "rush_dash", "rush_fin", "estela",
	"ulti_monster", "rasenshuriken",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Fede"
	d.vida_maxima = 1000.0
	d.velocidad_movimiento = 1.2
	d.velocidad_ataque = 1.4
	d.fuerza_salto = 16.5
	d.saltos_extra = 1  # doble salto
	d.dash_doble_toque = 11.0  # mini dash tocando dos veces ← o → (~90 px)
	d.escala_hurtbox = Vector2(1.05, 1.13)
	d.color_p1 = Color(0.15, 0.15, 0.15)
	d.color_p2 = Color(0.45, 0.85, 0.2)

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: golpes con un poco más de alcance (~135 px); cargadas pesadas
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 75.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 3, "recovery": 10,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(60, -158, 75, 26), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 155.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 10, "active": 4, "recovery": 20,  # pesada: más lenta
		"hitstun": 30, "blockstun": 18, "hitstop": 13,
		"hitbox": Rect2(60, -162, 82, 34), "empuje": 14.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 105.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 4, "recovery": 12,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(55, -143, 80, 30), "empuje": 7.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 200.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 11, "active": 5, "recovery": 22,  # pesada: más lenta
		"hitstun": 33, "blockstun": 20, "hitstop": 14,
		"hitbox": Rect2(55, -147, 88, 38), "empuje": 12.0, "lanza": 9.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida", "pose": "patada_baja",
		"danio": 65.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 5, "active": 3, "recovery": 11,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(45, -40, 75, 38), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Piña en el aire", "pose": "pina_aire",
		"danio": 75.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 5, "recovery": 9,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(40, -110, 60, 32), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 105.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 6, "recovery": 10,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(55, -42, 70, 40), "empuje": 7.0,
	})

	# --- 6 a 9
	_agregar(d, {
		"id": "agarre", "nombre": "Agarre", "pose": "agarre",
		"dialogos": ["¿Cuánto levantás?", "Vení que te hago una serie."],
		"danio": 120.0, "es_agarre": true,
		"startup": 5, "active": 4, "recovery": 22,
		"hitstun": 34, "hitstop": 10,
		"hitbox": Rect2(25, -170, 80, 50), "empuje": 14.0, "lanza": 9.0, "temblor": true,
	})
	# La peluca: se la pone, grita y la dispara. Va girando recta a velocidad
	# media y empuja fuerte al rival. Cooldown medio.
	_agregar(d, {
		"id": "especial_1", "nombre": "La peluca", "pose": "lanzar", "anim": "peluca",
		"dialogos": ["¡SOPLA, HIJO DE PERRA!"],
		"danio": 100.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"startup": 16, "active": 6, "recovery": 16,
		"hitstun": 26, "blockstun": 14, "hitstop": 9,
		"empuje": 22.0, "lanza": 6.0, "temblor": true,  # mucho knockback
		"es_proyectil": true, "proyectil_velocidad": 8.0, "proyectil_sprite": "peluca_vuela",
		"proyectil_origen": Vector2(110, -135), "proyectil_tamano": Vector2(64, 56),
		"cooldown": 210, "medidor_al_usar": 3.0,
	})
	# Monster Rush: se toma la lata y sale disparado (~220 px), con estela verde.
	_agregar(d, {
		"id": "especial_2", "nombre": "Monster Rush", "pose": "embestida",
		"dialogos": ["¡MONSTER RUSH!"],
		"anim": "rush", "anim_activo": "rush_dash", "anim_recuperacion": "rush_fin",
		"estela": "estela",
		"danio": 110.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 18, "active": 12, "recovery": 14,
		"hitstun": 24, "blockstun": 14, "hitstop": 9,
		"hitbox": Rect2(20, -150, 75, 150), "empuje": 12.0, "temblor": true,
		"dash_velocidad": 12.1, "corta_al_pegar": true,
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	# Ulti: saca una Monster blanca y una rosa, se las toma, carga el
	# rasenshuriken con el logo de Monster y lo lanza recto (Fede6).
	_agregar(d, {
		"id": "ulti", "nombre": "Rasenshuriken Monster", "pose": "ulti",
		"dialogos": ["¡Seré el próximo Hokage de Tortuguitas!"],
		"anim": "ulti_monster", "anim_prepara_en_3": true,
		"danio": 240.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 63, "active": 4, "recovery": 30,
		"hitstun": 40, "blockstun": 20, "hitstop": 14,
		"empuje": 18.0, "lanza": 10.0, "temblor": true,
		"es_proyectil": true, "proyectil_velocidad": 11.0, "proyectil_sprite": "rasenshuriken",
		"proyectil_origen": Vector2(125, -140), "proyectil_tamano": Vector2(120, 120),
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> AttackData:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
	return a
