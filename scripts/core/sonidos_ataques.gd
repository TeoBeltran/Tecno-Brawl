class_name SonidosAtaques
extends RefCounted
## Qué suena en cada ataque de cada personaje. Para cambiar uno, se cambia el
## nombre acá (los nombres y sus archivos están en la tabla SONIDOS de sonido.gd).
##
## Personaje -> nombre del ataque -> momento -> sonido. Momentos:
##   arranca: cuando empieza el movimiento.
##   sale: cuando el golpe se activa o el proyectil sale.
##   pega: cuando conecta.
## Lo que no está en la tabla usa el genérico (aire al lanzar, impacto al pegar).

const TABLA := {
	"Gonza": {
		"Te hago cosquillas": {"pega": "cosquillas"},
		"Te acoso": {"arranca": "corrida"},
		"Te paso un pedido": {"sale": "telefono", "pega": "teclazo"},
		"¿Ya pidieron comida?": {"arranca": "campana", "pega": "mordida"},
	},
	"Franco": {
		"Guitarrazo": {"pega": "guitarrazo"},
		"Guitarrazo cargado": {"pega": "guitarrazo"},
		"Estocada de guitarra": {"pega": "guitarrazo"},
		"Estocada cargada": {"pega": "guitarrazo"},
		"Barrida de guitarra": {"pega": "guitarrazo"},
		"Guitarrazo en el aire": {"pega": "guitarrazo"},
		"Estocada en el aire": {"pega": "guitarrazo"},
		"Agarre": {"pega": "guitarrazo"},
		"Riff de guitarra": {"sale": "riff", "pega": "nota"},
		"¡Néstor está vivo!": {"arranca": "solo"},
	},
	"Elias": {
		"Paquetazo": {"arranca": "golpe_fuerte_aire", "pega": "panzazo"},
		"Modo tortuga": {"arranca": "caparazon", "pega": "casco"},
	},
	"Ian": {
		"Teclazo": {"pega": "teclazo"},
		"Teclazo cargado": {"pega": "teclazo"},
		"Teclazo en el aire": {"pega": "teclazo"},
		"Compré medialunas": {"pega": "mordida"},
		"Hay pollos por todos lados": {"sale": "gallina", "pega": "crujido"},
		"Hee hee": {"arranca": "hee_hee"},
		"Pedido en camino": {"arranca": "bip", "sale": "moto_pasa", "pega": "choque"},
	},
	"Katana": {
		"Clinch": {"pega": "reinicio"},
		"La docena x 12 lucas": {"sale": "golpe_aire", "pega": "crujido"},
		"Corte Pendrive": {"arranca": "espada", "pega": "usb"},
		"Corte de impuestos": {"arranca": "espada", "sale": "corte", "pega": "corte"},
	},
	"El Psico": {
		"Gas": {"sale": "gas"},
		"Modo Frío": {"sale": "aire_frio", "pega": "hielo"},
		"Aires": {"sale": "aire_frio", "pega": "choque"},
	},
	"Fede": {
		"Agarre": {"pega": "pesas"},
		"La peluca": {"sale": "soplido", "pega": "cachetada"},
		"Monster Rush": {"arranca": "lata"},
		"Rasenshuriken Monster": {"arranca": "energia", "sale": "soplido", "pega": "explosion"},
	},
	"Tizi": {
		"El auto": {"arranca": "motor", "pega": "choque"},
		"Chancletazo": {"sale": "golpe_aire", "pega": "chancletazo"},
		"Biblia": {"sale": "papel", "pega": "libro"},
		"Modo Super Pachoncito": {"sale": "aura"},
	},
	"Mateo": {
		"Cachetada": {"pega": "cachetada"},
		"Cachetada cargada": {"pega": "cachetada"},
		"Choripán": {"sale": "golpe_aire", "pega": "crujido"},
		"Polenta": {"sale": "golpe_aire", "pega": "splat"},
		"Escupefuego": {"arranca": "motor", "sale": "llamarada", "pega": "quemado"},
	},
	"Gabi": {
		"Cascazo": {"pega": "casco"},
		"La balanza": {"pega": "balanza"},
		"Empujón de la balanza": {"pega": "pesas"},
		"Paseo de perros": {"arranca": "ladridos", "pega": "dentellada"},
		"TP": {"arranca": "teclado", "pega": "casco"},
		"La caja trabada": {"arranca": "error_ventana"},
	},
	"Doris": {
		"Llegó el sobre": {"arranca": "chasquido"},
		"Sobre": {"sale": "papel", "pega": "cachetada"},
		"Panzazo": {"arranca": "golpe_fuerte_aire", "pega": "panzazo"},
		"Cartel": {"sale": "error_cartel"},
	},
	"Capitán Delphi": {
		"Estocada": {"pega": "lanza"},
		"Estocada cargada": {"pega": "lanza"},
		"Estocada baja": {"pega": "lanza"},
		"Lanzazo en el aire": {"pega": "lanza"},
		"Lanzazos": {"pega": "lanza"},
		"Escudazo": {"pega": "escudo"},
		"Escudazo cargado": {"pega": "escudo"},
		"Escudazo en el aire": {"pega": "escudo"},
		"End!": {"pega": "escudo"},
		"¡Por Delphi!": {"arranca": "marcha", "pega": "escudo"},
		"Access Violation": {"sale": "error_ventana"},
		"Invalid Floating point": {"sale": "error_ventana"},
		"Error: no hay error": {"sale": "error_ventana"},
	},
	"Mr. Increíble": {
		"Latigazo con el mouse": {"arranca": "latigo"},
		"Latigazo bajo": {"arranca": "latigo"},
		"Latigazo en el aire": {"arranca": "latigo"},
		"Tecladazo": {"pega": "teclazo"},
		"Tecladazo en el aire": {"pega": "teclazo"},
		"Monitor de tubo": {"pega": "monitor"},
		"JOIN": {"arranca": "teclado", "pega": "columnas"},
		"Rollback": {"arranca": "rebobinar"},
		"DELETE sin WHERE": {"arranca": "teclado", "pega": "borrado"},
	},
}


static func buscar(personaje: String, a: AttackData, momento: String) -> String:
	var suyos: Dictionary = TABLA.get(personaje, {})
	return String((suyos.get(a.nombre, {}) as Dictionary).get(momento, ""))
