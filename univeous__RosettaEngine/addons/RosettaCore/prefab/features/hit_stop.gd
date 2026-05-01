class_name HitStop
extends Node

@export var freeze_rate := 0.07
@export var freeze_frame := 18


func _ready() -> void:
	EventBus.enemy_hitted.connect(freeze_engine)


func freeze_engine():
	Engine.time_scale = freeze_rate
	await get_tree().create_timer(freeze_frame * get_physics_process_delta_time() * freeze_rate, true, true).timeout
	Engine.time_scale = 1
