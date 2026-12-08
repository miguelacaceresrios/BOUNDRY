class_name Economy
extends Node
## Convierte los golpes de piezas en moneda (aplicando el combo) y gestiona las compras.

## Segundos sin golpes antes de que el combo se reinicie.
@export var combo_window := 1.5
@export var multiplier_per_combo := 0.1
@export var max_multiplier := 5.0

var currency := 0
var combo := 0

var _combo_timer := 0.0
## Compras realizadas por id de pieza, para escalar el precio.
var _purchases: Dictionary[StringName, int] = {}


func _ready() -> void:
	GameEvents.part_hit.connect(_on_part_hit)
	GameEvents.combo_boosted.connect(_on_combo_boosted)
	GameEvents.ball_drained.connect(_reset_combo)


func _process(delta: float) -> void:
	if combo == 0:
		return
	_combo_timer -= delta
	if _combo_timer <= 0.0:
		_reset_combo()


func multiplier() -> float:
	return minf(1.0 + combo * multiplier_per_combo, max_multiplier)


func cost_of(definition: PartDefinition) -> int:
	var bought: int = _purchases.get(definition.id, 0)
	return roundi(definition.base_cost * pow(definition.cost_growth, bought))


func add_currency(amount: int) -> void:
	currency += amount
	GameEvents.currency_changed.emit(currency)


func can_afford(definition: PartDefinition) -> bool:
	return currency >= cost_of(definition)


## Cobra la pieza si alcanza la moneda. Devuelve si la compra se hizo.
func try_buy(definition: PartDefinition) -> bool:
	var cost := cost_of(definition)
	if currency < cost:
		return false
	currency -= cost
	_purchases[definition.id] = _purchases.get(definition.id, 0) + 1
	GameEvents.currency_changed.emit(currency)
	return true


func _on_part_hit(part: Node2D, base_points: int) -> void:
	# Las piezas en casillas especiales multiplican sus puntos.
	var slot_multiplier: int = part.get_meta(&"slot_multiplier", 1)
	var gained := roundi(base_points * slot_multiplier * multiplier())
	combo += 1
	_combo_timer = combo_window
	currency += gained
	GameEvents.points_awarded.emit(gained, part.global_position)
	GameEvents.currency_changed.emit(currency)
	GameEvents.combo_changed.emit(combo, multiplier())


func _on_combo_boosted(amount: int) -> void:
	combo += amount
	_combo_timer = combo_window
	GameEvents.combo_changed.emit(combo, multiplier())


func _reset_combo() -> void:
	if combo == 0:
		return
	combo = 0
	GameEvents.combo_changed.emit(combo, multiplier())
