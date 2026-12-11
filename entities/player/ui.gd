extends Control

@export var pause_menu : Control
@export var _player : Player
@export var cursor: Control

@onready var _continue_btn = $PauseMenu/CenterContainer/VBoxContainer/Continue
@onready var _main_menu_btn = $PauseMenu/CenterContainer/VBoxContainer/MainMenu

var _show_cursor:bool=true

func _ready() -> void:
	pause_menu.hide()
	_continue_btn.connect('pressed', _toggle_pause_menu)
	_main_menu_btn.connect('pressed', _exit_to_main_menu)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("escape"):
		_toggle_pause_menu()

	if Input.is_action_just_pressed("rotate_camera"):
		Global.previous_mouse_position = get_window().get_mouse_position()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_show_cursor = false
	if Input.is_action_just_released("rotate_camera"):
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		Input.warp_mouse(Global.previous_mouse_position)
		_show_cursor = true
	if _show_cursor:
		cursor.position = get_window().get_mouse_position()

func _toggle_pause_menu():
	if pause_menu.is_visible_in_tree():
		Input.mouse_mode = Global.previous_mouse_mode
		pause_menu.hide()
	else:
		Global.update_view_mode(Global.ViewModes.PAUSE_MENU)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		pause_menu.show()

func _exit_to_main_menu():
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")
