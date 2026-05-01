extends Node

const ActionMenu = preload("res://features/battle/visual/ActionMenu.tscn")

onready var closeSound = $Close 
onready var actionSoundPlayer = $ActionSoundPlayer
onready var restrictionViolatedSoundPlayer = $RestrictionViolatedSoundPlayer

var menuManager
var battle
var actionMenuPosition 
var direction
func setup(initMenuManager, initBattle, initActionMenuPosition, initDirection):
	menuManager = initMenuManager
	battle = initBattle
	actionMenuPosition = initActionMenuPosition
	direction = initDirection
	return self

func _ready():
	menuManager.connect("menuOptionsAppended", self, "onMenuOptionsAppended")
	menuManager.connect("menuOptionsPopped", self, "onMenuOptionsPopped")
	menuManager.connect("actionExecuted", self, "onActionExecuted") 
	menuManager.connect("restrictionViolated", self, "onRestrictionViolated")


func onActionExecuted(action): 
	actionSoundPlayer.stream = action.sound
	actionSoundPlayer.play()

func onRestrictionViolated():
	restrictionViolatedSoundPlayer.play()

var menus = [] # only thing this currently does is manage position... might modify this.
func onMenuOptionsAppended(options: Array, title: String, actor: Actor):
	if menus.size() > 0:
		menus.back().active = false
	var optionLabels = createOptionlabels(options)
	var actionMenu = ActionMenu.instance().setup(optionLabels, title, actor, battle)
	add_child(actionMenu)
	menus.append(actionMenu)
	actionMenu.setPopupPosition(actionMenuPosition + (Vector2(10,10) * menus.size() * direction)) 
	actionMenu.connect("id_pressed", menuManager, "onOptionPressed")


func onMenuOptionsPopped(): 
	closeSound.play()
	var menu = menus.pop_back()
	menu.queue_free()
	if menus.size() > 0:
		menus.back().active = true


func createOptionlabels(options):
	var optionLabels = []
	for option in options:
		if option is Action: 
			optionLabels.append(option.name + " " + str(option.staminaCost) + "SP " + str(option.magicCost) + "MP")
		elif option is Array and option[0] is Item: #item 
			optionLabels.append(option[0].name+ " " + str(option[1]) + "/" + str(option[0].maxCharges) )
		elif option is Covenant:
			optionLabels.append(option.name)
		elif option is Soul:
			optionLabels.append(option.name)
		elif option is Actor:
			optionLabels.append(option.name)
		elif option is Option: 
			optionLabels.append(option.name)
		elif option is Pocket:
			optionLabels.append(option.name)
	return optionLabels