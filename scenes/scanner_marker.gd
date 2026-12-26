extends MeshInstance3D

func _ready() -> void:
	self.hide()
	await get_tree().create_timer(randf_range(0.5, 3.0)).timeout
	self.show()
	await get_tree().create_timer(4).timeout
	self.queue_free()
