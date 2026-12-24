extends StaticBody3D
class_name Structure

signal finished_building

@export_category('Components')
@export var health_component: HealthComponent
@export var hitbox_component: HitboxComponent

@export var meshes: Node3D
@export var fog_clear: Node3D
@export var holo_free: Node3D
@export var prebuilt:=false

var powered : float = 0.0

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
		if fog_clear:
			fog_clear.free()
		if holo_free:
			holo_free.queue_free()
	else:
		if prebuilt:
			set_all_mesh_mo(load("res://assets/materials/structure_break.tres").duplicate())
		else:
			set_all_mesh_som(0,load("res://assets/materials/structure_build.tres").duplicate())
			set_all_som_sp(0,'dissolve_value',0.0)
		add_to_group('savable_structures')
		health_component.connect('damaged', _damaged)
		input_event.connect(_on_input_event)

func load_data(structure_data: StructureData)->void:
	build_time = structure_data.time_to_build
	health_component.max_health = structure_data.health
	health_component.update()

func _structure_ready():
	pass

func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	if _built:
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			_structure_left_clicked()
func update_power(_power):
	pass

func _structure_left_clicked():
	pass

func set_all_som_sp(material_index:int, shader_param:String, value)->void:
	for mesh in _meshes:
		mesh.get_surface_override_material(material_index).set_shader_parameter(shader_param, value)

func set_all_mesh_mo(material:Material)->void:
	for mesh in _meshes:
		mesh.material_overlay = material
func set_all_mo_sp(shader_param:String, value)->void:
	for mesh in _meshes:
		mesh.material_overlay.set_shader_parameter(shader_param, value)

func set_all_mesh_som(material_idx:int,material:Material)->void:
	for mesh in _meshes:
		mesh.set_surface_override_material(material_idx, material)

func set_all_mnp_sp(shader_param:String, value)->void:
	for mesh in _meshes:
		mesh.mesh.material.next_pass.set_shader_parameter(shader_param, value)
func set_all_mnp(material:Material)->void:
	for mesh in _meshes:
		if mesh.mesh is ArrayMesh:
			for i in mesh.mesh.get_surface_count():
				mesh.mesh.surface_get_material(i).next_pass = material
		else:
			if !mesh.mesh.material:
				mesh.mesh.material = StandardMaterial3D.new()
			mesh.mesh.material.next_pass = material


func can_build_material():
	set_all_mesh_som(0,preload("res://assets/materials/wireframe-green.tres"))

func no_resource_material():
	set_all_mesh_som(0,preload("res://assets/materials/wireframe-orange.tres"))

func cant_build_material():
	set_all_mesh_som(0,preload("res://assets/materials/wireframe-red.tres"))

func build(delta:float)->bool:
	_current_build_time += delta
	if _current_build_time >= build_time or Settings.instant_build:
		AudioManager.play_sfx(preload("res://assets/audio/structure_finished_build.wav"))
		set_all_mesh_som(0, null)
		set_all_mesh_mo(load("res://assets/materials/structure_break.tres").duplicate())
		_built = true
		print('finished building %s' % name)
		_structure_ready()
		return true
	var build_progress =  _current_build_time/build_time
	set_all_som_sp(0,'dissolve_value',build_progress)
	#print(build_progress)	
	finished_building.emit()
	return false

func _damaged():
	if !_built:
		queue_free()
		return
	set_all_mo_sp('dissolve_value',1.0-health_component.health/health_component.max_health)


func save_data(save_file: FileAccess):
	save_file.store_var(global_transform)
	
