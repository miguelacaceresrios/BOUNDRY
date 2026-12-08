@tool
class_name Ball
extends RigidBody2D
## Bola del pinball. Usa CCD para no atravesar paredes a alta velocidad.

@export var radius := 12.0:
	set(value):
		radius = value
		queue_redraw()
@export var max_speed := 2200.0
@export var color := Color("f4f4f8")

## Cantidad de posiciones recientes que forman la estela.
@export var trail_length := 14

var _pending_reset := false
var _reset_position := Vector2.ZERO
var _trail := PackedVector2Array()
var _pull := Vector2.ZERO
var _pull_time := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE
	can_sleep = false
	gravity_scale = 0.7

	var material := PhysicsMaterial.new()
	material.bounce = 0.35
	material.friction = 0.1
	physics_material_override = material

	var circle := CircleShape2D.new()
	circle.radius = radius
	var collision := CollisionShape2D.new()
	collision.shape = circle
	add_child(collision)


## Aplica un impulso instantáneo (bumpers, lanzador, etc.).
func kick(impulse: Vector2) -> void:
	apply_central_impulse(impulse)


## Empuja la bola con una fuerza constante durante [param seconds] (sabotajes).
func add_pull(force: Vector2, seconds: float) -> void:
	_pull = force
	_pull_time = seconds


## Teletransporta la bola de forma segura para el motor de física.
func reset_to(global_pos: Vector2) -> void:
	_reset_position = global_pos
	_pending_reset = true


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if _pending_reset:
		_pending_reset = false
		state.transform = Transform2D(0.0, _reset_position)
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
		_trail.clear()
		_pull_time = 0.0
	if _pull_time > 0.0:
		_pull_time -= state.step
		state.linear_velocity += _pull * state.step
	if state.linear_velocity.length() > max_speed:
		state.linear_velocity = state.linear_velocity.limit_length(max_speed)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_trail.insert(0, global_position)
	if _trail.size() > trail_length:
		_trail.resize(trail_length)
	queue_redraw()


func _draw() -> void:
	# La estela se guarda en coordenadas globales; se dibuja sin la rotación de la bola.
	draw_set_transform_matrix(global_transform.affine_inverse())
	for i in range(1, _trail.size()):
		var t := 1.0 - float(i) / _trail.size()
		draw_line(_trail[i - 1], _trail[i], Color(color, t * 0.45), radius * 1.6 * t)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if _pull_time > 0.0:
		draw_arc(Vector2.ZERO, radius + 5.0, 0.0, TAU, 24, Color("a066ff"), 2.0, true)
	draw_circle(Vector2.ZERO, radius, color)
	# Brillo descentrado: deja ver el giro de la bola.
	draw_circle(Vector2(-radius * 0.35, -radius * 0.35), radius * 0.3, Color(1, 1, 1, 0.8))
