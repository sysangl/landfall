extends Node3D

var interact_timer := Timer.new()
var _camera: Camera3D
var active := false

func _ready() -> void:
	get_parent().connect('updated_view_mode',_view_mode_changed)
	interact_timer.autostart = false
	interact_timer.one_shot = false
	interact_timer.wait_time = 0.01
	interact_timer.connect('timeout', _interaction_check)
	add_child(interact_timer)
	await Global.player_loaded
	_camera = Global.player_node._camera
	
func _view_mode_changed(mode:Player.VIEW_MODES):
	if mode == Player.VIEW_MODES.INTERACT:
		#interact_timer.start()
		active = true
	else:
		#interact_timer.stop()
		active = false

func _interaction_check():
	var coords = _get_selected_coords()
	if not coords:
		return

func _process(delta: float) -> void:
	if active:
		if Input.is_action_just_pressed('left_click'):
			print(_get_selected_coords())
	
func _get_selected_coords():
	if get_viewport().gui_get_hovered_control():
		return null
	
	var mouse_pos = get_viewport().get_mouse_position()
	var from = _camera.project_ray_origin(mouse_pos)
	var to = from + _camera.project_ray_normal(mouse_pos) * 1000
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to)
	var collision = space_state.intersect_ray(query)
	if collision:
		var cx = snappedi(collision.position.x,1)
		var cz = snappedi(collision.position.z,1)
		return Vector3i(cx, 0, cz)
	else:
		return null
	
