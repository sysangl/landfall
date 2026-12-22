extends Node

var _enemies: Dictionary

func _ready() -> void:
	print('Registering enemies -------------------------------------')
	_load_enemies("res://data/enemies/")
	
func _load_enemies(path:String):
	var dir = DirAccess.open(path)
	if dir == null:
		push_error("Enemy directory: '%s' does not exist" % path)
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var full_path = path.path_join(file_name)
		if dir.current_is_dir() and file_name != "." and file_name != "..":
			_load_enemies(full_path)
		elif file_name.ends_with('.tres') or file_name.ends_with('.res'):
			var enemy = load(full_path)
			if enemy is EnemyData:
				if enemy.id == &"":
					push_warning("Enemy at %s has no ID, skipping" % full_path)
				elif !enemy.scene:
					push_warning("Enemy at %s has no Scene, skipping" % full_path)
				elif _enemies.has(enemy.id):
					push_warning("Duplicate enemy ID %s" % enemy.id)
				else:
					print("Registered %s" % enemy.id)
					_enemies[enemy.id] = enemy
		file_name  = dir.get_next()
	
	dir.list_dir_end()

func get_enemy(id:StringName)->EnemyData:
	return _enemies.get(id, null)
	
func list_enemies()->Array[EnemyData]:
	var result:Array[EnemyData] = []
	for sd in _enemies.values():
		result.append(sd)
	return result
