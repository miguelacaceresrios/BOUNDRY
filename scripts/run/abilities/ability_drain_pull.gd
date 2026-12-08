class_name AbilityDrainPull
extends EnemyAbility
## Arrastra la bola hacia el drenaje durante un rato.

@export var force := 700.0


func perform(enemy: Enemy) -> bool:
	if enemy.ball == null or enemy.board.is_in_launcher(enemy.ball.global_position):
		return false
	enemy.ball.add_pull(Vector2.DOWN * force, duration)
	enemy.announce(enemy.ball.global_position, "¡Succión!")
	return true
