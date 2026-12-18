class_name AttackData
extends Resource
## Ficha de un ataque. Todos los frames son a 60 fps y ANTES de aplicar
## la velocidad de ataque del personaje (que los divide).

enum Nivel { ALTO, MEDIO, BAJO }

@export var id: String = ""
@export var nombre: String = ""

@export_group("Daño")
@export var danio: float = 50.0
## Porcentaje del daño que pasa aunque el rival bloquee (0.2 = 20%).
@export var chip: float = 0.0
## ALTO y MEDIO se bloquean parado o agachado. BAJO solo agachado.
@export var nivel: Nivel = Nivel.MEDIO

@export_group("Frames")
@export var startup: int = 5
@export var active: int = 3
@export var recovery: int = 10
@export var hitstun: int = 16
@export var blockstun: int = 10
## Frames que se congela todo al conectar (sensación de impacto).
@export var hitstop: int = 5

@export_group("Golpe")
## Caja de golpe relativa a los pies del luchador, mirando a la derecha.
@export var hitbox: Rect2 = Rect2(25, -150, 80, 24)
@export var empuje: float = 4.0
## Si es mayor a 0, levanta al rival por el aire.
@export var lanza: float = 0.0
@export var golpes: int = 1
@export var intervalo_golpes: int = 0
@export var temblor: bool = false

@export_group("Tipo")
@export var es_agarre: bool = false
@export var agachado: bool = false
@export var dash_velocidad: float = 0.0
@export var es_proyectil: bool = false
@export var proyectil_velocidad: float = 9.0
@export var proyectil_radio: float = 22.0
@export var proyectil_origen: Vector2 = Vector2(50, -110)

@export_group("Uso")
## Cooldown en frames (60 = 1 segundo).
@export var cooldown: int = 0
@export var medidor_al_usar: float = 0.0
## Qué dibujo usa el luchador al hacer este ataque.
@export var pose: String = "pina"
## Textos que dice el personaje al usar el ataque (se elige uno al azar).
## Los ataques 6 a 9 (agarre, especiales y ulti) siempre llevan texto.
@export var dialogos: Array = []
## Sonido propio al lanzar el ataque y al pegar (nombre de la tabla de Sonido).
## Vacío = usa el genérico.
@export var sonido: String = ""
@export var sonido_impacto: String = ""

