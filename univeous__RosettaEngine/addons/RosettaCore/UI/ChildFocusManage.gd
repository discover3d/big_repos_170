class_name ChildFocusManage

var target_container:Container

var auto_select_first := false
var remember_select := false
var get_focus_on_mouse_enter := true
var enabled := false

var index := -1
signal focus_changed(index, item)
signal accept(index, item)
signal cancel(index, item)
signal left(index, item)
signal right(index, item)
signal up(index, item)
signal down(index, item)


func reset_focus() -> void:
	if !remember_select:
		index = -1
	if index == -1 and auto_select_first:
		next_focus()


func reset() -> void:
	index = -1


func init():
	enabled = true
	reset()
	reset_focus()
	for idx in target_container.get_child_count():
		var child = target_container.get_child(idx) as Control
		if child.has_meta("connected"): continue
		child.set_meta("connected", true)
		if child.has_meta("no_focus"):
			continue
		child.mouse_entered.connect(func():
			if get_focus_on_mouse_enter:
				if enabled:
					change_focus(child.get_index())
		)
		child.gui_input.connect(func(event:InputEvent):
			if event is InputEventMouseButton and \
			event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if enabled:
					change_focus(child.get_index())
					item_accept()
		)
		if child.material:
			child.material = child.material.duplicate()


func item_accept():
	if !enabled: return
	if index == -1: return
	var item = target_container.get_child(index)
	# print_debug("%s accept" % item.name)
	accept.emit(index, item)


func item_cancel():
	if !enabled: return
	if index == -1: return
	cancel.emit(index, target_container.get_child(index))


func item_left():
	if !enabled: return
	if index == -1: return
	left.emit(index, target_container.get_child(index))


func item_right():
	if !enabled: return
	if index == -1: return
	right.emit(index, target_container.get_child(index))


func item_up():
	if !enabled: return
	if index == -1: return
	up.emit(index, target_container.get_child(index))


func item_down():
	if !enabled: return
	if index == -1: return
	down.emit(index, target_container.get_child(index))


func next_focus():
	change_focus(index+1)
	var child = target_container.get_child(index)
	if not child.visible or child.has_meta("no_focus"):
		next_focus()
		return


func prev_focus():
	change_focus(index-1)
	var child = target_container.get_child(index)
	if not child.visible or child.has_meta("no_focus"):
		prev_focus()
		return


func change_focus(target_index):
	if index == target_index: return
	if target_index == -2:
		target_index = target_container.get_child_count() - 1
	index = target_index
	index = wrapi(index, 0, target_container.get_child_count())
	var child = target_container.get_child(index) as Control
	# print_debug("%s get focus" % child.name)
	child.grab_focus()
	if child.visible and not child.has_meta("no_focus"):
		emit_signal(&"focus_changed", index, child)
