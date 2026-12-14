extends Area3D

var speed = 50

var attack: Attack = Attack.new()
var origin

func _ready() -> void:
	self.connect('area_entered', _hit)
	attack.attack_damage = 1
	attack.damage_type = Attack.DAMAGE_TYPES.KINETIC
	attack.origin = origin
	await get_tree().create_timer(1.2).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	position += transform.basis.z * speed * delta


func _hit(area):
	if area is HitboxComponent:
		area.damage(attack)
	queue_free()
