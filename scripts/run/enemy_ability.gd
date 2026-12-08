class_name EnemyAbility
extends Resource
## Sabotaje que un enemigo puede ejecutar. Hereda de esta clase para crear habilidades nuevas
## (también desde mods) y sobrescribe [method perform].

@export var display_name := ""
## Cuánto dura el efecto, en segundos (si aplica).
@export var duration := 3.0


## Ejecuta la habilidad. Devuelve [code]false[/code] si no había nada que sabotear.
func perform(_enemy: Enemy) -> bool:
	return false


## Llama a [param callback] tras [param seconds], aunque el enemigo ya haya muerto.
func after(enemy: Enemy, seconds: float, callback: Callable) -> void:
	enemy.get_tree().create_timer(seconds, false).timeout.connect(callback)
