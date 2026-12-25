extends Resource
class_name StructureData

@export var id: StringName = &""
@export var name: String = ""
@export_multiline() var description: String = ""
@export var icon: Texture2D
@export var type:StructureType
@export var scene: PackedScene
@export var material_requirements:Array[ResourceAmount]
@export var time_to_build:float = 1.0
@export var health:float= 50.0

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
