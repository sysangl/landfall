extends Structure
class_name PowerPylon

@export var max_capacity = 100
@export var current_power :float = 0.0
@export var power_area: Area3D
@export var max_consumers:int = 15

var _producers:Dictionary[Structure, float]={}
var _consumers:Dictionary[Structure, float]={}

func _structure_ready():
	power_area.body_entered.connect(_on_body_entered)
	power_area.body_exited.connect(_on_body_exited)
	_get_existing_structures()

func _on_body_entered(structure: Structure):
	if structure is PowerProduction:
		print('Power producer registered')
		_producers[structure] = 0.0
		structure.power_output_updated.connect(_update_power_reserves.bind(structure))
	if structure.is_in_group('power_consumers'):
		print('Power consumer registered')
		_consumers[structure] = 0.0
		#structure.power_input_updated.connect(_update_power_distribution)
		_update_power_distribution()

func _on_body_exited(structure:Structure):
	if structure.is_in_group('power_producers'):
		_producers.erase(structure)
		_update_power_reserves()
	if structure.is_in_group('power_consumers'):
		_consumers.erase(structure)
		_update_power_distribution()


func _get_existing_structures():
	for structure in power_area.get_overlapping_bodies().filter(func(b): return b is Structure):
		if structure is PowerProduction:
			print('Power producer registered')
			_producers[structure] = 0.0
			structure.power_output_updated.connect(_update_power_reserves.bind(structure))
		if structure.is_in_group('power_consumers'):
			print('Power consumer registered')
			_consumers[structure] = 0.0
			#structure.power_input_updated.connect(_update_power_distribution)
	
	_update_power_reserves()

func _update_power_reserves(power_output = 0, structure = null):
	if structure:
		_producers[structure] = power_output
	var total = 0.0
	for v in _producers.values():
		total += v
		print('recieved %s power' % v)
	current_power = min(total, max_capacity)
	_update_power_distribution()
	
func _update_power_distribution():
	var available_power = current_power
	var power_per_struct = snappedf(available_power/_consumers.size(), 0.1)
	for s in _consumers.keys():
		var power= min(s.power_requirements, power_per_struct)
		print('pylon found %s, giving %s power' % [s.name, power])
		s.update_power(power)
		if "power_requirements" in s:
			available_power -= power 
	$Free/Label3D.text = str(available_power)
	$Free/Label3D2.text = str(available_power)
	$Free/Label3D3.text = str(available_power)

func _structure_left_clicked():
	_update_power_reserves()
