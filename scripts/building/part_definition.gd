class_name PartDefinition
extends Resource
## Datos de una pieza comprable: qué escena instanciar, cuánto cuesta y cuánto ocupa.

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var scene: PackedScene
@export var base_cost := 50
## Cada compra multiplica el precio de la siguiente por este factor.
@export var cost_growth := 1.5
## Radio que ocupa en el tablero, usado para validar la colocación.
@export var footprint_radius := 32.0
@export var color := Color.WHITE
