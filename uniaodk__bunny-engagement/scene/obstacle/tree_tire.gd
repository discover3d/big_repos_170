extends StaticBody2D

func movimentation(speed: float) -> void:
	position.x += speed

func _on_score_100_area_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.get_parent().score(25 if body.is_special_item_active else 50)

func _on_score_10_area_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.get_parent().score(10)

func _on_game_over_area_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		if body.is_special_item_active:
			body.get_parent().score(50)
			$sprite/animation.play("rotation")
		else:
			body.get_parent().game_over()
