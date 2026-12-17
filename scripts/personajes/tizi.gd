class_name PersonajeTizi
extends RefCounted
## Tizi: el más flaco de todos. Remera, short y chanclas. Golpes genéricos
## (los textos de los golpes se definen después). Doble salto y una zona de
## golpe 20% más angosta que el resto.
## Stats (hoja Stats): Defensa 4 · Ataque 5 · Vel Golpe 7 · Vel Mov 6 ·
## Rango Golpe 5 · Rango Esp 8.
##
## Sprites: personajes/Tizi/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380)), de Tizi2..5.jpeg. Las que todavía no están
## (agarre, daño, KO, victoria y especiales) usan otra tira de respaldo. "auto" es el especial 1, "chancla" tirar la chancla,
## "chancla_vuela" y "biblia" los proyectiles y "ulti" la transformación.
## Sprites de traje (transformado): personajes/Tizi/sprites_traje/ (se suman
## después; mientras tanto usa los normales con tinte dorado).

const CARPETA := "res://personajes/Tizi/sprites/"
const CARPETA_TRAJE := "res://personajes/Tizi/sprites_traje/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"auto", "auto_andando", "chancla", "chancla_vuela", "biblia", "ulti",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Tizi"
	d.vida_maxima = 1200.0
	d.cura_por_golpe_transformado = 0.25  # en la ulti, sus golpes lo curan el 25%
	d.dialogo_combo = "Esto es por Boog"  # al meter 3 golpes seguidos
	d.velocidad_movimiento = 1.6
	d.velocidad_ataque = 1.6
	d.fuerza_salto = 17.0
	d.saltos_extra = 1  # doble salto
	d.dash_doble_toque = 11.0  # mini dash tocando dos veces ← o → (~90 px)
	d.carga_ulti = 2.0  # la barra de ulti se llena con la mitad
	d.escala_anim = {"auto": 2.0, "auto_andando": 2.0}  # el auto a tamaño real
	d.escala_hurtbox = Vector2(0.8, 1.13)  # 20% más angosto, por flaco
	d.color_p1 = Color(0.35, 0.65, 0.95)
	d.color_p2 = Color(0.95, 0.55, 0.2)

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprites_transformado = CharacterData.cargar_tiras(CARPETA_TRAJE, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: golpes genéricos (alcance normal, ~112 px)
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 60.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 3, "recovery": 10,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(55, -153, 52, 22), "empuje": 4.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 120.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 4, "recovery": 18,
		"hitstun": 26, "blockstun": 16, "hitstop": 10,
		"hitbox": Rect2(55, -156, 58, 28), "empuje": 11.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 85.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 7, "active": 4, "recovery": 13,
		"hitstun": 18, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(50, -138, 67, 34), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 160.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 8, "active": 5, "recovery": 22,
		"hitstun": 30, "blockstun": 18, "hitstop": 11,
		"hitbox": Rect2(50, -141, 73, 40), "empuje": 9.0, "lanza": 9.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida", "pose": "patada_baja",
		"danio": 50.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 6, "active": 3, "recovery": 12,
		"hitstun": 15, "blockstun": 10, "hitstop": 4,
		"hitbox": Rect2(45, -80, 74, 30), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Piña en el aire", "pose": "pina_aire",
		"danio": 60.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 5, "recovery": 9,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(40, -138, 65, 26), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 85.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 6, "recovery": 10,
		"hitstun": 18, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(50, -58, 75, 38), "empuje": 6.0,
	})

	# --- 6 a 9 (los textos se definen después)
	_agregar(d, {
		"id": "agarre", "nombre": "Agarre", "pose": "agarre",
		"danio": 110.0, "es_agarre": true,
		"startup": 5, "active": 3, "recovery": 24,
		"hitstun": 34, "hitstop": 8,
		"hitbox": Rect2(15, -150, 65, 100), "empuje": 13.0, "lanza": 9.0, "temblor": true,
	})
	# El auto: se sube a un auto y cruza media pantalla (~640 px de alcance).
	# Poco daño, pero deja al rival al 70% de velocidad por 4 s. Cooldown 7 s.
	var auto := _agregar(d, {
		"id": "especial_1", "nombre": "El auto", "pose": "embestida", "anim": "auto",
		"dialogos": ["Uy re choqué lpm"],
		# Preparación: se sube al auto ("auto"); activo: el auto andando en loop
		# ("auto_andando"); recuperación: se baja (la tira "auto" al revés).
		"anim_activo": "auto_andando",
		"danio": 45.0, "chip": 0.15, "nivel": AttackData.Nivel.MEDIO,
		"startup": 10, "active": 40, "recovery": 18,
		"hitstun": 22, "blockstun": 14, "hitstop": 8,
		# El auto (dibujado a x2): pega con la trompa y el cuerpo que se puede
		# golpear es todo el auto.
		"hitbox": Rect2(150, -170, 120, 170), "hurtbox_ataque": Rect2(-260, -230, 520, 230),
		"empuje": 10.0,
		"dash_velocidad": 8.74, "corta_al_pegar": true,  # ~350 px de recorrido + el auto
		"ralentiza_frames": 240, "ralentiza_factor": 0.7,
		"cooldown": 420, "medidor_al_usar": 3.0,
	})
	# Chancletazo: tira la chancla, recta, hasta que sale de la pantalla.
	var chancla := _agregar(d, {
		"id": "especial_2", "nombre": "Chancletazo", "pose": "lanzar", "anim": "chancla", "anim_respaldo": "punch",
		"dialogos": ["Con esta me pega mi vieja"],
		"danio": 90.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"startup": 12, "active": 4, "recovery": 18,
		"hitstun": 22, "blockstun": 12, "hitstop": 8, "empuje": 7.0,
		"es_proyectil": true, "proyectil_tipo": "recto", "proyectil_sprite": "chancla_vuela",
		"proyectil_velocidad": 11.6,
		"proyectil_origen": Vector2(70, -130), "proyectil_tamano": Vector2(40, 30),
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	# Ulti: "Modo Super Pachoncito: ACTIVADO". Aura dorada y de traje: recupera
	# 300 de vida y por 10 s de pelea va más rápido, el auto pega más y la
	# chancla pasa a ser una biblia. Al activarla se reinician los cooldowns.
	_agregar(d, {
		"id": "ulti", "nombre": "Modo Super Pachoncito", "pose": "ulti", "no_cancelable": true, "anim": "ulti", "anim_respaldo": "idle",
		"dialogos": ["¡Modo Super Pachoncito: ACTIVADO!"],
		# Al activarla acerca al rival si está adelante en un área del ancho de
		# su auto (~240 px): no le hace daño, solo lo trae al lado.
		"danio": 0.0, "hitbox": Rect2(20, -170, 240, 170), "atrae": true, "no_bloqueable": true,
		"hitstun": 20, "empuje": 0.0,
		"startup": 40, "active": 1, "recovery": 20,
		"transforma": true,
	})
	d.transformacion_frames = 600       # 10 s de pelea
	d.transformacion_vel = 0.2          # +1 en Vel Golpe y Vel Mov
	d.transformacion_cura = 0.0  # ya no se cura al transformarse (solo el 25% de lo que pega)

	# Ataques que cambian mientras está transformado.
	var auto_t := auto.duplicate() as AttackData
	auto_t.danio = 120.0               # 75 más
	auto_t.ralentiza_frames = 300      # el slow dura 1 s más
	d.ataques_transformado["especial_1"] = auto_t
	var biblia := chancla.duplicate() as AttackData
	biblia.nombre = "Biblia"
	biblia.dialogos = ["Ahora vendo Biblias"]
	biblia.danio = 35.0
	biblia.proyectil_tipo = "recto"
	biblia.proyectil_sprite = "biblia"
	biblia.proyectil_velocidad = 16.0
	biblia.proyectil_vy = []
	biblia.proyectil_gravedad = 0.0
	biblia.proyectil_alcance = 0.0
	d.ataques_transformado["especial_2"] = biblia
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> AttackData:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
	return a
