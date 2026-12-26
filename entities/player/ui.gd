extends Control
class_name PlayerUI

@export var pause_menu : Control
@export var cursor: Control
@export var _settings_scene:PackedScene 
@export var _database_scene:PackedScene

@onready var _continue_btn = $PauseMenu/CenterContainer/VBoxContainer/Continue
@onready var _settings_btn = $PauseMenu/CenterContainer/VBoxContainer/Settings
@onready var _database_btn = $PauseMenu/CenterContainer/VBoxContainer/Database
@onready var _main_menu_btn = $PauseMenu/CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn = $PauseMenu/CenterContainer/VBoxContainer/Desktop
@onready var o_title = $MarginContainer/Objectives/Title
@onready var o_desc = $MarginContainer/Objectives/Description
@onready var o_banner = $MarginContainer/ObjectivesBanner
@onready var _coordinates_display = $MarginContainer/Coordinates
@onready var _build_menu = $MarginContainer/BuildMenu
@onready var _world_map = $WorldMap
@onready var _health_bar:ProgressBar = $MarginContainer/HealthBar

@onready var _wave_label:=$MarginContainer/WaveLabel

@export var _player_inventory_panel : Panel
@export var _player_inventory : InventoryUI

@onready var _production_ui:ProductionUI = $ProductionUI

var open_menus = Global.open_menus

func setup() -> void:
	Global.player.ui = self
	
	pause_menu.hide()
	GlobalInput.connect('toggle_pause_menu', _toggle_pause_menu)
	
	_continue_btn.connect('pressed', _toggle_pause_menu)
	_settings_btn.connect('pressed', _open_settings)
	_database_btn.connect('pressed', _open_database)
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)
	o_banner.hide()
	Global.objectives_director.connect('objective_updated', _update_objectives)
	
	_build_menu.hide()
	GlobalInput.connect('toggle_build_mode', _toggle_build_menu)

	_production_ui.hide()
	GlobalInput.connect('open_production_ui', _open_production_ui)
	
	_player_inventory_panel.hide()
	GlobalInput.toggle_player_inventory.connect(_toggle_player_inventory)
	_player_inventory.setup(Global.player.inventory)
	
	GlobalInput.connect('close_menu', _close_top_menu)
	
	GlobalInput.open_map.connect(_open_world_map)
	
	Global.player.health_component.damaged.connect(_on_damage)
	_health_bar.max_value = Global.player.health_component.max_health
	_health_bar.value = Global.player.health_component.health

func _process(_delta: float) -> void:
	if GlobalInput.show_cursor:
		cursor.position = get_window().get_mouse_position()
	_coordinates_display.text = str(round(Global.player.node.global_position))
	_wave_label.text = "Wave spawns in %s" % int(Global.enemy_wave_director.wave_timer.time_left)

func _on_damage():
	_health_bar.value = Global.player.health_component.health

func _close_top_menu():
	var m = open_menus.pop_back()
	if m:
		m.hide()

func _open_database():
	Global.main_root.add_child(_database_scene.instantiate())
	Global.update_view_mode(Global.ViewModes.EXTERNAL_UI)

func _open_production_ui(structure:Structure):
	open_menus.append(_production_ui)
	_production_ui.setup(structure)
	_production_ui.show()

func _toggle_build_menu(on:bool)->void:
	if on:
		_build_menu.show()
	else:
		_build_menu.hide()

func _open_settings():
	Global.main_root.add_child(_settings_scene.instantiate())
	Global.update_view_mode(Global.ViewModes.EXTERNAL_UI)

func _toggle_player_inventory(open:bool):
	if open:
		_player_inventory_panel.show()
		open_menus.append(_player_inventory_panel)
	else:
		_player_inventory_panel.hide()
		open_menus.erase(_player_inventory_panel)
	

func _update_objectives(title:String, desc: String):
	o_title.text = title
	o_desc.text = desc
	o_banner.show()
	await get_tree().create_timer(1).timeout
	o_banner.hide()

func _toggle_pause_menu():
	if pause_menu.is_visible_in_tree():
		Global.update_view_mode(Global.previous_view_mode)
		pause_menu.hide()
	else:
		Global.update_view_mode(Global.ViewModes.GUI)
		pause_menu.show()

func _exit_to_main_menu():
	Global.main_root.add_child(preload("res://menus/main_menu.tscn").instantiate())
	Global.game_root.queue_free()
	Global.game_root = null

func _exit_to_desktop():
	get_tree().quit()

func _open_world_map():
	_world_map.show()
	open_menus.append(_world_map)
