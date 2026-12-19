extends Structure
class_name PowerPylon

@export var max_capacity = 100
@export var current_power :int = 100
@export var power_area: Area3D
@export var max_consumers:int = 15

var _producers:Dictionary[Structure,int]={}
var _consumers:Dictionary[Structure,int]={}

func _structure_ready():
	power_area.body_entered.connect(_on_body_entered)
	power_area.body_exited.connect(_on_body_exited)
	

func _on_body_entered(structure: Structure):
	if structure.is_in_group('power_producers'):
		_producers[structure] = 0
		update_power_reserves(structure)
	if structure.is_in_group('power_consumers'):
		_consumers[structure] = 0
		update_power_distribution(structure)

func _on_body_exited(structure:Structure):
	if structure.is_in_group('power_producers'):
		_producers.erase(structure)
		update_power_reserves(structure)
	if structure.is_in_group('power_consumers'):
		_consumers.erase(structure)
		update_power_distribution(structure)



func update_power_reserves(structure:Structure):
	if 'power_output' in structure:
		current_power = ceili(min(max_capacity, current_power + structure.power_output))
	
func update_power_distribution(structure:Structure):
	var available_power = current_power
	var power_structures = power_area.get_overlapping_bodies().filter(func(s): return s.has_method('update_power'))
	var power_per_struct = ceili(current_power/power_structures.size())
	print('pylon found %s' % structure.name)
	structure.update_power(power_per_struct)
	if "power_requirements" in structure:
		available_power -= structure.power_requirements
	$Free/Label3D.text = str(available_power)
	$Free/Label3D2.text = str(available_power)
	$Free/Label3D3.text = str(available_power)
