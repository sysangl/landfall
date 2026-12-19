extends Structure
class_name PowerPylon

@export var max_power_storage = 100
@export var power_area: Area3D

@export var current_power :int = 100

func _structure_ready():
	power_area.body_entered.connect(_on_body_entered)
	

func _on_body_entered(structure: Structure):
	structure.power = ceili(current_power/power_area.get_overlapping_bodies().size())
	
	
