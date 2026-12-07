extends CanvasLayer
## Interfaz: moneda, combo, lanzador, controles y taller de piezas.

@export var economy: Economy

var _currency_label: Label
var _combo_label: Label
var _launch_bar: ProgressBar
var _build_hint: Label
## Botón del taller por cada [PartDefinition].
var _shop_buttons: Dictionary[PartDefinition, Button] = {}


func _ready() -> void:
	_build_status_panel()
	_build_shop_panel()

	GameEvents.currency_changed.connect(_on_currency_changed)
	GameEvents.combo_changed.connect(_on_combo_changed)
	GameEvents.launch_charge_changed.connect(func(charge: float) -> void: _launch_bar.value = charge)
	GameEvents.build_mode_changed.connect(_on_build_mode_changed)
	GameEvents.part_placed.connect(func(_part: Node2D, _def: Resource) -> void: _refresh_shop())
	_on_currency_changed(economy.currency)
	_on_combo_changed(0, 1.0)


func _build_status_panel() -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(48, 48)
	panel.add_theme_constant_override("separation", 8)
	add_child(panel)

	_currency_label = _make_label(56)
	panel.add_child(_currency_label)
	_combo_label = _make_label(28)
	_combo_label.modulate = Color("ffd166")
	panel.add_child(_combo_label)

	var launch_title := _make_label(20)
	launch_title.text = "Lanzador"
	panel.add_child(launch_title)
	_launch_bar = ProgressBar.new()
	_launch_bar.custom_minimum_size = Vector2(240, 16)
	_launch_bar.max_value = 1.0
	_launch_bar.show_percentage = false
	panel.add_child(_launch_bar)

	var controls := _make_label(20)
	controls.modulate = Color(1, 1, 1, 0.6)
	controls.text = "A / ←  flipper izquierdo\nD / →  flipper derecho\nEspacio / ↓  mantener para cargar, soltar para lanzar"
	panel.add_child(controls)


func _build_shop_panel() -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(1340, 48)
	panel.custom_minimum_size = Vector2(320, 0)
	panel.add_theme_constant_override("separation", 10)
	add_child(panel)

	var title := _make_label(32)
	title.text = "Taller"
	panel.add_child(title)

	for definition in PartCatalog.PARTS:
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(320, 72)
		button.add_theme_font_size_override("font_size", 20)
		button.tooltip_text = definition.description
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(GameEvents.build_requested.emit.bind(definition))
		panel.add_child(button)
		_shop_buttons[definition] = button

	_build_hint = _make_label(18)
	_build_hint.modulate = Color("5cffa1")
	_build_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_build_hint.custom_minimum_size = Vector2(320, 0)
	panel.add_child(_build_hint)


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _refresh_shop() -> void:
	for definition: PartDefinition in _shop_buttons:
		var button := _shop_buttons[definition]
		var cost := economy.cost_of(definition)
		button.text = "%s   ◆ %d\n%s" % [definition.display_name, cost, definition.description]
		button.disabled = not economy.can_afford(definition)


func _on_currency_changed(amount: int) -> void:
	_currency_label.text = "◆ %d" % amount
	_refresh_shop()


func _on_combo_changed(count: int, multiplier: float) -> void:
	_combo_label.text = "Combo %d  ×%.1f" % [count, multiplier] if count > 0 else ""


func _on_build_mode_changed(definition: Resource) -> void:
	if definition == null:
		_build_hint.text = ""
	else:
		_build_hint.text = "Colocando %s: clic izquierdo para colocar, clic derecho o Esc para cancelar." % definition.display_name
