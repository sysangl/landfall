extends StaticBody3D
class_name Structure

@export var material_cost: Dictionary[String, int]

@export_category('Components')
@export var health_component: HealthComponent
@export var hitbox_component: HitboxComponent

var hologram:=false

func _ready() -> void:
	if hologram:
		$CollisionShape3D.disabled = true
		health_component.free()
		hitbox_component.free()
