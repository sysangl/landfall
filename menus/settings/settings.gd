extends Control

@onready var save_btn :Button= $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Save
@onready var cancel_btn:Button= $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Cancel
@onready var exit_btn: Button= $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Exit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_btn.pressed.connect(_save_settings)
	cancel_btn.pressed.connect(_cancel_settings)
	exit_btn.pressed.connect(_cancel_settings)

func _cancel_settings()->void:
	Global.update_view_mode(Global.previous_view_mode)
	self.queue_free()

func _save_settings()->void:
	AudioManager._update_settings()
	Settings.save()
