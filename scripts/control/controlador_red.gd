class_name ControladorRed
extends Controlador
## Pelea en LAN: los dos luchadores usan este controlador. La Pelea le carga en
## "actual" los botones de cada frame (los propios y los que llegan por la red,
## ver Lockstep) justo antes de simularlo.

var actual := InputFrame.new()


func leer() -> InputFrame:
	return actual
