extends Resource
class_name InventorySlotData

@export var item: ResourceData = null
@export var quantity: int = 0

func is_empty():
	return item == null or quantity<=0

func clear()->void:
	item = null
	quantity = 0
