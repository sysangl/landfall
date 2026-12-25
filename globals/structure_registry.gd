extends Node

var _structures: Dictionary

func _ready() -> void:
	print('Registering Structures -------------------------------------')
	_load_structures("res://data/structures/")
	
func _load_structures(path:String):
	var dir = DirAccess.open(path)
	if dir == null:
		push_error("Structure directory: '%s' does not exist" % path)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var full_path = path.path_join(file_name)
		if dir.current_is_dir() and file_name != "." and file_name != "..":
			_load_structures(full_path)
		elif file_name.ends_with('.tres') or file_name.ends_with('.res'):
			var structure = load(full_path)
			if structure is StructureData:
				if structure.id == &"":
					push_warning("Structure at %s has no ID, skipping" % full_path)
				elif !structure.scene:
					push_warning("Structure at %s has no Scene, skipping" % full_path)
				elif _structures.has(structure.id):
					push_warning("Duplicate structure ID %s" % structure.id)
				else:
					print("Registered %s" % structure.id)
					_structures[structure.id] = structure
		file_name  = dir.get_next()
	
	dir.list_dir_end()

func get_structure(id:StringName)->StructureData:
	return _structures.get(id, null)
	
func list_structures()->Array[StructureData]:
	var result:Array[StructureData] = []
	for sd in _structures.values():
		result.append(sd)
	return result

func list_structures_by_type()->Dictionary[StructureData.StructureType, Array]:
	var result:Dictionary[StructureData.StructureType, Array]={}
	for sd in _structures.values():
		result.get_or_add(sd.type,[]).append(sd)
	return result
