class_name UIGrid
extends GridContainer

@export var auto_select_first := false
@export var remember_select := false
@export var get_focus_on_mouse_enter := true
var focus: ChildFocusManage


func _ready() -> void:
	for child in get_children():
		child = child as Control
		child.focus_mode = Control.FOCUS_CLICK
	focus = ChildFocusManage.new()
	focus.auto_select_first = auto_select_first
	focus.remember_select = remember_select
	focus.get_focus_on_mouse_enter = get_focus_on_mouse_enter
	visibility_changed.connect(focus.reset_focus)
	# init()


func clear():
	if focus: focus.reset()
	GDUtil.clear(self)


func init() -> void:
	focus.target_container = self
	focus.init()


func _input(event: InputEvent) -> void:
	if !is_visible_in_tree(): return
	if get_child_count() == 0: return
	if focus.target_container == null: return
	#get_viewport().set_input_as_handled()
	if Input.is_action_pressed("ui_down"):
		focus.change_focus(focus.index + columns)
		return
	if Input.is_action_pressed("ui_up"):
		focus.change_focus(focus.index - columns)
		return
	if Input.is_action_pressed("ui_left"):
		focus.prev_focus()
		return
	if Input.is_action_pressed("ui_right"):
		focus.next_focus()
		return
	if event.is_action_pressed("ui_accept"):
		focus.item_accept()
		return 
	if event.is_action_pressed("ui_cancel"):
		focus.item_cancel()
		return 
