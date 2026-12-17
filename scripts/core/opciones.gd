class_name Opciones
extends RefCounted
## Opciones del juego (sonido, volumen, pantalla completa) y códigos
## desbloqueados. Se guardan en la PC (user://opciones.cfg) y se aplican al
## abrir el juego (main.gd llama a aplicar()).

const ARCHIVO := "user://opciones.cfg"

## Código -> qué desbloquea.
const CODIGOS := {
	"535371": "adrian",
}


static func _cfg() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(ARCHIVO)  # si no existe, arranca vacío
	return cfg


static func _leer(clave: String, defecto: Variant) -> Variant:
	return _cfg().get_value("opciones", clave, defecto)


static func _guardar(seccion: String, clave: String, valor: Variant) -> void:
	var cfg := _cfg()
	cfg.set_value(seccion, clave, valor)
	cfg.save(ARCHIVO)


static func sonido() -> bool:
	return bool(_leer("sonido", true))


## Volumen general de 0 a 100 (música y efectos).
static func volumen() -> int:
	return int(_leer("volumen", 100))


static func pantalla_completa() -> bool:
	return bool(_leer("pantalla_completa", false))


static func set_sonido(si: bool) -> void:
	_guardar("opciones", "sonido", si)
	aplicar()


static func set_volumen(v: int) -> void:
	_guardar("opciones", "volumen", clampi(v, 0, 100))
	aplicar()


static func set_pantalla_completa(si: bool) -> void:
	_guardar("opciones", "pantalla_completa", si)
	aplicar()


## Aplica todo: el sonido y el volumen van al bus Master (música y efectos).
static func aplicar() -> void:
	var v := volumen()
	AudioServer.set_bus_mute(0, not sonido() or v == 0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, v / 100.0)))


# ------------------------------------------------------------------ códigos

## Prueba un código. Devuelve lo que desbloquea ("" si no existe).
static func probar_codigo(codigo: String) -> String:
	var que := String(CODIGOS.get(codigo.strip_edges(), ""))
	if que != "":
		_guardar("codigos", que, true)
	return que


## Desbloquea algo sin código (Doris al terminar la Torre Office Park).
static func desbloquear(que: String) -> void:
	_guardar("codigos", que, true)


static func desbloqueado(que: String) -> bool:
	return bool(_cfg().get_value("codigos", que, false))
