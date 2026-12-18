extends Node3D


func _ready() -> void:
	Global.world_root = self
	Global.world_ground_rid = $World.get_rid()
