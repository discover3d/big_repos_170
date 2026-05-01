extends Control

func _on_animation_finished(anim_name: String) -> void:
	self.queue_free()
