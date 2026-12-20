extends MarginContainer
class_name  ProductionUI

@export var player_inventory: InventoryUI
@export var transfer_label: Label
@export var transfer_amount: Label
@export var transfer_slider: HSlider
@export var transfer_slot: InventorySlotUI
@export var cancel_button: Button
@export var transfer_button: Button

@export var inventory_slot_ui_scene: PackedScene

@export var input_inventory:InventoryUI 
@export var output_inventory: InventoryUI

var _structure: Production

var transfer_max : int = 0

var _player_slot_ui : InventorySlotUI

func _ready() -> void:
	cancel_button.pressed.connect(_reset_transfer)
	transfer_button.pressed.connect(_confirm_transfer)
	player_inventory.slot_clicked.connect(_player_slot_clicked)
	transfer_slider.value_changed.connect(_update_transfer_value)
	
	input_inventory.slot_clicked.connect(_input_slot_clicked)
	output_inventory.slot_clicked.connect(_output_slot_clicked)

func setup(structure:Production):
	_structure = structure
	player_inventory.setup(Global.player_node.inventory)
	input_inventory.setup(structure.input_inventory)
	output_inventory.setup(structure.output_inventory)
	
	_reset_transfer()
	
	
func _player_slot_clicked(slot_idx:int):
	var pslot = player_inventory.get_slot(slot_idx)
	if !pslot.resource or pslot.quantity <= 0:
		_reset_transfer()
		return
	transfer_slider.editable = true
	transfer_slot.setup(slot_idx,pslot)
	transfer_max = transfer_slot._slot_data.quantity
	transfer_label.text = transfer_slot._slot_data.resource.name
	transfer_amount.text = "%s/%s" % [transfer_max, transfer_max]
	transfer_slider.max_value = transfer_max
	transfer_slider.value = transfer_max
	transfer_button.disabled = !RecipeRegistry.any_recipe_contain_all_inputs(_structure.recipes, [transfer_slot._slot_data.resource.id])
	
func _update_transfer_value(value):
	transfer_amount.text = "%s/%s" % [int(value),transfer_max]

func _reset_transfer()->void:
	transfer_slot.setup(-1,null)
	transfer_max = -1
	transfer_label.text = "-"
	transfer_amount.text = "-/-"
	transfer_slider.value = transfer_slider.max_value
	transfer_slider.editable = false

		

func _confirm_transfer()->void:
	var transferred_quantity = int(transfer_slider.value)
	var remaining = input_inventory._inventory.add_resource(transfer_slot._slot_data.resource, transferred_quantity)
	if remaining == transferred_quantity:
		return
	Global.player_node.inventory.remove_resource_at(transfer_slot.slot_index, transferred_quantity)
	transfer_slot.update()
	if transfer_max == int(transfer_slider.value):
		_reset_transfer()
	else:
		transfer_max = transfer_slot._slot_data.quantity
		transfer_label.text = transfer_slot._slot_data.resource.name
		transfer_amount.text = "%s/%s" % [transfer_max, transfer_max]
		transfer_slider.max_value = transfer_max
		transfer_slider.value = transfer_max

func _input_slot_clicked(slot_idx:int):
	var slot = input_inventory.get_slot(slot_idx)
	var transferred_quantity = slot.quantity
	player_inventory._inventory.add_resource(slot.resource, transferred_quantity)
	input_inventory._inventory.remove_resource_at(slot_idx, transferred_quantity)
	
func _output_slot_clicked(slot_idx:int):
	var slot = output_inventory.get_slot(slot_idx)
	var transferred_quantity = slot.quantity
	player_inventory._inventory.add_resource(slot.resource, transferred_quantity)
	output_inventory._inventory.remove_resource_at(slot_idx, transferred_quantity)
