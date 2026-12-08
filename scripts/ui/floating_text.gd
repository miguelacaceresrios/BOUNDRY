class_name FloatingText
extends Label
## Texto que sube y se desvanece (feedback de puntos ganados).

const RISE := 60.0
const DURATION := 0.7


static func spawn(parent: Node, text_value: String, at: Vector2, color := Color("ffd166"), font_size := 24) -> void:
	var label := FloatingText.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font_size)
	label.modulate = color
	label.z_index = 10
	parent.add_child(label)
	label.global_position = at - Vector2(20, 40)
	label._animate()


func _animate() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - RISE, DURATION).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, DURATION).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)
