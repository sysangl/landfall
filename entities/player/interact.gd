extends Node3D

@export var _camera: Camera3D
@export var marker: Marker3D
@export var attack: Marker3D

@export var bullet: PackedScene

var interact_timer := Timer.new()
var active := false
var player: Player

var build:= false

const CW_90 = PI/2
const ACW_90 = -CW_90


@export var structure_to_build : PackedScene
var stb

func _ready() -> void:
	interact_timer.autostart = false
	interact_timer.one_shot = false
	interact_timer.wait_time = 0.01
	interact_timer.connect('timeout', _interaction_check)
	add_child(interact_timer)
	player = self.get_parent()
	stb = structure_to_build.instantiate()
	stb.hologram = true
	marker.add_child(stb)
	marker.hide()

func _interaction_check():
	var coords = Global.get_selected_coords()
	if not coords:
		return

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed('build_mode'):
		_toggle_build_mode()
	if Input.is_action_just_pressed('left_click'):
		_handle_click()
	if build:
		var coords = Global.get_selected_coords()
		if coords:
			marker.global_position=coords
		
		if Input.is_action_just_pressed("build_rotate_acw"):
			marker.rotate_y(ACW_90)
		if Input.is_action_just_pressed("build_rotate_cw"):
			marker.rotate_y(CW_90)
	else:
		var coords = Global.get_selected_world_coords()
		if coords:
			coords.y = attack.global_position.y
			attack.look_at(coords, Vector3.UP, true)
	
func _handle_click():
	if build:
		var structure = structure_to_build.instantiate()
		Global.world_root.add_child(structure)
		structure.global_transform = marker.global_transform
	else:
		var b = bullet.instantiate()
		Global.world_root.add_child(b)
		b.transform = attack.global_transform
	
func _toggle_build_mode():
	if build:
		Global.update_view_mode(Global.ViewModes.NORMAL)
		marker.hide()
		build = false
	else:
		Global.update_view_mode(Global.ViewModes.BUILD)
		marker.show()
		build = true
	
