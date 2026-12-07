@tool
class_name Ring
extends Area2D
## Anillo atravesable: da pocos puntos pero alarga el combo.
## Sinergia: los anillos suben el multiplicador y los bumpers lo cobran.

@export var radius := 26.0:
	set(value):
		radius = value
		queue_redraw()
@export var points := 5
## Golpes extra que suma al combo al atravesarlo.
@export var combo_boost := 2
@export var color := Color("ffd166")
@export var hit_cooldown := 0.3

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
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 4.0, 0.0)
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if not body is Ball or _cooldown > 0.0:
		return
	_cooldown = hit_cooldown
	_flash = 1.0
	GameEvents.part_hit.emit(self, points)
	GameEvents.combo_boosted.emit(combo_boost)


func _draw() -> void:
	var lit := color.lerp(Color.WHITE, _flash * 0.7)
	var r := radius * (1.0 + _flash * 0.15)
	draw_circle(Vector2.ZERO, r, Color(lit, 0.08 + _flash * 0.2))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, lit, 4.0, true)
	draw_arc(Vector2.ZERO, r * 0.6, 0.0, TAU, 32, Color(lit, 0.5), 2.0, true)
