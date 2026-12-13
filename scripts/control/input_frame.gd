class_name InputFrame
extends RefCounted
## Lo que un controlador le "pide" al luchador en un frame.
## Al luchador no le importa si viene de un teclado, un joystick o un bot.

var izquierda := false
var derecha := false
var arriba := false
var abajo := false
var bloqueo := false
var pina := false
var patada := false
## Botones apretados justo en este frame: "pina", "patada", "especial_1", "especial_2".
var presionados: Array[String] = []
