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
Menú → JUGAR → selección de personaje → pelea (J1 vs bot con el Genérico).
En la selección: flechas para mover, A o Enter para elegir, Esc para volver.
- Fila 1: el equipo de Tecnolar (Gonza, Franco, Elias, Fede, Ian, El Psico, Katana, Mateo, Gabriel, Tizi). Solo Gonza está libre.
- Fila 2: el Genérico (lo usa el bot) y lugares vacíos.
- Stats (1-10): Defensa, Ataque, Velocidad y Rango. Los personajes programados las calculan solas (`CharacterData`); el resto usa los valores de diseño de `EQUIPO` en `scripts/ui/seleccion_personaje.gd`.
- Íconos de la grilla: `icons/<id>.png` (120×160). Si falta, usa un `icons/bloqueado_NN.png`.

## Dónde está cada cosa
- `scripts/ui/`: menú principal y selección de personaje.
- `scripts/personajes/generico.gd`: **números del personaje** (vida, velocidades, daño y frames de cada ataque). Para balancear, se toca acá.
- `scripts/data/`: fichas de personaje (`CharacterData`) y de ataque (`AttackData`).
- `scripts/control/`: controladores (jugador, bot). El luchador no sabe quién lo maneja.
- `scripts/pelea/luchador.gd`: máquina de estados, carga, bloqueo, hurtboxes y dibujo del luchador.
- `scripts/pelea/pelea.gd`: rounds, tiempo, golpes, hitstop, ulti, pausa.
- `scripts/pelea/hud.gd`: barras de vida, tiempo, barra de ulti, cooldowns, mensajes.
- `scripts/core/controles.gd`: teclas y joystick de los dos jugadores.

## Personajes con sprites
- Cada personaje con dibujo tiene `personajes/<Nombre>/sprites/<animación>.png`: tiras de 4 frames de 560×400, fondo transparente, pies en (280, 380) y 300 px de alto parado.
- Animaciones: idle, walk, jump, crouch, block, punch, kick, low_kick, jump_punch, jump_kick, grab, hit, ko, victory, especial_1, especial_2, proyectil, ulti.
- Las hojas originales (JPEG con fondo magenta) quedan en `personajes/<Nombre>/`; las tiras se generan a partir de ellas.
- Los golpes cargados usan la misma animación que el normal. Caminar para atrás es la caminata al revés.

## Textos de los ataques
Los ataques 6 a 9 (agarre, especial 1, especial 2 y ulti) siempre dicen algo: `dialogos` en cada ataque. Si hay más de un texto, sale uno al azar.

## Doble salto
`saltos_extra = 1` en el CharacterData. El segundo salto es más corto (70% del normal, o `fuerza_doble_salto`).
Lo van a tener: Franco, Fede, Ian, Katana, Mateo y Tizi (marcado en `EQUIPO`). Gonza no, y salta más bajo que el resto.

