# Tecno Brawl 2 — beta 1

Proyecto de Godot 4 (probado en 4.3; abre igual en versiones más nuevas).
Los personajes con sprites (Gonza) usan sus dibujos; el resto se dibuja por código.

## Controles (Jugador 1)
| Acción | Teclado | Joystick (Xbox) |
|---|---|---|
| Moverse / saltar / agacharse | ← → / ↑ / ↓ | Cruceta o stick |
| Doble salto (solo algunos personajes) | ↑ en el aire | ↑ en el aire |
| Piña (mantener = cargada) | A | X |
| Patada (mantener = cargada) | S | A |
| Bloquear (↓ + D = bloqueo bajo) | D | RB |
| Golpe bajo (agachado) | ↓ + A o ↓ + S | ↓ + X o ↓ + A |
| Agarre | A + S | X + A |
| Especial 1 | Q | Y |
| Especial 2 | W | B |
| Ulti (barra llena) | E (o Q + W) | LB |
| Pausa / ver hitboxes | Esc / F1 | Start |

Los controles también se ven en el juego: menú principal → CONTROLES, o en la pausa → Controles.
El Jugador 2 tiene un mapeo provisorio (I J K L + numpad 1-6) hasta que se diseñe el modo de 2 jugadores.

## Sonido
`scripts/core/sonido.gd` (autoload `Sonido`): tabla de qué suena en cada momento. Usa el pack de Kenney de `sound/Audio/` (CC0) y los "whoosh" propios de `sonidos/`.
Un ataque puede tener su sonido propio con `sonido` (al lanzarlo) y `sonido_impacto` (al pegar); si están vacíos usa los genéricos.

## Flujo
Menú → JUGAR → selección de personaje → dificultad → pelea (J1 vs CPU). Menú → JUGAR EN LAN → ver "Multijugador LAN".
En la selección: flechas para mover, A o Enter para elegir, Esc para volver.
- Fila 1: el equipo de Tecnolar (Gonza, Franco, Elias, Ian, Katana, El Psico, Fede, Tizi, Mateo, Gabi). Libres: Gonza, Franco, Elias, Ian, Katana y Tizi. El bot es el siguiente libre después del tuyo.
- Fila 2: **Aleatorio** (elige uno de los jugables al azar; el bot es el siguiente libre después del que salió) y personajes futuros bloqueados (Puff, Bombardilo, Linyera, Wolverine, Ojos Locos, IT del Abastecedor, Falso Viernes, Mr. Increíble, Capitán Delphi; lista `FUTUROS`).
- Stats (1-10): Defensa, Ataque, Velocidad y Rango. Los personajes programados las calculan solas (`CharacterData`); el resto usa los valores de diseño de `EQUIPO` en `scripts/ui/seleccion_personaje.gd`.
- Íconos de la grilla: `icons/<id>.png` (120×160). Si falta, usa un `icons/bloqueado_NN.png`.

## CPU (pelea contra la máquina)
Después de elegir tu personaje y el del rival se elige la dificultad con ← →: **Práctica** (el bot quieto de siempre), **Fácil**, **Intermedio** o **Difícil**. Se recuerda la última elegida.
La IA está en `scripts/control/controlador_bot.gd` (`ControladorBot`): aprieta botones como un jugador. Ve al rival con atraso (tiempo de reacción), tira un dado una vez por cada ataque que ve venir para decidir si bloquea, a veces castiga golpes fallados o recibe saltos con una piña, y cada tanto decide un plan (acercarse, pegar, especial, saltar, esperar, alejarse).
La dificultad son solo los números de `NIVELES` (reacción, bloqueo, agresividad, combos, errores…). Difícil es el máximo pero está pensado para ganarle sin sufrir: reacciona como una persona atenta, no perfecto.

