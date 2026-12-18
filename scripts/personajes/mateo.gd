class_name PersonajeMateo
extends RefCounted
## Mateo: flaquito de pelo largo, instagramer y tiktoker de IT. No sabe pelear:
## pega rápido y con daño medio, y hace la diferencia con los especiales.
## Con doble salto.
##
## Sprites: personajes/Mateo/sprites/<animación>.png, de Mateo2..6.jpeg. Tiras de
## 4 frames de 560x400 (pies en (280, 380), 300 px parado), menos "auto" y
## "llama", que son de 700x400.

const CARPETA := "res://personajes/Mateo/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"lanzar", "choripan", "polenta", "salpica", "ulti", "storytime", "servidor",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Mateo"
	d.vida_maxima = 1000.0
	d.velocidad_movimiento = 1.4
	d.velocidad_ataque = 1.6
	d.fuerza_salto = 17.0
	d.saltos_extra = 1  # doble salto
	d.carga_ulti = 1.4  # la barra de ulti se llena un 40% más rápido
	d.dialogo_combo = "Katana Wachin"
	d.escala_hurtbox = Vector2(0.9, 1.08)
	d.color_p1 = Color(0.16, 0.16, 0.19)  # remera
	d.color_p2 = Color(0.85, 0.15, 0.15)  # el auto

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprites.merge(CharacterData.cargar_tiras(CARPETA, ["auto", "llama"], 700, 400))
	d.sprite_pies = Vector2(280, 380)
	d.sprite_centro_proyectil = Vector2(280, 200)
	d.sprite_escala = 0.667

	# --- 1 a 5
	_agregar(d, {
		"id": "pina", "nombre": "Cachetada", "pose": "pina",
		"danio": 55.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 3, "recovery": 9,
		"hitstun": 18, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(25, -165, 87, 30), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Cachetada cargada", "pose": "pina",
		"danio": 115.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 8, "active": 5, "recovery": 24,
		"hitstun": 27, "blockstun": 17, "hitstop": 10,
		"hitbox": Rect2(25, -167, 92, 36), "empuje": 11.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada torpe", "pose": "patada",
		"danio": 75.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 7, "active": 4, "recovery": 12,
		"hitstun": 20, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(25, -128, 87, 46), "empuje": 7.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada torpe cargada", "pose": "patada",
		"danio": 135.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 12, "active": 6, "recovery": 28,
		"hitstun": 30, "blockstun": 18, "hitstop": 11,
		"hitbox": Rect2(25, -130, 93, 50), "empuje": 9.0, "lanza": 9.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Patada baja", "pose": "patada_baja",
		"danio": 55.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 6, "active": 4, "recovery": 12,
		"hitstun": 15, "blockstun": 10, "hitstop": 4,
		"hitbox": Rect2(20, -40, 90, 36), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Piña en el aire", "pose": "pina_aire",
		"danio": 55.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 7, "active": 8, "recovery": 14,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(20, -150, 100, 50), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Patada en el aire", "pose": "patada_aire",
		"danio": 70.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 8, "active": 9, "recovery": 15,
		"hitstun": 18, "blockstun": 12, "hitstop": 6,
		"hitbox": Rect2(15, -105, 105, 70), "empuje": 6.0,
	})

	# --- 6 a 9. En los textos, el que va repetido sale 2 de cada 3 veces.
	# Agarre: lo abraza, saca la selfie y lo empuja encandilado.
	var ag := _agregar(d, {
		"id": "agarre", "nombre": "Selfie", "pose": "agarre",
		"dialogos": ["¡Etiquetame!", "¡Etiquetame!", "¿Ya me seguiste en Instagram?"],
		"danio": 30.0, "es_agarre": true, "atrae": true,
		"startup": 7, "active": 5, "recovery": 34,
		"hitstun": 30, "hitstop": 4, "empuje": 0.0,
		"hitbox": Rect2(15, -165, 85, 110),
		"agarre_espera": 36, "agarre_flash": 12, "sonido_impacto": "agarre",
	})
	ag.sub_ataque = _nuevo({
		"id": "agarre", "nombre": "Selfie", "danio": 85.0, "es_agarre": true, "sin_escalado": true,
		"hitstun": 34, "hitstop": 8, "empuje": 14.0, "lanza": 7.0, "temblor": true,
		"ralentiza_frames": 45, "ralentiza_factor": 0.6,
	})
	# Especial 1: un choripán, una polenta, un choripán... ("danio" = el del choripán).
	var e1 := _agregar(d, {
		"id": "especial_1", "nombre": "Choripán y polenta", "pose": "lanzar", "anim": "lanzar",
		"dialogos": ["¡Liberen a Kristina!", "¡Liberen a Kristina!", "¿Ya me seguiste en TikTok?"],
		"danio": 100.0, "es_proyectil": true,
		"startup": 12, "active": 8, "recovery": 13,
		"cooldown": 90, "medidor_al_usar": 3.0,
	})
	e1.alterna = [
		_nuevo({
			"id": "especial_1", "nombre": "Choripán", "danio": 100.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
			"hitstun": 24, "blockstun": 14, "hitstop": 7, "empuje": 9.0,
			"es_proyectil": true, "proyectil_tipo": "recto", "proyectil_sprite": "choripan",
			"proyectil_velocidad": 12.5, "proyectil_origen": Vector2(60, -135), "proyectil_tamano": Vector2(52, 34),
		}),
		_nuevo({
			"id": "especial_1", "nombre": "Polenta", "danio": 90.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
			"hitstun": 24, "blockstun": 14, "hitstop": 7, "empuje": 5.0,
			"ralentiza_frames": 60, "ralentiza_factor": 0.55,
			"es_proyectil": true, "proyectil_tipo": "arco", "proyectil_sprite": "polenta", "proyectil_salpica": "salpica",
			"proyectil_velocidad": 8.5, "proyectil_vy": [-6.5], "proyectil_gravedad": 0.35,
			"proyectil_origen": Vector2(50, -120), "proyectil_tamano": Vector2(44, 36),
		}),
	]
	# Especial 2: el auto rojo entra de culo y escupe fuego por el caño de escape.
	_agregar(d, {
		"id": "especial_2", "nombre": "Escupefuego", "pose": "lanzar", "auto_fuego": true,
		"dialogos": ["¡Escuchá cómo suena!", "¡Escuchá cómo suena!", "¿Viste mi auto?"],
		"sin_dialogo_combo": true, "sonido": "motor",
		"danio": 35.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 22, "active": 52, "recovery": 18,
		"hitstun": 24, "blockstun": 16, "hitstop": 3, "empuje": 6.0,
		"hitbox": Rect2(45, -88, 435, 76), "hurtbox_ataque": Rect2(-70, -105, 110, 105),
		"golpes": 3, "intervalo_golpes": 10,
		"cooldown": 150, "medidor_al_usar": 3.0,
	})
	# Ulti: si entra en la historia, se corta la luz y la anécdota le pega.
	var u := _agregar(d, {
		"id": "ulti", "nombre": "Storytime", "pose": "ulti", "anim": "ulti",
		"dialogos": ["Storytime: el día que se cayó el sistema"],
		"sin_dialogo_combo": true, "danio": 300.0,
		"startup": 30, "active": 2, "recovery": 110,
		"hitbox": Rect2(0, -172, 320, 172),  # solo para que la CPU sepa hasta dónde llega
		"relato_alcance": 320.0, "relato_remate": "Parte 2 en mi perfil",
	})
	u.relato_dice = [14, 74, 136]
	u.relato_en = [62, 124, 212]  # antes del último, medio segundo de silencio
	u.relato = [
		_nuevo({"id": "ulti", "danio": 60.0, "hitstun": 40, "hitstop": 5, "empuje": 0.0, "sin_escalado": true,
			"dialogos": ["Viernes, 17:59..."], "etiqueta": "¡PUM!", "temblor": true}),
		_nuevo({"id": "ulti", "danio": 60.0, "hitstun": 40, "hitstop": 5, "empuje": 0.0, "sin_escalado": true,
			"dialogos": ["...alguien tocó producción..."], "etiqueta": "¡CRASH!", "temblor": true, "sonido_impacto": "vidrio"}),
		_nuevo({"id": "ulti", "danio": 180.0, "hitstun": 60, "hitstop": 14, "empuje": 0.0, "sin_escalado": true,
			"dialogos": ["...y no había backup"], "etiqueta": "¡PUUUM!", "temblor": true, "sonido_impacto": "derrumbe"}),
	]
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
