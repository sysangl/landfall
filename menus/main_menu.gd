extends Control

@onready var singleplayer_button := $MarginContainer/VBoxContainer/VBoxContainer/Singleplayer


func _ready() -> void:
	singleplayer_button.connect("pressed", _enter_singleplayer)
	
func _enter_singleplayer():
	get_tree().change_scene_to_file("res://game.tscn")
