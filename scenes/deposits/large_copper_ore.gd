extends StaticBody3D

@export var hitbox : HitboxComponent
@export var health : HealthComponent

@export var resources : Dictionary[String, int] = {
	"copper" : 80
}

#var shake_timer:=Timer.new()

func _ready() -> void:
	if hitbox:
		hitbox.connect('hit', _on_hit)
		#shake_timer.one_shot = true
		#shake_timer.autostart = false
		#add_child(shake_timer)
	if health:
		health.connect('destroyed', _on_destroyed)
		
func _on_hit(attack:Attack):
	#Global.loot_gained.emit(Global.player_node, resources)
	pass

func _on_destroyed(attack:Attack):
	Global.add_resource(attack.origin, resources)
	$Model.hide()
	$Particles.emitting = true
	await get_tree().create_timer(2).timeout
	self.queue_free()
	
