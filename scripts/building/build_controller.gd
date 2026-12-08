class_name BuildController
extends Node2D
## Modo construcción: la pieza elegida se ajusta a la casilla libre más cercana
## al ratón y se coloca al hacer clic.

## Distancia máxima del ratón a una casilla para ajustarse a ella.
const SNAP_DISTANCE := 60.0

@export var board: Board
@export var economy: Economy

var _selected: PartDefinition = null
var _enabled := true


func _ready() -> void:
	GameEvents.build_requested.connect(_on_build_requested)
	GameEvents.run_lost.connect(func(_stats: Dictionary) -> void:
		_enabled = false
		cancel()
	)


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


## Intenta comprar y colocar la pieza elegida en la casilla libre más cercana a [param global_pos].
func try_place_at(global_pos: Vector2) -> bool:
	if _selected == null:
		return false
	var slot := board.nearest_free_slot(global_pos, SNAP_DISTANCE)
	if slot < 0 or not economy.try_buy(_selected):
		return false
	var part: Node2D = _selected.scene.instantiate()
	board.place_in_slot(slot, part)
	GameEvents.part_placed.emit(part, _selected)
	cancel()
	return true


func cancel() -> void:
	if _selected == null:
		return
	_selected = null
	queue_redraw()
	GameEvents.build_mode_changed.emit(null)


func _on_build_requested(definition: Resource) -> void:
	if not _enabled or not economy.can_afford(definition):
		return
	_selected = definition
	GameEvents.build_mode_changed.emit(definition)


func _draw() -> void:
	if _selected == null:
		return
	# Resalta las casillas libres.
	for i in board.free_slots():
		draw_circle(to_local(board.slot_global_position(i)), 30.0, Color(0.36, 1.0, 0.63, 0.08))
	var mouse := get_global_mouse_position()
	var slot := board.nearest_free_slot(mouse, SNAP_DISTANCE)
	var radius := _selected.footprint_radius
	if slot >= 0:
		var at := to_local(board.slot_global_position(slot))
		draw_circle(at, radius, Color(_selected.color, 0.45))
		draw_arc(at, radius + 4.0, 0.0, TAU, 40, Color("5cffa1"), 2.0, true)
	else:
		var at := to_local(mouse)
		draw_circle(at, radius, Color(_selected.color, 0.2))
		draw_arc(at, radius + 4.0, 0.0, TAU, 40, Color("ff5c6c"), 2.0, true)
