extends Node

signal saved_game
signal loaded_game

const SAVE_GROUPS = ['savable_terrain', 'savable_structures','savable_player']

func _ready() -> void:
	pass
	
func _save_game_data(save_identifier:String=''):
	if not save_identifier:
		save_identifier = Time.get_datetime_string_from_system().replace(':','_').replace('T','_').replace('-','_')
	var save_file_path := "user://saves/"+str(save_identifier) + '.dat'
	var save_file = FileAccess.open(save_file_path, FileAccess.WRITE)
	
	for group in SAVE_GROUPS:
		for child in get_tree().get_nodes_in_group(group):
			child.export_to_bin(save_file)
	
	save_file.close()
	saved_game.emit()
	
func _load_game_data(save_identifier:String=''):
	if not save_identifier:
		save_identifier = Time.get_datetime_string_from_system().replace(':','_').replace('T','_').replace('-','_')
	var save_file_path := "user://saves/"+str(save_identifier) + '.dat'
	var save_file = FileAccess.open(save_file_path, FileAccess.WRITE)
	
	if FileAccess.get_open_error():
		print("Could not load save %s" % save_identifier)
		return
	
	for group in SAVE_GROUPS:
		for child in get_tree().get_nodes_in_group(group):
			child.import_from_bin(save_file)
	save_file.close()
	loaded_game.emit()
