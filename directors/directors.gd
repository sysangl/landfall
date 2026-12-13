extends Node3D
class_name Directors

signal loaded


func initialise() -> void:
	Global.directors = self
	var director_list = self.get_children()
	director_list.sort_custom(func(a,b): return a.priority > b.priority)
	print(director_list)
	for director in director_list:
		if not director.disabled:
			await director.run()
	
	loaded.emit()
	Global.directors_loaded.emit()
