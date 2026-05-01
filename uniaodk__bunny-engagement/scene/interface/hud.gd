extends CanvasLayer

func _on_pause_toggled(button_pressed: bool) -> void:
	$pause/sprite.frame = 1 if button_pressed else 0
	get_tree().paused = button_pressed
