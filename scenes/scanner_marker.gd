extends Sprite3D

func _ready() -> void:
	await get_tree().create_timer(4).timeout
	self.queue_free()
