extends Node



signal build_menu(open:bool)
signal toggle_pause_menu
signal camera_zoom(zoom_in:bool)

var show_cursor

func _process(_delta:float)->void:
	var hovering_control = get_viewport().gui_get_hovered_control() != null
	
	if Input.is_action_just_pressed("escape"):
		toggle_pause_menu.emit()
		
	if Global.current_view_mode == Global.ViewModes.NORMAL and not hovering_control:
		if Input.is_action_just_pressed("zoom_in"):
			camera_zoom.emit(true)
		elif Input.is_action_just_pressed("zoom_out"):
			camera_zoom.emit(false)

	if Input.is_action_just_pressed("rotate_camera"):
		Global.previous_mouse_position = get_window().get_mouse_position()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		show_cursor = false
	if Input.is_action_just_released("rotate_camera"):
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		Input.warp_mouse(Global.previous_mouse_position)
		show_cursor = true
