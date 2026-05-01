extends Node

func get_game_data() -> Dictionary:
	return {
		"nickname": GAME.nickname,
		"skin_id": GAME.skin_id
	}

func set_game_data(data: Dictionary) -> void:
	GAME.nickname = data.get("nickname") if  data.get("nickname") else GAME.nickname
	GAME.skin_id = data.get("skin_id") if data.get("skin_id") else GAME.skin_id

func load_progress() -> void:
	var file: File = File.new()
	open_file(file, File.READ)
	var json: JSONParseResult = JSON.parse(file.get_as_text())
	file.close()
	var data = json.result
	if data != null:
		set_game_data(data)
	
func save_progress() -> void:
	var file: File = File.new()
	open_file(file, File.WRITE)
	file.store_line(to_json(get_game_data()))
	file.close()

func open_file(file: File, model) -> void:
	if OS.get_name() == "Android":
		file.open("user://save.data", model)
	else:
		file.open("res://save.data", model)