## Modo Historia
Menú → MODO HISTORIA → elegís un capítulo → elegís tu personaje → peleás combate por combate contra la CPU en un orden fijo.
- **Capítulo 1 – Entrevista** (2 combates): Gonza y Franco, los dos en Fácil. Arranca desbloqueado.
- **Capítulo 2 – Torre Office Park** (7 combates): Ian (Fácil), Katana (Fácil), Tizi (Intermedio), Fede (Intermedio), Elias (Intermedio), Franco (Difícil) y Gonza (Difícil). Se desbloquea al ganar la Entrevista.
- **Capítulos 3 y 4:** se ven bloqueados, sin nombre, hasta la versión 1.0.
- Cada capítulo muestra solo su título; los bloqueados, solo un candado. Los combates que todavía no llegaste también se ven como "???" y se revelan al llegar.
- La dificultad de cada combate es interna: no se muestra en ningún lado.
- Si perdés: Reintentar o Abandonar. La vida se recupera en cada combate; cada pelea es al mejor de 3 rounds.
- El progreso (qué capítulos completaste) se guarda en la PC: `user://progreso.cfg` (en Windows, `%APPDATA%\Godot\app_userdata\Tecno Brawl 2\progreso.cfg`). Para empezar de cero, se borra ese archivo.
- Para cambiar capítulos, rivales, orden o dificultad se toca solo `CAPITULOS` en `scripts/torre/torre.gd`.

## Multijugador LAN
Menú → JUGAR EN LAN. Las dos PCs tienen que estar en la misma red (Wi-Fi o cable) y tener **la misma versión** del juego.
- **Crear sala**: le ponés nombre y queda esperando; muestra tu IP.
- **Buscar salas**: aparecen solas las salas de la red (la PC que crea la sala avisa por broadcast UDP una vez por segundo).
- **Conectar por IP**: si la sala no aparece en la lista (algunas redes bloquean el broadcast), se escribe la IP que muestra la otra PC.
- El que crea la sala es el J1 (izquierda) y el que se une el J2. Cada uno juega con los controles del J1 en su teclado o joystick.
- Selección: cada uno elige el suyo; cuando los dos eligieron, arranca. Esc con el personaje elegido = cambiarlo; Esc antes = salir de la sala.
- Pelea: Esc abre un menú pero **la pelea no se pausa** (tu luchador queda quieto mientras está abierto). Al final, revancha si aceptan los dos (A o Enter).
- Si el rival se va o se corta la red, se vuelve al menú LAN con el aviso.
- Puertos: 7777 (partida, UDP) y 7778 (búsqueda de salas, UDP). La primera vez Windows pregunta si el juego puede usar la red: aceptar en **redes privadas**.

Cómo funciona (`scripts/core/red.gd` = autoload `Red`, `scripts/pelea/lockstep.gd`): las dos PCs simulan la pelea entera y por la red solo viajan los botones de cada frame. Un frame se simula cuando están los botones de los dos, y lo que apretás se aplica 3 frames después (50 ms) para que llegue a tiempo. Por eso **todo lo que pasa en la pelea tiene que dar igual en las dos PCs**: nada de `randf()`, `pick_random()` ni `Engine.get_physics_frames()` en la lógica de pelea (usar `frame_sim`), y nada de leer el teclado directo en `Pelea`/`Luchador` (los botones llegan por el `Controlador`). Lo visual (temblor, textos, sonidos, diálogos) sí puede ser al azar. Cada segundo las PCs comparan un resumen del estado; si no coincide sale "Las PCs se desincronizaron" en pantalla.
Si se cambian números de personajes o reglas, subir `VERSION` en `red.gd` para que no se junten versiones distintas.

## Dónde está cada cosa
- `scripts/torre/`: Modo Historia (`torre.gd` = capítulos y progreso, `menu_historia.gd` = elegir capítulo, `pantalla_torre.gd` = la torre de cada capítulo).
- `scripts/ui/`: menú principal, menú LAN (`menu_lan.gd`) y selección de personaje.
- `scripts/core/red.gd`: salas, búsqueda en la red y mensajes entre las dos PCs. `scripts/pelea/lockstep.gd`: sincronización de la pelea online.
- `scripts/personajes/<nombre>.gd` (gonza, franco, elias, ian, katana, tizi, generico): **números de cada personaje** (vida, velocidades, daño y frames de cada ataque). Para balancear, se toca acá.
- `scripts/data/`: fichas de personaje (`CharacterData`) y de ataque (`AttackData`).
- `scripts/control/`: controladores (jugador, bot quieto, IA de la CPU, red). El luchador no sabe quién lo maneja.
- `scripts/pelea/luchador.gd`: máquina de estados, carga, bloqueo, hurtboxes y dibujo del luchador.
- `scripts/pelea/pelea.gd`: rounds, tiempo, golpes, hitstop, ulti, pausa.
- `scripts/pelea/hud.gd`: barras de vida, tiempo, barra de ulti, cooldowns, mensajes.
- `scripts/core/controles.gd`: teclas y joystick de los dos jugadores.

