extends Node

const Container = preload("res://features/battle/visual/Container.tscn");
const MenuManager = preload("res://features/battle/MenuManager.tscn");
const ConsiderationFormula = preload("res://model/action.gd").ConsiderationFormula

var battleEntity: Battle = preload("res://data//battle/testBattle.tres")
var partyMenuManager
var enemyMenuManager

func _ready():
	partyMenuManager = MenuManager.instance().setup(battleEntity, battleEntity.party)
	add_child(partyMenuManager)
	enemyMenuManager = MenuManager.instance().setup(battleEntity, battleEntity.enemies)
	add_child(enemyMenuManager)
	var container = Container.instance().setup(battleEntity, self, partyMenuManager, enemyMenuManager);
	add_child(container)

const ENEMY_AI_TICK = 0.3
var timer = 0
var isNavigating = false
signal optionHovered()
func _process(delta):
	timer += delta
	if (timer < ENEMY_AI_TICK):
		return
	timer = 0

	# enemy AI
	# if enemyMenuManager.caster == null:
	# 	var nonIdlingEnemies = getNonIdlingEnemies(battleEntity.enemies)
	# 	if nonIdlingEnemies.size() > 0:
	# 		var randomEnemy = selectRandomItem(battleEntity.enemies)
	# 		enemyMenuManager.openInitialMenu(randomEnemy)
	# elif enemyMenuManager.action == null and not isNavigating:
	# 	considerOptions()
	# elif enemyMenuManager.target == null and not isNavigating:
	# 	considerTargets()

func getNonIdlingEnemies(enemies: Array):
	var nonIdlingEnemies = []
	for enemy in enemies:
		if sigmoidFunction(enemy.stamina, enemy.maxStamina/2) > randf():
			nonIdlingEnemies.append(enemy)
	return nonIdlingEnemies

func considerOptions():
	isNavigating = true
	var options = enemyMenuManager.menuOptions.back()
	var currentSelectedOption = -1
	var weights := []
	for option in options: 
		var weight = getWeight(option)
		weights.append(weight)
		currentSelectedOption += 1
		emit_signal("optionHovered", currentSelectedOption)
		var considerationTime = clamp(weight * .001, .1, 1)
		yield(get_tree().create_timer(considerationTime), "timeout") 

	var randomIdx = getWeightedRandomIndex(weights)
	var navigateDirection = 1
	if randomIdx < currentSelectedOption: 
		navigateDirection = -1
	while currentSelectedOption != randomIdx:
		yield(get_tree().create_timer(0.15), "timeout")
		currentSelectedOption += navigateDirection
		emit_signal("optionHovered", currentSelectedOption)
	yield(get_tree().create_timer(0.2), "timeout")
	enemyMenuManager.onOptionPressed(randomIdx)
	isNavigating = false

func considerTargets():
	isNavigating = true
	var targets = enemyMenuManager.menuOptions.back()
	var currentSelectedOption = -1
	var weights := []
	for target in targets: 
		var weight = getTargetWeight(target)
		weights.append(weight)
		currentSelectedOption += 1
		emit_signal("optionHovered", currentSelectedOption)
		var considerationTime = clamp(weight * .001, .1, 1)
		yield(get_tree().create_timer(considerationTime), "timeout") 

	var randomIdx = getWeightedRandomIndex(weights)
	var navigateDirection = 1
	if randomIdx < currentSelectedOption: 
		navigateDirection = -1
	while currentSelectedOption != randomIdx:
		yield(get_tree().create_timer(0.15), "timeout")
		currentSelectedOption += navigateDirection
		emit_signal("optionHovered", currentSelectedOption)
	yield(get_tree().create_timer(0.2), "timeout")
	enemyMenuManager.onOptionPressed(randomIdx)
	isNavigating = false

func getTargetWeight(target):
	if !enemyMenuManager.action:
		return 100

	if target is Array: 
		if target.size() == 0: 
			return 100
		target = target[0]

	var action = enemyMenuManager.action
	match action.considerationFormula:
		ConsiderationFormula.DEFAULT:
			if target is Member:
				return 100
			return 0 # enemy 
		ConsiderationFormula.HEAL_SELF:
			return 100
	return 100

func getWeight(option: Resource):
	match option.considerationFormula:
		ConsiderationFormula.DEFAULT:
			return 100
		ConsiderationFormula.HEAL_SELF:
			if !enemyMenuManager.caster: 
				return 0
			var midpoint = 13
			var probability = sigmoidFunction(enemyMenuManager.caster.getTickingHealth(), midpoint)
			var weightedProbability = 500 * probability
			return weightedProbability
	return 100

func getWeightedRandomIndex(weights: Array) -> int:
    var totalWeight := 0.0
    for weight in weights:
        totalWeight += weight
    
    var randValue := randf() * totalWeight
    var cumulativeWeight := 0.0
    for i in range(weights.size()):
        cumulativeWeight += weights[i]
        if randValue <= cumulativeWeight:
            return i
    
    return -1

var steepness := 1
func sigmoidFunction(value: int, midpoint: int):
    return 1 / (1 + exp(-(steepness * (value - midpoint))))

func openInitialMenu(memberEntity: Resource):
	partyMenuManager.openInitialMenu(memberEntity)


func popMenuOption():
	partyMenuManager.popMenuOption()
	

func breakCommitmentVow(actor: Resource):
	partyMenuManager.breakCommitmentVow(actor)


func selectRandomItem(array: Array):
    if array.empty():
        return null  
    var randomIndex = randi() % array.size()
    return array[randomIndex]