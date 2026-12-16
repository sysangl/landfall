extends Structure
class_name PowerProduction


@export_category('Requirements')
@export var resource_requirements : Dictionary[String, float] = {}
var _resources := []


@export_category("Output")
@export var efficiency : float = 100.0
@export var power : float = 10.0
var power_output:float=0.0

@export_category("Components")
@export var inventory : ProductionInventoryComponent

var _production_progress = 0.0

func _ready() -> void:
	_resources = resource_requirements.keys()


func _process(delta: float) -> void:
	for r in _resources:
		if !inventory.has_enough(r):
			return
	for r in _resources:
		inventory.remove_item(r, delta * resource_requirements[r])
	power_output = efficiency * power