## Personajes con sprites
- Cada personaje con dibujo tiene `personajes/<Nombre>/sprites/<animación>.png`: tiras de 4 frames de 560×400, fondo transparente, pies en (280, 380) y 300 px de alto parado.
- Animaciones: idle, walk, jump, crouch, block, punch, kick, low_kick, jump_punch, jump_kick, grab, hit, ko, victory, especial_1, especial_2, proyectil, ulti. Extras: rayo (Franco), caparazon (Elias), moonwalk y moto (Ian).
- Las hojas originales (JPEG con fondo magenta) quedan en `personajes/<Nombre>/`; las tiras se generan a partir de ellas.
- Los golpes cargados usan la misma animación que el normal. Caminar para atrás es la caminata al revés.

## Textos de los ataques
Los ataques 6 a 9 (agarre, especial 1, especial 2 y ulti) siempre dicen algo: `dialogos` en cada ataque. Si hay más de un texto, sale uno al azar.

## Doble salto
`saltos_extra = 1` en el CharacterData. El segundo salto es más corto (70% del normal, o `fuerza_doble_salto`).
Lo tienen Franco, Ian, Katana y Tizi; lo van a tener: Fede y Mateo (marcado en `EQUIPO`). Gonza no, y salta más bajo que el resto.


## Mecánicas especiales (opciones de `AttackData`)
- `cruza_lado`: agarre que deja al rival del otro lado (Elias).
- `proyectil_tipo`: "recto", "arco" (pollos de Ian, con `proyectil_cantidad`, `proyectil_vy` y `proyectil_gravedad`), "cae" (factura de Elias: marca el piso y cae sobre el rival después de `proyectil_espera`) o "vehiculo" (moto de Ian: cruza toda la pantalla).
- `armadura` e `inmune_proyectiles`: el caparazón de Elias aguanta un golpe y los proyectiles lo atraviesan.
- `anim_activo`: tira que se repite mientras el ataque está activo (caparazon, moonwalk).
- `secuencia`: combo encadenado (ulti de Elias: piña, piña, patada, piña). Si el primero conecta, el resto entra seguro.
- `ralentiza_al_usar`: pone lento al rival apenas se usa, sin pegarle (moonwalk de Ian).
- `enchufa_frames` y `roba_medidor`: el Corte Pendrive de Katana deja al rival trabado con "Copiando…", lo expulsa y le roba barra de ulti.
- `corte_pantalla`: la ulti de Katana parte la pantalla a la mitad (shader en `pelea.gd`).
- `anim`: tira propia del ataque (Paquetazo de Elias, especiales de Katana).
- `transforma` (ulti de Tizi, "Modo Super Pachoncito"): recupera vida y por `transformacion_frames` va más rápido y cambia ataques (`ataques_transformado` en CharacterData). Usa los sprites de `personajes/Tizi/sprites_traje/`; si falta alguno, el normal con tinte dorado. Si lo noquean, se corta.
- Rango de especiales: si el dash espera a la preparación (`anim_activo`, `dialogo_al_activar`, `secuencia`), solo cuenta el tiempo activo, igual que en la pelea.
- Bloqueo de ultis: `no_bloqueable` (rayo de Franco: se esquiva agachado o muy alto; moto de Ian: solo saltando), `solo_bloqueo_bajo` (corte de Katana: solo agachado y bloqueando), `chip_por_golpe` (Gonza: 75% el 1er golpe bloqueado y 100% los demás; Elias: 100%) y `cancela_tras_bloqueos` (Elias: 2 bloqueados seguidos cortan la ráfaga).
