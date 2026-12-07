@tool
class_name Board
extends Node2D
## Tablero base: paredes, carril del lanzador y drenaje.
## Las piezas (bumpers, flippers) son hijos instanciados en la escena,
## así se pueden mover desde el editor.

const SIZE := Vector2(640, 980)
const WALL_THICKNESS := 16.0
## Zona del carril donde la bola descansa antes de lanzarse.
const LAUNCHER_RECT := Rect2(580, 880, 60, 100)
## Zona bajo los flippers: si la bola entra, se pierde.
const DRAIN_RECT := Rect2(0, 940, 580, 80)
## Zona donde el jugador puede colocar piezas compradas.
const BUILD_RECT := Rect2(30, 140, 520, 580)

## Segmentos de pared en coordenadas locales del tablero (pares de puntos).
const WALLS := [
	# Contorno exterior
	[Vector2(0, 120), Vector2(120, 0)],
	[Vector2(120, 0), Vector2(520, 0)],
	[Vector2(520, 0), Vector2(640, 120)],
	[Vector2(0, 120), Vector2(0, 760)],
	[Vector2(640, 120), Vector2(640, 980)],
	# Carril del lanzador
	[Vector2(580, 260), Vector2(580, 980)],
	[Vector2(580, 980), Vector2(640, 980)],
	# Rampas hacia los flippers
	[Vector2(0, 760), Vector2(170, 850)],
	[Vector2(580, 760), Vector2(410, 850)],
]

@export var background_color := Color("161625")
@export var wall_color := Color("6c6c9a")

@onready var _ball_spawn: Marker2D = $BallSpawn
@onready var _parts: Node2D = $Parts


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_build_walls()
	_build_drain()


func ball_spawn_position() -> Vector2:
	return _ball_spawn.global_position


func is_in_launcher(global_pos: Vector2) -> bool:
	return LAUNCHER_RECT.has_point(to_local(global_pos))


## Indica si un círculo de [param radius] en [param global_pos] cabe en la zona construible.
func is_buildable(global_pos: Vector2, radius: float) -> bool:
	return BUILD_RECT.grow(-radius).has_point(to_local(global_pos))


func get_parts() -> Array[Node]:
	return _parts.get_children()


func add_part(part: Node2D, global_pos: Vector2) -> void:
	_parts.add_child(part)
	part.global_position = global_pos


## Dibuja el contorno de la zona construible sobre [param canvas] (vista previa).
func draw_buildable_area(canvas: CanvasItem) -> void:
	var rect := Rect2(canvas.to_local(to_global(BUILD_RECT.position)), BUILD_RECT.size)
	canvas.draw_rect(rect, Color(0.36, 1.0, 0.63, 0.05))
	canvas.draw_rect(rect, Color(0.36, 1.0, 0.63, 0.35), false, 2.0)


func _build_walls() -> void:
	var material := PhysicsMaterial.new()
	material.bounce = 0.3
	material.friction = 0.05

	var body := StaticBody2D.new()
	body.name = "Walls"
	body.physics_material_override = material
	for segment in WALLS:
		var a: Vector2 = segment[0]
		var b: Vector2 = segment[1]
		var rect := RectangleShape2D.new()
		rect.size = Vector2(a.distance_to(b) + WALL_THICKNESS, WALL_THICKNESS)
		var collision := CollisionShape2D.new()
		collision.shape = rect
		collision.position = (a + b) * 0.5
		collision.rotation = (b - a).angle()
		body.add_child(collision)
	add_child(body)


func _build_drain() -> void:
	var rect := RectangleShape2D.new()
	rect.size = DRAIN_RECT.size
	var collision := CollisionShape2D.new()
	collision.shape = rect
	collision.position = DRAIN_RECT.get_center()
	var drain := Area2D.new()
	drain.name = "Drain"
	drain.add_child(collision)
	add_child(drain)
	drain.body_entered.connect(_on_drain_body_entered)


func _on_drain_body_entered(body: Node2D) -> void:
	if body is Ball:
		GameEvents.ball_drained.emit()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), background_color)
	draw_rect(DRAIN_RECT, Color(1, 0.2, 0.3, 0.08))
	for segment in WALLS:
		draw_line(segment[0], segment[1], wall_color, WALL_THICKNESS)
		draw_circle(segment[0], WALL_THICKNESS * 0.5, wall_color)
		draw_circle(segment[1], WALL_THICKNESS * 0.5, wall_color)
