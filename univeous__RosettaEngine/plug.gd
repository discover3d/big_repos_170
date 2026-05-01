extends "res://addons/gd-plug/plug.gd"

func _plugging():
	# Declare plugins with plug(repo, args)
	# For example, clone from github repo("user/repo_name")
	# plug("imjp94/gd-YAFSM") # By default, gd-plug will only install anything from "addons/" directory
	# Or you can explicitly specify which file/directory to include
	# plug("imjp94/gd-YAFSM", {"include": ["addons/"]}) # By default, gd-plug will only install anything from "addons/" directory

	plug("PunchablePlushie/godot-game-settings")
	plug("nathanhoad/godot_dialogue_manager", {"on_updated": "modify_dialogue_manager_test_dialog"})
	# plug("ramokz/phantom-camera")
	plug("KoBeWi/Godot-Universal-Fade")
	# plug("ceceppa/anima", {"branch": "godot-4", "include": ["addons/anima"]})
	# plug("MarcoFazioRandom/Virtual-Joystick-Godot", {"include": ["joystick"], "install_root":"addons/"})
	# plug("Multirious/gd-advanced-inspector-exporter")

	# Dev
	plug("Ark2000/PankuConsole", {"dev": true})
	plug("teebarjunk/godot-4.0-tool_button", {"dev": true, "on_updated": "modify_tool_button"})
	plug("godot-extended-libraries/godot-debug-menu", {"dev": true})
	plug("godot-extended-libraries/godot-plugin-refresher", {"dev": true})
	plug("imjp94/gd-plug-ui", {"dev": true})
	plug("Dark-Peace/SuperSpector", {"dev": true})
	plug("Xrayez/godot-editor-icons-previewer", {"dev": true, "branch": "gd4"})

	# Others

	# plug("LetterN/Godot-FontAwesome")
	# plug("V-Sekai/godot-vrm")
	# plug("Portponky/better-terrain")
	# plug("LD2Studio/ControlCamera3D")
	# plug("derkork/godot-statecharts")


func modify_dialogue_manager_test_dialog(_plugin):
	var content = FileAccess.get_file_as_string("res://addons/dialogue_manager/views/main_view.gd")
	
	var old_line = "	editor_plugin.get_editor_interface().play_custom_scene(test_scene_path)"
	var new_line = '	ProjectSettings.set("editor/run/main_run_args", test_scene_path)\n	editor_plugin.get_editor_interface().play_main_scene()\n	ProjectSettings.set("editor/run/main_run_args", "")'
	
	if content.find(old_line) == -1:
		push_error("Failed to modify dialogue manager test dialog.")
		return

	content = content.replace(old_line, new_line)
	FileAccess.open("res://addons/dialogue_manager/views/main_view.gd", FileAccess.WRITE).store_string(content)


func modify_tool_button(_plugin):
	var content = FileAccess.get_file_as_string("res://addons/tool_button/TB_InspectorPlugin.gd")
	
	var old_line = 'if ProjectSettings.get_setting("show_default_buttons"):'
	var new_line = 'if true: # ProjectSettings.get_setting("show_default_buttons"):'
	
	if content.find(old_line) == -1:
		push_error("Failed to modify tool button plugin.")
		return

	content = content.replace(old_line, new_line)
	FileAccess.open("res://addons/tool_button/TB_InspectorPlugin.gd", FileAccess.WRITE).store_string(content)
	
