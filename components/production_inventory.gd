extends Node3D
class_name ProductionInventoryComponent

signal added_item

@export var inventory : Dictionary[String, float] = {}

func add_item(id:String, amount:float):
	if inventory.keys().has(id):
		inventory[id] += amount
	else:
		inventory[id] = amount

func remove_item(id:String, amount:float):
	if inventory.keys().has(id):
		inventory[id] -= amount

func has_enough(id:String, amount:float=0.0)->bool:
	if inventory.keys().has(id):
		if inventory[id] >= amount:
			return true
	return false
