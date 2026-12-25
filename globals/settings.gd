extends Node
#class_name Settings

var mouse_sensitivity = 0.05
var inventory_update_frequency = 0.1

# Cheats
var instant_build = false
var no_build_reqs = false

var config := ConfigFile.new()

var settings_file_path = "user://settings.cfg"


func _ready() -> void:
	var err = config.load(settings_file_path)
	if err != OK:
		if err == ERR_FILE_NOT_FOUND:
			_setup_default_config()
		else:
			return

func _setup_default_config():
	var infile = FileAccess.open("res://data/default_settings.cfg",FileAccess.READ)
	var outfile = FileAccess.open(settings_file_path,FileAccess.WRITE)
	var buffer = infile.get_buffer(infile.get_length())
	outfile.store_buffer(buffer)
	outfile.flush()
	outfile.close()
	infile.close()
	var _err = config.load(settings_file_path)

func _setup_config():
	pass

func save():
	config.save(settings_file_path)
	print(config.encode_to_text())
	
