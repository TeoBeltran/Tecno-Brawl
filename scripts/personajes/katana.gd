class_name PersonajeKatana
extends RefCounted
## Katana: hace muay thai y es muy bueno con el IT. Pelado al ras, katana en la
## cintura que solo desenvaina en el estoque y en la ulti. El más completo.
## Stats que da (1-10): Defensa 6 · Ataque 7 · Velocidad 7 · Rango 5.
##
## Sprites: personajes/Katana/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380)), sacadas de Katana2..5.jpeg.
## Las hitboxes están medidas sobre los dibujos (a escala 0.667).

const CARPETA := "res://personajes/Katana/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"especial_1", "especial_2", "ulti", "lanzar_empanadas", "empanadas",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Katana"
	d.vida_maxima = 1200.0
	d.velocidad_movimiento = 1.0
	d.velocidad_ataque = 1.4
	d.fuerza_salto = 16.5
	d.saltos_extra = 1  # doble salto
	d.dash_doble_toque = 11.0  # mini dash tocando dos veces ← o →
	d.escala_hurtbox = Vector2(1.0, 1.13)
	d.color_p1 = Color(0.12, 0.12, 0.14)
	d.color_p2 = Color(0.7, 0.15, 0.15)

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: muay thai
	_agregar(d, {
		"id": "pina", "nombre": "Jab y cross", "pose": "pina",
		"danio": 75.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 3, "recovery": 9,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(55, -162, 59, 26), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Codazo", "pose": "pina",
		"danio": 140.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 4, "recovery": 15,
		"hitstun": 27, "blockstun": 17, "hitstop": 11,
		"hitbox": Rect2(55, -165, 65, 32), "empuje": 13.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Teep", "pose": "patada",
		"danio": 95.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 4, "recovery": 12,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(45, -148, 65, 38), "empuje": 11.0,  # la patada frontal empuja
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada circular", "pose": "patada",
		"danio": 165.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 7, "active": 5, "recovery": 18,
		"hitstun": 30, "blockstun": 19, "hitstop": 12,
		"hitbox": Rect2(45, -150, 71, 44), "empuje": 12.0, "lanza": 8.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Low kick", "pose": "patada_baja",
		"danio": 55.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 5, "active": 3, "recovery": 10,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(45, -90, 64, 40), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Codazo en el aire", "pose": "pina_aire",
		"danio": 75.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 5, "recovery": 9,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(30, -158, 45, 35), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Rodillazo volador", "pose": "patada_aire",
		"danio": 95.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 6, "recovery": 10,
		"hitstun": 20, "blockstun": 12, "hitstop": 8,
		"hitbox": Rect2(25, -122, 40, 40), "empuje": 8.0,
	})

	# --- 6 a 9: agarre, especiales y ulti (siempre con texto)
	# Clinch de muay thai, rodillazo y lo revolea del otro lado.
	_agregar(d, {
		"id": "agarre", "nombre": "Clinch", "pose": "agarre",
		"dialogos": ["¿Probaste reiniciarlo?"],
		"danio": 105.0, "es_agarre": true, "cruza_lado": true,
		"startup": 4, "active": 4, "recovery": 20,
		"hitstun": 34, "hitstop": 10,
		"hitbox": Rect2(25, -170, 68, 50), "empuje": 10.0, "lanza": 8.0, "temblor": true,
	})
	# Empanadas: tira una bandejita de empanadas que va recta a velocidad media.
	_agregar(d, {
		"id": "especial_1", "nombre": "La docena x 12 lucas", "pose": "lanzar",
		"dialogos": ["¡La docena x 12 lucas!"], "anim": "lanzar_empanadas",
		"danio": 85.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"startup": 14, "active": 6, "recovery": 18,
		"hitstun": 22, "blockstun": 14, "hitstop": 8, "empuje": 8.0,
		"es_proyectil": true, "proyectil_velocidad": 8.0, "proyectil_sprite": "empanadas",
		"proyectil_origen": Vector2(90, -145), "proyectil_tamano": Vector2(70, 40),
		"cooldown": 120, "medidor_al_usar": 3.0,
	})
	# APAGADO (reemplazado por las empanadas): desenvaina y tira una estocada larga.
	# Para volver a usarlo, cambiar su id a "especial_1" y sacarle ese id a las empanadas.
	_agregar(d, {
		"id": "golpe_libertario_apagado", "nombre": "Golpe Libertario", "pose": "embestida",
		"dialogos": ["¡Golpe Libertario!"], "anim": "especial_1",
		"danio": 85.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"startup": 12, "active": 9, "recovery": 18,
		"hitstun": 22, "blockstun": 14, "hitstop": 9,
		"hitbox": Rect2(60, -133, 140, 26), "empuje": 9.0,  # la punta corta el aire más lejos
		"dash_velocidad": 13.5,
		"cooldown": 120, "medidor_al_usar": 3.0,
	})
	# Corte Pendrive: le aparece un USB en la pelada y hace un cabezazo con dash.
	# Si pega "se enchufa": el rival queda trabado con "Copiando…", después lo
	# expulsa y le roba un poco de barra de ulti. Si lo bloquean, se frena.
	_agregar(d, {
		"id": "especial_2", "nombre": "Corte Pendrive", "pose": "embestida",
		"dialogos": ["¡Corte Pendrive!"], "anim": "especial_2",
		"danio": 80.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
		"startup": 10, "active": 24, "recovery": 16,
		"hitstun": 30, "blockstun": 14, "hitstop": 8,
		"hitbox": Rect2(35, -148, 52, 34), "empuje": 0.0,
		"dash_velocidad": 11.0, "corta_al_pegar": true,
		"enchufa_frames": 80, "roba_medidor": 15.0,
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	# Ulti: dice "Corte...", desenvaina despacio (pausa) y al cortar cambia a
	# "...¡de impuestos!" mientras la línea cruza toda la pantalla a la altura
	# del pecho. Le pega esté donde esté; agachado lo esquiva.
	_agregar(d, {
		"id": "ulti", "nombre": "Corte de impuestos", "pose": "ulti", "no_cancelable": true,
		"dialogos": ["Corte..."], "dialogo_activo": "...¡de impuestos!", "anim": "ulti",
		"danio": 345.0, "danio_pct_vida_rival": 0.25,  # 25% de la vida máxima del rival
		"chip": 0.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 90, "active": 20, "recovery": 30,
		"hitstun": 45, "blockstun": 22, "hitstop": 16,
		# Pega en toda la pantalla (de pie, agachado o saltando). Es la única ulti
		# que se puede bloquear: agachado Y bloqueando a la vez (el bloqueo tapa
		# 75 de daño, el resto entra igual).
		"hitbox": Rect2(-1500, -420, 3000, 360), "empuje": 10.0, "lanza": 9.0,
		"corte_pantalla": true, "temblor": true, "solo_bloqueo_bajo": true, "ulti_bloqueable": true,
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> void:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
