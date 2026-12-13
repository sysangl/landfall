extends Control

@export var pause_menu : Control
@export var _player : Player
@export var cursor: Control

@onready var _continue_btn = $PauseMenu/CenterContainer/VBoxContainer/Continue
@onready var _main_menu_btn = $PauseMenu/CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn = $PauseMenu/CenterContainer/VBoxContainer/Desktop


func _ready() -> void:
	pause_menu.hide()
	GlobalInput.connect('toggle_pause_menu', _toggle_pause_menu)
	
	_continue_btn.connect('pressed', _toggle_pause_menu)
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)
	

func _process(delta: float) -> void:
	if GlobalInput.show_cursor:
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

func _exit_to_desktop():
	get_tree().quit()
