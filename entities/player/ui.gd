extends Control

@export var pause_menu : Control
@export var _player : Player
@export var cursor: Control
@export var _settings_scene:PackedScene

@onready var _continue_btn = $PauseMenu/CenterContainer/VBoxContainer/Continue
@onready var _settings_btn = $PauseMenu/CenterContainer/VBoxContainer/Settings
@onready var _main_menu_btn = $PauseMenu/CenterContainer/VBoxContainer/MainMenu
@onready var _desktop_btn = $PauseMenu/CenterContainer/VBoxContainer/Desktop
@onready var o_title = $MarginContainer/Objectives/Title
@onready var o_desc = $MarginContainer/Objectives/Description
@onready var o_banner = $MarginContainer/ObjectivesBanner
@onready var _coordinates_display = $MarginContainer/Coordinates
@onready var _build_menu = $MarginContainer/BuildMenu
@onready var _selected_structure_label = $MarginContainer/BuildMenu/Label

@export var _player_inventory_panel : Panel
@export var _player_inventory : InventoryUI


@onready var _inventory = $MarginContainer/Inventory
var _inventory_labels:Dictionary[String, Label]
var _inventory_update_timer:= Timer.new()

@onready var _production_ui:ProductionUI = $ProductionUI

var open_menus = []

func _ready() -> void:
	pause_menu.hide()
	GlobalInput.connect('toggle_pause_menu', _toggle_pause_menu)
	
	_continue_btn.connect('pressed', _toggle_pause_menu)
	_settings_btn.connect('pressed', _open_settings)
	_main_menu_btn.connect('pressed', _exit_to_main_menu)
	_desktop_btn.connect('pressed', _exit_to_desktop)
	o_banner.hide()
	Global.objectives_director.connect('objective_updated', _update_objectives)
	GlobalInput.connect('b_selected_structure', _update_selected_structure)
	
	_build_menu.hide()
	GlobalInput.connect('toggle_build_mode', _toggle_build_menu)

	_production_ui.hide()
	GlobalInput.connect('open_production_ui', _open_production_ui)
	
	_player_inventory_panel.hide()
	GlobalInput.toggle_player_inventory.connect(_toggle_player_inventory)
	_player_inventory.setup(_player.inventory)
	
	GlobalInput.connect('close_menu', _close_top_menu)

	#_inventory_update_timer.wait_time = Settings.inventory_update_frequency
	#_inventory_update_timer.autostart = true
	#_inventory_update_timer.one_shot = false
	#_inventory_update_timer.connect('timeout', _update_inventory)
	#add_child(_inventory_update_timer)

func _process(delta: float) -> void:
	if GlobalInput.show_cursor:
		cursor.position = get_window().get_mouse_position()
	_coordinates_display.text = str(round(Global.player_node.global_position))

func _close_top_menu():
	var m = open_menus.pop_back()
	if m:
		m.hide()
	Global.nothing_open = open_menus.is_empty()

func _open_production_ui(structure:Structure):
	open_menus.append(_production_ui)
	_production_ui.setup()
	_production_ui.show()

func _toggle_build_menu(on:bool)->void:
	if on:
		_build_menu.hide()
	else:
		_build_menu.show()

func _open_settings():
	add_child(_settings_scene.instantiate())

func _toggle_player_inventory():
	if _player_inventory_panel.visible:
		_player_inventory_panel.hide()
		open_menus.erase(_player_inventory_panel)
	elif Global.nothing_open:
		_player_inventory_panel.show()
		open_menus.append(_player_inventory_panel)
	

#func _update_inventory():
	#pass
	#var pi = Global.player_node.inventory.slots
	#for slot in pi:
		#if id not in _inventory_labels.keys():
			#var l = Label.new()
			#var ls = LabelSettings.new()
			#ls.font_size = 32
			#l.label_settings = ls
			#_inventory.add_child(l)
			#_inventory_labels[id] = l
		#_inventory_labels[id].text = "%s %s" % [id, pi[id]]
	

func _update_selected_structure(sbtn:BuildMenuStructureButton):
	var structure:Structure = sbtn.structure.instantiate()
	var materials = ""
	for r in structure.material_cost:
		materials += "%s: %s, " % [r.resource.name, r.quantity]
	_selected_structure_label.text = 'Cost [%s]' % materials
	structure.queue_free()

func _update_objectives(title:String, desc: String):
	o_title.text = title
	o_desc.text = desc
	o_banner.show()
	await get_tree().create_timer(1).timeout
	o_banner.hide()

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
