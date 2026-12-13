# Tecno Brawl 2 — beta 1

Proyecto de Godot 4 (probado en 4.3; abre igual en versiones más nuevas).
No usa imágenes: todo se dibuja por código hasta que haya arte.

## Controles (Jugador 1)
| Acción | Tecla | Joystick (Xbox) |
|---|---|---|
| Moverse / saltar / agacharse | A D / W / S | Cruceta o stick |
| Piña (mantener = cargada) | F | X |
| Patada (mantener = cargada) | G | A |
| Bloquear (S + H = bloqueo bajo) | H | RB |
| Especial 1: Embestida | R | Y |
| Especial 2: Bola Tecno | T | B |
| Agarre | F + G | X + A |
| Patada baja | S + G | abajo + A |
| Ulti: Ráfaga Tecno (barra llena) | R + T | Y + B |
| Pausa / ver hitboxes | Esc / F1 | Start |

El Jugador 2 ya está mapeado (flechas + numpad 1-5), pero la beta lo maneja el bot quieto.
Para probar 1 vs 1: en `scripts/pelea/pelea.gd` cambiar `ControladorBotQuieto.new()` por `ControladorJugador.new(2)`.

## Flujo
Menú → JUGAR → selección de personaje (grilla de 2×10, solo el Genérico libre) → pelea.
En la selección: A/D/W/S o flechas para mover, F o Enter para elegir, Esc para volver.
Para sumar un personaje: en `scripts/ui/seleccion_personaje.gd`, `_ready()`, poné `roster[N] = TuPersonaje.crear()`.

## Dónde está cada cosa
- `scripts/ui/`: menú principal y selección de personaje.
- `scripts/personajes/generico.gd`: **números del personaje** (vida, velocidades, daño y frames de cada ataque). Para balancear, se toca acá.
- `scripts/data/`: fichas de personaje (`CharacterData`) y de ataque (`AttackData`).
- `scripts/control/`: controladores (jugador, bot). El luchador no sabe quién lo maneja.
- `scripts/pelea/luchador.gd`: máquina de estados, carga, bloqueo, hurtboxes y dibujo del luchador.
- `scripts/pelea/pelea.gd`: rounds, tiempo, golpes, hitstop, ulti, pausa.
- `scripts/pelea/hud.gd`: barras de vida, tiempo, barra de ulti, cooldowns, mensajes.
- `scripts/core/controles.gd`: teclas y joystick de los dos jugadores.
