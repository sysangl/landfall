extends Control

@export var ui_click_sfx : AudioStream

@onready var singleplayer_button := $MarginContainer/VBoxContainer/VBoxContainer/Singleplayer
@onready var settings_btn := $MarginContainer/VBoxContainer/VBoxContainer/Settings
@onready var database_btn := $MarginContainer/VBoxContainer/VBoxContainer/Database
@onready var credits_btn := $MarginContainer/VBoxContainer/VBoxContainer/Credits
@onready var desktop_btn := $MarginContainer/VBoxContainer/VBoxContainer/Desktop

var _settings_scene:=preload("res://menus/settings/settings.tscn")
var _database_scene:=preload("res://menus/database/database_ui.tscn")
var _credits_scene:=preload("res://menus/credits/credits_ui.tscn")

func _ready() -> void:
	singleplayer_button.connect("pressed", _enter_singleplayer)
	settings_btn.connect("pressed", _open_settings)
	database_btn.connect("pressed",_open_database)
	desktop_btn.connect("pressed", _exit_to_desktop)
	credits_btn.connect("pressed", _open_credits)
	AudioManager.play_music(preload("res://assets/audio/bgm/main_menu_music.ogg"))
	$SubViewportContainer/SubViewport/Node3D/FlameParticles.emitting = true
	
func _enter_singleplayer():
	Global.is_in_game = true
	Global.main_root.add_child(preload("res://scenes/game.tscn").instantiate())
	self.queue_free()

func _open_settings():
	Global.main_root.add_child(_settings_scene.instantiate())

func _open_database():
	Global.main_root.add_child(_database_scene.instantiate())

func _open_credits():
	Global.main_root.add_child(_credits_scene.instantiate())

func _exit_to_desktop():
	get_tree().quit()
