extends Resource
class_name PlayerData

var health_component:HealthComponent
var hitbox_component:HitboxComponent
@export var inventory : Inventory = Inventory.new()
var node: Player
