class_name Controlador
extends RefCounted
## Base de todos los controladores. Sin sobrescribir no aprieta nada.

func leer() -> InputFrame:
	return InputFrame.new()


## Se llama al empezar cada round (la IA de la CPU limpia lo que tenía pensado).
func reiniciar() -> void:
	pass
