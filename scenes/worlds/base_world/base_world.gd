extends Node3D


func _ready() -> void:
	Global.world_root = self
	$Directors.initialise()
