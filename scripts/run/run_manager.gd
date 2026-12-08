class_name RunManager
extends Node
## Dirige una run: genera el tablero a partir de una semilla, encadena rondas
## contra enemigos, cuenta las bolas y decide cuándo se pierde.
##
## Los puntos que gana el jugador son daño contra el enemigo de la ronda.

const BALLS_PER_ROUND := 3
const BASE_ENEMY_HP := 120
const HP_GROWTH := 1.55
const STARTING_CURRENCY := 30
const STARTING_BUMPERS := 2
const ROUND_BONUS := 25
const NEXT_ROUND_DELAY := 1.5
const ENEMY_SCENE := preload("res://scenes/run/enemy.tscn")

@export var board: Board
@export var ball: Ball
@export var economy: Economy
## Semilla fija para pruebas; 0 = aleatoria.
@export var fixed_seed := 0

var rng := RandomNumberGenerator.new()
var run_seed := 0
var round_number := 0
var rounds_cleared := 0
var balls_left := BALLS_PER_ROUND
var enemy: Enemy = null
var is_over := false


func _ready() -> void:
	MetaProgress.ensure_loaded()
	run_seed = fixed_seed if fixed_seed != 0 else randi()
	rng.seed = run_seed
	GameEvents.points_awarded.connect(_on_points_awarded)
	GameEvents.ball_drained.connect(_on_ball_drained)
	# Se difiere para que la interfaz ya esté escuchando.
	_start_run.call_deferred()


func _start_run() -> void:
	var patterns := ContentRegistry.patterns()
	var pattern: SlotPattern = patterns[rng.randi() % patterns.size()]
	board.setup_slots(pattern.roll(rng))
	_place_starting_parts()
	economy.add_currency(STARTING_CURRENCY)
	GameEvents.run_started.emit({"seed": run_seed, "pattern_name": pattern.display_name})
	_start_round()


func _place_starting_parts() -> void:
	var bumper: PartDefinition = null
	for definition: PartDefinition in ContentRegistry.parts():
		if definition.id == &"bumper":
			bumper = definition
	if bumper == null:
		return
	for i in STARTING_BUMPERS:
		var free := board.free_slots()
		if free.is_empty():
			return
		board.place_in_slot(free[rng.randi() % free.size()], bumper.scene.instantiate())


func _start_round() -> void:
	round_number += 1
	balls_left = BALLS_PER_ROUND
	var definition := _pick_enemy()
	var hp := roundi(BASE_ENEMY_HP * pow(HP_GROWTH, round_number - 1) * definition.hp_multiplier)
	enemy = ENEMY_SCENE.instantiate()
	enemy.setup(definition, hp, board, ball, rng)
	enemy.died.connect(_on_enemy_died)
	board.add_enemy(enemy)
	GameEvents.round_started.emit(round_number, definition.display_name, definition.description)
	GameEvents.enemy_hp_changed.emit(hp, hp)
	GameEvents.balls_changed.emit(balls_left, BALLS_PER_ROUND)


func _pick_enemy() -> EnemyDefinition:
	var pool: Array[EnemyDefinition] = []
	for definition: EnemyDefinition in ContentRegistry.enemies():
		if definition.min_round <= round_number:
			pool.append(definition)
	return pool[rng.randi() % pool.size()]


func _on_points_awarded(amount: int, _at: Vector2) -> void:
	if is_instance_valid(enemy) and not is_over:
		enemy.take_damage(amount)


func _on_enemy_died() -> void:
	rounds_cleared += 1
	var bonus := ROUND_BONUS * round_number
	economy.add_currency(bonus)
	GameEvents.round_won.emit(round_number, bonus)
	GameEvents.enemy_acted.emit("¡Derrotado!", enemy.global_position)
	enemy.queue_free()
	enemy = null
	await get_tree().create_timer(NEXT_ROUND_DELAY, false).timeout
	if not is_over:
		_start_round()


func _on_ball_drained() -> void:
	if is_over or enemy == null:
		return
	balls_left -= 1
	GameEvents.balls_changed.emit(balls_left, BALLS_PER_ROUND)
	if balls_left <= 0:
		_lose()


func _lose() -> void:
	is_over = true
	var earned := MetaProgress.record_run(round_number, rounds_cleared)
	GameEvents.run_lost.emit({
		"round": round_number,
		"rounds_cleared": rounds_cleared,
		"scrap_earned": earned,
		"scrap_total": MetaProgress.scrap,
		"best_round": MetaProgress.best_round,
	})
