extends ToolButton

const EmotionKey = preload("res://model/emotion.gd").EmotionKey

onready var label = $Label
onready var cursor = $Cursor
onready var panicBar = $PanicBar

var labelText: String
var actor: Actor
func setup(initLabelText, initActor):
	labelText = initLabelText
	actor = initActor
	return self

func _ready():
	panicBar.max_value = randi() % (int(actor.getEmotionValue(EmotionKey.PANIC))+1)
	if panicBar.max_value > 0: 
		panicBar.visible = true
	var shakeLevel = str(actor.getEmotionValue(EmotionKey.PANIC)*10)
	label.bbcode_text = "[shake rate=25 level=%s]%s[/shake]" % [shakeLevel, labelText]

	var bounceTween = create_tween().set_loops()
	bounceTween.tween_property(cursor, "offset", Vector2(4, 0), .5).from_current()

func _process(delta):
	panicBar.value += delta
	if panicBar.value >= panicBar.max_value:
		panicBar.visible = false

func setActive(value: bool):
	cursor.visible = value