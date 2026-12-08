class_name EnemyDefinition
extends Resource
## Datos de un enemigo: aspecto, vida y sabotajes.

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var color := Color.WHITE
## Multiplica la vida base de la ronda.
@export var hp_multiplier := 1.0
## Ronda mínima en la que puede aparecer.
@export var min_round := 1
@export var move_speed := 70.0
## Segundos entre sabotajes.
@export var action_interval := 6.0
## Lista de [EnemyAbility]. En cada acción se elige una al azar.
@export var abilities: Array = []
## Puntos (y daño extra) al golpear al enemigo con la bola.
@export var hit_points := 15