@export_group("Efectos especiales")
## Si pega (no bloqueado), el rival queda lento estos frames (60 = 1 segundo).
@export var ralentiza_frames: int = 0
## Cuánto lo frena: 0.5 = se mueve y ataca a la mitad de velocidad.
@export var ralentiza_factor: float = 0.5
## Rayo: se dibuja a lo largo de toda la hitbox mientras está activo.
@export var es_rayo: bool = false
## Ralentiza al rival apenas se usa (sin tener que pegarle), con ralentiza_frames.
@export var ralentiza_al_usar: bool = false
## Agarre que deja al rival del otro lado (Elias).
@export var cruza_lado: bool = false
## Tira de sprites propia del ataque (ej. "paquetazo"). Si el personaje todavía
## no la tiene, usa anim_respaldo.
@export var anim: String = ""
@export var anim_respaldo: String = "punch"
## Agarre que trae al rival hasta pegado adelante en vez de empujarlo (Ian).
@export var atrae: bool = false
## Golpes que aguanta sin frenarse mientras hace el ataque (caparazón de Elias).
@export var armadura: int = 0
## No se puede cancelar: si le pegan mientras lo hace, recibe el daño pero sigue
## (ultis de Franco, Ian, Katana y Fede). Si el golpe lo noquea, cae igual.
@export var no_cancelable: bool = false
## Las ultis no se bloquean, salvo las que tienen esto (Katana: agachado y
## bloqueando; igual el bloqueo tapa como máximo 75 de daño).
@export var ulti_bloqueable: bool = false
## Si es mayor a 0, el daño es esta parte de la vida máxima del rival (ulti de
## Katana: 0.33) en vez de "danio".
@export var danio_pct_vida_rival: float = 0.0
## Mientras hace el ataque, los proyectiles lo atraviesan.
@export var inmune_proyectiles: bool = false
## Tira que se repite mientras el ataque está activo (caparazón, moonwalk).
## La preparación usa la tira del ataque hacia adelante y la recuperación al revés.
@export var anim_activo: String = ""
## La tira de anim_activo se dibuja de espaldas al rival (moonwalk: avanza
## hacia el rival caminando "para atrás").
@export var anim_activo_de_espaldas: bool = false
## Apenas toca al rival (golpe o bloqueo) el ataque se corta y pasa a la
## recuperación (moonwalk de Ian).
@export var corta_al_pegar: bool = false
## El diálogo sale cuando termina la preparación (después de la pausa), no al
## arrancar el ataque (ulti de Elias).
@export var dialogo_al_activar: bool = false
## "Se enchufa" al rival al pegar (Corte Pendrive de Katana): lo deja trabado
## estos frames con una barrita de "Copiando…", después lo expulsa y le roba
## roba_medidor de barra de ulti.
@export var enchufa_frames: int = 0
@export var roba_medidor: float = 0.0
## Corta la pantalla a la mitad con una línea horizontal (ulti de Katana).
@export var corte_pantalla: bool = false
## Segundo diálogo: reemplaza al primero cuando termina la preparación
## (ulti de Katana: "Corte..." y al cortar "...¡de impuestos!").
@export var dialogo_activo: String = ""
## Mientras dura el ataque, el cuerpo que se puede golpear es esta caja en vez
## del cuerpo normal (el auto de Tizi).
@export var hurtbox_ataque: Rect2 = Rect2()
## Con anim_activo: tira para la recuperación (hacia adelante). Vacío = la del
## ataque al revés.
@export var anim_recuperacion: String = ""
## Efecto que se dibuja detrás mientras el ataque está activo (la estela verde
## del Monster Rush de Fede) y su escala.
@export var estela: String = ""
@export var estela_escala: float = 1.0
## Con anim: la preparación se reparte en 3 tiempos (frames 0, 1 y 2) y el
## frame 3 queda desde que sale el golpe (ulti de Fede: latas, tomar,
## cargar y lanzar).
@export var anim_prepara_en_3: bool = false
## Invocación (especial 1 de Adrian): al salir el golpe aparece este ayudante
## adelante ("lore"). El ataque en sí no pega; el daño y la caja son los del dash
## del ayudante.
@export var invoca: String = ""
## Ataque de lo que tira otro (los sobres de Lore, los carteles de la ulti de Adrian).
var sub_ataque: AttackData = null
## Ulti de Adrian: carteles que salen volando hacia el rival mientras dura el
## activo, uno cada intervalo_carteles frames, y los frames que vuelan (corto alcance).
@export var carteles: Array = []
@export var intervalo_carteles: int = 10
@export var cartel_vida: int = 24
## Gas (especial 1 del Psico): al salir el golpe lo rodea una nube que lo sigue
## gas_frames frames. La caja es la hitbox del ataque; hace gas_danio por cada
## segundo (60 frames) que el rival está adentro. No frena al rival.
@export var gas_frames: int = 0
@export var gas_danio: float = 0.0
## Frames que dura el proyectil (0 = hasta salir de la pantalla). Tipo "fijo":
## queda quieto donde aparece (aire del Psico) y empuja una sola vez.
@export var proyectil_vida: int = 0
## Tipo "cae" con varios: distancia en x entre uno y otro (ulti del Psico).
@export var proyectil_separacion: float = 0.0
## Entre todos los que salen juntos pegan una sola vez (ulti del Psico).
@export var proyectil_un_golpe: bool = false
## Tipo "cae": se ve arriba del rival mientras espera (aires del Psico), en vez
## de caer desde afuera de la pantalla.
@export var proyectil_visible_esperando: bool = false
## Varios proyectiles de la misma tirada: si pega más de uno, el segundo que pega
## hace este extra (0.33 = +33%); solo uno lo tiene (pollos de Ian).
@export var bonus_varios_golpes: float = 0.0
## Transformación (ulti de Tizi): al terminar la preparación activa el modo
## transformado del personaje (ver CharacterData.transformacion_*).
@export var transforma: bool = false

