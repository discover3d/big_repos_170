extends Node

const EmotionKey = preload("res://model/emotion.gd").EmotionKey
const CovenantKey = preload("res://model/covenant.gd").CovenantKey
const State = preload("res://model/actor.gd").State
const CovenantState = preload("res://model/actor.gd").CovenantState
const TargetType = preload("res://model/targetType.gd").TargetType
const ActionType = preload("res://model/action.gd").ActionType
const EffectType = preload("res://model/action.gd").EffectType
const RestrictionType = preload("res://model/action.gd").RestrictionType
var itemExecutions = preload("res://features/battle/itemExecutions.gd").new()

const ATTACK_ACTION = preload("res://data/action/attack.tres")

var menuOptions = []
var target: Actor
var caster: Actor
var action: Action
var item: Item
var covenant: Covenant

var menuTimer
var individualMenuTimer = 0
var staminaFromVitalityCovenant = {}
# restriction variables
var firstActionTaken = false
var splinterUsed = false
const SPLINTER_ACTION = preload("res://data/action/splinter.tres")

var battleEntity: Battle = preload("res://data/battle/testBattle.tres")
var actors: Array

func setup(initBattleEntity: Battle, initActors: Array):
	battleEntity = initBattleEntity
	actors = initActors
	return self

var timer: float = 0
const TICK = .5
func _process(delta):
	if menuOptions.size() == 0:
		setCaster(null) # hacky? solution to reset caster (happens when exiting menus one at a time)

	timer += delta
	if (timer < TICK):
		return
	timer = 0

	if menuTimer != null:
		menuTimer += TICK

	if (caster and covenant):
		toggleCovenant(covenant, caster)

	if (caster and action and target):
		queueAction(caster, action, target)
	
	if (caster and item and target):
		consumeItem(item, caster, target)

	for actor in actors:
		updateStats(actor)
		setState(actor)
		checkDecisivenessVow(actor, caster)
		if actor.state != State.CASTING and actor.stamina > actor.maxStamina - actor.getEmotionValue(EmotionKey.EXCITED) * 10 :
			setCaster(actor)
			action = ATTACK_ACTION
			target = selectRandomItem(getAllActors())

signal casterSet(actor)
func setCaster(actor):
	caster = actor 
	emit_signal("casterSet", actor)

func updateStats(actor):
	# Remove if removing states
	# if actor.state == State.REFLECT:
	# 	actor.updateMagic(-1)
	# elif actor.state == State.COUNTER:
	# 	actor.updateStamina(-1)
	if (actor.getShield() > 0):
		actor.updateShield(-actor.shieldDecayRate)
	if (actor.state != State.GUARD and actor.state != State.DEAD and actor.state != State.CASTING):
		if actor.getEmotionValue(EmotionKey.ANXIETY) > 0 and menuOptions.size() > 0 and caster == actor: 
			actor.updateStamina(-menuOptions.size())
		else:
			actor.updateStamina(actor.staminaRegenRate)
			if actor.covenants.get(CovenantKey.VITALITY) == CovenantState.ACTIVE:
				actor.updateStamina(1)
				staminaFromVitalityCovenant[actor.name] = staminaFromVitalityCovenant.get(actor.name, 0) + 1
	if (actor.getTickingHealth() > 0):
		actor.tickHealth()


const NON_EXHAUSTABLE_STATES = [State.ACTION, State.CASTING, State.DEAD]
func setState(actor: Resource):
	if actor.state != State.DEAD and actor.health == 0:
		actor.setState(State.DEAD)
		actor.setQueuedAction(null)
		actor.setTarget(null)
	elif actor.stamina < 0 and !NON_EXHAUSTABLE_STATES.has(actor.state):
		actor.setShield(0)
		actor.setState(State.EXHAUSTED)
	elif actor.state == State.DEAD and actor.health > 0: 
		actor.setState(State.NORMAL)
	elif actor.state == State.EXHAUSTED and actor.stamina > 0:
		actor.setState(State.NORMAL)


