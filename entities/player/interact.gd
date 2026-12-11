extends Node3D

@export var _camera: Camera3D
@export var marker: Marker3D


var interact_timer := Timer.new()
var active := false
var player: Player

var build:= false

@export var structure_to_build : PackedScene
var stb

func _ready() -> void:
	Global.connect('updated_view_modes',_view_mode_changed)
	interact_timer.autostart = false
	interact_timer.one_shot = false
	interact_timer.wait_time = 0.01
	interact_timer.connect('timeout', _interaction_check)
	add_child(interact_timer)
	player = self.get_parent()
	stb = structure_to_build.instantiate()
	stb.hologram = true
	marker.add_child(stb)
	stb.hide()

func _view_mode_changed(mode:Global.ViewModes):
	if mode == Global.ViewModes.INTERACT:
		active = true
		build = false
		print('interact mode')
	elif mode == Global.ViewModes.BUILD:
		active = true
		build = true
		print('build mode')
	elif mode == Global.ViewModes.PAUSE_MENU:
		# only set to false, don't exit out
		active = false
	else:
		# exit out
		#interact_timer.stop()
		active = false

func _interaction_check():
	var coords = Global.get_selected_coords()
	if not coords:
		return

func _process(delta: float) -> void:
	if active:
		if Input.is_action_just_pressed('build_mode'):
			_toggle_build_mode()
		if Input.is_action_just_pressed('left_click'):
			_handle_click()
		if build:
			var coords = Global.get_selected_coords()
			if coords:
				marker.global_position=coords
	
func _handle_click():
	if build:
		var structure = structure_to_build.instantiate()
		Global.world_root.add_child(structure)
		structure.global_position = marker.global_position
	
func _toggle_build_mode():
	if build:
		Global.update_view_mode(Global.ViewModes.INTERACT)
		marker.hide()
	else:
		Global.update_view_mode(Global.ViewModes.BUILD)
		marker.show()
	
