extends Resource
class_name Inventory

signal item_updated
signal item_added
signal item_removed
signal item_inventory_full
signal fluid_updated
signal fluid_added
signal fluid_inventory_full

@export_category("Items")
@export var slots : Array[InventoryData] = []	
@export var max_slots:int = 4 
@export var max_stack_size:int=20

@export_category("Fluids")
@export var tanks: Array[InventoryData] = []
@export var max_tanks:int = 1
@export var max_tank_volume:int=100


func _init(slot_count=-1, max_slot_size=-1) -> void:
	if slot_count > 0:
		max_slots = slot_count
	if max_slot_size > 0:
		max_stack_size = max_slot_size
	build_inventory()
	
func build_inventory():
	slots.clear()
	print('building inv with %s slots' % max_slots)
	for i in max_slots:
		slots.append(InventoryData.new())

func add_resource(resource:ResourceData, amount:int=1)->int:
	if resource == null or amount <= 0:
		return amount
	
	if resource.type == resource.ResourceType.ITEM:
		return _add_item(resource, amount)
	elif resource.type == resource.ResourceType.FLUID: 
		return _add_fluid(resource, amount)
	return amount

func _add_item(item:ResourceData, amount:int=1)->int:
	var remaining:int = amount
	if item.stackable:
		for i in slots.size():
			if remaining <= 0:
				break
			if slots[i].resource != null and slots[i].resource.id == item.id:
				var space = max_stack_size - slots[i].quantity
				if space > 0:
					var add = mini(space,remaining)
					slots[i].quantity += add
					remaining -= add
					item_updated.emit(i)

	for i in slots.size():
		if remaining <= 0:
			break
		if slots[i].is_empty():
			var add = mini(remaining,max_stack_size)
			slots[i].resource = item
			slots[i].quantity = add
			remaining -= add
			item_added.emit(i)
	
	if remaining >= 0:
		item_inventory_full.emit()

	return remaining

func _add_fluid(item:ResourceData, amount:int=1)->int:
	var remaining:int = amount
	for i in tanks.size():
		if remaining <= 0:
			break
		if tanks[i].resource != null and tanks[i].resource.id == item.id:
			var space = max_tank_volume - tanks[i].quantity
			if space > 0:
				var add = mini(space,remaining)
				tanks[i].quantity += add
				remaining -= add
				fluid_updated.emit()

	for i in tanks.size():
		if remaining <= 0:
			break
		if tanks[i].is_empty():
			var add = mini(remaining,max_tank_volume)
			tanks[i].resource = item
			tanks[i].quantity = add
			remaining -= add
			fluid_added.emit()
	
	if remaining >= 0:
		fluid_inventory_full.emit()

	return remaining


func remove_resource_at(idx:int, amount:int=1)->bool:
	if idx < 0:
		return false
	var slot_tank:InventoryData
	if idx >= max_slots:
		if idx-max_slots >= max_tanks:
			return false	
		slot_tank = tanks[idx-max_slots]
	else:
		slot_tank = slots[idx]
		
	if slot_tank.is_empty() or amount <= 0 or amount > slot_tank.quantity:
		return false

	slot_tank.quantity -= amount
	if slot_tank.quantity <= 0.0:
		slot_tank.clear()

	item_removed.emit(idx)
	return true


#func remove_resource_by_id(resource_id:StringName, amount:int = 1)->int:
	#var removed = 0
	##var resource = ResourceRegistry.get_resource(resource_id)
	##if type:
		#if type == ResourceData.ResourceType.ITEM:
			#for i in slots.size():
				#if removed >= amount:
					#break
				#if slots[i].resource != null and slots[i].resource.id == resource_id:
					#var to_remove = mini(amount - removed, slots[i].quantity)
					#remove_resource_at(i, to_remove)
					#removed += to_remove
					#item_removed.emit(i)
		#elif type == ResourceData.ResourceType.FLUID:
			#for i in tanks.size():
				#if removed >= amount:
					#break
				#if tanks[i].resource != null and tanks[i].resource.id == resource_id:
					#var to_remove = mini(amount - removed, tanks[i].quantity)
					#remove_resource_at(slots.size() + i, to_remove)
					#removed += to_remove
#
	#return removed

func remove_resource_by_id(resource_id:StringName, amount:int=1)->int:
	var removed = 0
	for i in slots.size():
		if removed >= amount:
			break
		if slots[i].resource != null and slots[i].resource.id == resource_id:
			var to_remove = mini(amount - removed, slots[i].quantity)
			remove_resource_at(i, to_remove)
			removed += to_remove
			item_removed.emit(i)
	return removed

func count_resource(resource_id:StringName)->int:
	var total = 0
	for i in slots.size():
		if slots[i].resource != null and slots[i].resource.id == resource_id:
			total += slots[i].quantity
	return total

func count_fluid(resource_id:StringName)->int:
	var total = 0
	for i in tanks.size():
		if tanks[i].resource != null and tanks[i].resource.id == resource_id:
			total += tanks[i].quantity
	return total

func has_resource(resource_id:StringName, amount:int=1)->bool:
	return count_resource(resource_id) >= amount

func is_slots_full()->bool:
	for slot in slots:
		if slot.is_empty():
			return false
	return true
	
func is_tanks_full()->bool:
	for tank in tanks:
		if tank.is_empty():
			return false
	return true
