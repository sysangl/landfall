extends Node3D


func _ready() -> void:
	Global.world_root = self
	print('initialising Directors')
	$Directors.initialise()
	Global.world_ground_rid = $World.get_rid()
	AudioManager.play_music(load("res://assets/audio/bgm/Sacred.mp3"))
