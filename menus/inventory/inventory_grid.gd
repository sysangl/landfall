extends MarginContainer
class_name InventoryUI

signal slot_clicked(slot_idx:int)

@export var grid_columns:int = 6
@onready var grid = $ScrollContainer/Inventory

var _inventory: Inventory
var _slot_scene:PackedScene=preload("res://menus/inventory/inventory_slot.tscn")
var _slot_uis:Array[InventorySlotUI]=[]
var _is_setup = false

func setup(inventory:Inventory)->void:
	grid.columns = grid_columns
	if inventory != _inventory and _is_setup:
		_inventory.item_added.disconnect(_on_slot_update)
		_inventory.item_removed.disconnect(_on_slot_update)
		_inventory.item_updated.disconnect(_on_slot_update)
		_is_setup = false
	if not _is_setup:
		_inventory = inventory
		_is_setup = true
		_inventory.item_added.connect(_on_slot_update)
		_inventory.item_removed.connect(_on_slot_update)
		_inventory.item_updated.connect(_on_slot_update)
	_build_grid()
	
func _build_grid()->void:
	for child in grid.get_children():
		child.queue_free()
	_slot_uis.clear()
	for i in _inventory.slots.size():
		var slot_ui: InventorySlotUI= _slot_scene.instantiate()
		grid.add_child(slot_ui)
		slot_ui.setup(i,_inventory.slots[i])
		slot_ui.connect('slot_clicked', _on_slot_clicked)
		_slot_uis.append(slot_ui)


func _on_slot_clicked(slot_idx:int, mouse_button)->void:
	match mouse_button:
		MOUSE_BUTTON_LEFT:
			_handle_left_click(slot_idx)
		MOUSE_BUTTON_RIGHT:
			_handle_right_click(slot_idx)
			
func _handle_left_click(slot_idx:int)->void:
	slot_clicked.emit(slot_idx)
	pass
	
func _handle_right_click(_slot_idx:int)->void:
	pass

func get_slot(slot_idx:int)->InventoryData:
	return _inventory.slots[slot_idx]

func _on_slot_update(slot_idx)->void:
	if slot_idx >=0 and slot_idx < _slot_uis.size():
		_slot_uis[slot_idx].update()
