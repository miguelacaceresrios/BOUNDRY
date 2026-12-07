class_name BuildController
extends Node2D
## Modo construcción: muestra una vista previa de la pieza bajo el ratón,
## valida la posición y la coloca en el tablero al hacer clic.

## Separación mínima entre piezas, en píxeles.
const PART_MARGIN := 10.0

@export var board: Board
@export var economy: Economy
@export var ball: Ball

var _selected: PartDefinition = null


func _ready() -> void:
	GameEvents.build_requested.connect(_on_build_requested)


func _process(_delta: float) -> void:
	if _selected != null:
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _selected == null:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			try_place_at(get_global_mouse_position())
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		cancel()
		get_viewport().set_input_as_handled()


func is_building() -> bool:
	return _selected != null


## Intenta comprar y colocar la pieza seleccionada en [param global_pos].
func try_place_at(global_pos: Vector2) -> bool:
	if _selected == null or not is_valid_position(global_pos, _selected):
		return false
	if not economy.try_buy(_selected):
		return false
	var part: Node2D = _selected.scene.instantiate()
	board.add_part(part, global_pos)
	GameEvents.part_placed.emit(part, _selected)
	cancel()
	return true


func is_valid_position(global_pos: Vector2, definition: PartDefinition) -> bool:
	var radius := definition.footprint_radius
	if not board.is_buildable(global_pos, radius):
		return false
	for part in board.get_parts():
		if not "radius" in part:
			continue
		var min_distance: float = part.radius + radius + PART_MARGIN
		if part.global_position.distance_to(global_pos) < min_distance:
			return false
	if ball and ball.global_position.distance_to(global_pos) < ball.radius + radius + PART_MARGIN:
		return false
	return true


func cancel() -> void:
	if _selected == null:
		return
	_selected = null
	queue_redraw()
	GameEvents.build_mode_changed.emit(null)


func _on_build_requested(definition: Resource) -> void:
	if not economy.can_afford(definition):
		return
	_selected = definition
	GameEvents.build_mode_changed.emit(definition)


func _draw() -> void:
	if _selected == null:
		return
	board.draw_buildable_area(self)
	var pos := get_global_mouse_position()
	var valid := is_valid_position(pos, _selected) and economy.can_afford(_selected)
	var tint := Color("5cffa1") if valid else Color("ff5c6c")
	var local := to_local(pos)
	draw_circle(local, _selected.footprint_radius, Color(_selected.color, 0.35))
	draw_arc(local, _selected.footprint_radius + PART_MARGIN * 0.5, 0.0, TAU, 40, tint, 2.0, true)
