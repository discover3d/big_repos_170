class_name Action extends Option

const State = preload("res://model/actor.gd").State
const TargetType = preload("res://model/targetType.gd").TargetType

enum ConsiderationFormula {
	DEFAULT,
	HEAL_SELF,
}

enum ActionType {
	ATTACK,
	SHIELD,
	HEAL_BLEED,
	HEAL,
	HEAL_STAMINA,
}

enum RestrictionType {
	NONE,
	TARGET_FULL_HEALTH,
	CASTER_FULL_HEALTH,
	TARGET_TARGETED,
	TARGET_ALIVE,
	TARGET_DYING, 
	TARGET_DEAD,
	TARGET_EXHAUSTED,
	TARGET_CASTING,
	BATTLE_FIRST_ACTION,
	ACTION_ONCE_PER_BATTLE,
	TARGET_TARGETING_NOT_CASTER
	# TARGET_LESS_HEALTH_THEN_CASTER,
	# CASTER_LOW_HEALTH,
	# ACTION_ONCE_PER_BATTLE,
	# TARGET_KILL,
	# TARGET_SHIELD_BREAK,
	# TARGET_TARGETING_NOT_CASTER,
	# CASTER_ATTACKED_DURING_CAST
}

enum EffectType {
	BOOST_POTENCY,
	DOUBLE,
	HALVE,
	CLEAVE,
	DOUBLE_STRIKE,
	STEEL,
	BLOODLUST,
	REVENGE,
	DAMAGE_STAMINA,
	REFUND_STAMINA,
	PAIN,
	GANGUP,
}

export (String) var description
export (int) var staminaCost
export (int) var magicCost
export (TargetType) var targetType
export (Resource) var sound
export (int) var castTimeInMs = 1000
export (ActionType) var actionType
export (int) var potency
export (State) var queueState = State.CASTING
export (ConsiderationFormula) var considerationFormula = ConsiderationFormula.DEFAULT
export (RestrictionType) var restriction = RestrictionType.NONE
export (Array, EffectType) var effects = []

func isMagicalAction():
	return magicCost > 0

		
