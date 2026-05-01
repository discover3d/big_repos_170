tool
class_name Actor extends Option

const EmotionKey = preload("res://model/emotion.gd").EmotionKey
const CovenantKey = preload("res://model/covenant.gd").CovenantKey

enum State {
	NORMAL,
	DEAD,
	EXHAUSTED,
	CASTING, 
	ATTACK, 
	GUARD,
	PERFECTGUARD,
	DODGE, 
	COUNTER, 
	REFLECT,
	ACTION
} 

enum CovenantState {
	ACTIVE,
	INACTIVE,
	BROKEN
}

# max values set to 10000000 due to initialization bug with clamp and internal references, not Inf because those are floats
export(int) var health setget setHealth, getHealth
export(int) var maxHealth = 1000000
export(int) var tickingHealth setget setTickingHealth, getTickingHealth
export(int) var stamina setget setStamina, getStamina
export(int) var maxStamina = 1000000
export(int) var staminaRegenRate
export(int) var magic setget setMagic, getMagic
export(int) var maxMagic = 1000000
export(int) var shield = 0 setget setShield, getShield
export(int) var shieldDecayRate = 1
export(State) var state  = State.NORMAL setget setState, getState 
export(int) var flow = 0 setget setFlow, getFlow
export(Resource) var queuedAction = null setget setQueuedAction, getQueuedAction
export(Resource) var target = null setget setTarget, getTarget
export(Resource) var soul
export(Resource) var pocket
export(Dictionary) var emotionalState = {}
export(Dictionary) var covenants = {}

signal healthUpdated(value)
signal tickingHealthUpdated(value);
signal staminaUpdated(value)
signal magicUpdated(value)
signal healthTicked()
signal stateUpdated(value)
signal shieldUpdated(value)

func setHealth(value):
	health = clamp(value, 0, maxHealth)
	
func getHealth():
	return health
	
func getTickingHealth():
	return tickingHealth
	
func updateHealth(value):
	setHealth(value+getHealth())
	emit_signal("healthUpdated", value)

func setTickingHealth(value):
	tickingHealth = clamp(value, 0, maxHealth)

func updateTickingHealth(value):
	setTickingHealth(value)
	emit_signal("tickingHealthUpdated", value)

const GLOBAL_TICK_RATE = 1
func tickHealth():
	var tick = min(GLOBAL_TICK_RATE, tickingHealth)
	tickingHealth = clamp(tickingHealth-tick, 0, maxHealth)
	health = clamp(health-tick, 0, maxHealth)
	emit_signal("healthTicked")
	
func setStamina(value):
	stamina = clamp(value, -1000000, maxStamina)

func getStamina():
	return stamina

func updateStamina(value):
	setStamina(value+getStamina())
	emit_signal("staminaUpdated", value)

func setMagic(value):
	magic = clamp(value, 0, maxMagic)

func getMagic():
	return magic

func updateMagic(value):
	setMagic(value+getMagic())
	emit_signal("magicUpdated", value)

func getShield():
	return shield

func setShield(value):
	shield = clamp(value, 0, maxStamina)

func updateShield(value):
	setShield(value+getShield())
	emit_signal("shieldUpdated", value)

func setState(value: int): # State as enums can't be used as types...
	state = value
	emit_signal("stateUpdated", value)

func getState():
	return state

func getQueuedAction():
	return queuedAction

func setQueuedAction(action: Resource):
	queuedAction = action 

signal attackBlocked()
func receiveDamage(value):
	if value > 0 and state == State.EXHAUSTED:
		value *= 2
	if shield > value:
		emit_signal("attackBlocked")
	var newTickingHealth = value+getTickingHealth()-getShield()
	if value > 0:
		updateStamina(-getShield())
		updateShield(-value)
	setTickingHealth(newTickingHealth)
	emit_signal("tickingHealthUpdated", value)
	if newTickingHealth > getHealth():
		updateHealth(-(newTickingHealth-health)) 

func getFlow():
	return flow

signal flowUpdated(value)
func setFlow(value: int):
	flow = value
	emit_signal("flowUpdated", value)

func getEmotionValue(emotionKey: int): #EmotionKey
	var emotionValue = emotionalState.get(emotionKey, 0)
	if covenants.get(CovenantKey.DECISIVENESS) == CovenantState.ACTIVE:
		emotionValue = floor(emotionValue/2)
	elif covenants.get(CovenantKey.DECISIVENESS) == CovenantState.BROKEN:
		emotionValue = floor(emotionValue*2)
	return min(emotionValue, 5)


signal vowUpdated(value)
func setCovenantState(covenantKey: int, covenantState: int):
	covenants[covenantKey] = covenantState
	emit_signal("vowUpdated", covenantState)

func getTarget():
	return target

func setTarget(newTarget: Resource):
	target = newTarget