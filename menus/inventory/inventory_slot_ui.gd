extends Panel
class_name InventorySlotUI

@onready var name_label = $Name
@onready var amount_label = $Amount
@onready var icon = $TextureRect

var _slot_data : InventoryData

func setup(slot_data:InventoryData) -> void:
	_slot_data = slot_data
	update()
	
	
func update():
	if _slot_data == null or _slot_data.is_empty():
		icon.texture = null
		amount_label.hide()
	else:
		icon.texture = _slot_data.resource.icon
		if _slot_data.quantity > 1:
			amount_label.text = str(_slot_data.quantity)
			amount_label.show()
		else:
			amount_label.hide()
