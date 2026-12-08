class_name SlotPattern
extends Resource
## Plantilla de casillas donde se pueden colocar piezas.
## Cada run aplica mutaciones: quita algunas casillas y vuelve especiales otras.

@export var id: StringName
@export var display_name := ""
## Posiciones de las casillas en coordenadas locales del tablero.
@export var points := PackedVector2Array()
## Probabilidad de que una casilla desaparezca en esta run.
@export_range(0.0, 1.0) var removal_chance := 0.15
## Probabilidad de que una casilla sea especial (multiplica los puntos).
@export_range(0.0, 1.0) var special_chance := 0.15
@export var special_multiplier := 2
## Nunca quedarán menos casillas que esto tras las mutaciones.
@export var min_slots := 8


## Genera las casillas de una run: Array de {position: Vector2, multiplier: int}.
func roll(rng: RandomNumberGenerator) -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	var removable := points.size() - min_slots
	for p in points:
		if removable > 0 and rng.randf() < removal_chance:
			removable -= 1
			continue
		var multiplier := special_multiplier if rng.randf() < special_chance else 1
		slots.append({"position": p, "multiplier": multiplier})
	return slots
