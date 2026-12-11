extends Node3D

@export var _camera: Camera3D

var interact_timer := Timer.new()
var active := false
var player: Player

var build:= false

func _ready() -> void:
	Global.connect('updated_view_modes',_view_mode_changed)
	interact_timer.autostart = false
	interact_timer.one_shot = false
	interact_timer.wait_time = 0.01
	interact_timer.connect('timeout', _interaction_check)
	add_child(interact_timer)
	player = self.get_parent()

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
	
func _handle_click():
	print(Global.get_selected_coords())

	
func _toggle_build_mode():
	if build:
		Global.update_view_mode(Global.ViewModes.INTERACT)
	else:
		Global.update_view_mode(Global.ViewModes.BUILD)
	
