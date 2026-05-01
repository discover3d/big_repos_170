extends CanvasLayer

var http_request = preload("res://script/http_request.gd").new()

func _ready() -> void:
	add_child(http_request)
	http_request.get_ranking()
	yield(http_request.req_get_ranking, "request_completed")
	update_ranking(http_request.returnValue)

func update_ranking(ranking) -> void:
	for i in range(5):
		if typeof(ranking) == TYPE_DICTIONARY:
			var hbox = $vbox_position/vbox.get_children()[i + 1]
			hbox.get_node("name").text = ranking.name.split("_")[0]
			hbox.get_node("score").text = str(ranking.score, " pts")
			hbox.get_node("date").text = convert_date(ranking.date)
			break
		if (ranking.size() - 1) < i:
			break
		var hbox = $vbox_position/vbox.get_children()[i + 1]
		hbox.get_node("name").text = ranking[i].name.split("_")[0]
		hbox.get_node("score").text = str(ranking[i].score, " pts")
		hbox.get_node("date").text = convert_date(ranking[i].date)

func convert_date(dateStr: String) -> String:
	var date = dateStr.split(" ")[0];
	var dateSplit = date.split("/");
	return str(dateSplit[1], "/", dateSplit[0], "/", dateSplit[2])
	
func _on_btn_reload_animation_finished(anim_name: String) -> void:
	if anim_name == "bite":
		get_tree().reload_current_scene()
		get_tree().paused = false
		self.queue_free()

func _on_btn_quit_animation_finished(anim_name: String) -> void:
	if anim_name == "bite":
		get_tree().paused = false
		get_tree().change_scene("res://scene/interface/menu.tscn")

func disable_clicks() -> void:
	$hbox_btn/btn_reload.disabled = true
	$hbox_btn/btn_quit.disabled = true

func _on_btn_reload_pressed() -> void:
	disable_clicks()

func _on_btn_quit_pressed() -> void:
	disable_clicks()
