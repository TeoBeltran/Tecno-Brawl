class_name Torre
extends RefCounted
## Modo Torre: peleas en un orden fijo contra la CPU. El último piso es el jefe.
## Para cambiar el orden, los rivales o la dificultad se toca solo PISOS.
##   id: personaje (gonza, franco, elias, ian, katana).
##   nivel: dificultad de la CPU (ControladorBot.Nivel: 0 Fácil, 1 Intermedio,
##          2 Difícil, 3 Jefe).
##   vida: multiplica la vida del rival (opcional, 1 = normal).
##   jefe: true en el piso final (se muestra distinto en la torre).

const PISOS := [
	{"id": "gonza", "nivel": 0},
	{"id": "katana", "nivel": 0},
	{"id": "ian", "nivel": 1},
	{"id": "elias", "nivel": 1},
	{"id": "franco", "nivel": 2},
	{"id": "gonza", "nivel": 3, "vida": 1.2, "jefe": true},
]


static func cantidad() -> int:
	return PISOS.size()


static func crear_personaje(id: String) -> CharacterData:
	match id:
		"gonza":
			return PersonajeGonza.crear()
		"franco":
			return PersonajeFranco.crear()
		"elias":
			return PersonajeElias.crear()
		"ian":
			return PersonajeIan.crear()
		"katana":
			return PersonajeKatana.crear()
	return PersonajeGenerico.crear()


## El rival del piso i, ya con la vida del piso aplicada.
static func crear_rival(i: int) -> CharacterData:
	var piso: Dictionary = PISOS[i]
	var d := crear_personaje(piso.id)
	d.vida_maxima *= float(piso.get("vida", 1.0))
	return d


static func es_jefe(i: int) -> bool:
	return PISOS[i].get("jefe", false)


static func nombre_nivel(i: int) -> String:
	return ControladorBot.NOMBRES[int(PISOS[i].nivel)]


## Ícono del personaje (icons/<id>.png, también con la primera en mayúscula).
static func icono(id: String) -> Texture2D:
	for ruta: String in ["res://icons/%s.png" % id, "res://icons/%s.png" % id.capitalize()]:
		if ResourceLoader.exists(ruta):
			return load(ruta) as Texture2D
	return null
