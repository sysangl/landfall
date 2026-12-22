extends Area3D

var speed = 50

var attack: Attack = Attack.new()
var origin
var lifetime= 0.0
var alive := true

func _ready() -> void:
	area_entered.connect(_hit)
	body_entered.connect(_hit)
	
	attack.attack_damage = 1
	attack.damage_type = Attack.DAMAGE_TYPES.KINETIC
	attack.origin = origin
	_lifetime_kill.call_deferred()

func _lifetime_kill():
	await get_tree().create_timer(0.6).timeout
	if !alive:
		return
	alive = false
	_kill()

func _kill():
	$CollisionShape3D.set_deferred("disabled", true)
	$Bullet.hide()
	$GPUParticles3D.emitting = true
	

func _physics_process(delta: float) -> void:
	if alive:
		position += transform.basis.z * speed * delta
		lifetime += delta
	
func _hit(object):
	if object is HitboxComponent:
		object.damage(attack)
	if !alive:
		return
	alive = false
	_kill()
