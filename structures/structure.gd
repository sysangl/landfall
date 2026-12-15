extends StaticBody3D
class_name Structure

@export var material_cost: Dictionary[String, int]

@export_category('Components')
@export var health_component: HealthComponent
@export var hitbox_component: HitboxComponent

@export var mesh: MeshInstance3D
@export var fog_clear: Node3D

var hologram:=false

func _ready() -> void:
	if hologram:
		$CollisionShape3D.disabled = true
		health_component.free()
		hitbox_component.free()
		fog_clear.free()
	else:
		add_to_group('savable_structures')
		health_component.connect('damaged', _damaged)
		
func _damaged():
	mesh.mesh.material.set_shader_parameter('dissolve_value', health_component.health/health_component.max_health)


func save_data(save_file: FileAccess):
	save_file.store_var(global_transform)
	
