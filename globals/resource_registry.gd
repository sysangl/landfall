extends Node

var _resources: Dictionary

func _ready() -> void:
	print('Registering Resources')
	_load_resources("res://data/resources/")
	
func _load_resources(path:String):
	var dir = DirAccess.open(path)
	if dir == null:
		push_error("Resource directory: '%s' does not exist" % path)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var full_path = path.path_join(file_name)
		if dir.current_is_dir() and file_name != "." and file_name != "..":
			_load_resources(full_path)
		elif file_name.ends_with('.tres') or file_name.ends_with('.res'):
			var resource = load(full_path)
			if resource is ResourceData:
				if resource.id == &"":
					push_warning("Resource at %s has no ID, skipping" % full_path)
				elif _resources.has(resource.id):
					push_warning("Duplicate item ID %s" % resource.id)
				else:
					print("Registered %s" % resource.id)
					_resources[resource.id] = resource
		file_name  = dir.get_next()
	
	dir.list_dir_end()

func get_resource(id:StringName)->ResourceData:
	return _resources.get(id, null)
	
func get_resource_type(id:StringName)->ResourceData.ResourceType:
	var r = get_resource(id)
	if r:
		return r.type
	return r
