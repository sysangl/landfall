extends StaticBody3D
class_name Structure

signal finished_building

@export_category('Components')
@export var health_component: HealthComponent
@export var hitbox_component: HitboxComponent

@export var model: MeshInstance3D
@export var fog_clear: Node3D
@export var prebuilt:=false

var hologram:=false
var _built = false

var _current_build_time:float = 0.0

var build_time:float

func _ready() -> void:
	_built = prebuilt
	if hologram:
		$CollisionShape3D.set_deferred('disabled', true)
		health_component.free()
		hitbox_component.free()
		fog_clear.free()
	else:
		if !prebuilt:
			model.get_surface_override_material(0).set_shader_parameter('dissolve_value', 0.0)
		add_to_group('savable_structures')
		health_component.connect('damaged', _damaged)
		_structure_ready()

func load_data(structure_data: StructureData)->void:
	build_time = structure_data.time_to_build
	health_component.max_health = structure_data.health
	health_component.update()

func _structure_ready():
	pass

func can_build_material():
	model.set_surface_override_material(0, preload("res://assets/materials/wireframe-green.tres"))

func no_resource_material():
	model.set_surface_override_material(0, preload("res://assets/materials/wireframe-orange.tres"))

func cant_build_material():
	model.set_surface_override_material(0, preload("res://assets/materials/wireframe-red.tres"))

func build(delta:float)->bool:
	_current_build_time += delta
	if _current_build_time >= build_time:
		AudioManager.play_sfx(preload("res://assets/audio/structure_finished_build.wav"))
		model.get_surface_override_material(0).set_shader_parameter('dissolve_value', 1.0)
		_built = true
		return true
	var build_progress =  _current_build_time/build_time
	model.get_surface_override_material(0).set_shader_parameter('dissolve_value', build_progress)
	#print(build_progress)	
	finished_building.emit()
	return false

func _damaged():
	if !_built:
		return
	model.get_surface_override_material(0).next_pass.set_shader_parameter('dissolve_value', 1.0-health_component.health/health_component.max_health)


func save_data(save_file: FileAccess):
	save_file.store_var(global_transform)
	
