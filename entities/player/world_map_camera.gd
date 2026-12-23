extends Camera3D

func _ready() -> void:
	GlobalInput.world_map_zoom.connect(_on_zoom)

func _on_zoom(zoom_in:bool):
	if zoom_in:
		self.size = clampf(size-5.0, 30.0, 250.0)
	else:
		self.size = clampf(size+5.0, 30.0, 250.0)

func _physics_process(_delta: float) -> void:
	self.position.x = Global.player.node.global_position.x
	self.position.z = Global.player.node.global_position.z
	
	#var move_direction := Input.get_vector("left", "right", "forward","back")
	#position.x += move_direction.x * 4
	#position.z += move_direction.y * 4
