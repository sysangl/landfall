extends Area3D
class_name HitboxComponent

signal hit(attack:Attack)

@export var health_component: HealthComponent
@export var damage_modifier : float = 1.0

func damage(attack: Attack):
	attack.attack_damage *= damage_modifier
	if health_component:
		health_component.damage(attack)
	hit.emit(attack)
