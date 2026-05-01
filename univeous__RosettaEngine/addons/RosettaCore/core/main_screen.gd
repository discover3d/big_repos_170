class_name MainScreen
extends Control

# @export var screen_transition:ScreenTransition
# @export var fade: Fade
#var default_fade_options := {
#	"time": 1,
#	"color": Color.BLACK
#}

var _screen: Node
var fading := false
# var fades := []


#func _ready() -> void:
#	if screen_transition == null:
#		screen_transition = $ScreenTransition


func switch_to_screen(scene: PackedScene, options := {}):
#	screen_transition.finish_all()

	if _screen and _screen.has_method("pause"):
		_screen.pause()
	
	print_debug(options)
	
	if !options.get('no_fade_out', false):
		var time = options.get("fade_out", {"time": 1}).time
		await fade_out(time)
#	await screen_transition.transition_in(options.get('transition_in', {}))
	clear_game_content()
	var new_screen = scene.instantiate()
	$ScreenLayer.add_child(new_screen)

	var new_screen_init_data := {}
	if new_screen.has_method(&"initialize"):
		new_screen_init_data = new_screen.initialize(options.get('screen_options', {}))
	
	_screen = new_screen
	
#	await screen_transition.transition_out(options.get('transition_out', {}))

	if !options.get('no_fade_in', false) and not "no_fade_in" in new_screen_init_data:
		var time = options.get("fade_in", {"time": 1}).time
		await fade_in(time)


	if _screen.has_method(&"on_transition_complete"):
		_screen.on_transition_complete()


func fade_out(time := 1.0):
	var fade := Fade.fade_out(time)
#	fades.append(fade)
	if time == 0: return
	fading = true
	await fade.finished
#	fades.erase(fade)
	fading = false


func fade_in(time := 1.0):
	var fade = Fade.fade_in(time)
#	fades.append(fade)
	if time == 0: return
	fading = true
	await fade.finished
#	fades.erase(fade)
	fading = false


#func kill_fades():
#	for fade in fades:
#		fade.queue_free()
#	fades.clear()


func clear_game_content():
	GDUtil.clear($ScreenLayer)
	GDUtil.clear(get_tree().current_scene)


func is_fading(): return fading
