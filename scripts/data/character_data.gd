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
@export var color_p1: Color = Color(0.25, 0.55, 1.0)
@export var color_p2: Color = Color(0.95, 0.3, 0.3)
## Frames que hay que mantener el botón para que el golpe salga cargado.
@export var frames_umbral_carga: int = 20
## Al llegar a este tope el golpe cargado sale solo.
@export var frames_carga_max: int = 75
## id -> AttackData. Ids: pina, pina_cargada, patada, patada_cargada,
## patada_baja, agarre, especial_1, especial_2, ulti.
@export var ataques: Dictionary = {}


func ataque(id: String) -> AttackData:
	return ataques.get(id) as AttackData


# --- Estadísticas para la futura pantalla de selección (escala 1 a 10) ---

func stat_defensa() -> float:
	return clampf(vida_maxima / 1000.0 * 5.0, 1.0, 10.0)


func stat_ataque() -> float:
	var ids := ["pina", "patada", "especial_1", "especial_2"]
	var total := 0.0
	for id: String in ids:
		var a := ataque(id)
		if a:
			total += a.danio
	return clampf(total / ids.size() / 70.0 * 5.0, 1.0, 10.0)


func stat_velocidad() -> float:
	return clampf((velocidad_movimiento + velocidad_ataque) / 2.0 * 5.0, 1.0, 10.0)
