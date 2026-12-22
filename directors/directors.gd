extends Node3D
class_name Directors

signal loaded
signal loading_director(director:Director)

var director_list:Array=[]
func _ready():
	director_list = self.get_children().filter(func(n):return n is Director and !n.disabled)
func initialise() -> void:
	Global.directors = self
	director_list.sort_custom(func(a,b): return a.priority > b.priority)
	print(director_list)
	for director in director_list:
		loading_director.emit(director)
		await get_tree().create_timer(randf_range(0.2, 1.0)).timeout
		await director.run()
	
	loaded.emit()
	Global.directors_loaded.emit()
