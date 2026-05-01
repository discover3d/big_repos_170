class_name GameState
extends Node

const save_path = "user://save/"
const save_extension = ".sav"
const backup_extension = ".bak"

@export var date: String
@export var variables := {}
@export var play_time := 0.0
@export var position : Vector2
@export var facing: Vector2
@export var room_id: String
@export var backlogs := [{"": "Weclome to aoisnvgsdzkafd."}]

const MAX_LOG_COUNT := 100

signal flag_set(flag_id)
signal var_set(var_id)


signal backlog_added(item)
signal backlog_removed # always first

signal loaded



func _init():
	date = Time.get_datetime_string_from_system()


func get_var(var_id: String):
	return variables.get(var_id)


func set_var(var_id: String, val):
	variables[var_id] = val
	var_set.emit(var_id)


func modify_var(var_id: String, amount:int):
	set_var(var_id, get_var(var_id)+amount)


func get_flag(flag_id: String) -> bool:
	return variables.get(flag_id, false)


func set_flag(flag_id: String, val := true):
	variables[flag_id] = val
	flag_set.emit(flag_id)


func add_backlog(log_item: Dictionary):
	backlogs.append(log_item)
	backlog_added.emit(log_item)
	if backlogs.size() > MAX_LOG_COUNT:
		backlogs.pop_front()
		backlog_removed.emit()


func Save(save_name: String):
	if !is_instance_valid(Game.playerNode): return
	date = Time.get_datetime_string_from_system()
	play_time += Game.stopwatch.elapsed_seconds
	Game.stopwatch.start()
	position = Game.playerNode.position
	facing = Game.playerNode.sprite.facing
	room_id = Game.roomScreen.current_room_id
	
	var path = "%s%s%s" % [save_path, save_name, save_extension]
	
	GDUtil.ensure_folder_exists(save_path)
	if GameState.save_exists(save_name):
		DirAccess.copy_absolute(path, 
			"%s%s%s" % [save_path, save_name, backup_extension])
	
	Serializer.save_obj(self, path, Serializer.FORMAT.Json if OS.is_debug_build() else Serializer.FORMAT.Bin)
	print_debug("Game saved at %s.sav" % save_name)


func Load(save_name: String):
	print_debug("loading save from %s" % save_name)
	if not GameState.save_exists(save_name):
		push_error("save file %s do not exist." % save_name)
		return
	
	var path = "%s%s%s" % [save_path, save_name, save_extension]
	Serializer.load_into_obj(path, Serializer.FORMAT.Json if OS.is_debug_build() else Serializer.FORMAT.Bin, self)
	print_debug("game loaded")
	loaded.emit()


static func save_exists(save_name: String) -> bool:
	return FileAccess.file_exists("%s%s%s" % [save_path, save_name, save_extension])


static func any_save_exists() -> bool:
	var save_dir = DirAccess.open(save_path)
	return save_dir and save_dir.get_files().size() > 0


func reset():
	variables.clear()
	play_time = 0.0
	# TODO
