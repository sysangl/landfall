extends MarginContainer
class_name  ProductionUI

@export var player_inventory: InventoryUI
@export var transfer_label: Label
@export var transfer_amount: Label
@export var transfer_slider: HSlider
@export var transfer_slot: InventorySlotUI

var transfer_max : int = 0

func setup() -> void:
	player_inventory.setup(Global.player_node.inventory)
	player_inventory.slot_clicked.connect(_player_slot_clicked)
	transfer_slider.value_changed.connect(_update_transfer_value)
	
func _player_slot_clicked(slot_idx:int):
	transfer_slot.setup(0,player_inventory.get_slot(slot_idx))
	transfer_max = transfer_slot._slot_data.quantity
	transfer_label.text = transfer_slot._slot_data.resource_name
	transfer_amount.text = "%s/%s" % [transfer_max, transfer_max]
	transfer_slider.value = transfer_max
	transfer_slider.max_value = transfer_max
	
	
func _update_transfer_value(value):
	transfer_amount.text = "%s/%s" % [int(value),transfer_max]
