extends CharacterBody2D

@export var velocity_component: VelocityComponent
@export var max_speed := 300
var direction : Vector2
var active := false

func _ready() -> void:
#	if not is_instance_valid(velocity_component):
#		velocity_component = get_node()
	$Controller.queue_free()
	$Icon.hide()

func deactivate():
	active = false

func activate():
	active = true


func _process(delta : float) -> void:
	direction.x = -Input.get_action_strength("move_left") + Input.get_action_strength("move_right")
	direction.y = -Input.get_action_strength("move_up") + Input.get_action_strength("move_down")
	direction = direction.normalized()
	var should_dash = GDUtil.XOR(Game.settings.always_dash, Input.is_action_pressed("dash"))
	if should_dash:
		velocity_component.max_speed = max_speed * 1.5
	else:
		velocity_component.max_speed = max_speed


func play_anim(anim_name:String) -> void:
	# print(anim_name)
	$AnimationPlayer.play(anim_name)


func _physics_process(delta : float) -> void:
	if direction != Vector2.ZERO:
		velocity_component.accelerate(delta, direction)
	else:
		velocity_component.decelerate(delta)
#	if Input.is_action_just_pressed("LMB"):
#		velocity_component.apply_impulse(direction, 1000, false)
	velocity_component.move(self)


func _on_interact_area_2d_area_entered(area: Area2D) -> void:
	$Icon.show()


func _on_interact_area_2d_area_exited(area: Area2D) -> void:
	if $InteractArea2D.has_overlapping_areas(): return
	if $InteractArea2D.has_overlapping_bodies(): return
	$Icon.hide()


func _on_interact_area_2d_body_entered(body: Node2D) -> void:
	$Icon.show()


func _on_interact_area_2d_body_exited(body: Node2D) -> void:
	if $InteractArea2D.has_overlapping_areas(): return
	if $InteractArea2D.has_overlapping_bodies(): return
	$Icon.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("action"):
		if $InteractArea2D.has_overlapping_areas():
			var action = $InteractArea2D.get_overlapping_areas()[0].get_meta("action", "")
			EventBus.parse(action, [Game.Portrait])
		elif $InteractArea2D.has_overlapping_bodies():
			var body = $InteractArea2D.get_overlapping_bodies()[0]
			var action = body.get_meta("action", "")
			var metas = {}
			for meta in body.get_meta_list():
				metas[meta] = body.get_meta(meta)
			print(action)
			if body.has_method("action"): body.action()
			else:
				EventBus.parse(action, [Game.Portrait, metas])
