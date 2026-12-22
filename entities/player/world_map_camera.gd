extends Camera3D

func _physics_process(_delta: float) -> void:
	self.position.x = Global.player_node.global_position.x
	self.position.z = Global.player_node.global_position.z
	
	#var move_direction := Input.get_vector("left", "right", "forward","back")
	#position.x += move_direction.x * _delta * 15
	#position.z += move_direction.y * _delta * 15
