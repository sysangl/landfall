extends Node3D
## [b]DO NOT USE DIRECTLY[/b] [br]
## Base Director Class [br]
class_name Director

@warning_ignore("unused_signal")
signal finished

var priority :int = -1

@export var disabled:= false

func _ready() -> void:
	print('Initialise ', get_script().get_global_name())
	pass
	#process_thread_group = Node.PROCESS_THREAD_GROUP_SUB_THREAD

func run():
	pass

func disable():
	self.disabled = true
func enable():
	self.disabled = false
