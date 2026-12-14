extends Control

@onready var save_btn := $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Save
@onready var cancel_btn := $MarginContainer/MarginContainer/VBoxContainer/HBoxContainer/Cancel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	save_btn.connect("pressed", _save_settings)
	cancel_btn.connect("pressed", _cancel_settings)

func _cancel_settings()->void:
	self.queue_free()

func _save_settings()->void:
	pass
