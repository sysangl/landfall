extends TextureButton
class_name BuildMenuStructureButton

@export var structure: PackedScene
@export var structure_name: String = "Unnamed Structure"

func _ready() -> void:
	self.connect("pressed", _selected)
	
func _selected():
	GlobalInput.b_selected_structure.emit(self)
