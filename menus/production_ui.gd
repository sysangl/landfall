extends MarginContainer

@export var player_inventory_container: GridContainer

var _inventory_button = preload("res://menus/production_ui_inventory_button.tscn")
var buttons = {}

func _process(_delta:float) -> void:
	if visible and Global.player_node:
		var player_inventory = Global.player_node.inventory_component.inventory
		for resource in player_inventory:
			var ib = buttons.get(resource, null)
			if not ib:
				ib = _inventory_button.instantiate()
				ib.resource_name = resource
				ib.resource_amount = player_inventory[resource]
				buttons[resource] = ib
				player_inventory_container.add_child(ib)
			else:
				ib.update_amount(player_inventory[resource])
