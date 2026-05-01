extends Node2D

const SPEED_PERC_X := 0.9
const SPEED_PERC_Y := 0.2
const SPEED_ROTATION := 0.3
const ROTATION_DEGREE_CENTER := -30.0
const ROTATION_DEGREE_UP := 0.0
const ROTATION_DEGREE_DOWN := -60.0
const WAIT_TIME_PERC := 0.35
const MAX_AMPLITUDE := 25

var timer_change_direction := Timer.new()
var direction_y := -1

func _ready() -> void:
	randomize()
	timer_change_direction.one_shot = true
	add_child(timer_change_direction)

func _on_hitbox_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		if body.is_special_item_active:
			$score_50_area.monitoring = false
			$score_50_area.monitorable = false
			$animation.play("explosion")
			body.get_parent().score(50)
		else:
			body.get_parent().game_over()

func movimentation(speed: float) -> void:
	position.x += speed * SPEED_PERC_X
	if timer_change_direction.is_stopped():
		var rotation_calc = (SPEED_ROTATION * direction_y) + $sprite.rotation_degrees
		var can_rotate = $sprite.rotation_degrees > ROTATION_DEGREE_DOWN or $sprite.rotation < ROTATION_DEGREE_UP
		$sprite.rotation_degrees =  rotation_calc if can_rotate else $sprite.rotation_degrees
		position.y += speed * SPEED_PERC_Y * direction_y
		if abs(position.y) > MAX_AMPLITUDE:
			$sprite.rotation_degrees = ROTATION_DEGREE_CENTER
			direction_y = -direction_y
			wait_change_direction()

func wait_change_direction() -> void:
	timer_change_direction.wait_time = randf() * WAIT_TIME_PERC
	timer_change_direction.start()

func _on_score_10_area_body_entered(body: Node) -> void:
	if body.is_in_group("player") and not body.is_special_item_active:
		body.get_parent().score(10)


func _on_score_50_area_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		$hitbox.monitoring = false
		body.jump(true)
		$animation.play("explosion")
		body.get_parent().score(50)


func _on_animation_finished(anim_name: String) -> void:
	if anim_name == "explosion":
		queue_free()
