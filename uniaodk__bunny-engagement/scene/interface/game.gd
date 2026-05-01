extends Node2D

export var nickname = "BOT"
var base_speed = -3.0
var total_points := 0
var ranking = preload("res://scene/interface/ranking.tscn").instance()
var http_request = preload("res://script/http_request.gd").new()

func _ready() -> void:
	$hud/score.text = str(total_points)
	add_child(http_request)
	$player/sprite.texture = load(GAME.SKINS.get(str(GAME.skin_id)))

func _process(_delta: float) -> void:
	$forest.speed = speed_calc()

func speed_calc() -> float:
	var points_speed = total_points if total_points <= 900 else 900
	return base_speed - ((points_speed / 50) * 0.2)
	
func game_over() -> void:
	get_tree().paused = true
	http_request.add_score(GAME.nickname, total_points)
	yield(http_request.req_add_score, "request_completed")
	ranking.get_node("hbox_btn/btn_reload").visible = true
	add_child(ranking)
	
func score(points: int) -> void:
	total_points += points
	$player.show_points_get(points)
	$hud/score.text = str(total_points)
