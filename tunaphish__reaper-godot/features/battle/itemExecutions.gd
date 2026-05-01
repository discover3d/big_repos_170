const HEAL_POTENCY = 20
func potion(_caster: Actor, target: Actor): 
	target.updateHealth(HEAL_POTENCY)
	
const BOMB_POTENCY = 20
func bomb(_caster: Actor, target: Actor): 
	target.receiveDamage(BOMB_POTENCY)