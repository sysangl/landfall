extends Structure
class_name Production

signal produced(resources:Dictionary[String, int])

@export var on := true
@export var produce_on_tick := false

@export_category('Requirements')
@export var solid_requirements : Dictionary[String, float] = {}
@export var fluid_requirements : Dictionary[String, float] = {}
var _solids := []
var _fluids := []
var _resources := []
var _resource_requirements := {}

@export_category("Output")
@export var time_to_produce : float = 1.0
@export var efficiency : float = 1.0
@export var output_products : Dictionary[String, float] = {}
@export var output_nonmaterial : Dictionary[String, float] = {}

@export_category("Components")
@export var inventory : ProductionInventoryComponent

var _production_progress = 0.0

var _production_timer:=Timer.new()

func _structure_ready() -> void:
	_solids = solid_requirements.keys()
	_fluids = fluid_requirements.keys()
	_resources.append_array(_solids)
	_resources.append_array(_fluids)
	_resource_requirements.merge(solid_requirements)
	_resource_requirements.merge(fluid_requirements)
	
	_production_timer.one_shot = true
	_production_timer.autostart = on
	_production_timer.wait_time = time_to_produce / efficiency
	_production_timer.connect('timeout', _attempt_production)
	add_child(_production_timer)
	input_event.connect(_on_input_event)

func _attempt_production():
	if !on:
		return
	for r in _resources:
		if !inventory.has_enough(r):
			return
	for r in _resources: 
		inventory.remove_item(r, _resource_requirements[r])
	
	if not output_products.is_empty():
		produced.emit()
	_production_timer.start()

func _on_input_event(camera, event, click_position, click_normal, shape_idx):
	if _built:
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			GlobalInput._open_production_ui(self)
