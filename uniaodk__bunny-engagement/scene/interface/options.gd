extends Control

func _ready() -> void:
	if not GAME.nickname.empty():
		$name.text = GAME.nickname
	update_box_check()

func _process(_delta: float) -> void:
	if $name.text.length() < 3:
		$btn_save.disabled = true
		$btn_save.modulate = Color.darkgray
	else:
		$btn_save.disabled = false
		$btn_save.modulate = Color.white

func _on_save_btn_animation_finished(anim_name: String) -> void:
	if anim_name == "bite":
		GAME.nickname = $name.text
		PERSISTENCE.save_progress()
		get_tree().change_scene("res://scene/interface/menu.tscn")

func disable_clicks() -> void:
	$name.editable = false
	$btn_save.disabled = false

func _on_btn_save_pressed() -> void:
	disable_clicks()

func _on_ollie_pressed() -> void:
	GAME.skin_id = 0
	update_box_check()

func _on_theo_pressed() -> void:
	GAME.skin_id = 1
	update_box_check()

func update_box_check() -> void:
	$hbox_bunny/ollie/box.frame = 1 if GAME.skin_id == 0 else 0
	$hbox_bunny/theo/box.frame = 1 if GAME.skin_id == 1 else 0
