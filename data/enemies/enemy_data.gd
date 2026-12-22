extends Resource
class_name EnemyData

@export var id: StringName = &""
@export var name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var type:EnemyType
@export var faction:Global.FACTIONS
@export var health:float = 18
@export var scene:PackedScene

enum EnemyType {
	ENEMY
}
