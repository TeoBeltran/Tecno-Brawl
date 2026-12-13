class_name Controlador
extends RefCounted
## Base de todos los controladores. Sin sobrescribir no aprieta nada.

func leer() -> InputFrame:
	return InputFrame.new()
