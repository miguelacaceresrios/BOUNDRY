@tool
class_name Flipper
extends AnimatableBody2D
## Flipper controlado por el jugador. El origen del nodo es el pivote.

enum Side { LEFT, RIGHT }

@export var side := Side.LEFT:
	set(value):
		side = value
		_refresh()
@export var length := 110.0:
	set(value):
		length = value
		_refresh()
@export var base_radius := 14.0
@export var tip_radius := 7.0
## Ángulo en reposo, por debajo de la horizontal.
@export_range(0, 90) var rest_angle_deg := 30.0
## Ángulo al activarse, por encima de la horizontal.
@export_range(0, 90) var active_angle_deg := 30.0
## Velocidad de giro en rad/s.
@export var swing_speed := 22.0
@export var color := Color("e8e8f0")

var _angle := 0.0
var _polygon := PackedVector2Array()
var _frozen_time := 0.0


func _ready() -> void:
	_refresh()
	if Engine.is_editor_hint():
		return
	sync_to_physics = false
	var collision := CollisionPolygon2D.new()
	collision.polygon = _polygon
	add_child(collision)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var action := &"flip_left" if side == Side.LEFT else &"flip_right"
	var pressed := Input.is_action_pressed(action)
	if _frozen_time > 0.0:
		_frozen_time = maxf(_frozen_time - delta, 0.0)
		pressed = false
		if _frozen_time == 0.0:
			queue_redraw()
	var target := -deg_to_rad(active_angle_deg) if pressed else deg_to_rad(rest_angle_deg)
	_angle = move_toward(_angle, target, swing_speed * delta)
	rotation = _angle * _dir()


## Bloquea el flipper en reposo durante [param seconds] (sabotaje de enemigos).
func freeze_for(seconds: float) -> void:
	_frozen_time = maxf(_frozen_time, seconds)
	queue_redraw()


func is_frozen() -> bool:
	return _frozen_time > 0.0


func _dir() -> float:
	return 1.0 if side == Side.LEFT else -1.0


func _refresh() -> void:
	_polygon = _build_polygon()
	_angle = deg_to_rad(rest_angle_deg)
	rotation = _angle * _dir()
	queue_redraw()


## Cápsula cónica: semicírculo trasero en el pivote y semicírculo en la punta.
func _build_polygon() -> PackedVector2Array:
	var points := PackedVector2Array()
	var steps := 8
	for i in steps + 1:
		var a := PI * 0.5 + PI * i / steps
		points.append(Vector2(cos(a), sin(a)) * base_radius)
	for i in steps + 1:
		var a := -PI * 0.5 + PI * i / steps
		points.append(Vector2(length, 0) + Vector2(cos(a), sin(a)) * tip_radius)
	if side == Side.RIGHT:
		for i in points.size():
			points[i].x = -points[i].x
	return points


func _draw() -> void:
	if _polygon.size() >= 3:
		draw_colored_polygon(_polygon, Color("8fe3ff") if is_frozen() else color)
	draw_circle(Vector2.ZERO, 4.0, Color("2a2a3a"))
