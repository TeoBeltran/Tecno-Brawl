class_name Lockstep
extends RefCounted
## Sincronización de la pelea en LAN ("lockstep con demora").
## Cada PC simula la pelea entera. Lo único que viaja por la red son los botones
## de cada jugador en cada frame (un número). Un frame se simula recién cuando
## están los botones de los dos, así las dos PCs calculan exactamente lo mismo.
## Lo que apretás se aplica DEMORA frames después (3 frames = 50 ms): en ese
## tiempo llega a la otra PC y casi nunca hay que esperar.

const DEMORA := 3

# Botones mantenidos
const IZQ := 1
const DER := 2
const ARRIBA := 4
const ABAJO := 8
const BLOQUEO := 16
const PINA := 32
const PATADA := 64
const MANTENIDOS := 127
# Recién apretados (se acumulan si el frame tiene que esperar, para no perderlos)
const ARRIBA_PRES := 128
const PRESIONADOS := {
	"pina": 256, "patada": 512, "especial_1": 1024, "especial_2": 2048, "ulti": 4096,
	"aceptar": 8192,  # Enter / A del joystick (revancha)
}

## Próximo frame a simular (el mismo número en las dos PCs).
var frame := 0
var lado_local := 1
var teclado: Controlador = ControladorJugador.new(1)  # cada uno juega con los controles de J1
var _locales := {}
var _pendientes := 0


func _init(lado: int) -> void:
	lado_local = lado
	for f in DEMORA:
		_locales[f] = 0


## Se llama una vez por frame de física, se simule o no.
## bloqueado = true mientras el menú está abierto (no se mandan botones).
func muestrear(bloqueado: bool) -> void:
	var f := InputFrame.new() if bloqueado else teclado.leer()
	var bits := codificar(f)
	if not bloqueado and Input.is_action_just_pressed("ui_accept"):
		bits |= PRESIONADOS["aceptar"]
	_pendientes |= bits & ~MANTENIDOS
	var objetivo := frame + DEMORA
	if not _locales.has(objetivo):
		var b := (bits & MANTENIDOS) | _pendientes
		_pendientes = 0
		_locales[objetivo] = b
		Red.enviar_input(objetivo, b)


## True si ya están los botones de los dos para el frame actual.
func listo() -> bool:
	return _locales.has(frame) and (frame < DEMORA or Red.inputs_rival.has(frame))


## [input del J1, input del J2] para el frame actual.
func inputs() -> Array[InputFrame]:
	var mio := decodificar(int(_locales[frame]))
	var suyo := decodificar(0 if frame < DEMORA else int(Red.inputs_rival[frame]))
	if lado_local == 1:
		return [mio, suyo]
	return [suyo, mio]


func avanzar() -> void:
	_locales.erase(frame)
	Red.inputs_rival.erase(frame)
	frame += 1


static func codificar(f: InputFrame) -> int:
	var b := 0
	if f.izquierda: b |= IZQ
	if f.derecha: b |= DER
	if f.arriba: b |= ARRIBA
	if f.abajo: b |= ABAJO
	if f.bloqueo: b |= BLOQUEO
	if f.pina: b |= PINA
	if f.patada: b |= PATADA
	if f.arriba_presionado: b |= ARRIBA_PRES
	for p: String in f.presionados:
		b |= int(PRESIONADOS.get(p, 0))
	return b


static func decodificar(b: int) -> InputFrame:
	var f := InputFrame.new()
	f.izquierda = b & IZQ != 0
	f.derecha = b & DER != 0
	f.arriba = b & ARRIBA != 0
	f.abajo = b & ABAJO != 0
	f.bloqueo = b & BLOQUEO != 0
	f.pina = b & PINA != 0
	f.patada = b & PATADA != 0
	f.arriba_presionado = b & ARRIBA_PRES != 0
	for p: String in PRESIONADOS:
		if b & int(PRESIONADOS[p]) != 0:
			f.presionados.append(p)
	return f
