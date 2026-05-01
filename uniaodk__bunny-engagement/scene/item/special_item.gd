extends Area2D

func _ready() -> void:
	$strawberry.visible = GAME.skin_id == 0
	$apple.visible = GAME.skin_id == 1

func movimentation(speed: float) -> void:
	position.x += speed

func _on_special_item_body_entered(body: Node) -> void:
	if body.name == "player":
		self.queue_free()
		body.active_special_item()
