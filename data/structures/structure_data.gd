extends Resource
class_name StructureData

@export var id: StringName = &""
@export var name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var type:StructureType
@export var scene: PackedScene
@export var material_requirements:Array[ResourceAmount]

enum StructureType {
	ARMAMENTS,
	FLUIDS,
	MINING,
	NEXUS,
	POWER,
	FACTORY,
	STRUCTURAL,
	UTILITY
}
