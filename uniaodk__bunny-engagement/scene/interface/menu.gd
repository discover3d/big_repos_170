extends Control

func _ready() -> void:
	$nickname.text = GAME.nickname

func _on_start_game_animation_finished(anim_name: String) -> void:
	if anim_name == "bite":
		get_tree().change_scene("res://scene/interface/game.tscn")

func _on_btn_ranking_animation_finished(anim_name: String) -> void:
	if anim_name == "bite":
		get_tree().change_scene("res://scene/interface/ranking.tscn")

func _on_options_animation_finished(anim_name: String) -> void:
	if anim_name == "bite":
		get_tree().change_scene("res://scene/interface/options.tscn")

func disable_clicks() -> void:
	$hbox/ranking.disabled = true
	$hbox/start_game.disabled = true
	$hbox/options.disabled = true

func _on_start_game_pressed() -> void:
	disable_clicks()

func _on_ranking_pressed() -> void:
	disable_clicks()

func _on_options_pressed() -> void:
	disable_clicks()
