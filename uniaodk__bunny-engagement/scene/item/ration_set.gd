extends Node2D

func movimentation(speed: float) -> void:
	self.position.x += speed


func _on_clean_area_entered(area: Area2D) -> void:
	if area.is_in_group("item") and not ["r1", "r2", "r3", "r4", "r5"].has(area.name):
		area.queue_free()
