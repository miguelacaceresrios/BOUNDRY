class_name Enemy
extends AnimatableBody2D
## Enemigo físico en el tablero: patrulla la parte alta, recibe daño de los puntos
## del jugador (más daño si la bola lo golpea) y sabotea la máquina cada cierto tiempo.

signal died

const RADIUS := 30.0
## Tiempo de aviso antes de cada sabotaje.
const TELEGRAPH_TIME := 0.8
const KICK_STRENGTH := 550.0

var definition: EnemyDefinition
var board: Board
var ball: Ball
var rng: RandomNumberGenerator
var max_hp := 100
var hp := 100

var _min_x := 0.0
var _max_x := 0.0
var _direction := 1.0
var _action_timer := 0.0
var _telegraph := 0.0
var _flash := 0.0
var _hit_cooldown := 0.0
var _time := 0.0


func setup(def: EnemyDefinition, hp_value: int, board_ref: Board, ball_ref: Ball, rng_ref: RandomNumberGenerator) -> void:
	definition = def
	board = board_ref
	ball = ball_ref
	rng = rng_ref
	max_hp = hp_value
	hp = hp_value


func _ready() -> void:
	sync_to_physics = false
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	var collision := CollisionShape2D.new()
	collision.shape = circle
	add_child(collision)

	var sensor_circle := CircleShape2D.new()
	sensor_circle.radius = RADIUS + 4.0
	var sensor_collision := CollisionShape2D.new()
	sensor_collision.shape = sensor_circle
	var sensor := Area2D.new()
	sensor.add_child(sensor_collision)
	add_child(sensor)
	sensor.body_entered.connect(_on_body_entered)

	var lane := board.get_enemy_lane()
	_min_x = lane.x
	_max_x = lane.y
	_direction = 1.0 if rng.randf() < 0.5 else -1.0
	_action_timer = definition.action_interval


func _physics_process(delta: float) -> void:
	_time += delta
	_hit_cooldown = maxf(_hit_cooldown - delta, 0.0)
	_flash = maxf(_flash - delta * 5.0, 0.0)

	position.x += _direction * definition.move_speed * delta
	if position.x < _min_x or position.x > _max_x:
		position.x = clampf(position.x, _min_x, _max_x)
		_direction = -_direction

	if _telegraph > 0.0:
		_telegraph -= delta
		if _telegraph <= 0.0:
			_perform_random_ability()
	else:
		_action_timer -= delta
		if _action_timer <= 0.0 and not definition.abilities.is_empty():
			_telegraph = TELEGRAPH_TIME
			_action_timer = definition.action_interval
	queue_redraw()


func take_damage(amount: int) -> void:
	if hp <= 0:
		return
	hp = maxi(hp - amount, 0)
	_flash = 1.0
	GameEvents.enemy_hp_changed.emit(hp, max_hp)
	if hp == 0:
		died.emit()


## Muestra un texto sobre el tablero cuando el enemigo sabotea algo.
func announce(at: Vector2, text: String) -> void:
	GameEvents.enemy_acted.emit(text, at)


func _perform_random_ability() -> void:
	# Prueba las habilidades en orden aleatorio hasta que una tenga efecto.
	var order := range(definition.abilities.size())
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: int = order[i]
		order[i] = order[j]
		order[j] = tmp
	for index: int in order:
		var ability: EnemyAbility = definition.abilities[index]
		if ability.perform(self):
			return


func _on_body_entered(body: Node2D) -> void:
	if not body is Ball or _hit_cooldown > 0.0:
		return
	_hit_cooldown = 0.1
	var direction := (body.global_position - global_position).normalized()
	(body as Ball).kick(direction * KICK_STRENGTH)
	GameEvents.part_hit.emit(self, definition.hit_points)


func _draw() -> void:
	var c := definition.color.lerp(Color.WHITE, _flash * 0.8)
	var wobble := sin(_time * 6.0) * 2.0
	# Aviso: anillo que se cierra antes del sabotaje.
	if _telegraph > 0.0:
		var t := _telegraph / TELEGRAPH_TIME
		draw_arc(Vector2.ZERO, RADIUS + 6.0 + t * 30.0, 0.0, TAU, 40, Color(1, 0.3, 0.3, 1.0 - t), 3.0, true)
	draw_circle(Vector2.ZERO, RADIUS + wobble, c.darkened(0.5))
	draw_circle(Vector2.ZERO, RADIUS * 0.82 + wobble, c)
	# Ojos que miran hacia la bola.
	var look := Vector2.ZERO
	if is_instance_valid(ball):
		look = (ball.global_position - global_position).limit_length(1.0) * 3.0
	for side in [-1.0, 1.0]:
		var eye := Vector2(side * 10.0, -4.0)
		draw_circle(eye, 7.0, Color.WHITE)
		draw_circle(eye + look, 3.5, Color("161625"))
	# Barra de vida.
	var bar := Rect2(-RADIUS, -RADIUS - 16.0, RADIUS * 2.0, 6.0)
	draw_rect(bar, Color(0, 0, 0, 0.6))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * float(hp) / max_hp, bar.size.y)), Color("ff5c6c"))
