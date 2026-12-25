extends Control

@export var exit_btn :Button


func _ready() -> void:
	exit_btn.pressed.connect(_exit_credits)

func _exit_credits():
	self.queue_free()
