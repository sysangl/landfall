extends Node



signal build_menu(open:bool)
signal toggle_pause_menu
signal toggle_build_mode
signal toggle_player_inventory
signal camera_zoom(zoom_in:bool)
signal build_rotate(cw:bool)
signal interact_left_click
signal interact_hold_left_click
signal build_left_click
signal close_menu
signal b_selected_structure(structure)
signal open_production_ui(structure: Structure)

var show_cursor := true

var _build_mode := false

func _process(_delta:float)->void:
	var hovering_control = get_viewport().gui_get_hovered_control() != null
	
	if !Global.is_in_game:
		return
	
	## Universal actions
	if Input.is_action_just_pressed("rotate_camera"):
		Global.previous_mouse_position = get_window().get_mouse_position()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		show_cursor = false
	if Input.is_action_just_released("rotate_camera"):
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		Input.warp_mouse(Global.previous_mouse_position)
		show_cursor = true
	

	## View Mode toggles
	if Input.is_action_just_pressed("escape"):
		if Global.nothing_open:
			toggle_pause_menu.emit()
		else:
			close_menu.emit()
		
	if Input.is_action_just_pressed('build_mode'):
		if _build_mode:
			toggle_build_mode.emit(false)
		else:
			toggle_build_mode.emit(true)
		_build_mode = !_build_mode

	if Input.is_action_just_pressed("toggle_inventory"):
		toggle_player_inventory.emit()

	## In interaction mode
	if Global.view_mode == Global.ViewModes.NORMAL:
		if not hovering_control:
			if Input.is_action_just_pressed("zoom_in"):
				camera_zoom.emit(true)
			elif Input.is_action_just_pressed("zoom_out"):
				camera_zoom.emit(false)
			if Input.is_action_pressed("left_click"):
				interact_hold_left_click.emit()
			if Input.is_action_just_pressed("left_click"):
				interact_left_click.emit()

	## In Build Mode
	elif Global.view_mode == Global.ViewModes.BUILD:
		if not hovering_control:
			if Input.is_action_just_pressed('left_click'):
				build_left_click.emit()
				
			if Input.is_action_just_pressed("build_rotate_acw"):
				build_rotate.emit(false)
			if Input.is_action_just_pressed("build_rotate_cw"):
				build_rotate.emit(true)
