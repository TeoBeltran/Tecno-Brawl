class_name CharacterData
extends Resource
## Ficha de un personaje: estadísticas base y sus ataques.

@export var nombre: String = "Genérico"
@export var vida_maxima: float = 1000.0
## Multiplica la velocidad al caminar, saltar de costado y hacer dash.
@export var velocidad_movimiento: float = 1.0
## Divide los frames de cada ataque (1.2 = pega un 20% más rápido).
@export var velocidad_ataque: float = 1.0
@export var fuerza_salto: float = 17.0
## Transformación (ulti de Tizi): cuánto dura (frames de pelea), cuánto suma a
## cada velocidad, cuánta vida recupera, qué ataques cambia mientras dura (id ->
## AttackData) y los sprites que usa (si no tiene, usa los normales con tinte dorado).
var transformacion_frames := 0
var transformacion_vel := 0.0
var transformacion_cura := 0.0
var ataques_transformado := {}
var sprites_transformado := {}
## Multiplica todo lo que carga la barra de ulti (1.5 = necesita un 33% menos).
var carga_ulti := 1.0
## Escala extra al dibujar ciertas tiras (ej. el auto de Tizi a x2): nombre -> factor.
var escala_anim := {}
## Mini dash al tocar dos veces rápido ← o → (0 = no tiene): velocidad por frame.
var dash_doble_toque := 0.0
## Vida que recupera cada vez que bloquea un golpe (Gonza 50, Elias 25, Doris 100).
var cura_al_bloquear := 0.0
## Daño que le hace al rival cada vez que le bloquea un golpe; además lo empuja
## lejos (Ian y Tizi: 50).
var contra_al_bloquear := 0.0
## Multiplica todo el daño que hace (golpes, especiales, ulti, gas, Lore...).
## Psico, Franco, Doris y Gonza: 1.1 (+10%).
var multiplicador_danio := 1.0
## Al bloquear empuja lejos al rival (y le corta el ataque), aunque no le haga daño (Ian).
var empuja_al_bloquear := false
## Frames que el rival queda lento (moverse y pegar) cuando le bloquea un golpe (Tizi).
var lento_al_bloquear := 0
## Detalles de contra_al_bloquear: cuánto empuja, cada cuántos frames puede salir
## (0 = siempre), si ignora los proyectiles y la frase que dice (Capitán Delphi).
var contra_empuje := 16.0
var contra_cada := 0
var contra_solo_cuerpo := false
var contra_dialogo := ""
## Tira que se ve cuando sale el contragolpe (el mordisco de Mr. Increíble) y la
## vida que recupera con él.
var contra_anim := ""
var contra_cura := 0.0
## Frase que a veces dice al pegar un golpe básico (chance 0 a 1), como mucho
## una vez cada dialogo_golpe_cada frames.
var dialogo_golpe := ""
var dialogo_golpe_chance := 0.0
var dialogo_golpe_cada := 300
## Transformado (Tizi en la ulti): se cura esta parte del daño que hace con sus golpes.
var cura_por_golpe_transformado := 0.0

## Frase que dice al meter 3 golpes en pocos segundos (vacía = no dice nada).
@export var dialogo_combo: String = ""
## Saltos extra en el aire (1 = doble salto).
@export var saltos_extra: int = 0
## Fuerza del salto en el aire. Si es 0, usa el 70% del salto normal.
@export var fuerza_doble_salto: float = 0.0
## Agranda o achica las cajas del cuerpo (hurtboxes) y el empuje.
## (1, 1) = el tamaño del Genérico.
@export var escala_hurtbox: Vector2 = Vector2.ONE
@export var color_p1: Color = Color(0.25, 0.55, 1.0)
@export var color_p2: Color = Color(0.95, 0.3, 0.3)
## Frames que hay que mantener el botón para que el golpe salga cargado.
@export var frames_umbral_carga: int = 20
## Al llegar a este tope el golpe cargado sale solo.
@export var frames_carga_max: int = 75
## Sprites opcionales. Si está vacío, el luchador se dibuja con el muñeco de código.
## nombre de animación -> Array de Texture2D (mirando a la derecha). Ver cargar_tiras().
@export var sprites: Dictionary = {}
## Punto de los pies dentro de cada frame (en píxeles del PNG).
@export var sprite_pies: Vector2 = Vector2.ZERO
## Escala con la que se dibujan los frames en la pelea.
@export var sprite_escala: float = 1.0
## Centro del proyectil dentro de su frame (tira "proyectil").
@export var sprite_centro_proyectil: Vector2 = Vector2.ZERO
## id -> AttackData. Ids: pina, pina_cargada, patada, patada_cargada,
## patada_baja, agarre, especial_1, especial_2, ulti.
@export var ataques: Dictionary = {}


