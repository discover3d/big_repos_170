extends Node

@export var move_speed := 80

var move_direction := Vector2.ZERO
var move_direction_override := Vector2.ZERO


func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		move_direction = Vector2.ZERO


func _unhandled_input(event):
	var prev_direction := move_direction
	var direction := Vector2.ZERO
	if event is InputEventAction and event.action == "no_action":
		move_direction = Vector2.ZERO
		return
	direction.x = Input.get_axis("move_left", "move_right")
	direction.y = Input.get_axis("move_up", "move_down")
#	
#	if Input.is_action_pressed("move_left"):
#		direction.x -= 1
#	if Input.is_action_pressed("move_right"):
#		direction.x += 1
#	if Input.is_action_pressed("move_down"):
#		direction.y += 1
#	if Input.is_action_pressed("move_up"):
#		direction.y -= 1

	direction.x = clamp(direction.x, -1, 1)
	direction.y = clamp(direction.y, -1, 1)
	move_direction = direction


func _physics_process(delta):
	var player = get_parent() as CharacterBody2D
	
	if move_direction_override != Vector2.ZERO:
		player.velocity = move_direction_override * move_speed * 0.8
		player.move_and_slide()
		return
	
	if move_direction == Vector2.ZERO:
		player.velocity = lerp(player.velocity, Vector2.ZERO, 0.3)
		player.move_and_slide()
		return

	var target_velocity = move_direction * move_speed
	target_velocity /= move_direction.length()

	var should_dash = GDUtil.XOR(Game.settings.always_dash, Input.is_action_pressed("dash"))
	if should_dash:
		target_velocity *= 2.2
	player.velocity = lerp(player.velocity, target_velocity, 0.3)
	player.move_and_slide()


func move_toward(direction: Vector2, time: float):
	move_direction_override = direction
	await get_tree().create_timer(time).timeout
	move_direction_override = Vector2.ZERO


func clear_input():
	var event = InputEventAction.new()
	event.action = "no_action"
	_unhandled_input(event)
