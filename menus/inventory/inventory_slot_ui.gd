extends Panel
class_name InventorySlotUI

signal slot_clicked(slot_index:int, mouse_idx)

@onready var name_label = $Name
@onready var amount_label = $Amount
@onready var icon = $TextureRect

var slot_index:int=-1
var _slot_data : InventoryData

func setup(slot_idx:int, slot_data:InventoryData) -> void:
	_slot_data = slot_data
	slot_index = slot_idx
	update()
	
	
func update():
	if _slot_data == null or _slot_data.is_empty():
		icon.texture = null
		amount_label.hide()
		name_label.hide()
	else:
		icon.texture = _slot_data.resource.icon
		if _slot_data.quantity > 1:
			amount_label.text = str(_slot_data.quantity)
			amount_label.show()
			name_label.show()
			name_label.text = _slot_data.resource.name
		else:
			amount_label.hide()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		slot_clicked.emit(slot_index, event.button_index)
