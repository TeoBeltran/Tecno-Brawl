class_name PersonajeIncreible
extends RefCounted
## Mr. Increíble: programador y analista de bases de datos senior. Pega con cosas
## de una PC de los 90 (mouse, teclado y monitor de tubo). Bloquea con un sánguche
## de milanesa de Tío Bigote: si le pegan cuerpo a cuerpo se lo come, se cura 50 y
## empuja al rival (como mucho una vez por segundo). Sin doble salto ni mini dash.
##
## Sprites: personajes/MrInceible/sprites/<animación>.png (tiras de 4 frames de
## 640x400, pies en (320, 380), 300 px parado), de Increible2..5.jpeg. Son más
## anchas que las de los demás para que entre el cable del mouse.
## "mordisco" (bloqueo), "monitor" (cargados), "join" (Q), "rollback" (W), "ulti".
## Las columnas del JOIN y la zona de la ulti se dibujan por código.

const CARPETA := "res://personajes/MrInceible/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"mordisco", "monitor", "join", "rollback", "ulti",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Mr. Increíble"
	d.vida_maxima = 1200.0
	d.velocidad_movimiento = 0.8
	d.velocidad_ataque = 1.0
	d.fuerza_salto = 15.0
	d.saltos_extra = 0  # sin doble salto
	# Bloqueo: el mordisco.
	d.empuja_al_bloquear = true
	d.contra_empuje = 13.0
	d.contra_cada = 60
	d.contra_solo_cuerpo = true
	d.contra_dialogo = "Así no se puede hablar"
	d.contra_anim = "mordisco"
	d.contra_cura = 50.0
	d.dialogo_combo = "Te falta un índice"
	d.dialogo_golpe = "¿Ya profileaste?"
	d.dialogo_golpe_chance = 0.15
	d.dialogo_golpe_cada = 300
	d.escala_hurtbox = Vector2(1.3, 1.08)
	d.color_p1 = Color(0.95, 0.95, 0.95)  # chomba
	d.color_p2 = Color(1.0, 0.5, 0.1)  # letras naranjas

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 640, 400)
	d.sprite_pies = Vector2(320, 380)
	d.sprite_escala = 0.667

	# --- 1 a 5: la piña es el mouse (latigazo) y la patada, el teclado
	_agregar(d, {
		"id": "pina", "nombre": "Latigazo con el mouse", "pose": "pina",
		"danio": 70.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 4, "recovery": 12,
		"hitstun": 18, "blockstun": 11, "hitstop": 5,
		"hitbox": Rect2(40, -152, 145, 28), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Tecladazo", "pose": "patada",
		"danio": 100.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 8, "active": 4, "recovery": 14,
		"hitstun": 21, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(35, -165, 93, 60), "empuje": 8.0,
	})
	for id: String in ["pina_cargada", "patada_cargada"]:
		_agregar(d, {
			"id": id, "nombre": "Monitor de tubo", "pose": "patada", "anim": "monitor",
			"danio": 145.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
			"startup": 10, "active": 5, "recovery": 20,
			"hitstun": 31, "blockstun": 20, "hitstop": 12,
			"hitbox": Rect2(30, -175, 110, 130), "empuje": 12.0, "lanza": 8.0, "temblor": true,
		})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Latigazo bajo", "pose": "patada_baja",
		"danio": 55.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 7, "active": 4, "recovery": 14,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(40, -48, 140, 34), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Latigazo en el aire", "pose": "pina_aire",
		"danio": 65.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 6, "recovery": 11,
		"hitstun": 17, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(40, -100, 140, 85), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Tecladazo en el aire", "pose": "patada_aire",
		"danio": 85.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 7, "active": 6, "recovery": 12,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(25, -125, 95, 90), "empuje": 7.0,
	})

	# --- 6 a 9
	# Agarre: en realidad es un empujón fuerte (no se bloquea).
	_agregar(d, {
		"id": "agarre", "nombre": "Empujón", "pose": "agarre",
		"dialogos": ["Volvé cuando estés más tranquilo"],
		"danio": 90.0, "es_agarre": true,
		"startup": 6, "active": 4, "recovery": 22,
		"hitstun": 34, "hitstop": 9,
		"hitbox": Rect2(30, -160, 70, 70), "empuje": 18.0, "lanza": 6.0, "temblor": true,
	})
	# Especial 1: JOIN. "danio" es la suma de los dos impactos (para la stat).
	var e1 := _agregar(d, {
		"id": "especial_1", "nombre": "JOIN", "pose": "lanzar", "anim": "join",
		"dialogos": ["¡LEFT JOIN!", "¡RIGHT JOIN!"], "dialogo_segun_lado": true,
		"danio": 125.0, "es_proyectil": true, "proyectil_alcance": 560.0,
		"startup": 14, "active": 6, "recovery": 18,
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	e1.join = [
		_nuevo({
			"id": "join_1", "nombre": "JOIN", "danio": 80.0, "nivel": AttackData.Nivel.MEDIO,
			"hitstun": 34, "blockstun": 14, "hitstop": 7, "empuje": 11.0, "sin_escalado": true,
			"es_proyectil": true, "proyectil_tipo": "join", "proyectil_sigue": true,
			"proyectil_velocidad": 13.0, "proyectil_origen": Vector2(65, -45), "proyectil_tamano": Vector2(44, 90),
		}),
		_nuevo({
			"id": "join_2", "nombre": "JOIN", "danio": 45.0, "nivel": AttackData.Nivel.MEDIO,
			"hitstun": 26, "hitstop": 10, "empuje": 2.0, "sin_escalado": true, "temblor": true,
			"es_proyectil": true, "proyectil_tipo": "join_fija",
			"proyectil_velocidad": 0.0, "proyectil_origen": Vector2(0, -45), "proyectil_tamano": Vector2(44, 90),
		}),
	]
	# Especial 2: dash hacia atrás, toca el teclado y recupera el daño reciente.
	_agregar(d, {
		"id": "especial_2", "nombre": "Rollback", "pose": "lanzar", "anim": "rollback",
		"dialogos": ["Hagamos un rollback"],
		"danio": 40.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 3, "active": 16, "recovery": 26,
		"hitstun": 24, "blockstun": 14, "hitstop": 5,
		"hitbox": Rect2(15, -165, 95, 130), "empuje": 13.0,
		"dash_velocidad": -13.0, "rollback_frames": 180, "rollback_tope": 150.0,
		"cooldown": 480, "medidor_al_usar": 3.0,
	})
	# Ulti: marca la zona donde está el rival y, un segundo después, borra todo.
	_agregar(d, {
		"id": "ulti", "nombre": "DELETE sin WHERE", "pose": "ulti", "anim": "ulti",
		"dialogo_activo": "Uh... me olvidé el WHERE",
		"danio": 300.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 60, "active": 22, "recovery": 34,
		"hitstun": 40, "hitstop": 14, "empuje": 6.0, "lanza": 11.0, "temblor": true,
		"hitbox": Rect2(), "zona_ancho": 250.0,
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
