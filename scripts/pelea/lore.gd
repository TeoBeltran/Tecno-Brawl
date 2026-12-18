class_name Lore
extends Node2D
## Lore: la invoca Adrian con su especial 1. No es un luchador: aparece en una
## nube de humo, hace un dash corto que pega, dice "Llegó el sobre", tira 3
## sobres muy rápidos (recto, en diagonal un poco hacia arriba y un poco hacia
## abajo), salta y desaparece en el humo dejando un tronquito en su lugar.
## No se le puede pegar. La mueve la Pelea con tick().
##
## Sprites (en los de Adrian): lore_aparece, lore_dash, lore_tira,
## lore_escape (saltar, humo, humo con el tronco, el tronco solo) y sobre.

## Momentos (frames desde que aparece).
const DASH := 24
const DASH_MUEVE := 30    # arranca a moverse
const DASH_FRENA := 42    # deja de moverse
const TIRA := 54
const LANZA := 78         # salen los sobres
const ESCAPE := 102
const TRONCO := 126       # queda el tronquito solo
const FIN := 186

const VEL_DASH := 13.0
const VEL_SOBRE := 22.0
const VY_SOBRE := 3.5     # diagonal "un poco" hacia arriba / abajo
const DIALOGO := "Llegó el sobre"

var dueno: Luchador       # Adrian
var ataque: AttackData    # el especial 1: daño y caja del dash
var dir := 1
var t := 0
var vivo := true
var ya_pego := false


## Para el globo de diálogo (CapaEfectos lo pone arriba de la cabeza).
func alto() -> float:
	return 168.0


func tick() -> void:
	t += 1
	queue_redraw()
	if t > DASH_MUEVE and t <= DASH_FRENA:
		position.x = clampf(position.x + VEL_DASH * dir, Pelea.LIMITE_IZQ, Pelea.LIMITE_DER)
		_pegar_dash()
	if t == TIRA and dueno.pelea:
		dueno.pelea.efectos.dialogo(self, DIALOGO, 70)
	if t == LANZA and dueno.pelea:
		for vy in [0.0, -VY_SOBRE, VY_SOBRE]:
			dueno.pelea.lanzar_sobre(self, ataque.sub_ataque, Vector2(VEL_SOBRE * dir, vy))
	if t == ESCAPE + 8:
		Sonido.tocar("humo")
	if t >= FIN:
		vivo = false


func _pegar_dash() -> void:
	if ya_pego:
		return
	var defensor := dueno.rival
	var r := ataque.hitbox
	var hb := Rect2(position + r.position, r.size)
	if dir == -1:
		hb = Rect2(Vector2(position.x - r.position.x - r.size.x, position.y + r.position.y), r.size)
	for caja in defensor.hurtboxes():
		if hb.intersects(caja):
			ya_pego = true
			dueno.pelea._resolver_golpe(dueno, defensor, ataque, hb.intersection(caja).get_center(), dir)
			# Lo levantó: pasa directo a tirar los sobres, que le entran en el aire.
			t = TIRA - 1
			return


func _tira_y_cuadro() -> Array:
	if t < DASH:
		return ["lore_aparece", mini(3, t / 6)]
	if t < TIRA:
		if t < DASH_MUEVE:
			return ["lore_dash", 0]
		if t <= DASH_FRENA:
			return ["lore_dash", 1 if (t - DASH_MUEVE) < 6 else 2]
		return ["lore_dash", 3]
	if t < ESCAPE:
		return ["lore_tira", clampi((t - TIRA) / 12, 0, 3)]
	if t < TRONCO:
		return ["lore_escape", clampi((t - ESCAPE) / 8, 0, 2)]
	return ["lore_escape", 3]


func _draw() -> void:
	var tc := _tira_y_cuadro()
	var tiras: Array = dueno.datos.sprites.get(tc[0], [])
	if tiras.is_empty():
		return
	var tex := tiras[int(tc[1])] as Texture2D
	var alfa := 1.0
	if t > FIN - 20:
		alfa = float(FIN - t) / 20.0  # el tronquito se desvanece
	var e := dueno.datos.sprite_escala
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(e * dir, e))
	draw_texture(tex, -dueno.datos.sprite_pies, Color(1, 1, 1, alfa))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
