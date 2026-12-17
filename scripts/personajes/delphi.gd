class_name PersonajeDelphi
extends RefCounted
## Capitán Delphi: gladiador gordo y pelado, con lanza y escudo. Tanque de
## contraataque: lento, sin doble salto ni mini dash. Al bloquear un golpe cuerpo
## a cuerpo lo devuelve ("Tus golpes me hacen daño NULL", como mucho uno por segundo).
##
## Sprites: personajes/Delphi/sprites/<animación>.png (tiras de 4 frames de
## 560x400, pies en (280, 380), 316 px parado con el casco), de Delphi2..6.jpeg.
## "carga" y "carga_corre" (Q), "musica" (W), "ulti"; vinilo, bola_disco,
## gallina y gallina_salto son lo que larga el especial de música.

const CARPETA := "res://personajes/Delphi/sprites/"
const ANIMACIONES := [
	"idle", "walk", "jump", "crouch", "block",
	"punch", "kick", "low_kick", "jump_punch", "jump_kick",
	"grab", "hit", "ko", "victory",
	"carga", "carga_corre", "musica", "ulti",
	"vinilo", "bola_disco", "gallina", "gallina_salto",
]


static func crear() -> CharacterData:
	var d := CharacterData.new()
	d.nombre = "Capitán Delphi"
	d.vida_maxima = 1400.0
	d.velocidad_movimiento = 0.8
	d.velocidad_ataque = 0.8
	d.fuerza_salto = 14.5
	d.saltos_extra = 0  # sin doble salto
	d.contra_al_bloquear = 50.0
	d.contra_empuje = 6.0
	d.contra_cada = 60
	d.contra_solo_cuerpo = true
	d.contra_dialogo = "Tus golpes me hacen daño NULL"
	d.escala_hurtbox = Vector2(1.4, 1.06)
	d.color_p1 = Color(0.7, 0.5, 0.2)  # bronce
	d.color_p2 = Color(0.75, 0.15, 0.1)  # penacho rojo

	d.sprites = CharacterData.cargar_tiras(CARPETA, ANIMACIONES, 560, 400)
	d.sprite_pies = Vector2(280, 380)
	d.sprite_escala = 0.667
	d.sprite_centro_proyectil = Vector2(280, 200)

	# --- 1 a 5: la piña es la lanza y la patada, el escudo
	_agregar(d, {
		"id": "pina", "nombre": "Estocada", "pose": "pina",
		"danio": 70.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 4, "active": 4, "recovery": 8,
		"hitstun": 20, "blockstun": 11, "hitstop": 6,
		"hitbox": Rect2(45, -140, 124, 28), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "pina_cargada", "nombre": "Estocada cargada", "pose": "pina",
		"danio": 130.0, "chip": 0.1, "nivel": AttackData.Nivel.ALTO,
		"startup": 6, "active": 5, "recovery": 16,
		"hitstun": 29, "blockstun": 18, "hitstop": 11,
		"hitbox": Rect2(45, -144, 135, 34), "empuje": 12.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada", "nombre": "Escudazo", "pose": "patada",
		"danio": 80.0, "nivel": AttackData.Nivel.MEDIO,
		"startup": 5, "active": 4, "recovery": 10,
		"hitstun": 20, "blockstun": 13, "hitstop": 8,
		"hitbox": Rect2(35, -160, 65, 75), "empuje": 8.0,
	})
	_agregar(d, {
		"id": "patada_cargada", "nombre": "Escudazo cargado", "pose": "patada",
		"danio": 155.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 7, "active": 5, "recovery": 18,
		"hitstun": 32, "blockstun": 20, "hitstop": 13,
		"hitbox": Rect2(35, -165, 78, 85), "empuje": 12.0, "lanza": 9.0, "temblor": true,
	})
	_agregar(d, {
		"id": "patada_baja", "nombre": "Estocada baja", "pose": "patada_baja",
		"danio": 55.0, "nivel": AttackData.Nivel.BAJO, "agachado": true,
		"startup": 5, "active": 4, "recovery": 11,
		"hitstun": 16, "blockstun": 10, "hitstop": 5,
		"hitbox": Rect2(40, -85, 125, 26), "empuje": 6.0,
	})
	_agregar(d, {
		"id": "pina_aire", "nombre": "Lanzazo en el aire", "pose": "pina_aire",
		"danio": 65.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 6, "recovery": 10,
		"hitstun": 17, "blockstun": 10, "hitstop": 6,
		"hitbox": Rect2(40, -90, 95, 60), "empuje": 5.0,
	})
	_agregar(d, {
		"id": "patada_aire", "nombre": "Escudazo en el aire", "pose": "patada_aire",
		"danio": 85.0, "nivel": AttackData.Nivel.ALTO,
		"startup": 5, "active": 6, "recovery": 11,
		"hitstun": 19, "blockstun": 12, "hitstop": 7,
		"hitbox": Rect2(30, -120, 65, 75), "empuje": 7.0,
	})

	# --- 6 a 9
	# Agarre: "Begin..." lo trae, lo retiene 0,75 s y "End!" lo empuja.
	# golpes = 2 solo para que el segundo no baje por el escalado de combos.
	var ag := _agregar(d, {
		"id": "agarre", "nombre": "Begin... End!", "pose": "agarre",
		"dialogos": ["Begin..."],
		"danio": 30.0, "es_agarre": true, "atrae": true, "golpes": 2,
		"startup": 4, "active": 4, "recovery": 20,
		"hitstun": 20, "hitstop": 5,
		"hitbox": Rect2(30, -150, 70, 60), "empuje": 0.0,
		"agarre_espera": 45, "agarre_ventana": 18, "agarre_lento": 60,
	})
	ag.sub_ataque = _nuevo({
		"id": "agarre", "nombre": "End!", "dialogos": ["End!"], "danio": 80.0, "es_agarre": true,
		"hitstun": 34, "hitstop": 11, "empuje": 15.0, "lanza": 8.0, "temblor": true,
	})
	# Especial 1: dash con el escudo y, apenas termina o pega, 3 lanzazos.
	_agregar(d, {
		"id": "especial_1", "nombre": "¡Por Delphi!", "pose": "embestida",
		"dialogos": ["¡Por Delphi!"],
		"anim": "carga", "anim_activo": "carga_corre",
		"danio": 30.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 8, "active": 16, "recovery": 1,
		"hitstun": 32, "blockstun": 16, "hitstop": 6,
		"hitbox": Rect2(35, -165, 70, 130), "empuje": 3.0,
		"dash_velocidad": 19.44, "corta_al_pegar": true,
		"encadena": "lanzazos",
		"cooldown": 120, "medidor_al_usar": 3.0,
	})
	_agregar(d, {
		"id": "lanzazos", "nombre": "Lanzazos", "pose": "pina",
		"danio": 30.0, "chip": 0.1, "nivel": AttackData.Nivel.MEDIO,
		"startup": 3, "active": 27, "recovery": 14,
		"hitstun": 22, "blockstun": 14, "hitstop": 4,
		"hitbox": Rect2(35, -145, 134, 40), "empuje": 3.0,
		"golpes": 3, "intervalo_golpes": 11, "anim_por_golpe": true,
	})
	# Especial 2: vinilo, bola disco y gallina. "danio" es la suma (para la stat).
	var e2 := _agregar(d, {
		"id": "especial_2", "nombre": "¡Escuchá este temón!", "pose": "lanzar",
		"dialogos": ["¡Escuchá este temón!"], "anim": "musica",
		"danio": 66.0, "es_proyectil": true,
		"startup": 12, "active": 2, "recovery": 14,
		"cooldown": 360, "medidor_al_usar": 3.0,
	})
	e2.mezcla = [
		_nuevo({
			"id": "mezcla_vinilo", "nombre": "Vinilo", "sonido": "vinilo",
			"danio": 15.0, "nivel": AttackData.Nivel.ALTO,
			"hitstun": 14, "blockstun": 8, "hitstop": 4, "empuje": 3.0,
			"es_proyectil": true, "proyectil_velocidad": 22.0, "proyectil_sprite": "vinilo",
			"proyectil_origen": Vector2(75, -142), "proyectil_tamano": Vector2(50, 30),
		}),
		_nuevo({
			"id": "mezcla_bola", "nombre": "Bola disco", "sonido": "bola_disco",
			"danio": 35.0, "nivel": AttackData.Nivel.MEDIO,
			"hitstun": 20, "blockstun": 12, "hitstop": 7, "empuje": 6.0,
			"es_proyectil": true, "proyectil_tipo": "rueda", "proyectil_sigue": true,
			"proyectil_velocidad": 7.0, "proyectil_gravedad": 1.4,
			"proyectil_radio": 46.0, "proyectil_tamano": Vector2(68, 68), "proyectil_sprite": "bola_disco",
		}),
		_nuevo({
			"id": "mezcla_gallina", "nombre": "Gallina", "sonido": "gallina",
			"danio": 16.0, "nivel": AttackData.Nivel.MEDIO,
			"hitstun": 16, "blockstun": 10, "hitstop": 5, "empuje": 3.0,
			"es_proyectil": true, "proyectil_tipo": "salta",
			"proyectil_velocidad": 6.0, "proyectil_origen": Vector2(80, 0),
			"proyectil_radio": 38.0, "proyectil_tamano": Vector2(52, 52), "proyectil_sprite": "gallina",
			"invierte_frames": 120,
		}),
	]
	# Ulti: tres ventanas de error que caen donde está el rival en ese momento.
	var u := _agregar(d, {
		"id": "ulti", "nombre": "Access Violation", "pose": "ulti", "anim": "ulti",
		"dialogos": ["Sufrí estos errores!"],
		"danio": 0.0, "startup": 20, "active": 88, "recovery": 16,
		"hitbox": Rect2(), "intervalo_ventanas": 34,
	})
	u.ventanas = [
		_ventana("Access Violation", 80.0, Vector2(240, 110), 48, 0.0),
		_ventana("Invalid Floating point", 80.0, Vector2(280, 110), 48, 0.0),
		_ventana("Error: no hay error", 140.0, Vector2(400, 190), 40, 9.0),
	]
	return d


static func _ventana(texto: String, danio: float, tamano: Vector2, hitstun: int, lanza: float) -> AttackData:
	return _nuevo({
		"id": "ulti", "nombre": texto, "ventana_texto": texto,
		"danio": danio, "nivel": AttackData.Nivel.ALTO,
		"hitstun": hitstun, "hitstop": 8, "empuje": 0.0, "lanza": lanza, "temblor": true,
		"es_proyectil": true, "proyectil_tipo": "cae", "proyectil_sigue": true,
		"proyectil_gravedad": 2.4, "proyectil_espera": 12, "proyectil_tamano": tamano,
	})


static func _nuevo(props: Dictionary) -> AttackData:
	var a := AttackData.new()
	for clave: String in props:
		a.set(clave, props[clave])
	return a


static func _agregar(d: CharacterData, props: Dictionary) -> AttackData:
	var a := _nuevo(props)
	d.ataques[a.id] = a
	return a
