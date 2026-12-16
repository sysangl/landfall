extends Control

@export var ui_click_sfx : AudioStream

@onready var singleplayer_button := $MarginContainer/VBoxContainer/VBoxContainer/Singleplayer
@onready var settings_btn := $MarginContainer/VBoxContainer/VBoxContainer/Settings
@onready var desktop_btn := $MarginContainer/VBoxContainer/VBoxContainer/Desktop

var _settings_scene:=preload("res://menus/settings/settings.tscn")

func _ready() -> void:
	singleplayer_button.connect("pressed", _enter_singleplayer)
	settings_btn.connect("pressed", _open_settings)
	desktop_btn.connect("pressed", _exit_to_desktop)
	
func _enter_singleplayer():
	AudioManager.play_sfx(ui_click_sfx)
	Global.is_in_game = true
	get_tree().change_scene_to_file("res://scenes/worlds/base_world/base_world.tscn")

func _open_settings():
	AudioManager.play_sfx(ui_click_sfx)
	
	get_tree().current_scene.add_child(_settings_scene.instantiate())

func _exit_to_desktop():
	get_tree().quit()
