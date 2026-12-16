extends Resource
class_name ResourceData

@export var id: StringName = &""
@export var name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var resource_type:ResourceType

enum ResourceType {
	ITEM,
	FLUID,
	NONMATERIAL,
	OTHER
}