@export_group("Capitán Delphi")
## Al terminar el activo (o apenas pega, con corta_al_pegar) sale enseguida este
## otro ataque, sin recuperación en el medio ("¡Por Delphi!": dash -> lanzazos).
@export var encadena: String = ""
## Con varios golpes: repite el dibujo del golpe una vez por cada intervalo_golpes.
@export var anim_por_golpe: bool = false
## Agarre en dos tiempos ("Begin... End!"): después de agarrar lo retiene estos
## frames y recién ahí pega sub_ataque. El rival tiene UN intento de escaparse
## apretando bloqueo de nuevo en los últimos agarre_ventana frames; si le sale,
## no hay segundo golpe y el que agarró queda lento agarre_lento frames.
@export var agarre_espera: int = 0
@export var agarre_ventana: int = 0
@export var agarre_lento: int = 0
## Especial de música: vinilo, bola disco y gallina (en ese orden), cada uno con
## su ataque. La bola sale mezcla_espera_1 frames después del vinilo y la gallina
## mezcla_espera_2 frames después de que la bola toca el piso. El cooldown
## arranca al salir la gallina, o cuando le cortan el especial.
var mezcla: Array = []
@export var mezcla_espera_1: int = 30
@export var mezcla_espera_2: int = 15
## Ulti: ventanas de error que caen sobre el rival, una cada intervalo_ventanas.
var ventanas: Array = []
@export var intervalo_ventanas: int = 30
## Texto de la ventana (el proyectil se dibuja como una ventana de error).
@export var ventana_texto: String = ""
## El proyectil no desaparece al pegar: sigue su camino sin volver a pegar.
@export var proyectil_sigue: bool = false
## Si pega (no bloqueado), el rival queda "drogado" estos frames: se le invierten
## izquierda y derecha.
@export var invierte_frames: int = 0

@export_group("Mr. Increíble")
## JOIN: sale una columna al lado del que lo tira y otra aparece un poco detrás
## del rival. La primera avanza y pega (join[0]); si el rival termina chocando
## contra la otra, recibe el segundo golpe (join[1]).
var join: Array = []
## Cuánto detrás del rival aparece la otra columna, y hasta dónde llega el JOIN.
@export var join_detras: float = 95.0
@export var join_alcance: float = 560.0
## dialogos[0] si el rival está a la izquierda, dialogos[1] si está a la derecha.
@export var dialogo_segun_lado: bool = false
## Este golpe no baja por el escalado de combos.
@export var sin_escalado: bool = false
## Rollback: dash hacia atrás (dash_velocidad negativa) y al llegar recupera el
## daño recibido en los últimos rollback_frames, hasta rollback_tope. Solo pega
## en los primeros 4 frames del dash. Si lo cortan antes, no se cura.
@export var rollback_frames: int = 0
@export var rollback_tope: float = 0.0
## Ulti "DELETE sin WHERE": ancho de la zona que se marca donde está el rival al
## tirarla. Al terminar la preparación pega a quien siga adentro.
@export var zona_ancho: float = 0.0