func queueAction(queuedCaster, queuedAction, queuedTarget):
	clearSelections()

	# handle flow level
	var flow = 0 
	for member in actors:
		if member.state == State.ACTION:
			if !queuedAction.isMagicalAction():
				flow = member.flow + 1
				if member.covenants.get(CovenantKey.COMMITMENT) == CovenantState.ACTIVE:
					flow = flow + 1
				elif member.covenants.get(CovenantKey.COMMITMENT) == CovenantState.BROKEN:
					flow = 0
				flow = min(flow, 3)
			else: 
				flow = member.flow
	queuedCaster.setFlow(flow)

	# handle flow discount
	var magicCost 
	match flow:
		0: magicCost = queuedAction.magicCost
		1: magicCost = int(queuedAction.magicCost * 0.75)
		2: magicCost = int(queuedAction.magicCost * 0.50) 
		3: magicCost = 0

	# apply costs
	queuedCaster.updateStamina(-queuedAction.staminaCost)
	queuedCaster.updateMagic(-magicCost)
	if magicCost > queuedCaster.magic:
		queuedCaster.receiveDamage(magicCost-queuedCaster.magic)
	
	# queue action
	var actionTimer = get_tree().create_timer(queuedAction.castTimeInMs/1000.0)
	var metadata = { "menuTimer": menuTimer, "menusNavigated": menuOptions.size() }	
	actionTimer.connect("timeout", self, "executeAction", [queuedAction, queuedCaster, queuedTarget, metadata])
	menuTimer = null
	queuedCaster.setState(queuedAction.queueState)
	queuedCaster.setQueuedAction(queuedAction)
	queuedCaster.setTarget(queuedTarget)
	if queuedAction.isMagicalAction():
		breakVitalityVow(queuedCaster)

func getCombatants():
	return battleEntity.enemies + battleEntity.party

signal actionExecuted(action)
signal restrictionViolated()
func executeAction(queuedAction, queuedCaster, queuedTarget, _metadata):
	if queuedCaster.state == State.DEAD: 
		return

	queuedCaster.setState(State.ACTION)
	queuedCaster.setQueuedAction(null)
	queuedCaster.setTarget(null)
	yield(get_tree().create_timer(0.7), "timeout") # lower to .3 later
	queuedCaster.setFlow(0)
	queuedCaster.setState(State.NORMAL)

	if !isRestrictionsUpheld(queuedCaster, queuedTarget, queuedAction):
		emit_signal("restrictionViolated")
		return

	var targets = [queuedTarget]
	if queuedAction.effects.has(EffectType.CLEAVE):
		if battleEntity.enemies.has(queuedTarget):
			targets = battleEntity.enemies
		else:
			targets = battleEntity.party

	if queuedAction.effects.has(EffectType.DOUBLE_STRIKE):
		targets = targets + targets

	var potency = queuedAction.potency
	if queuedAction.effects.has(EffectType.BOOST_POTENCY):
		potency += 10

	if queuedAction.effects.has(EffectType.STEEL):
		potency += queuedCaster.getShield()
		queuedCaster.updateShield(-queuedCaster.getShield())
	
	if queuedAction.effects.has(EffectType.REVENGE):
		potency += queuedCaster.getTickingHealth()

	if queuedAction.effects.has(EffectType.BLOODLUST):
		var count = 0
		for combatant in getCombatants():
			if combatant.tickingHealth > 0:
				count += 1				
		potency += count*10

	if queuedAction.effects.has(EffectType.DOUBLE):
		potency *= 2

	if queuedAction.effects.has(EffectType.HALVE):
		potency /= 2

	if queuedAction.effects.has(EffectType.GANGUP):
		var count = 1
		for combatant in getCombatants():
			if combatant.getTarget() == queuedTarget:
				count += 1
		potency *= count * .5 

	if not firstActionTaken:
		firstActionTaken = true

	if queuedAction == SPLINTER_ACTION and not splinterUsed:
		splinterUsed = true

	for currentTarget in targets:
		resolveAction(queuedCaster, currentTarget, queuedAction, potency)
		emit_signal("actionExecuted", queuedAction)
		yield(get_tree().create_timer(0.3), "timeout")


