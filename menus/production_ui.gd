extends MarginContainer

@export var player_inventory_container: GridContainer

var _inventory_button = preload("res://menus/production_ui_inventory_button.tscn")

func _ready() -> void:
	var player_inventory = Global.player_node.inventory_component.inventory
	for resource in player_inventory:
		var ib = _inventory_button.instantiate()
		ib.resource_name = resource
		ib.resource_amount = player_inventory[resource]
		player_inventory_container.add_child(ib)
