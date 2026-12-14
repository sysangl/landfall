extends Node3D
class_name InventoryComponent

signal added_item

@export var inventory : Dictionary[String, int] = {}

func add_item(id:String, amount:int):
	print('Adding ', id, ' [%s]' % amount)
	if inventory.keys().has(id):
		inventory[id] += amount
	else:
		inventory[id] = amount

func remove_item(id:String, amount:int):
	if inventory.keys().has(id):
		inventory[id] -= amount

func has_enough(id:String, amount:int)->bool:
	if inventory.keys().has(id):
		if inventory[id] >= amount:
			return true
	return false
