extends Node

@export var next_screen: PackedScene
@export var no_skip := false
@export var wait_time := 4.0
@export var transition_out_time := 3.0

var _timer: Timer

func _enter_tree():
	if(wait_time <= 0.0):
		return
	_timer = Timer.new()
	_timer.wait_time = wait_time
	_timer.one_shot = true
	_timer.timeout.connect(go_to_next_screen)
	add_child(_timer)


func _ready():
	if(wait_time <= 0.0):
		return
	_timer.start()


func _unhandled_input(event: InputEvent) -> void:
	if no_skip: return

	var skip := false
	if(Input.is_action_just_pressed("ui_accept")): skip = true
	if(GDUtil.is_mouse_click(event, MOUSE_BUTTON_LEFT)): skip = true
	
	if not skip: return
	
	set_process_input(false)
	if _timer: _timer.stop()
	go_to_next_screen()


func go_to_next_screen():
	Game.screen.switch_to_screen(next_screen, {'fade_out': {'time': transition_out_time}})

