extends Area3D


func _ready() -> void:
	body_entered.connect(_on_body_enter)
	
func _on_body_enter(body):
	if body is Player:
		var a = Attack.new()
		a.damage_type = a.DAMAGE_TYPES.VOID
		a.attack_damage = 1e9
		body.health_component.damage(a)
		body.free()
		await get_tree().create_timer(1).timeout
		Global.spawn_player.emit()
func _reset_player():
	pass
