extends Panel
class_name StructureSlotUI

signal slot_clicked(structure_data:StructureData)

@onready var name_label = $Name
@onready var icon = $TextureRect

var slot_index:int=-1
var _structure_data : StructureData

func setup(slot_idx:int, slot_data:StructureData) -> void:
	_structure_data = slot_data
	slot_index = slot_idx
	update()
	
	
func update():
	if _structure_data == null :
		icon.texture = null
		name_label.hide()
	else:
		icon.texture = _structure_data.resource.icon
		name_label.show()
		name_label.text = _structure_data.resource.name


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		slot_clicked.emit(_structure_data)
