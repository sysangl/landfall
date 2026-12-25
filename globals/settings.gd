extends Node
#class_name Settings

var mouse_sensitivity = 0.05
var inventory_update_frequency = 0.1

# Cheats
var instant_build = false
var no_build_reqs = false

var config = ConfigFile.new()

func _ready() -> void:
	var err = config.load("user://settings.cfg")
	if err != OK:
		if err == ERR_FILE_NOT_FOUND:
			pass
		else:
			return

func _setup_config():
	pass
