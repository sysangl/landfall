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

@export var inputs: VBoxContainer
@export var outputs: VBoxContainer
var _input_slots:Array[InventorySlotUI]=[]
var _output_slots:Array[InventorySlotUI]=[]

var _structure: Production

var transfer_max : int = 0

var _player_slot_ui : InventorySlotUI

func _ready() -> void:
	cancel_button.pressed.connect(_reset_transfer)
	transfer_button.pressed.connect(_confirm_transfer)
	player_inventory.slot_clicked.connect(_player_slot_clicked)
	transfer_slider.value_changed.connect(_update_transfer_value)

func setup(structure:Production):
	_structure = structure
	player_inventory.setup(Global.player_node.inventory)
	_reset_transfer()
	for i in structure.max_input:			
		var sui:InventorySlotUI = inventory_slot_ui_scene.instantiate()
		_input_slots.append(sui)
		inputs.add_child(sui)
		sui.update()
	for i in structure.max_output:			
		var sui:InventorySlotUI = inventory_slot_ui_scene.instantiate()
		_input_slots.append(sui)
		outputs.add_child(sui)
		sui.update()
	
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

		

func get_free_input_slot_idx()->int:
	for i in _input_slots.size():
		var slot = _input_slots[i]
		if slot._slot_data != null:
			if slot._slot_data.resource.id == transfer_slot._slot_data.resource.id:
				return -1
		else:
			return i
	return -1

func _confirm_transfer()->void:
	var idx = get_free_input_slot_idx()
	if idx < 0:
		return
	var input_slot = _input_slots[idx]
	Global.player_node.inventory.remove_resource_at(transfer_slot.slot_index, int(transfer_slider.value))
	transfer_slot.update()
	#player_inventory._slot_uis[transfer_slot.slot_index].update()
	var transfered_slot_data: InventoryData = transfer_slot._slot_data.duplicate()
	transfered_slot_data.quantity = int(transfer_slider.value)
	input_slot.setup(idx, transfered_slot_data)
	transfer_max = transfer_slot._slot_data.quantity
	transfer_label.text = transfer_slot._slot_data.resource.name
	transfer_amount.text = "%s/%s" % [transfer_max, transfer_max]
	transfer_slider.max_value = transfer_max
	transfer_slider.value = transfer_max
