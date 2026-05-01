extends Node

const EmotionKey = preload("res://model/emotion.gd").EmotionKey
const ActionButton = preload("res://features/battle/visual/ActionButton.tscn")
onready var popup = $Popup
onready var modal = $Modal
onready var container = $Popup/VStack
onready var header = $Popup/VStack/Header
onready var selectSound = $Select
onready var hoverSound = $Hover
onready var petrifiedSound = $Petrified
onready var petrifiedFilter = $Popup/PetrifiedFilter

var options: Array #String Array
var title: String
var actor: Actor
var battle
func setup(initOptions, initTitle, initActor, initBattle):
	options = initOptions
	title = initTitle
	actor = initActor
	battle = initBattle
	return self

var active = true
var petrifiedCounter = 0
func _ready():
	if actor is Enemy:
		modal.free()
		battle.connect("optionHovered", self, "onOptionHovered")
	if actor is Member:
		modal.connect("pressed", self, "onModalPressed")
	header.text = title
	for index in options.size():
		var option = options[index] 
		var actionButton = ActionButton.instance().setup(option, actor)
		container.add_child(actionButton)
		if actor is Member:
			actionButton.connect("pressed", self, "onPressed", [index])	
	petrifiedFilter.connect("pressed", self, "onPetrifiedFilterPressed")
	petrifiedCounter = randi() % (int(actor.getEmotionValue(EmotionKey.PETRIFIED))+1)
	petrifiedFilter.visible = petrifiedCounter > 0
	selectSound.play()


func onOptionHovered(option: int):
	var children = container.get_children()
	for idx in range(1, children.size()):
		var child = children[idx]
		if idx == option+1 and active:
			child.setActive(true)
		else:
			child.setActive(false)
	hoverSound.play()

signal id_pressed(id)
func onPressed(id):
	emit_signal("id_pressed", id)


func onModalPressed():
	battle.popMenuOption()
	battle.breakCommitmentVow(actor)


func onPetrifiedFilterPressed():
	petrifiedCounter -= 1
	if petrifiedCounter < 1:
		petrifiedFilter.queue_free()
	petrifiedSound.play()
	shakePopup()
	

func shakePopup(duration = 0.03, magnitude = 10, frequency = 10):
	var shakeTween = create_tween()
	var initPosition = popup.rect_position
	for i in frequency:
		var randomVector2 = Vector2(rand_range(-magnitude, magnitude), rand_range(-magnitude, magnitude))
		shakeTween.tween_property(popup, "rect_position", initPosition + randomVector2, duration)
	shakeTween.tween_property(popup, "rect_position", initPosition, duration)
	

func setPopupPosition(position: Vector2):
	popup.rect_position = position
