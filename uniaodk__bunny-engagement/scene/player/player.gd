extends KinematicBody2D

var pointScene = preload("res://scene/interface/points.tscn")
var lock_x_movimentation := 0.0
var gravity := 30.0
var velocity := Vector2.ZERO
var jump_impulse := 630.0
var delay_fly := 0.0
var double_jump := false
var is_special_item_active := true

func _ready() -> void:
	lock_x_movimentation = position.x;
	$timer/special_item.texture = load(GAME.SPECIAL_ITEMS.get(str(GAME.skin_id)))

func _process(delta: float) -> void:
	show_timer()
	position.x = lock_x_movimentation
	if is_on_floor():
		delay_fly = 0
		$animation.play("crazy" if is_special_item_active else "run")
		if Input.is_action_just_pressed("jump"):
			jump(true)
	else:
		if double_jump and Input.is_action_just_pressed("jump"):
			jump(false)
		delay_fly += delta
		velocity.y += gravity
		if delay_fly > 0.2:
			$animation.play("crazy" if is_special_item_active else "fly")
	velocity = move_and_slide(velocity, Vector2.UP)

func show_timer() -> void:
	$timer.visible = is_special_item_active
	$timer/label.text = str("%.2f" % $timer_special_item.time_left, "s")

func jump(active_double_jump: bool) -> void:
	double_jump = active_double_jump
	velocity.y = -jump_impulse
	$animation.play("crazy" if is_special_item_active else "fly")

func active_special_item() -> void:
	is_special_item_active = true
	get_parent().base_speed = -5
	$timer_special_item.start()

func _on_timer_special_item_timeout() -> void:
	is_special_item_active = false
	get_parent().base_speed = -3

func show_points_get(score: int) -> void:
	var point = pointScene.instance()
	point.get_node("label").text = str(score, " pts")
	add_child(point)
