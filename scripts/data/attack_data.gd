class_name AttackData
extends Resource
## Ficha de un ataque. Todos los frames son a 60 fps y ANTES de aplicar
## la velocidad de ataque del personaje (que los divide).

enum Nivel { ALTO, MEDIO, BAJO }

@export var id: String = ""
@export var nombre: String = ""

@export_group("Daño")
@export var danio: float = 50.0
## Porcentaje del daño que pasa aunque el rival bloquee (0.2 = 20%).
@export var chip: float = 0.0
## ALTO y MEDIO se bloquean parado o agachado. BAJO solo agachado.
@export var nivel: Nivel = Nivel.MEDIO

@export_group("Frames")
@export var startup: int = 5
@export var active: int = 3
@export var recovery: int = 10
@export var hitstun: int = 16
@export var blockstun: int = 10
## Frames que se congela todo al conectar (sensación de impacto).
@export var hitstop: int = 5

@export_group("Golpe")
## Caja de golpe relativa a los pies del luchador, mirando a la derecha.
@export var hitbox: Rect2 = Rect2(25, -150, 80, 24)
@export var empuje: float = 4.0
## Si es mayor a 0, levanta al rival por el aire.
@export var lanza: float = 0.0
@export var golpes: int = 1
@export var intervalo_golpes: int = 0
@export var temblor: bool = false

@export_group("Tipo")
@export var es_agarre: bool = false
@export var agachado: bool = false
@export var dash_velocidad: float = 0.0
@export var es_proyectil: bool = false
@export var proyectil_velocidad: float = 9.0
@export var proyectil_radio: float = 22.0
@export var proyectil_origen: Vector2 = Vector2(50, -110)

@export_group("Uso")
## Cooldown en frames (60 = 1 segundo).
@export var cooldown: int = 0
@export var medidor_al_usar: float = 0.0
## Qué dibujo usa el luchador al hacer este ataque.
@export var pose: String = "pina"
