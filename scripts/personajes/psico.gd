class_name PersonajePsico
extends RefCounted
## El Psico: el más alto de todos (~1,90), era psicólogo y se pasó a soporte IT.
## Saco de vestir, pantalón de Independiente y zapatillas. Sin doble salto.
## Sprite un 10% más alto que el resto (321 px parado) y cuerpo más grande.
##
## Sprites: personajes/Psico/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380)), de Psico2..5.jpeg. "gas_pose" es tirar el gas
## y "gas" la nube; "frio" sacar el control y "aire" el aire que sopla;
## "ulti" la pose de la ulti y "aire_cae" los aires que caen.

const CARPETA := "res://personajes/Psico/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"gas_pose", "gas", "frio", "aire", "ulti", "aire_cae",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "El Psico"
	d.vida_maxima = 1400.0
	d.velocidad_movimiento = 1.2
	d.velocidad_ataque = 1.0
	d.fuerza_salto = 16.0
	d.saltos_extra = 0
	d.multiplicador_danio = 1.1  # +10% de daño en todo
	d.dash_doble_toque = 11.0  # mini dash tocando dos veces ← o →
	d.escala_hurtbox = Vector2(1.05, 1.24)  # el más alto
	d.color_p1 = Color(0.12, 0.13, 0.2)   # saco azul oscuro
	d.color_p2 = Color(0.7, 0.1, 0.12)    # pantalón rojo

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 82.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 3, "recovery": 11,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(60, -178, 68, 26), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 140.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 8, "active": 4, "recovery": 18,
		"hitstun": 28, "blockstun": 17, "hitstop": 12,
		"hitbox": Rect2(60, -182, 48, 32), "empuje": 13.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 112.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 4, "recovery": 13,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(55, -132, 85.8, 34), "empuje": 8.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 185.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 10, "active": 5, "recovery": 20,
		"hitstun": 31, "blockstun": 19, "hitstop": 13,
		"hitbox": Rect2(55, -136, 62, 40), "empuje": 12.0, "lanza": 9.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida", "pose": "patada_baja",
		"danio": 65.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 6, "active": 3, "recovery": 12,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(55, -50, 58, 36), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Piña en el aire", "pose": "pina_aire",
		"danio": 70.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 5, "recovery": 10,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(45, -132, 45, 30), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 95.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 6, "recovery": 11,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(55, -72, 55, 36), "empuje": 7.0,
	})

	# --- 6 a 9
	_agregar(d, {
		"id": "agarre", "nombre": "Agarre", "pose": "agarre",
		"dialogos": ["Gordiii"],
		"danio": 110.0, "es_agarre": true,
		"startup": 6, "active": 4, "recovery": 22,
		"hitstun": 32, "hitstop": 10,
		"hitbox": Rect2(30, -178, 62, 50), "empuje": 14.0, "lanza": 8.0, "temblor": true,
	})
	# Gas: primero sale la nube y después la frase. La nube lo sigue 10 s y
	# saca 20 por cada segundo que el rival está adentro. La recarga de 6 s
	# arranca cuando se termina el gas (10 s + 6 s desde que lo tira).
	_agregar(d, {
		"id": "especial_1", "nombre": "Gas", "pose": "lanzar", "anim": "gas_pose",
		"dialogos": ["¿Quién se cagó? Yo no fui"], "dialogo_al_activar": true,
		"danio": 20.0, "gas_frames": 600, "gas_danio": 20.0,
		"startup": 14, "active": 2, "recovery": 14,
		"hitbox": Rect2(-133, -230, 266, 230),
		"cooldown": 960, "medidor_al_usar": 3.0,
	})
	# Modo Frío: saca el control, pone un aire adelante y el viento empuja fuerte.
	_agregar(d, {
		"id": "especial_2", "nombre": "Modo Frío", "pose": "lanzar", "anim": "frio",
		"dialogos": ["Lo pongo en 16°"],
		"danio": 122.0, "chip": 0.15, "nivel": AttackData.Nivel.MEDIO,
		"startup": 16, "active": 2, "recovery": 20,
		"hitstun": 22, "blockstun": 12, "hitstop": 8,
		"empuje": 26.0, "lanza": 4.0, "temblor": true,
		"es_proyectil": true, "proyectil_tipo": "fijo", "proyectil_sprite": "aire",
		# El aire se dibuja de 120 a 387 px adelante; el viento empuja desde 43
		# hasta 387 (la caja va corrida hacia él con proyectil_caja_offset).
		"proyectil_origen": Vector2(253, -140), "proyectil_tamano": Vector2(344, 150),
		"proyectil_caja_offset": Vector2(-38, 0),
		"proyectil_vida": 40, "proyectil_alcance": 387.0,
		"cooldown": 240, "medidor_al_usar": 3.0,
	})
	# Ulti: aparecen 3 aires arriba del rival, que queda lento (-33%) y a los
	# 2,5 s caen. Entre los 3 pegan una sola vez.
	_agregar(d, {
		"id": "ulti", "nombre": "Aires", "pose": "ulti", "anim": "ulti",
		"dialogos": ["Sí, tengo más aires"],
		"danio": 250.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 16, "active": 2, "recovery": 20,
		"hitstun": 36, "blockstun": 18, "hitstop": 14,
		"empuje": 8.0, "lanza": 8.0, "temblor": true,
		"es_proyectil": true, "proyectil_tipo": "cae", "proyectil_sprite": "aire_cae",
		"proyectil_cantidad": 3, "proyectil_separacion": 180.0, "proyectil_espera": 150,
		"proyectil_gravedad": 0.8, "proyectil_tamano": Vector2(150, 80),
		"proyectil_un_golpe": true, "proyectil_visible_esperando": true,
		"ralentiza_al_usar": true, "ralentiza_frames": 150, "ralentiza_factor": 0.67,
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> AttackData:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
	return a
