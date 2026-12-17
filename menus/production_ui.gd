extends MarginContainer
class_name  ProductionUI

@export var player_inventory: InventoryUI

func setup() -> void:
	player_inventory.setup(Global.player_node.inventory)
