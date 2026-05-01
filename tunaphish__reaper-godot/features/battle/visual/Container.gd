extends PanelContainer

var State = preload("res://model/actor.gd").State
const ActorHud = preload("res://features/battle/visual/ActorHud.tscn")
const Stage = preload("res://features/battle/visual/Stage.tscn")
const MenuContainer = preload("res://features/battle/visual/MenuContainer.tscn")

const defaultSound = preload("res://assets/sounds/attack.wav")

onready var enemyBarNode = $VStack/EnemyBar
onready var stageContainer = $VStack/StageContainer
onready var partyBarNode = $VStack/PartyBar

onready var menuDisabledSound = $MenuDisabled

var battleEntity: Battle
var battle
var partyMenuManager
var enemyMenuManager

func setup(initBattleEntity: Battle, initBattle, initPartyMenuManager, initEnemyMenuManager):
	battleEntity = initBattleEntity
	battle = initBattle
	partyMenuManager = initPartyMenuManager
	enemyMenuManager = initEnemyMenuManager
	return self

const INITIAL_ENEMY_ACTION_MENU_POSITION = Vector2(8,150);
const INITIAL_PARTY_ACTION_MENU_POSITION = Vector2(290,580);
func _ready():
	var enemyMenuContainer = MenuContainer.instance().setup(enemyMenuManager, battle, INITIAL_ENEMY_ACTION_MENU_POSITION, 1)
	add_child(enemyMenuContainer)
	var partyMenuContainer = MenuContainer.instance().setup(partyMenuManager, battle, INITIAL_PARTY_ACTION_MENU_POSITION, -1)
	add_child(partyMenuContainer)
	
	for enemy in battleEntity.enemies:
		var enemyHud = ActorHud.instance().setup(enemy)
		enemyBarNode.add_child(enemyHud)
		enemyMenuManager.connect("casterSet", enemyHud, "onCasterSet")
	
	var stage = Stage.instance().setup(battleEntity)
	stageContainer.add_child(stage)

	for member in battleEntity.party:
		var memberHud = ActorHud.instance().setup(member)
		partyBarNode.add_child(memberHud);
		memberHud.connect("memberPressed", self, "onMemberPressed")
		partyMenuManager.connect("casterSet", memberHud, "onCasterSet")

func onMemberPressed(memberEntity):
	battle.openInitialMenu(memberEntity)


func onOpenDisabledMenu():
	menuDisabledSound.play()
