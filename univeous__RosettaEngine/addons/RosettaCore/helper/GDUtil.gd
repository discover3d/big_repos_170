class_name GDUtil


static func clear(node:Node, exclude := []):
	for child in node.get_children():
		if not child in exclude:
			child.queue_free()


static func is_mouse_click(event: InputEvent, button_index: int) -> bool:
	if not event is InputEventMouseButton: return false
	event = event as InputEventMouseButton
	if not event.pressed: return false
	if event.button_index != button_index: return false
	return true


static func XOR(a:bool, b:bool) -> bool:
	return (!a and b) or (a and !b)


static func create_inherited_scene(_inherits: PackedScene, _root_name: String = "") -> PackedScene:
	if(_root_name == ""):
		_root_name = _inherits._bundled["names"][0];
	var scene := PackedScene.new()
	scene._bundled = {"base_scene": 0, "conn_count": 0, "conns": [], "editable_instances": [], 
					"names": [_root_name], "node_count": 1, "node_paths": [], 
					"nodes": [-1, -1, 2147483647, 0, -1, 0, 0], 
					"variants": [_inherits], "version": 3}
	return scene
