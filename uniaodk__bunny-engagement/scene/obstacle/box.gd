extends StaticBody2D

var stop_movimentation := false

func movimentation(speed: float) -> void:
	if not stop_movimentation:
		position.x += speed
	
func _on_hitbox_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		if body.is_special_item_active:
			stop_movimentation = true
			body.get_parent().score(30)
			$animation.play("to_infinite_and_beyond")
		else:
			body.get_parent().game_over()

func _on_clean_area_entered(area: Area2D) -> void:
	if area.is_in_group("item") or area.is_in_group("obstacle"):
		area.queue_free()

func _on_score_area_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		body.get_parent().score(10);

func _on_clean_body_entered(body: Node) -> void:
	if not ["box", "bird"].has(body.name)  and (body.is_in_group("item") or body.is_in_group("obstacle")):
		body.queue_free()

func _on_animation_finished(anim_name: String) -> void:
	if anim_name == "to_infinite_and_beyond":
		queue_free()
