@tool
extends EditorPlugin

var original_button: Button
var custom_button: Button
var original_shortcut:Shortcut


func initialize(force := false) -> void:
	# var game_scene = load("addons/RosettaCore/game.tscn")
	# print(game_scene.name)
	# ProjectSettings.set_setting("RosettaCore/initialized", true)
	create_game_scene(force)
	create_event_bus(force)
	create_runner(force)
	ProjectSettings.set_setting("application/run/main_scene", "res://runner.tscn")
	ProjectSettings.save()


func create_game_scene(force := false) -> void:
	if not force and FileAccess.file_exists("res://game.tscn"):
		return
	var game = load("addons/RosettaCore/core/game.tscn").duplicate()
	game.resource_path = "res://addons/RosettaCore/core/game.tscn"
	var game_interited = GDUtil.create_inherited_scene(game)#game.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	# game.pack(game_interited)	
	ResourceSaver.save(game_interited, "res://game.tscn")
	add_autoload_singleton("Game", "res://game.tscn")


func create_event_bus(force := false) -> void:
	if not force and FileAccess.file_exists("res://event_bus.gd"):
		if not Engine.has_singleton("EventBus"):
			add_autoload_singleton("EventBus", "res://event_bus.gd")
			return

	var event_bus := GDScript.new()
	event_bus.set_source_code('extends "res://addons/RosettaCore/core/event_bus.gd"')
	ResourceSaver.save(event_bus, "res://event_bus.gd")
#	Engine.unregister_singleton("EventBus")
#	Engine.register_singleton("EventBus", load("res://event_bus.gd"))
	add_autoload_singleton("EventBus", "res://event_bus.gd")


func create_runner(force := false) -> void:
	if not force and FileAccess.file_exists("res://runner.tscn"):
		return
	var runner = Node.new()
	var runner_instance = PackedScene.new()
	runner_instance.pack(runner)
	ResourceSaver.save(runner_instance, "res://runner.tscn")


func _enter_tree() -> void:
	if not is_initialized():
		initialize()
	
		modify_run_current_scene_button()


func _exit_tree():
	if custom_button:
		custom_button.queue_free()
	_enable_origianl_button()
	original_button = null


func is_initialized() -> bool:
	return ProjectSettings.get_setting("RosettaCore/initialized", false)


func modify_run_current_scene_button():
	#	if original_button and !original_button.visible:
	#		return
	
		var node := Control.new()
		add_control_to_container(EditorPlugin.CONTAINER_TOOLBAR, node)
	
		_search_for_run_current_scene_button(node.get_parent())
		
		_disable_original_button()
	
		custom_button = Button.new()
		custom_button.modulate = Color.AQUAMARINE
		custom_button.tooltip_text = original_button.tooltip_text + "\nModified by RosettaCore."
		for property in ["icon", "focus_mode", "flat"]:
			custom_button.set(property, original_button.get(property))
		custom_button.shortcut = original_shortcut
		custom_button.pressed.connect(run_current_scene)
		original_button.get_parent().add_child(custom_button)
		original_button.get_parent().move_child(custom_button, original_button.get_index())
	
		remove_control_from_container(EditorPlugin.CONTAINER_TOOLBAR, node)
		node.queue_free()
	
	
func _disable_original_button():
	original_shortcut = original_button.shortcut
	#original_index = original_button.get_index()
	original_button.shortcut = null
	original_button.visible = false


func _enable_origianl_button():
	original_button.shortcut = original_shortcut
	original_button.visible = true
	
	
func _search_for_run_current_scene_button(root:Control):
	# push_error(root.name)
	for c in root.get_children():
		# push_error(c.name)
		if c.name.contains("EditorRunBar"):
			for b in c.get_child(0).get_child(0).get_children():
				#print(b.tooltip_text)
				if "shortcut" in b:
					if b.shortcut.get_as_text() == "F6":
						original_button = b


func run_current_scene():
	ProjectSettings.set("editor/run/main_run_args", get_editor_interface().get_edited_scene_root().scene_file_path)
	get_editor_interface().play_main_scene()
	ProjectSettings.set("editor/run/main_run_args", "")
	
