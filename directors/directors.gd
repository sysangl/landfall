extends Node3D
class_name Directors

signal loaded

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for director in self.get_children():
		director.run()
	
	loaded.emit()
