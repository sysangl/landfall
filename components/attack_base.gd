extends Resource
class_name Attack

enum DAMAGE_TYPES {
	KINETIC,
	ENERGY,
	FIRE,
	WATER,
	VOID,
	CUSTOM,
}

var attack_damage = 0.0
var damage_type: DAMAGE_TYPES = DAMAGE_TYPES.KINETIC
var origin
