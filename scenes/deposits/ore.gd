extends StaticBody3D
class_name Ore

@export var hitbox : HitboxComponent
@export var health : HealthComponent

enum GainEvents {
	HIT,
	DESTROY
}

@export var gained_on : GainEvents
@export var after_damage : float = 0
@export var resources : Array[ResourceAmount] = []

var _rock_break_sfx = [
	preload("res://assets/audio/rock_smash_1.wav"),
	preload("res://assets/audio/rock_smash_2.wav"),
	preload("res://assets/audio/rock_smash_3.wav")
]

var _damage : float =0.0


func _ready() -> void:
	if hitbox:
		hitbox.connect('hit', _on_hit)
	if health:
		health.connect('destroyed', _on_destroyed)
	
func _on_hit(attack:Attack):
	if gained_on == GainEvents.HIT and attack.origin and attack.origin is Player:
		if after_damage > 0.0:
			_damage += attack.attack_damage
			if _damage >= after_damage:
				_damage -= after_damage
				for resource in resources:
					Global.player_node.inventory.add_resource(resource.resource, resource.quantity)
		else:
				for resource in resources:
					Global.player_node.inventory.add_resource(resource.resource, resource.quantity)
	if $Model is Node3DShake:
		$Model.add_trauma(1)

func _on_destroyed(attack:Attack):
	AudioManager.play_sfx(_rock_break_sfx.pick_random())
	$Model.hide()
	$Particles.emitting = true
	$CollisionShape3D.free()
	hitbox.monitoring = false
	if gained_on == GainEvents.DESTROY and attack.origin and attack.origin is Player:
			for resource in resources:
				Global.player_node.inventory.add_resource(resource.resource, resource.quantity)
	await get_tree().create_timer(2).timeout
	self.free()
	
