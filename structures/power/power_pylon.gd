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
	var available_power = current_power
	var power_structures = power_area.get_overlapping_bodies().filter(func(s): return s.has_method('update_power'))
	var power_per_struct = ceili(current_power/power_structures.size())
	for structure in power_structures:
		print('pylon found %s' % structure.name)
		structure.update_power(power_per_struct)
		if "power_requirements" in structure:
			available_power -= structure.power_requirements
	$Free/Label3D.text = str(available_power)
	$Free/Label3D2.text = str(available_power)
	$Free/Label3D3.text = str(available_power)


func _structure_left_clicked():
	update_power_distribution()
