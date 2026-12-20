extends Structure
class_name PowerPylon

@export var max_capacity = 100
@export var current_power :float = 100
@export var power_area: Area3D
@export var max_consumers:int = 15

var _producers:Dictionary[Structure, float]={}
var _consumers:Dictionary[Structure, float]={}

func _structure_ready():
	power_area.body_entered.connect(_on_body_entered)
	power_area.body_exited.connect(_on_body_exited)
	

func _on_body_entered(structure: Structure):
	if structure is PowerProduction:
		_consumers[structure] = 0.0
		structure.power_output_updated.connect(_update_power_reserves)
	if structure.is_in_group('power_consumers'):
		_consumers[structure] = 0.0
		structure.power_input_updated.connect(_update_power_distribution)

func _on_body_exited(structure:Structure):
	if structure.is_in_group('power_producers'):
		_producers.erase(structure)
		_update_power_reserves()
	if structure.is_in_group('power_consumers'):
		_consumers.erase(structure)
		_update_power_distribution()



func _update_power_reserves():
	var total = 0.0
	for v in _producers.values():
		total += v
	current_power = min(total, max_capacity)
	_update_power_distribution()
	
func _update_power_distribution():
	var available_power = current_power
	var power_structures = power_area.get_overlapping_bodies().filter(func(s): return s.has_meta('_power_consumer'))
	var power_per_struct = snappedf(available_power/power_structures.size(), 0.1)
	for s in power_structures:
		print('pylon found %s' % s.name)
		s.update_power(power_per_struct)
		if "power_requirements" in s:
			available_power -= min(s.power_requirements, power_per_struct)
	$Free/Label3D.text = str(available_power)
	$Free/Label3D2.text = str(available_power)
	$Free/Label3D3.text = str(available_power)