@export_group("Mateo")
## Proyectil que va cambiando: cada uso tira el siguiente de la lista (choripán,
## polenta, choripán...). Vacío = tira siempre el propio ataque.
var alterna: Array = []
## Tira que se ve cuando el proyectil revienta: frame 0 en el aire, 2 en el piso.
@export var proyectil_salpica: String = ""
## Agarre en dos tiempos: en los últimos frames de la espera sale el flash.
@export var agarre_flash: int = 0
## Escupefuego: el luchador se dibuja adentro del auto y la hitbox es la
## llamarada que sale del caño de escape. El fuego no cuenta como parte del cuerpo.
@export var auto_fuego: bool = false
## Ulti "Storytime": golpes del relato, en orden (cada uno con su frase en
## dialogos y cuándo pega en relato_en). Vacío = no es un relato.
var relato: Array = []
## Frame del relato en que dice cada frase y en que pega cada golpe.
var relato_dice: Array = []
var relato_en: Array = []
## Entra en la historia si está en el piso y a esta distancia o menos.
@export var relato_alcance: float = 0.0
@export var relato_remate: String = ""
## Texto al pegar, en vez de "¡HIT!".
@export var etiqueta: String = ""
## Sus golpes no cuentan para la frase de los 3 golpes (dialogo_combo).
@export var sin_dialogo_combo: bool = false

@export_group("Gabi")
## TP ("Bastión teamviewer"): aparece detrás del rival tp_antes frames antes de
## pegar. Con la flecha para atrás apretada se va tp_escape px y no pega.
@export var teletransporte: bool = false
@export var tp_antes: int = 10
@export var tp_escape: float = 280.0
## Relato con la luz prendida: las frases salen como cartel rojo sobre el rival.
@export var relato_con_luz: bool = false
## Paseo de perros: la hitbox son los dos perros, que van adelante con la correa
## (no cuentan como parte del cuerpo).
@export var perros: bool = false
## Agarre de la balanza: mientras lo retiene, el rival está arriba de la balanza.
@export var balanza: bool = false
## La stat de Ataque cuenta todos los golpes del ataque, no uno solo.
@export var stat_suma_golpes: bool = false

@export_group("Bloqueo de ultis")
## No se puede bloquear: solo se esquiva (rayo de Franco, moto de Ian).
@export var no_bloqueable: bool = false
## Solo se bloquea agachado y bloqueando a la vez (corte de Katana).
@export var solo_bloqueo_bajo: bool = false
## Daño que entra al bloquear cada golpe (1.0 = todo). El último valor se
## repite para los golpes siguientes. Vacío = usa chip.
@export var chip_por_golpe: Array = []
## Si se bloquean estos golpes seguidos, el ataque se corta (ulti de Elias).
@export var cancela_tras_bloqueos: int = 0
## Combo: ids de ataques que se encadenan uno detrás de otro, cada intervalo_golpes
## frames (ulti de Elias). Si el primero conecta, el resto entra seguro.
@export var secuencia: Array = []

@export_group("Proyectil (más opciones)")
## "recto" (va derecho), "arco" (con gravedad), "cae" (cae desde arriba sobre
## el rival, después de proyectil_espera), "vehiculo" (entra desde el borde de
## atrás y cruza toda la pantalla), "fijo" (queda quieto adelante), "rueda" (cae
## en el medio de los dos y rueda hacia el rival) o "salta" (va por el piso
## dando un saltito cada tanto). "join" y "join_fija": las columnas de Mr. Increíble.
@export var proyectil_tipo: String = "recto"
@export var proyectil_cantidad: int = 1
## Velocidad vertical inicial de cada proyectil (tipo "arco"), uno por proyectil.
@export var proyectil_vy: Array = []
@export var proyectil_gravedad: float = 0.0
@export var proyectil_espera: int = 0
## Tamaño de la caja de golpe; si es cero usa proyectil_radio.
@export var proyectil_tamano: Vector2 = Vector2.ZERO
## Tira de sprites que usa el proyectil.
@export var proyectil_sprite: String = "proyectil"
## Corre la caja de golpe del proyectil respecto de donde se dibuja (moto de Ian).
@export var proyectil_caja_offset: Vector2 = Vector2.ZERO
## Hasta dónde llega el proyectil, para la stat de Rango (0 = lejos, 560 px).
@export var proyectil_alcance: float = 0.0
