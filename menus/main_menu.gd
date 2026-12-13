extends Control

@onready var singleplayer_button := $MarginContainer/VBoxContainer/VBoxContainer/Singleplayer
@onready var desktop_btn := $MarginContainer/VBoxContainer/VBoxContainer/Desktop

func _ready() -> void:
	singleplayer_button.connect("pressed", _enter_singleplayer)
	desktop_btn.connect("pressed", _exit_to_desktop)
	
func _enter_singleplayer():
	get_tree().change_scene_to_file("res://scenes/worlds/base_world/base_world.tscn")

func _exit_to_desktop():
	get_tree().quit()
