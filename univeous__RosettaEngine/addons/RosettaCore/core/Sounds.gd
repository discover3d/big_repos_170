class_name Sounds
extends Node

@export var bus: AudioBusLayout

@onready var _bgm_track_1 := $Bgm/Track1
@onready var _bgm_track_2 := $Bgm/Track2
@onready var _bgm_track_extra := $Bgm/TrackExtra

@onready var anim_player := $AnimationPlayer


func _ready() -> void:
	EventBus.to_bgm.connect(to_bgm)


func to_bgm(audio_stream: AudioStream, fade_time: float) -> void:
	#TODO fading
	
	if _bgm_track_2.playing:
		_bgm_track_1.stream = audio_stream
		_bgm_track_1.play()
		anim_player.play("FadeToTrack1", -1, 1.0 / fade_time)
	else:
		_bgm_track_2.stream = audio_stream
		_bgm_track_2.play()
		anim_player.play("FadeToTrack2", -1, 1.0 / fade_time)


