extends Structure
class_name PowerPylon

@export var max_power_storage = 100
@export var power_area: Area3D

@export var current_power :int = 100

func _structure_ready():
	power_area.body_entered.connect(_on_body_entered)
	

func _on_body_entered(structure: Structure):
	update_power_distribution()
	
func update_power_distribution():
	var power_structures = power_area.get_overlapping_bodies().filter(func(s): return s.has_method('update_power'))
	for structure in power_structures:
		print('pylon found %s' % structure.name)
		structure.update_power(ceili(current_power/power_structures.size()))

func _structure_left_clicked():
	update_power_distribution()
