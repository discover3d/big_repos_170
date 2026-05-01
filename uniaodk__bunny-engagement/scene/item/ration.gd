extends Node2D

func movimentation(speed: float) -> void:
	position.x += speed;

func _on_ration_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.get_parent().score(5)
		self.queue_free()
