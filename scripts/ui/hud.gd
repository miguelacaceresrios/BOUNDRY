extends CanvasLayer
## Interfaz: estado de la run, moneda, combo, lanzador, taller y pantalla de derrota.

@export var economy: Economy

var _round_label: Label
var _enemy_label: Label
var _enemy_bar: ProgressBar
var _balls_label: Label
var _currency_label: Label
var _combo_label: Label
var _launch_bar: ProgressBar
var _seed_label: Label
var _shop_panel: VBoxContainer
var _build_hint: Label
var _banner: Label
var _game_over: PanelContainer
var _game_over_label: Label
## Botón del taller por cada [PartDefinition].
var _shop_buttons: Dictionary[PartDefinition, Button] = {}


func _ready() -> void:
	_build_status_panel()
	_build_shop_panel()
	_build_banner()
	_build_game_over()

	GameEvents.currency_changed.connect(_on_currency_changed)
	GameEvents.combo_changed.connect(_on_combo_changed)
	GameEvents.launch_charge_changed.connect(func(charge: float) -> void: _launch_bar.value = charge)
	GameEvents.build_mode_changed.connect(_on_build_mode_changed)
	GameEvents.part_placed.connect(func(_part: Node2D, _def: Resource) -> void: _refresh_shop())
	GameEvents.run_started.connect(_on_run_started)
	GameEvents.round_started.connect(_on_round_started)
	GameEvents.enemy_hp_changed.connect(_on_enemy_hp_changed)
	GameEvents.balls_changed.connect(_on_balls_changed)
	GameEvents.round_won.connect(_on_round_won)
	GameEvents.run_lost.connect(_on_run_lost)
	_on_currency_changed(economy.currency)
	_on_combo_changed(0, 1.0)


# --- Construcción de la interfaz ---

func _build_status_panel() -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(48, 40)
	panel.custom_minimum_size = Vector2(420, 0)
	panel.add_theme_constant_override("separation", 8)
	add_child(panel)

	_round_label = _make_label(40)
	panel.add_child(_round_label)
	_enemy_label = _make_label(24)
	_enemy_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_enemy_label)
	_enemy_bar = ProgressBar.new()
	_enemy_bar.custom_minimum_size = Vector2(420, 24)
	_enemy_bar.show_percentage = false
	_enemy_bar.add_theme_stylebox_override("fill", _flat_style(Color("ff5c6c")))
	panel.add_child(_enemy_bar)
	_balls_label = _make_label(28)
	panel.add_child(_balls_label)

	panel.add_child(_spacer(16))
	_currency_label = _make_label(52)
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

	var controls := _make_label(18)
	controls.modulate = Color(1, 1, 1, 0.55)
	controls.text = "A / ←  flipper izquierdo\nD / →  flipper derecho\nEspacio / ↓  cargar y lanzar"
	panel.add_child(controls)

	_seed_label = _make_label(16)
	_seed_label.modulate = Color(1, 1, 1, 0.35)
	panel.add_child(_seed_label)


func _build_shop_panel() -> void:
	_shop_panel = VBoxContainer.new()
	_shop_panel.position = Vector2(1340, 48)
	_shop_panel.custom_minimum_size = Vector2(320, 0)
	_shop_panel.add_theme_constant_override("separation", 10)
	add_child(_shop_panel)

	var title := _make_label(32)
	title.text = "Taller"
	_shop_panel.add_child(title)

	_build_hint = _make_label(18)
	_build_hint.modulate = Color("5cffa1")
	_build_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_build_hint.custom_minimum_size = Vector2(320, 0)
	_shop_panel.add_child(_build_hint)


## Los botones se crean al empezar la run, cuando ya se cargaron los mods.
func _populate_shop() -> void:
	for definition: PartDefinition in ContentRegistry.parts():
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(320, 72)
		button.add_theme_font_size_override("font_size", 20)
		button.tooltip_text = definition.description
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(GameEvents.build_requested.emit.bind(definition))
		_shop_panel.add_child(button)
		_shop_panel.move_child(button, _build_hint.get_index())
		_shop_buttons[definition] = button
	_refresh_shop()


func _build_banner() -> void:
	_banner = _make_label(64)
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_banner.position.y = 420
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.modulate.a = 0.0
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner)


func _build_game_over() -> void:
	_game_over = PanelContainer.new()
	_game_over.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_game_over.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_game_over.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style := _flat_style(Color(0.06, 0.06, 0.1, 0.92))
	style.set_content_margin_all(40)
	style.set_corner_radius_all(12)
	style.border_color = Color("ff5c6c")
	style.set_border_width_all(3)
	_game_over.add_theme_stylebox_override("panel", style)
	_game_over_label = _make_label(30)
	_game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_over.add_child(_game_over_label)
	_game_over.visible = false
	add_child(_game_over)


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _spacer(height: float) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, height)
	return spacer


func _flat_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	return style


func _show_banner(text: String, color: Color) -> void:
	_banner.text = text
	_banner.modulate = color
	var tween := create_tween()
	tween.tween_interval(1.2)
	tween.tween_property(_banner, "modulate:a", 0.0, 0.5)


# --- Reacciones a eventos ---

func _refresh_shop() -> void:
	for definition: PartDefinition in _shop_buttons:
		var button := _shop_buttons[definition]
		var cost := economy.cost_of(definition)
		button.text = "%s   ◆ %d\n%s" % [definition.display_name, cost, definition.description]
		button.disabled = not economy.can_afford(definition)


func _on_run_started(info: Dictionary) -> void:
	_populate_shop()
	_seed_label.text = "Patrón: %s · Semilla %d" % [info.pattern_name, info.seed]


func _on_round_started(round_number: int, enemy_name: String, enemy_description: String) -> void:
	_round_label.text = "Ronda %d" % round_number
	_enemy_label.text = "%s: %s" % [enemy_name, enemy_description]
	_show_banner("Ronda %d\n%s" % [round_number, enemy_name], Color.WHITE)


func _on_enemy_hp_changed(hp: int, max_hp: int) -> void:
	_enemy_bar.max_value = max_hp
	_enemy_bar.value = hp


func _on_balls_changed(balls_left: int, max_balls: int) -> void:
	_balls_label.text = "Bolas  " + "●".repeat(balls_left) + "○".repeat(max_balls - balls_left)


func _on_round_won(round_number: int, bonus: int) -> void:
	_show_banner("¡Ronda %d superada!\n+◆ %d" % [round_number, bonus], Color("5cffa1"))


func _on_run_lost(stats: Dictionary) -> void:
	_shop_panel.visible = false
	_game_over_label.text = "RUN TERMINADA\n\nLlegaste a la ronda %d (%d superadas)\n+%d chatarra · Total: %d\nMejor ronda: %d\n\nPulsa R para una nueva run" % [
		stats.round, stats.rounds_cleared, stats.scrap_earned, stats.scrap_total, stats.best_round]
	_game_over.visible = true


func _on_currency_changed(amount: int) -> void:
	_currency_label.text = "◆ %d" % amount
	_refresh_shop()


func _on_combo_changed(count: int, multiplier: float) -> void:
	_combo_label.text = "Combo %d  ×%.1f" % [count, multiplier] if count > 0 else ""


func _on_build_mode_changed(definition: Resource) -> void:
	if definition == null:
		_build_hint.text = ""
	else:
		_build_hint.text = "Colocando %s: clic en una casilla libre. Clic derecho o Esc para cancelar." % definition.display_name
