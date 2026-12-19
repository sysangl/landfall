extends StaticBody3D
class_name Structure

signal finished_building

@export_category('Components')
@export var health_component: HealthComponent
@export var hitbox_component: HitboxComponent

@export var meshes: Node3D
@export var fog_clear: Node3D
@export var prebuilt:=false

var hologram:=false
var _built = false

var _current_build_time:float = 0.0

var build_time:float

# TODO: could iter over every mesh, but could just use a linked shader res?
var _meshes:Array = []

func _ready() -> void:
	_built = prebuilt
	_meshes = meshes.get_children().filter(func(n): return n is MeshInstance3D)
	if hologram:
		$CollisionShape3D.set_deferred('disabled', true)
		health_component.free()
		hitbox_component.free()
		fog_clear.free()
	else:
		if !prebuilt:
			set_all_som_sp(0,'dissolve_value',0.0)
		add_to_group('savable_structures')
		health_component.connect('damaged', _damaged)
		_structure_ready()

func load_data(structure_data: StructureData)->void:
	build_time = structure_data.time_to_build
	health_component.max_health = structure_data.health
	health_component.update()

func _structure_ready():
	pass

func set_all_som_sp(material_index:int, shader_param:String, value)->void:
	for mesh in _meshes:
		mesh.get_surface_override_material(material_index).set_shader_parameter(shader_param, value)

func set_all_mesh_som(material)->void:
	for mesh in _meshes:
		mesh.set_surface_override_material(0, material)

func can_build_material():
	set_all_mesh_som(preload("res://assets/materials/wireframe-green.tres"))

func no_resource_material():
	set_all_mesh_som(preload("res://assets/materials/wireframe-orange.tres"))

func cant_build_material():
	set_all_mesh_som(preload("res://assets/materials/wireframe-red.tres"))

func build(delta:float)->bool:
	_current_build_time += delta
	if _current_build_time >= build_time:
		AudioManager.play_sfx(preload("res://assets/audio/structure_finished_build.wav"))
		set_all_som_sp(0,'dissolve_value',1.0)
		_built = true
		return true
	var build_progress =  _current_build_time/build_time
	set_all_som_sp(0,'dissolve_value',build_progress)
	#print(build_progress)	
	finished_building.emit()
	return false

func _damaged():
	if !_built:
		return
	set_all_som_sp(0,'dissolve_value',health_component.health/health_component.max_health)


func save_data(save_file: FileAccess):
	save_file.store_var(global_transform)
	