func resolveAction(queuedCaster, queuedTarget, queuedAction, potency):
	match queuedAction.actionType:
		ActionType.ATTACK:
			queuedTarget.receiveDamage(potency)
		ActionType.SHIELD:
			queuedTarget.updateShield(potency)
		ActionType.HEAL_BLEED:
			queuedTarget.receiveDamage(-potency)
		ActionType.HEAL:
			queuedTarget.updateHealth(potency)
		ActionType.HEAL_STAMINA:
			queuedTarget.updateStamina(potency)
	
	# additional effects
	if queuedAction.effects.has(EffectType.DAMAGE_STAMINA):
		queuedTarget.updateStamina(-potency)

	if queuedAction.effects.has(EffectType.REFUND_STAMINA):
		queuedCaster.updateStamina(queuedAction.staminaCost)

	if queuedAction.effects.has(EffectType.PAIN):
		queuedCaster.receiveDamage(potency)
		
func isRestrictionsUpheld(queuedCaster, queuedTarget, queuedAction):
	match queuedAction.restriction:
		RestrictionType.NONE:
			return true
		RestrictionType.TARGET_FULL_HEALTH:
			return queuedTarget.maxHealth == queuedTarget.health
		RestrictionType.CASTER_FULL_HEALTH:
			return queuedCaster.maxHealth == queuedCaster.health
		RestrictionType.TARGET_TARGETED:
			for member in battleEntity.party:
				if member.getTarget() == queuedTarget:
					 return true
			for enemy in battleEntity.enemies:
				if enemy.getTarget() == queuedTarget:
					 return true
			return false
		RestrictionType.TARGET_ALIVE:
			return queuedTarget.getState() != State.DEAD
		RestrictionType.TARGET_DYING:
			return queuedTarget.getTickingHealth() == queuedTarget.getHealth()
		RestrictionType.TARGET_DEAD:
			return queuedTarget.getState() == State.DEAD
		RestrictionType.TARGET_EXHAUSTED:
			return queuedTarget.getState() == State.EXHAUSTED
		RestrictionType.TARGET_CASTING:
			return queuedTarget.getState() == State.CASTING
		RestrictionType.BATTLE_FIRST_ACTION:
			return not firstActionTaken
		RestrictionType.ACTION_ONCE_PER_BATTLE:
			return not splinterUsed 
		RestrictionType.TARGET_TARGETING_NOT_CASTER:
			return queuedTarget.getTarget() != null and queuedTarget.getTarget() != queuedCaster
		# RestrictionType.TARGET_LESS_HEALTH_THEN_CASTER:
		# 	return queuedTarget.health < queuedCaster.healths
		# RestrictionType.CASTER_LOW_HEALTH:
		# 	return queuedCaster.health <= queuedCaster.maxHealth / 2

		# RestrictionType.TARGET_KILL:
		# 	# help 
		# 	return true 
		# RestrictionType.TARGET_SHIELD_BREAK:
		# 	# help 
		# 	return true 
		# RestrictionType.TARGET_TARGETING_NOT_CASTER:
		# 	# help 
		# 	return true 
		# RestrictionType.CASTER_ATTACKED_DURING_CAST:
		# 	# help 
		# 	return true 

func consumeItem(queuedItem, queuedCaster, queuedTarget):
	pass
	# clearSelections()
	# var itemResource = queuedItem[0]
	# var charges = queuedItem[1]
	# queuedItem[1] = charges-1
	# var itemExecution = itemResource.get_execution_name()
	# var metadata = {}
	# yield(get_tree().create_timer(0.3), "timeout")
	# itemExecutions.call(itemExecution, queuedCaster, target, metadata) #potential for metadata
	# emit_signal("actionExecuted", itemResource)


