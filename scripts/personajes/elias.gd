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

## Skins: carpeta de sprites de cada una (0 = la normal, 1 = EliasB). Solo cambia
## el dibujo; ataques, stats y textos son los mismos.
const SKINS := ["res://personajes/Elias/sprites/", "res://personajes/EliasB/sprites/"]
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"especial_1", "especial_2", "proyectil", "ulti", "caparazon", "paquetazo",
]


static func crear(skin := 0) -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Elias"
	d.vida_maxima = 1800.0
	d.velocidad_movimiento = 0.8  # camina lento...
	d.velocidad_ataque = 1.0      # ...pero pega rápido
	d.fuerza_salto = 14.5         # salto bajo
	d.saltos_extra = 0
	d.cura_al_bloquear = 25.0
	d.dialogo_combo = "Pierde Boca pierde la familia"  # al meter 3 golpes seguidos
	d.escala_hurtbox = Vector2(1.5, 1.13)  # ancho y musculoso
	d.color_p1 = Color(0.12, 0.2, 0.55)  # camiseta azul
	d.color_p2 = Color(0.6, 0.22, 0.2)

	d.sprites = CharacterData.cargar_tiras(SKINS[clampi(skin, 0, SKINS.size() - 1)], ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: golpes cortos, pesados y rápidos
	_agregar(d, {
		"id": "pina", "nombre": "Piña", "pose": "pina",
		"danio": 90.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 3, "recovery": 9,
		"hitstun": 18, "blockstun": 11, "hitstop": 7,
		"hitbox": Rect2(55, -158, 42, 28), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Piña cargada", "pose": "pina",
		"danio": 180.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 4, "recovery": 16,
		"hitstun": 28, "blockstun": 18, "hitstop": 12,
		"hitbox": Rect2(55, -160, 49, 34), "empuje": 14.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Patada", "pose": "patada",
		"danio": 115.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 5, "active": 4, "recovery": 11,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(45, -135, 39, 47), "empuje": 8.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Patada cargada", "pose": "patada",
		"danio": 210.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 6, "active": 5, "recovery": 18,
		"hitstun": 32, "blockstun": 20, "hitstop": 13,
		"hitbox": Rect2(45, -138, 47, 52), "empuje": 11.0, "lanza": 8.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Barrida", "pose": "patada_baja",
		"danio": 75.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 5, "active": 3, "recovery": 11,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(40, -40, 80, 38), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Martillazo en el aire", "pose": "pina_aire",
		"danio": 90.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 5, "recovery": 9,
		"hitstun": 18, "blockstun": 11, "hitstop": 7,
		"hitbox": Rect2(35, -100, 56, 42), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Pisotón en el aire", "pose": "patada_aire",
		"danio": 115.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 6, "recovery": 10,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(40, -50, 77, 45), "empuje": 8.0,
	})

	# --- 6 a 9: agarre, especiales y ulti (siempre con texto)
	# Lo revolea por arriba y lo deja del otro lado.
	_agregar(d, {
		"id": "agarre", "nombre": "Te mando al otro lado", "pose": "agarre",
		"dialogos": ["¡Vení acá, pelotudo!"],
		"danio": 135.0, "es_agarre": true, "cruza_lado": true,
		"startup": 4, "active": 4, "recovery": 20,
		"hitstun": 36, "hitstop": 10,
		"hitbox": Rect2(25, -160, 75, 45), "empuje": 10.0, "lanza": 8.0, "temblor": true,
	})
	# Paquetazo: dash cortito y estocada con el desodorante escondido en el
	# pantalón (chiste interno). Tira "paquetazo" (Elias6.jpeg); mientras no
	# esté, usa la piña.
	_agregar(d, {
		"id": "especial_1", "nombre": "Paquetazo", "pose": "embestida",
		"dialogos": ["¿Querés paquetazo?"],
		"anim": "paquetazo", "anim_respaldo": "punch",
		"danio": 125.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO,
		"startup": 9, "active": 8, "recovery": 18,
		"hitstun": 24, "blockstun": 14, "hitstop": 9,
		"hitbox": Rect2(30, -110, 70, 45), "empuje": 10.0, "temblor": true,
		"dash_velocidad": 11.0,
		"cooldown": 120, "medidor_al_usar": 3.0,
	})
	# APAGADO (reemplazado por el Paquetazo): teclea en la notebook y le cae una
	# factura gigante desde arriba. Para volver a usarlo, cambiar su id a
	# "especial_1" y sacarle ese id al Paquetazo.
	_agregar(d, {
		"id": "cae_web_apagado", "nombre": "Pidió CAE desde el sistema web", "pose": "lanzar",
		"anim": "especial_1",
		"dialogos": ["¡Pidió CAE desde el sistema web!"],
		"danio": 150.0, "chip": 0.2, "nivel": AttackData.Nivel.ALTO,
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
		"danio": 115.0, "chip": 0.2, "nivel": AttackData.Nivel.MEDIO, "agachado": true,
		"startup": 10, "active": 36, "recovery": 14,
		"hitstun": 22, "blockstun": 14, "hitstop": 8,
		"hitbox": Rect2(-30, -100, 110, 100), "empuje": 12.0,
		"dash_velocidad": 11.1, "armadura": 1, "inmune_proyectiles": true,
		"anim_activo": "caparazon",
		"cooldown": 180, "medidor_al_usar": 3.0,
	})
	# Ulti: primero dice la frase, después una mini pausa (congelamiento + carga,
	# como el rayo de Franco) y al soltarse la pausa sale con un dash cortito y
	# el combo piña, piña, patada, piña casi instantáneo, con el daño de sus
	# golpes normales. Si el primero conecta, el resto entra seguro.
	_agregar(d, {
		"id": "ulti", "nombre": "Se conectó Elias", "pose": "ulti",
		"dialogos": ["¿Vos dijiste \"SE CONECTÓ ELIAS Y DEJÓ DE FUNCIONAR\"?"],
		"danio": 0.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 40, "active": 24, "recovery": 20,
		"hitstun": 22, "blockstun": 10, "hitstop": 5,
		"secuencia": ["pina", "pina", "patada", "pina"], "intervalo_golpes": 6,
		"dash_velocidad": 8.0, "temblor": true,
		# Bloqueo: cada golpe bloqueado entra igual al 100%, pero si le bloquean
		# 2 seguidos se corta la ráfaga.
		"chip_por_golpe": [1.0], "cancela_tras_bloqueos": 2,
	})
	return d


static func _agregar(d: CharacterData, props: Dictionary) -> void:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	d.ataques[a.id] = a
