extends Node3D
class_name ProductionInventoryComponent

@warning_ignore("unused_signal")
signal added_item

@export var valid_inputs : Array[String]
@export var input_inventory : Dictionary[String, int] = {}
@export var output_inventory : Dictionary[String, int] = {}
@export var max_item_capacity:int = 20
@export var max_fluid_capacity:int = 0

func input_item(id:String, amount:int)->bool:
	if !can_accept(id):
		return false
	if input_inventory.keys().has(id):
		input_inventory[id] += amount
	else:
		input_inventory[id] = amount
	return true

func can_accept(id:String)->bool:
	return id in valid_inputs

func takeout_input_item(id:String, amount:int)->int:
	if input_inventory.keys().has(id):
		var a = min(input_inventory[id],amount)
		input_inventory[id] -= a
		return a
	return 0

func use_input_item(id:String, amount:int):
	if input_inventory.keys().has(id):
		var a = min(input_inventory[id],amount)
		input_inventory[id] -= a
		return true
	return false

func output_item(id:String, amount:int):
	if output_inventory.keys().has(id):
		output_inventory[id] += amount
	else:
		output_inventory[id] = amount

func has_enough(id:String, amount:float=0.0)->bool:
	if input_inventory.keys().has(id):
		if input_inventory[id] >= amount:
			return true
	return false

func enough_space(resources:Dictionary[String, int])->bool:
	for r in resources.keys():
		if resources[r]+output_inventory.get(r, INF) > max_item_capacity:
			return false
	return true
