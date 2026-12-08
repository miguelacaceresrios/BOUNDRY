@tool
class_name Board
extends Node2D
## Tablero base: paredes, carril del lanzador, drenaje y casillas de construcción.
## Las piezas colocadas viven en el nodo Parts; los flippers vienen de la escena.

const SIZE := Vector2(640, 980)
const WALL_THICKNESS := 16.0
## Zona del carril donde la bola descansa antes de lanzarse.
const LAUNCHER_RECT := Rect2(580, 880, 60, 100)
## Zona bajo los flippers: si la bola entra, se pierde.
const DRAIN_RECT := Rect2(0, 940, 580, 80)
## Altura y recorrido horizontal por donde patrullan los enemigos.
const ENEMY_Y := 210.0
const ENEMY_LANE := Vector2(80, 500)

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

## Casillas de la run: {position: Vector2, multiplier: int, part: Node2D o null}.
var _slots: Array[Dictionary] = []


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_build_walls()
	_build_drain()


func ball_spawn_position() -> Vector2:
	return _ball_spawn.global_position


func is_in_launcher(global_pos: Vector2) -> bool:
	return LAUNCHER_RECT.has_point(to_local(global_pos))


func get_enemy_lane() -> Vector2:
	return ENEMY_LANE


func add_enemy(enemy: Node2D) -> void:
	enemy.position = Vector2((ENEMY_LANE.x + ENEMY_LANE.y) * 0.5, ENEMY_Y)
	add_child(enemy)


func get_parts() -> Array[Node]:
	return _parts.get_children()


# --- Casillas ---

func setup_slots(slots: Array[Dictionary]) -> void:
	_slots.clear()
	for slot in slots:
		_slots.append({"position": slot.position, "multiplier": slot.multiplier, "part": null})
	queue_redraw()


func slot_count() -> int:
	return _slots.size()


func slot_global_position(index: int) -> Vector2:
	return to_global(_slots[index].position)


func slot_multiplier(index: int) -> int:
	return _slots[index].multiplier


func is_slot_free(index: int) -> bool:
	return _slots[index].part == null


func free_slots() -> Array[int]:
	var result: Array[int] = []
	for i in _slots.size():
		if is_slot_free(i):
			result.append(i)
	return result


## Casilla libre más cercana a [param global_pos] dentro de [param max_distance], o -1.
func nearest_free_slot(global_pos: Vector2, max_distance: float) -> int:
	var best := -1
	var best_distance := max_distance
	var local := to_local(global_pos)
	for i in _slots.size():
		var d: float = local.distance_to(_slots[i].position)
		if d <= best_distance and is_slot_free(i):
			best = i
			best_distance = d
	return best


## Coloca [param part] en la casilla. Las casillas especiales multiplican sus puntos.
func place_in_slot(index: int, part: Node2D) -> void:
	_slots[index].part = part
	part.position = _slots[index].position
	part.set_meta(&"slot_multiplier", _slots[index].multiplier)
	_parts.add_child(part)
	queue_redraw()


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
	_draw_slots()


func _draw_slots() -> void:
	var font := ThemeDB.fallback_font
	for slot in _slots:
		var special: bool = slot.multiplier > 1
		var tint := Color("ffd166") if special else Color(1, 1, 1, 0.25)
		draw_arc(slot.position, 34.0, 0.0, TAU, 32, tint, 2.0 if special else 1.5, true)
		if special and slot.part == null:
			draw_string(font, slot.position + Vector2(-14, 8), "×%d" % slot.multiplier,
					HORIZONTAL_ALIGNMENT_LEFT, -1, 22, tint)