func ataque(id: String) -> AttackData:
	return ataques.get(id) as AttackData


## Carga tiras horizontales (una por animación, frames del mismo tamaño) y las
## corta en frames. Devuelve nombre -> Array de AtlasTexture. Las que no existen se saltean.
static func cargar_tiras(carpeta: String, nombres: Array, ancho: int, alto: int, cuadros := 4) -> Dictionary:
	var res := {}
	for n: String in nombres:
		var ruta := carpeta + n + ".png"
		if not ResourceLoader.exists(ruta):
			continue
		var tex := load(ruta) as Texture2D
		var lista: Array = []
		for i in cuadros:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * ancho, 0, ancho, alto)
			lista.append(at)
		res[n] = lista
	return res


# --- Estadísticas para la futura pantalla de selección (escala 1 a 10) ---

func stat_defensa() -> float:
	return clampf(vida_maxima / 1000.0 * 5.0, 1.0, 10.0)


func stat_ataque() -> float:
	var ids := ["pina", "patada", "especial_1", "especial_2"]
	# Los ataques que no pegan (por ejemplo el moonwalk de Ian) no cuentan.
	var total := 0.0
	var n := 0
	for id: String in ids:
		var a := ataque(id)
		if a and a.danio > 0.0:
			total += a.danio * (a.golpes if a.auto_fuego or a.stat_suma_golpes else 1)
			var sigue := ataque(a.encadena) if a.encadena != "" else null
			if sigue:  # dash + lanzazos (Capitán Delphi)
				total += sigue.danio * sigue.golpes
			n += 1
	if n == 0:
		return 1.0
	return clampf(total / n * multiplicador_danio / 70.0 * 5.0, 1.0, 10.0)


func stat_velocidad() -> float:
	return clampf((velocidad_movimiento + velocidad_ataque) / 2.0 * 5.0, 1.0, 10.0)


## Rango de golpe: alcance promedio de la piña y la patada (112 px = 5).
func stat_rango_golpe() -> float:
	var alcance := 0.0
	var n := 0
	for id: String in ["pina", "patada"]:
		var a := ataque(id)
		if a:
			alcance += a.hitbox.position.x + a.hitbox.size.x
			n += 1
	if n == 0:
		return 1.0
	return clampf(alcance / n / 112.0 * 5.0, 1.0, 10.0)


## Rango de especiales: alcance promedio del especial 1 y el 2 (325 px = 5).
## Un proyectil cuenta como 560 px; los demás, hasta dónde llega la caja de
## golpe más lo que recorre con el dash.
func stat_rango_especial() -> float:
	var alcance := 0.0
	var n := 0
	for id: String in ["especial_1", "especial_2"]:
		var a := ataque(id)
		if a == null:
			continue
		if a.teletransporte:
			alcance += Pelea.SEPARACION_MAX  # llega a cualquier lado
		elif a.es_proyectil:
			alcance += a.proyectil_alcance if a.proyectil_alcance > 0.0 else 560.0
		else:
			# Igual que en la pelea: si el dash espera a la preparación (caparazón,
			# moonwalk, auto), solo cuenta el tiempo activo.
			var frames := a.startup + a.active
			if a.anim_activo != "" or a.dialogo_al_activar or a.secuencia.size() > 0:
				frames = a.active
			var dash := maxf(0.0, a.dash_velocidad) * velocidad_movimiento * frames / velocidad_ataque
			var llega := a.hitbox.position.x + a.hitbox.size.x
			var sigue := ataque(a.encadena) if a.encadena != "" else null
			if sigue:  # el dash termina en otro golpe (Capitán Delphi)
				llega = maxf(llega, sigue.hitbox.position.x + sigue.hitbox.size.x)
			alcance += llega + dash
		n += 1
	if n == 0:
		return 1.0
	return clampf(alcance / n / 65.0, 1.0, 10.0)


## Rango que se muestra en la selección: promedio del rango de golpe y el de especiales.
func stat_rango() -> float:
	return (stat_rango_golpe() + stat_rango_especial()) / 2.0
