extends Control

@onready var save_btn :Button= $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Save
@onready var reset_btn:Button= $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Reset
@onready var exit_btn: Button= $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Exit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_btn.pressed.connect(_save_settings)
	reset_btn.pressed.connect(_reset_settings)
	exit_btn.pressed.connect(_cancel_settings)

func _cancel_settings()->void:
	Global.update_view_mode(Global.previous_view_mode)
	self.queue_free()

func _reset_settings()->void:
	AudioManager._load_settings()

func _save_settings()->void:
	AudioManager._update_settings()
	Settings.save()
