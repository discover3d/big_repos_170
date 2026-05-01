extends Node

signal enemy_hitted
signal to_bgm(bgm, fade_time)
signal show_backlog

var BalloonScene # = load("res://dialogues/balloon/balloon_balike.tscn")

func parse(actions: String, extra_state := []):
	extra_state.append(Game)
	var r = RegEx.new()
	r.compile("\\S+")
	var tokens = r.search_all(actions).map(func(result): return result.get_string())
	print_debug(tokens)
	
	var actioned := false
	
	for i in tokens.size():
		var token = tokens[i]
		match token:
#			"change_room":
#				var room_id = tokens[i+1]
#				var facing = str_to_var("Vector2(%s)" % tokens[i+2])
#				if facing == null:
#					facing = Vector2.DOWN
#					i -= 1
#				i += 3
#				Game.move_player(facing.x, facing.y, 0.5)
#				Game.playerNode.set_process_unhandled_input(false)
#				await get_tree().create_timer(0.5).timeout
#				Game.screen.change_room(room_id, target_pos, facing, true)
#				actioned = true
#				continue
			"dialog":
				var dialog_id = tokens[i+1]
				var title := "0"
				title = tokens[i+2] if tokens.size() > i + 2 else "0"
				start_dialog(dialog_id, title, extra_state)
				if title != "0":
					i += 1
				i += 2
				actioned = true
				continue
	return actioned


func show_dialogue(resource: Resource, title: String = "0", extra_game_states: Array = []) -> void:
	Game.mainLayer.process_mode = PROCESS_MODE_DISABLED
	var balloon: Node = (BalloonScene).instantiate()
	extra_game_states.append(balloon)
	get_tree().current_scene.add_child(balloon)
	balloon.start(resource, title, extra_game_states)
	DialogueManager.dialogue_ended.connect(func(_r): Game.mainLayer.process_mode = PROCESS_MODE_INHERIT)


func start_dialog(dialog_id :String, title := "0", extra_state := []):
	var dialogue = load("res://dialogues/%s.dialogue" % dialog_id)
	show_dialogue(dialogue, title, extra_state)
