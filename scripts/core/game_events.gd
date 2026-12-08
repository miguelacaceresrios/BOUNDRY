extends Node
## Bus de eventos global. Desacopla simulación, economía, construcción e interfaz.

# --- Simulación ---
## Una pieza del tablero fue golpeada por la bola y otorga [param base_points].
signal part_hit(part: Node2D, base_points: int)
## Una pieza suma [param amount] golpes extra al combo actual.
signal combo_boosted(amount: int)
## La bola salió del tablero por el drenaje.
signal ball_drained
## La bola fue disparada desde el lanzador.
signal ball_launched
## Carga actual del lanzador, de 0.0 a 1.0.
signal launch_charge_changed(charge: float)

# --- Economía ---
## Puntos ganados (ya multiplicados) en una posición global del mundo.
signal points_awarded(amount: int, at: Vector2)
signal currency_changed(amount: int)
signal combo_changed(count: int, multiplier: float)

# --- Construcción ---
## La interfaz pide empezar a colocar una pieza ([PartDefinition]).
signal build_requested(definition: Resource)
## Cambió la pieza en colocación; [code]null[/code] si se salió del modo construcción.
signal build_mode_changed(definition: Resource)
## Se colocó una pieza nueva en el tablero.
signal part_placed(part: Node2D, definition: Resource)

# --- Run ---
## Empezó una run. [param info]: seed, pattern_name.
signal run_started(info: Dictionary)
## Empezó una ronda contra [param enemy_name].
signal round_started(round_number: int, enemy_name: String, enemy_description: String)
signal enemy_hp_changed(hp: int, max_hp: int)
## Un enemigo saboteó algo; [param text] se muestra en [param at].
signal enemy_acted(text: String, at: Vector2)
signal balls_changed(balls_left: int, max_balls: int)
## Se derrotó al enemigo de la ronda y se cobró [param bonus].
signal round_won(round_number: int, bonus: int)
## Se acabaron las bolas. [param stats]: round, rounds_cleared, scrap_earned, scrap_total, best_round.
signal run_lost(stats: Dictionary)
