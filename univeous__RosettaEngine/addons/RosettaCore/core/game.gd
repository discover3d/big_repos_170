extends Node

@onready var screen: MainScreen = $MainScreen
@onready var mainLayer: Control = $MainScreen/ScreenLayer
@onready var settings: Settings = $Settings
# @onready var uihelper: UIHelper = $UIHelper
@onready var reference_stash: ReferenceStash = $ReferenceStash
@onready var state: GameState = $State
# @onready var Portrait = $MainScreen/PortraitLayer/PortraitManager
# @onready var Widgets = $MainScreen/WidgetLayer
# @onready var Prompt = $MainScreen/UILayer/Prompt
var stopwatch: Stopwatch
var balloon: CanvasLayer

var non_pause_nodes := [
	AnimatedSprite2D,
	GPUParticles2D,
	AudioStreamPlayer
]

#var fast_forward := false #used by dialog and portrait etc


func _enter_tree() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)
	call_deferred(&"initialize")
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node : Node) -> void:
	match node:
		var n:
			if (n is AnimatedSprite2D or \
			n is Camera2D or n is AudioStreamPlayer\
			or n is GPUParticles2D or n is AnimationPlayer):
				n.process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta) -> void:
	var project_name = ProjectSettings.get_setting("application/config/name")
	if OS.is_debug_build():
		DisplayServer.window_set_title("%s v%s - %.2f FPS" % [
			project_name, "0.0.1",# preload("res://version.gd").VERSION, 
			Engine.get_frames_per_second()])
	else:
		DisplayServer.window_set_title(project_name)


func initialize() -> void:
	var first_screen = settings.first_screen

	if OS.is_debug_build():
		var args = OS.get_cmdline_args()
		if args.size() > 1:
			print(args)
			first_screen = load(args[1])
	
	if(!first_screen or !first_screen is PackedScene): return

	#screen.screen_transition.transition_in({"time": 0.0})
	# Fade.fade_out(0)
	screen.switch_to_screen(first_screen, {'fade_in': {'time': 3.0}, 'no_fade_out': true})
	stopwatch = Stopwatch.new()


func init_game(save_name := "") -> void:
	state.reset()
	if save_name != "":
		state.Load(save_name)
	stopwatch.start()


#func new_game():
#	init_game()
#	state.position = settings.start_player_position
#	state.room_id = settings.start_room_id
#	screen.switch_to_screen(Screens.room_screen)


#func start_from_save(save_name: String):
#	if not GameState.save_exists(save_name):
#		OS.alert("%s save not found!" % save_name)
#		return
#	init_game(save_name)
#	screen.switch_to_screen(Screens.room_screen)


#func move_player(dir_x, dir_y, time):
#	if ! is_instance_valid(playerNode): return
#	# var movement = playerNode.get_node("PlayerMovementComponent") as PlayerMovementComponent
#	var direction = Vector2(dir_x, dir_y)
#	playerNode.movement.move_toward(direction, time)
	#playerNode.movenent.move_direction = direction
	#playerNode.movement.walking_sprite.play_anim(direction.normalized())


#for Dialogue use
#func change_room(room_id: String, pos, facing):
#	pos = str_to_var(pos)
#	facing = str_to_var(facing)
#	if not is_instance_valid(roomScreen): return
#	Events.exec({
#		type="change_room",id=room_id,pos=pos,facing=facing
#	})

func to_scene(path:String, options := {}):
	screen.switch_to_screen(load(path), options)


func test() -> void:
	print("this is a test message.")
