class_name Escenario
extends Node2D
## Fondo de la pelea: una imagen de background/ que ocupa toda la pantalla.
##
## El piso es invisible: los personajes siempre pisan la misma línea
## (Luchador.SUELO_Y) y acá se dice a qué altura de la imagen cae en cada fondo.
## La cámara de la Pelea se acerca al doble y muestra una parte de la imagen.
## Para sumar un fondo: copiar la imagen (16:9) a background/ y agregar una línea.
##   archivo: la imagen.
##   suelo: altura de la imagen (0 = arriba, 720 = abajo) donde apoyan los pies.
const FONDOS := [
	{"archivo": "res://background/afuera.jpeg", "suelo": 634.0},
	{"archivo": "res://background/escaleras.jpeg", "suelo": 640.0},
	{"archivo": "res://background/implementaciones.jpeg", "suelo": 640.0},
	{"archivo": "res://background/soporte.jpeg", "suelo": 640.0},
	{"archivo": "res://background/fichador.jpeg", "suelo": 650.0},
]
## La imagen se dibuja apenas más grande que la pantalla, para que no se vean los
## bordes cuando tiembla.
const MARGEN := Vector2(24.0, 13.5)

## Índice en FONDOS (-1 = ninguno: se usa el dibujado por código).
var fondo := -1
var _tex: Texture2D


func _init(i := -1) -> void:
	if i < 0 or i >= FONDOS.size() or not ResourceLoader.exists(FONDOS[i].archivo):
		return
	fondo = i
	_tex = load(FONDOS[i].archivo) as Texture2D


## Índice del fondo por el nombre de su archivo ("afuera"); -1 si no está.
static func indice(nombre: String) -> int:
	for i in FONDOS.size():
		if String(FONDOS[i].archivo).get_file().get_basename() == nombre:
			return i
	return -1


static func al_azar() -> int:
	return randi() % FONDOS.size()


## Cuánto hay que subir la imagen para que su piso quede en la línea de los pies.
func corrimiento() -> float:
	return float(FONDOS[fondo].suelo) - Luchador.SUELO_Y if fondo >= 0 else 0.0


func _draw() -> void:
	if _tex:
		draw_texture_rect(_tex, Rect2(-MARGEN - Vector2(0, corrimiento()), Vector2(1280, 720) + MARGEN * 2.0), false)
		return
	_dibujar_provisorio()


func _dibujar_provisorio() -> void:
	var suelo := Luchador.SUELO_Y
	# cielo en franjas
	var franjas := 12
	for i in franjas:
		var t := float(i) / franjas
		var col := Color(0.07, 0.06, 0.16).lerp(Color(0.32, 0.14, 0.38), t)
		draw_rect(Rect2(-100, -100 + i * (suelo + 100) / franjas, 1480, (suelo + 100) / franjas + 1), col)
	# grilla tecno de fondo
	for x in range(-100, 1400, 80):
		draw_line(Vector2(x, 120), Vector2(x, suelo), Color(0.6, 0.3, 1.0, 0.08), 2.0)
	for y in range(120, int(suelo), 60):
		draw_line(Vector2(-100, y), Vector2(1400, y), Color(0.6, 0.3, 1.0, 0.08), 2.0)
	# luna
	draw_circle(Vector2(1040, 150), 60.0, Color(1.0, 0.85, 0.6, 0.18))
	draw_circle(Vector2(1040, 150), 42.0, Color(1.0, 0.9, 0.7, 0.35))
	# piso
	draw_rect(Rect2(-100, suelo, 1480, 300), Color(0.14, 0.11, 0.18))
	draw_line(Vector2(-100, suelo), Vector2(1400, suelo), Color(0.9, 0.4, 1.0, 0.8), 4.0)
	for x in range(-100, 1400, 90):
		draw_line(Vector2(x, suelo), Vector2(640 + (x - 640) * 1.8, 720), Color(0.9, 0.4, 1.0, 0.15), 2.0)
