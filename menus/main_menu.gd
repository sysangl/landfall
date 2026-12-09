extends Control

@onready var singleplayer_button := $MarginContainer/VBoxContainer/VBoxContainer/Singleplayer


func _ready() -> void:
	singleplayer_button.connect("pressed", _enter_singleplayer)
	
func _enter_singleplayer():
	get_tree().change_scene_to_file("res://scenes/worlds/base_world/base_world.tscn")
