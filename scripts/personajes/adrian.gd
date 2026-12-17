class_name PersonajeAdrian
extends RefCounted
## Adrian: jefe final del Modo Historia (no se elige en la selección).
## Mide 1,70 (más chico que el resto), gordito. Tanque medio lento: pega entre
## lento y medio, daño entre medio y alto, mucha vida. Sin doble salto ni dash.
## Lore solo aparece en su especial 1 (ver scripts/pelea/lore.gd).
##
## Sprites: personajes/Adrian/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380), 262 px parado), de Adrian2..5.jpeg y Lore2.jpeg.
## "invocar" chasquea y señala (Q), "panzazo" (W), "frustrado" y "rafaga"
## (ulti); lore_aparece, lore_dash, lore_tira, lore_escape y sobre son de Lore.

const CARPETA := "res://personajes/Adrian/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"invocar", "panzazo", "frustrado", "rafaga",
	"lore_aparece", "lore_dash", "lore_tira", "lore_escape", "sobre",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Doris"  # así se muestra en todos lados
	d.vida_maxima = 1610.0
	d.velocidad_movimiento = 0.8
	d.velocidad_ataque = 0.8
	d.fuerza_salto = 14.0
	d.saltos_extra = 0  # sin doble salto
	d.multiplicador_danio = 1.1  # +10% de daño en todo
	d.cura_al_bloquear = 100.0
	d.escala_hurtbox = Vector2(1.4, 1.02)  # ancho y más bajo que el resto
	d.color_p1 = Color(0.95, 0.95, 0.92)  # chomba blanca
	d.color_p2 = Color(0.45, 0.3, 0.15)   # pantalón marrón

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 105.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 3, "recovery": 11,
		"hitstun": 18, "blockstun": 11, "hitstop": 7,
		"hitbox": Rect2(50, -152, 40, 26), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 160.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 8, "active": 4, "recovery": 18,
		"hitstun": 29, "blockstun": 18, "hitstop": 12,
		"hitbox": Rect2(50, -156, 52, 32), "empuje": 14.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 140.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 4, "recovery": 13,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(45, -112, 44.2, 32), "empuje": 8.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 195.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 10, "active": 5, "recovery": 20,
		"hitstun": 32, "blockstun": 20, "hitstop": 13,
		"hitbox": Rect2(45, -116, 55, 38), "empuje": 12.0, "lanza": 9.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida", "pose": "patada_baja",
		"danio": 70.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 6, "active": 3, "recovery": 12,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(45, -36, 52, 34), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Piña en el aire", "pose": "pina_aire",
		"danio": 80.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 5, "recovery": 10,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(45, -125, 50, 30), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 105.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 6, "recovery": 11,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(50, -62, 45, 36), "empuje": 7.0,
	})

	# --- 6 a 9
	# Agarre: golpe con los dos puños a la vez.
	_agregar(d, {
		"id": "agarre", "nombre": "Doble puño", "pose": "agarre",
		"dialogos": ["No funcionó"],
		"danio": 130.0, "es_agarre": true,
		"startup": 6, "active": 4, "recovery": 22,
		"hitstun": 34, "hitstop": 11,
		"hitbox": Rect2(30, -152, 62, 44), "empuje": 15.0, "lanza": 8.0, "temblor": true,
	})
	# Especial 1: invoca a Lore. Adrian chasquea y señala; Lore hace el dash
	# (daño y caja de acá) y tira los 3 sobres (sub_ataque).
	var e1 := _agregar(d, {
		"id": "especial_1", "nombre": "Llegó el sobre", "pose": "lanzar", "anim": "invocar",
		"invoca": "lore",
		"danio": 200.0, "chip": 0.15, "nivel": AttackData.Nivel.MEDIO,
		"startup": 16, "active": 2, "recovery": 18,
		"hitstun": 60, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(15, -140, 60, 140), "empuje": 5.0, "lanza": 15.0,
		"cooldown": 540, "medidor_al_usar": 3.0,
	})
	e1.sub_ataque = _nuevo({
		"id": "sobre", "nombre": "Sobre", "pose": "lanzar",
		"danio": 80.0, "chip": 0.15, "nivel": AttackData.Nivel.ALTO,
		"hitstun": 16, "blockstun": 9, "hitstop": 5, "empuje": 5.0,
		"es_proyectil": true, "proyectil_sprite": "sobre",
		"proyectil_origen": Vector2(60, -115), "proyectil_tamano": Vector2(46, 30),
	})
	# Especial 2: panzazo con un medio dash; en el impacto la panza crece.
	_agregar(d, {
		"id": "especial_2", "nombre": "Panzazo", "pose": "embestida", "anim": "panzazo",
		"danio": 199.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 14, "active": 8, "recovery": 16,
		"hitstun": 26, "blockstun": 14, "hitstop": 10,
		"hitbox": Rect2(25, -135, 72, 105), "empuje": 16.0, "temblor": true,
		"dash_velocidad": 9.0, "corta_al_pegar": true,
		"cooldown": 120, "medidor_al_usar": 3.0,  # 33% menos
	})
	# Ulti: "No funcionó". Ráfaga de piñas propia y, mientras tanto, salen
	# volando cortos los carteles Sincro, Actualizador y SQL (2 de cada uno).
	var u := _agregar(d, {
		"id": "ulti", "nombre": "No funcionó", "pose": "ulti",
		"dialogos": ["Tomá esto"],
		"anim": "frustrado", "anim_activo": "rafaga", "anim_recuperacion": "idle",
		"danio": 18.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 24, "active": 60, "recovery": 16,
		"hitstun": 14, "blockstun": 8, "hitstop": 3,
		"hitbox": Rect2(40, -165, 62, 85), "empuje": 1.5,
		"golpes": 10, "intervalo_golpes": 6,
		"carteles": ["Sincro", "Actualizador", "SQL", "Sincro", "Actualizador", "SQL"],
		"intervalo_carteles": 10, "cartel_vida": 26,
	})
	u.sub_ataque = _nuevo({
		"id": "ulti", "nombre": "Cartel", "pose": "lanzar",
		"danio": 20.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"hitstun": 14, "blockstun": 8, "hitstop": 3, "empuje": 2.0,
		"es_proyectil": true, "proyectil_velocidad": 9.0,
		"proyectil_origen": Vector2(70, -140), "proyectil_tamano": Vector2(100, 36),
	})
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
