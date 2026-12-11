extends MeshInstance3D
class_name Structure

@export var material_cost: Dictionary[String, int]

@export_category('Components')
@export var health_component: HealthComponent
@export var hitbox_component: HitboxComponent

var hologram:=false

func _ready() -> void:
	if hologram:
		for c in get_children():
			c.free()
		return
