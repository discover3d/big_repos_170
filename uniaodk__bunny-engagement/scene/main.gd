extends Control

func _ready() -> void:
	PERSISTENCE.load_progress()
	if GAME.nickname.empty():
		get_tree().change_scene("res://scene/interface/options.tscn")
	else:
		get_tree().change_scene("res://scene/interface/menu.tscn")
