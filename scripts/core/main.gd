extends Node2D
## Orquesta la partida: mods, controles, lanzador, respawn de la bola y feedback.

## Mínimo para que la bola salga siempre del carril (~1090 con la gravedad actual).
const LAUNCH_MIN := 1150.0
const LAUNCH_MAX := 1600.0
## Segundos para cargar el lanzador al máximo.
const CHARGE_TIME := 1.0
## Velocidad máxima para considerar que la bola está quieta en el carril.
const REST_SPEED := 40.0

@onready var board: Board = $Board
@onready var ball: Ball = $Ball
@onready var fx: Node2D = $Fx

var _charge := 0.0
var _run_over := false


func _ready() -> void:
	# Antes de que la run pida contenido (RunManager arranca de forma diferida).
	ModLoader.load_all()
	_setup_input()
	GameEvents.ball_drained.connect(_on_ball_drained)
	GameEvents.points_awarded.connect(_on_points_awarded)
	GameEvents.enemy_acted.connect(_on_enemy_acted)
	GameEvents.run_lost.connect(func(_stats: Dictionary) -> void: _run_over = true)
	ball.global_position = board.ball_spawn_position()


func _unhandled_input(event: InputEvent) -> void:
	if _run_over and event.is_action_pressed(&"new_run"):
		get_tree().reload_current_scene()


func _physics_process(delta: float) -> void:
	var previous := _charge
	if _ball_ready_to_launch() and not _run_over:
		if Input.is_action_pressed(&"launch"):
			_charge = minf(_charge + delta / CHARGE_TIME, 1.0)
		elif _charge > 0.0:
			ball.kick(Vector2.UP * lerpf(LAUNCH_MIN, LAUNCH_MAX, _charge) * ball.mass)
			_charge = 0.0
			GameEvents.ball_launched.emit()
	else:
		_charge = 0.0
	if _charge != previous:
		GameEvents.launch_charge_changed.emit(_charge)


func _ball_ready_to_launch() -> bool:
	return board.is_in_launcher(ball.global_position) and ball.linear_velocity.length() < REST_SPEED


func _on_ball_drained() -> void:
	ball.reset_to(board.ball_spawn_position())


func _on_points_awarded(amount: int, at: Vector2) -> void:
	FloatingText.spawn(fx, "+%d" % amount, at)


func _on_enemy_acted(text: String, at: Vector2) -> void:
	FloatingText.spawn(fx, text, at, Color("ff5c6c"), 30)


## Acciones registradas por código para no depender de project.godot.
## Más adelante se pueden mover a Proyecto > Configuración > Mapa de entrada.
func _setup_input() -> void:
	var bindings := {
		&"flip_left": [KEY_A, KEY_LEFT],
		&"flip_right": [KEY_D, KEY_RIGHT],
		&"launch": [KEY_SPACE, KEY_DOWN],
		&"new_run": [KEY_R],
	}
	for action: StringName in bindings:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
