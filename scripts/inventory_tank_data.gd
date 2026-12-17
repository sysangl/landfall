extends Resource
class_name InventoryTankData

@export var fluid: ResourceData = null
@export var quantity: int = 0

func is_empty():
	return fluid == null or quantity<=0

func clear()->void:
	fluid = null
	quantity = 0
