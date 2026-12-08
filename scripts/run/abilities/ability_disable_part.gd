class_name AbilityDisablePart
extends EnemyAbility
## Apaga una pieza al azar del jugador durante un rato.


func perform(enemy: Enemy) -> bool:
	var candidates: Array[Node2D] = []
	for part in enemy.board.get_parts():
		if part is Flipper or part.process_mode == Node.PROCESS_MODE_DISABLED:
			continue
		candidates.append(part)
	if candidates.is_empty():
		return false
	var part: Node2D = candidates[enemy.rng.randi() % candidates.size()]
	# Un nodo deshabilitado sale de la física y deja de procesar.
	part.process_mode = Node.PROCESS_MODE_DISABLED
	part.modulate = Color(0.35, 0.35, 0.4)
	after(enemy, duration, func() -> void:
		if is_instance_valid(part):
			part.process_mode = Node.PROCESS_MODE_INHERIT
			part.modulate = Color.WHITE
	)
	enemy.announce(part.global_position, "¡Apagado!")
	return true