signal menuOptionsPopped()
func clearSelections():
	setCaster(null)
	action = null
	target = null
	item = null
	covenant = null 
	while menuOptions.size() > 0:
		popMenuOption()
		yield(get_tree().create_timer(0.1), "timeout")


func popMenuOption():
	individualMenuTimer = 0
	menuOptions.pop_back()
	emit_signal("menuOptionsPopped")


func getAllActors(): 
	return battleEntity.party + battleEntity.enemies


signal openDisabledMenu()
var disabledStates = [State.DEAD, State.EXHAUSTED, State.CASTING]
var defensiveStates = [State.GUARD, State.COUNTER, State.REFLECT]
func openInitialMenu(memberEntity: Resource):
	menuTimer = 0
	if defensiveStates.has(memberEntity.state):
		memberEntity.setState(State.NORMAL)
	if disabledStates.has(memberEntity.state):
		emit_signal("openDisabledMenu")
		return
	setCaster(memberEntity)
	appendMenuOptions(memberEntity.soul.options, memberEntity.soul.name)


signal menuOptionsAppended(options, title, caster)
func appendMenuOptions(initOptions, title):
	individualMenuTimer = 0 
	var unfilteredOptions = initOptions.duplicate()
	
	var options = []
	for option in unfilteredOptions:
		if option is Array and option[0] is Item:
			if option[1] > 0:
				options.append(option)
		elif option is Covenant and caster:
			if caster.covenants.get(option.covenantKey, CovenantState.INACTIVE) != CovenantState.BROKEN:
				options.append(option)
		else:
			options.append(option)

	if caster.getEmotionValue(EmotionKey.CONFUSION) * 0.1 > randf():
		options.shuffle()
	menuOptions.append(options)
	emit_signal("menuOptionsAppended", options, title, caster)


func onOptionPressed(id):
	var option = menuOptions.back()[id]
	if option is Action:
		action = option
		handleTarget(option)
	elif option is Array and option[0] is Item: 
		item = option
		handleTarget(option[0])
	elif option is Covenant:
		covenant = option
	elif option is Soul: 
		appendMenuOptions(option.options, option.name)	
	elif option is Pocket: 
		appendMenuOptions(option.items, option.name)
	elif option is Actor: # Action Single Target
		target = option

func handleTarget(option: Resource): #For Item or Action 
	if option.targetType == TargetType.SINGLE:
		appendMenuOptions(getAllActors(), "Target")
	elif option.targetType == TargetType.SELF:
		target = caster


func selectRandomItem(array: Array):
	if array.empty():
		return null  
	var randomIndex = randi() % array.size()
	return array[randomIndex]


func toggleCovenant(queuedCovenant, queuedCaster): 
	clearSelections()
	var covenantState = queuedCaster.covenants.get(queuedCovenant.covenantKey, CovenantState.INACTIVE)
	if covenantState == CovenantState.INACTIVE: 
		queuedCaster.setCovenantState(queuedCovenant.covenantKey, CovenantState.ACTIVE)
	elif covenantState == CovenantState.ACTIVE: 
		queuedCaster.setCovenantState(queuedCovenant.covenantKey, CovenantState.INACTIVE)


func checkDecisivenessVow(actor: Resource, queuedCaster: Resource):
	if queuedCaster == null:
		individualMenuTimer = 0
		return
	if queuedCaster == actor:
		individualMenuTimer += TICK
		if individualMenuTimer > 1.0: 
			breakVow(CovenantKey.DECISIVENESS, actor)


func breakCommitmentVow(actor: Resource):
	breakVow(CovenantKey.COMMITMENT, actor)


func breakVitalityVow(actor: Resource):
	breakVow(CovenantKey.VITALITY, actor)
	var staminaLost = -staminaFromVitalityCovenant.get(actor.name, 0)*2
	actor.updateStamina(staminaLost)


func breakVow(covenantKey: int, actor: Resource):
	if actor.covenants.get(covenantKey) != CovenantState.ACTIVE:
		return 
	actor.setCovenantState(covenantKey, CovenantState.BROKEN)
	clearSelections()
