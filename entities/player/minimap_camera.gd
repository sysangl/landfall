extends Camera3D


func _physics_process(delta: float) -> void:
	self.global_position.x = Global.player_node.global_position.x
	self.global_position.z = Global.player_node.global_position.z
	
