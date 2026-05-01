extends Node2D

var boxScene = preload("res://scene/obstacle/box.tscn")
var birdScene = preload("res://scene/obstacle/bird.tscn")
var rationScene = preload("res://scene/item/ration.tscn")
var rationSetScene = preload("res://scene/item/ration_set.tscn")
var specialItemScene = preload("res://scene/item/special_item.tscn")
var treeTireScene = preload("res://scene/obstacle/tree_tire.tscn")
export var speed : float = -3.0
var floor_width := 0.0
var parallax_width := 640.0

func _ready() -> void:
	floor_width = $floor/sprite.texture.get_size().x * $floor/sprite.scale.x
	rand_timer_spawn()

func _process(_delta: float) -> void:
	floor_controller()
	parallax_controller()
	rand_timer_spawn()
	spawn_controller($box_spawn)
	spawn_controller($bird_spawn)
	spawn_controller($ration_spawn)
	spawn_controller($ration_set_spawn)
	spawn_controller($tree_tire_spawn)
	spawn_controller($special_item_spawn)

func rand_timer_spawn() -> void:
	randomize()
	var perc_by_speed = abs((speed / 3.0) * 1.3)
	$timer_bird_spawn.wait_time = (randi() % 3 + 5.0) - perc_by_speed
	$timer_box_spawn.wait_time = (randi() % 5 + 3.73) - perc_by_speed
	$timer_tree_tire_spawn.wait_time = (randi() % 10 + 3.73) - perc_by_speed
	$timer_ration_spawn.wait_time = (randi() % 2 + 0.5)
	$timer_ration_set_spawn.wait_time = (randi() % 15 + 10.0) - perc_by_speed
	$timer_special_item_spawn.wait_time = (randi() % 20 + 15.0) - perc_by_speed

func floor_controller() -> void:
	$floor/sprite.position.x += speed
	if $floor/sprite.position.x < -floor_width:
		$floor/sprite.position.x +=  floor_width

func parallax_controller() -> void:
	$parallax/hill_close.position.x += speed * 0.2
	$parallax/hill_far.position.x += speed * 0.1
	$parallax/clouds.position.x += speed * 0.05
	reset_position($parallax/hill_close)
	reset_position($parallax/hill_far)
	reset_position($parallax/clouds)

func reset_position(parallax: Sprite) -> void:
	if parallax.position.x < -parallax_width:
		parallax.position.x += parallax_width

func spawn_controller(spawn: Node2D) -> void:
	for child in spawn.get_children():
		child.movimentation(speed)
		if child.position.x < - (floor_width * 2.5):
			child.queue_free()

func _on_timer_box_spawn_timeout() -> void:
	$box_spawn.add_child(boxScene.instance())

func _on_timer_bird_spawn_timeout() -> void:
	$bird_spawn.add_child(birdScene.instance())

func _on_timer_ration_spawn_timeout() -> void:
	$ration_spawn.add_child(rationScene.instance())

func _on_timer_ration_set_spawn_timeout() -> void:
	$ration_set_spawn.add_child(rationSetScene.instance())

func _on_timer_tree_tire_spawn_timeout() -> void:
	$tree_tire_spawn.add_child(treeTireScene.instance())

func _on_timer_special_item_spawn_timeout() -> void:
	$special_item_spawn.add_child(specialItemScene.instance())
