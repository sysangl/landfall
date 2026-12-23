extends Node3D

signal attack

@export var marker: Marker3D
@export var grid_overlay: MeshInstance3D
@export var scanner_pulse: MeshInstance3D
@export var scanner_cooldown:float = 10.0
var _sp_cd_timer:=Timer.new()
@onready var _scanner_collision : Area3D = $Scanner

var interact_timer := Timer.new()
var active := false
var player: Player

var build:= false

const CW_90 = PI/2
const ACW_90 = -CW_90

var _selected_structure : StructureData
var stb : Structure

var max_build_range = 19.5**2

var _current_structure:Structure

var collider:Node3D

func _ready() -> void:
	interact_timer.autostart = false
	interact_timer.one_shot = false
	interact_timer.wait_time = 0.01
	interact_timer.connect('timeout', _interaction_check)
	add_child(interact_timer)
	player = self.get_parent()

	_sp_cd_timer.wait_time = scanner_cooldown
	_sp_cd_timer.autostart = false
	_sp_cd_timer.one_shot = true
	add_child(_sp_cd_timer)

	marker.hide()
	grid_overlay.hide()
	
	GlobalInput.connect("toggle_build_mode", _toggle_build_mode)
	GlobalInput.connect("build_rotate", _rotate_structure)
	GlobalInput.connect("interact_left_click", _interact_left_click)
	GlobalInput.connect("interact_hold_left_click", _interact_hold_left_click)
	GlobalInput.connect("build_left_click", _build_left_click)
	GlobalInput.connect("b_selected_structure", _on_selected_structure)
	GlobalInput.connect("scanner_pulse", _scanner_pulse)

func _interaction_check():
	var coords = Global.get_selected_coords()
	if not coords:
		return

func _process(delta: float) -> void:
	if build:
		var coords = Global.get_selected_coords()
		if coords:
			marker.global_position=coords
		if _current_structure:
			var is_finished = _current_structure.build(delta)
			if is_finished:
				Global.world_director.nav_region.bake_navigation_mesh()
				_current_structure = null
	
		if stb:
			collider = Global.get_selected_collider([stb.get_rid()])
			if collider:
				stb.cant_build_material()
			elif _enough_resources(_selected_structure):
				stb.can_build_material()
			else:
				stb.no_resource_material()
		else:
			collider = Global.get_selected_collider()

		#grid_overlay.mesh.material.set_shader_parameter('offset', Vector3(player.global_position.x, 0.5, player.global_position.z))

func _interact_left_click():
	return
	
func _interact_hold_left_click():
	var _collider:Node3D = Global.get_selected_collider()
	if !_collider:
		attack.emit()
	elif !_collider.is_in_group("player_structures"):
		attack.emit()

func _build_left_click():
	var can_build = true
	if collider:
		print("Can't build: %s at location" % collider)
		if collider is Structure:
			if !collider._built:
				print('Resuming build of ', collider.name)
				_current_structure = collider
		return
	
	if _selected_structure and can_build:
		var structure:Structure = _selected_structure.scene.instantiate()

		if marker.global_position.distance_squared_to(Global.player_node.global_position) > max_build_range or !_enough_resources(_selected_structure):
			can_build = false
		if can_build:
			Global.world_director.nav_region.add_child(structure)
			structure.add_to_group("player_structures")
			structure.global_transform = marker.global_transform
			if !Settings.no_build_reqs:
				for ra in _selected_structure.material_requirements:
					Global.player_node.inventory.remove_resource_by_id(ra.resource.id, ra.quantity)
			_current_structure = structure
			structure.load_data(_selected_structure)
		else:
			structure.queue_free()

func _toggle_build_mode(on: bool):
	if stb:
		stb.free()
	_selected_structure = null
	stb = null
	if on:
		marker.show()
		build = true
		grid_overlay.show()
	else:
		marker.hide()
		build = false
		grid_overlay.hide()
		_current_structure = null

func _on_selected_structure(sd: StructureData):
	if stb:
		stb.free()
	if _selected_structure!=null and _selected_structure.id == sd.id:
		_selected_structure = null
		stb = null
		return
	_selected_structure = sd
	stb = sd.scene.instantiate()
	stb.hologram = true
	marker.add_child(stb)

func _enough_resources(structure_data:StructureData)->bool:
	if Settings.no_build_reqs:
		return true
	for ra in structure_data.material_requirements:
		if !Global.player_node.inventory.has_resource(ra.resource.id, ra.quantity):
			return false
	return true
	
	
func _rotate_structure(cw: bool):
	if cw:
		marker.rotate_y(CW_90)
	else:
		marker.rotate_y(ACW_90)

func _scanner_pulse():
	if _sp_cd_timer.is_stopped():
		scanner_pulse.start()
		_sp_cd_timer.start()
		var bodies = _scanner_collision.get_overlapping_bodies()
		for body in bodies:
			var m = preload("res://scenes/scanner_marker.tscn").instantiate()
			m.position.y = 4
			body.add_child(m)
