class_name AbilityFreezeFlipper
extends EnemyAbility
## Congela uno de los flippers: deja de responder durante un rato.


func perform(enemy: Enemy) -> bool:
	var flippers: Array[Flipper] = []
	for part in enemy.board.get_parts():
		if part is Flipper and not part.is_frozen():
			flippers.append(part)
	if flippers.is_empty():
		return false
	var flipper: Flipper = flippers[enemy.rng.randi() % flippers.size()]
	flipper.freeze_for(duration)
	enemy.announce(flipper.global_position, "¡Congelado!")
	return true
