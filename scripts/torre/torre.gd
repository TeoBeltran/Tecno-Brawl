class_name Torre
extends RefCounted
## Modo Historia: capítulos con peleas en orden fijo contra la CPU.
## Para cambiar el orden, los rivales o la dificultad se toca solo CAPITULOS.
##
## Cada capítulo:
##   id: nombre interno (se usa para guardar el progreso).
##   nombre: el que se muestra cuando está desbloqueado.
##   pisos: las peleas, en orden. Vacío = capítulo que todavía no existe
##          (se muestra bloqueado hasta la "version").
##   fin_titulo / fin_texto: pantalla al completarlo (%s = tu personaje).
## Cada piso:
##   id: personaje (gonza, franco, elias, ian, katana, tizi, fede, psico, delphi, adrian).
##   nivel: dificultad interna de la CPU (0 Fácil, 1 Intermedio, 2 Difícil,
##          3 Jefe). No se muestra en ningún lado.
##   vida: multiplica la vida del rival (opcional).
##   por: si el rival está reemplazando a otro personaje (se muestra "por X").
##   nota: texto que aparece en la torre cuando te toca ese piso (opcional).
##   skin: qué skin del personaje usa (opcional; Franco 1 = FrancoB).
##   desbloquea (en el capítulo): qué se desbloquea al completarlo.
## Un capítulo se desbloquea al completar el anterior. El progreso se guarda
## en la PC (user://progreso.cfg).

const CAPITULOS := [
	{
		"id": "entrevista", "nombre": "Entrevista",
		"fin_titulo": "¡ENTREVISTA SUPERADA!",
		"fin_texto": "¡Quedaste, %s! Se desbloqueó la Torre Office Park.",
		"pisos": [
			{"id": "gonza", "nivel": 0},
			{"id": "franco", "nivel": 0},
			{"id": "adrian", "nivel": 1},
		],
	},
	{
		"id": "office_park", "nombre": "Torre Office Park",
		"fin_titulo": "¡TORRE COMPLETADA!",
		"fin_texto": "Le ganaste a todos, %s.",
		"desbloquea": "adrian",  # al terminarla, Doris queda jugable
		"pisos": [
			{"id": "katana", "nivel": 0},
			{"id": "ian", "nivel": 0},
			{"id": "psico", "nivel": 0},
			{"id": "tizi", "nivel": 1},
			{"id": "fede", "nivel": 1},
			{"id": "elias", "nivel": 1},
			{"id": "franco", "nivel": 1, "skin": 1},
			{"id": "gonza", "nivel": 2},
			{"id": "adrian", "nivel": 2, "vida": 2.0},  # jefe final: el doble de vida
		],
	},
	{"id": "capitulo_3", "nombre": "", "pisos": [], "version": "1.0"},
	{"id": "capitulo_4", "nombre": "", "pisos": [], "version": "1.0"},
]

const ARCHIVO := "user://progreso.cfg"

## El capítulo que se está jugando (índice en CAPITULOS).
static var actual := 0


static func capitulo() -> Dictionary:
	return CAPITULOS[actual]


static func pisos() -> Array:
	return capitulo().pisos


static func cantidad() -> int:
	return pisos().size()


static func nombre() -> String:
	return capitulo().nombre


static func piso(i: int) -> Dictionary:
	return pisos()[i]


static func es_ultimo(i: int) -> bool:
	return i == cantidad() - 1


## Un piso marcado como jefe (opcional; hoy ninguno lo usa).
static func es_jefe(i: int) -> bool:
	return piso(i).get("jefe", false)


static func crear_personaje(id: String, skin := 0) -> CharacterData:
	match id:
		"gonza":
			return PersonajeGonza.crear()
		"franco":
			return PersonajeFranco.crear(skin)
		"elias":
			return PersonajeElias.crear(skin)
		"ian":
			return PersonajeIan.crear()
		"katana":
			return PersonajeKatana.crear()
		"tizi":
			return PersonajeTizi.crear()
		"fede":
			return PersonajeFede.crear()
		"psico":
			return PersonajePsico.crear()
		"delphi":
			return PersonajeDelphi.crear()
		"adrian":
			return PersonajeAdrian.crear()  # jefe final, no se elige
	return PersonajeGenerico.crear()


## El rival del piso i del capítulo actual, ya con la vida del piso aplicada.
static func crear_rival(i: int) -> CharacterData:
	var p := piso(i)
	var d := crear_personaje(p.id, int(p.get("skin", 0)))
	d.vida_maxima *= float(p.get("vida", 1.0))
	return d


static func nivel(i: int) -> int:
	return int(piso(i).nivel)


## Ícono del personaje (icons/<id>.png, también con la primera en mayúscula).
static func icono(id: String) -> Texture2D:
	for ruta: String in ["res://icons/%s.png" % id, "res://icons/%s.png" % id.capitalize()]:
		if ResourceLoader.exists(ruta):
			return load(ruta) as Texture2D
	return null


# ------------------------------------------------------------------ progreso

static func completado(id: String) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(ARCHIVO) != OK:
		return false
	return bool(cfg.get_value("historia", id, false))


static func marcar_completado(id: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load(ARCHIVO)  # si no existe, arranca vacío
	cfg.set_value("historia", id, true)
	cfg.save(ARCHIVO)


## Se puede jugar el capítulo i: tiene peleas y el anterior está completado.
static func desbloqueado(i: int) -> bool:
	var c: Dictionary = CAPITULOS[i]
	if c.pisos.is_empty():
		return false
	return i == 0 or Debug.ACTIVO or completado(CAPITULOS[i - 1].id)
