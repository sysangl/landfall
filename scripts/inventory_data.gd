extends Resource
class_name InventoryData

@export var resource: ResourceData = null
@export var quantity: int = 0

func is_empty():
	return resource == null or quantity<=0

func clear()->void:
	resource = null
	quantity = 0
