extends Node

signal saved_game
signal loaded_game

const SAVE_GROUPS = ['savable_terrain', 'savable_structures','savable_player']

## what every save_folder contains
const DIRECTORY_STRUCTURE = {
	"player" : {
		"player": "savable_player",
		"inventory": "savable_inventory"
	},
	"world": {
		"chunks" : {
			"chunk_id":"savable_chunks" # contains terrain and structure data
		},
		"entities" : {
			"entity_id" : "savable_entities"
		}
	}
}
## string : dict = folder_name : file_or_folder_names
## string : string = file_name : file_contents/group_name
## if value is dict, recurse.
## else if value is string, use as group name for save



func _ready() -> void:
	pass
	

func _build_save_directory_data(save_identifier:String='0'):
	@warning_ignore("unused_variable")
	var BASE_DIRECTORY = "user://saves/" + save_identifier
	for key in DIRECTORY_STRUCTURE.keys():
		var value = DIRECTORY_STRUCTURE[key]
		while typeof(value) == TYPE_STRING:
			pass
	

func _save_game_data(save_identifier:String=''):
	if not save_identifier:
		save_identifier = Time.get_datetime_string_from_system().replace(':','_').replace('T','_').replace('-','_')
	var save_file_path := "user://saves/"+str(save_identifier) + '.dat'
	var save_file = FileAccess.open(save_file_path, FileAccess.WRITE)
	
	for group in SAVE_GROUPS:
		for child in get_tree().get_nodes_in_group(group):
			if child.has_method('save_data'):
				child.call('save_data',save_file)
	
	save_file.close()
	@warning_ignore("unused_variable")
	var save_size = FileAccess.get_size(save_file_path)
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
