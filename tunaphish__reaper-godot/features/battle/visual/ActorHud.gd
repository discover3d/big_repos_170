extends PanelContainer

var State = preload("res://model/actor.gd").State
var CovenantState = preload("res://model/actor.gd").CovenantState
const Resources = preload("res://features/battle/visual/Resources.tscn")

onready var vstack = $VStack
onready var nameLabel = $VStack/Name
onready var avatarButton = $AvatarButton
onready var avatar = $Avatar
onready var castWindow = $CastWindow
onready var selectWindow = $SelectWindow
onready var actionFlash = $ActionFlash
onready var vowMadeSound = $VowContainer/VowMade
onready var vowStoppedSound = $VowContainer/VowStopped
onready var vowBrokenSound = $VowContainer/VowBroken
onready var deathSound = $Death

var actor: Actor
func setup(initActor: Actor):
	actor = initActor
	return self

func _ready():
	if actor is Member:
		avatar.texture = actor.avatar
		avatarButton.connect("pressed", self, "onAvatarButtonPressed")
	var resources = Resources.instance().setup(actor)
	vstack.add_child(resources)
	nameLabel.text = actor.name

	actor.connect("healthUpdated", self, "onHealthUpdated")
	actor.connect("tickingHealthUpdated", self, "onTickingHealthUpdated")
	actor.connect("stateUpdated", self, "onStateUpdated")
	actor.connect("vowUpdated", self, "onVowUpdated")

func _process(delta):
	renderCastingWindow(delta)

var timer 
func renderCastingWindow(delta): 
	if not actor.getQueuedAction(): 
		timer = null 
		castWindow.rect_size = Vector2.ZERO
		return 
	if not timer and actor.getQueuedAction():
		timer = 0
	if timer and timer < actor.getQueuedAction().castTimeInMs:
		var newSize = Vector2(128, clamp(rect_size.y * (timer*1000/actor.getQueuedAction().castTimeInMs), 0, rect_size.y))
		castWindow.rect_size = newSize
	timer += delta

func onHealthUpdated(value):
	if (value < 0):
		shakeSprite()

func onTickingHealthUpdated(value):
	shakeSprite()

func shakeSprite(duration = 0.03, magnitude = 10, frequency = 10):
	var shakeTween = create_tween()
	var initPosition = avatar.rect_position
	for i in frequency:
		var randomVector2 = Vector2(rand_range(-magnitude, magnitude), rand_range(-magnitude, magnitude))
		shakeTween.tween_property(avatar, "rect_position", initPosition + randomVector2, duration)
	shakeTween.tween_property(avatar, "rect_position", initPosition, duration)
	
signal memberPressed(actor)
func onAvatarButtonPressed():
	emit_signal("memberPressed", actor)

func onStateUpdated(value):
	if (value == State.ACTION):
		actionFlash.visible = true 
	else:
		actionFlash.visible = false
	if (value == State.DEAD):
		deathSound.play()


func onVowUpdated(value):
	if value == CovenantState.ACTIVE:
		vowMadeSound.play()
	elif value == CovenantState.INACTIVE:
		vowStoppedSound.play()
	elif value == CovenantState.BROKEN:
		vowBrokenSound.play()


func onCasterSet(caster):
	if caster and caster.name == actor.name:
		selectWindow.visible = true
	else:
		selectWindow.visible = false