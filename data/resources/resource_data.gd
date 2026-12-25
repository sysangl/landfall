extends Resource
class_name ResourceData

@export var id: StringName = &""
@export var name: String = ""
@export_multiline() var description: String = ""
@export var icon: Texture2D
@export var type:ResourceType
@export var stackable : bool = true

enum ResourceType {
	ITEM,
	FLUID,
	NONMATERIAL,
	OTHER
}
