@tool
class_name Bumper
extends StaticBody2D
## Pieza circular que repele la bola y otorga puntos al ser golpeada.

@export var radius := 32.0:
	set(value):
		radius = value
		queue_redraw()
@export var kick_strength := 650.0
@export var points := 10
@export var color := Color("ff4f8b")
## Tiempo mínimo entre golpes, evita contar dos veces el mismo contacto.
@export var hit_cooldown := 0.08

var _flash := 0.0
var _cooldown := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var circle := CircleShape2D.new()
	circle.radius = radius
	var collision := CollisionShape2D.new()
	collision.shape = circle
	add_child(collision)

	# Sensor algo más grande que el cuerpo para detectar el contacto.
	var sensor_circle := CircleShape2D.new()
	sensor_circle.radius = radius + 4.0
	var sensor_collision := CollisionShape2D.new()
	sensor_collision.shape = sensor_circle
	var sensor := Area2D.new()
	sensor.add_child(sensor_collision)
	add_child(sensor)
	sensor.body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 5.0, 0.0)
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if not body is Ball or _cooldown > 0.0:
		return
	_cooldown = hit_cooldown
	var direction := (body.global_position - global_position).normalized()
	(body as Ball).kick(direction * kick_strength)
	_flash = 1.0
	GameEvents.part_hit.emit(self, points)


func _draw() -> void:
	var lit := color.lerp(Color.WHITE, _flash * 0.7)
	# Pulso: el bumper se infla un poco al ser golpeado.
	var r := radius * (1.0 + _flash * 0.12)
	draw_circle(Vector2.ZERO, r, lit.darkened(0.45))
	draw_circle(Vector2.ZERO, r * 0.78, lit)
	draw_circle(Vector2.ZERO, r * 0.35, Color.WHITE.lerp(lit, 0.5))
