extends Structure
class_name Production

signal produced(resources:Dictionary[String, int])
signal not_enough_resources
signal power_input_updated

@export var on := true

@export var recipes: Array[RecipeData] = []
@export var input_inventory:Inventory=Inventory.new()
@export var output_inventory:Inventory=Inventory.new()

@export var power_required :float = 0.0

var _working:= false

var _production_progress = 0.0

var _production_timer:=Timer.new()

var max_input:int = 0
var max_output:int = 0


func _structure_ready() -> void:
	for pr in recipes:
		max_input = max(max_input, pr.item_input.size())
		max_output = max(max_output, pr.item_output.size())
	input_inventory.max_slots = max_input
	input_inventory.build_inventory()
	output_inventory.max_slots = max_output
	output_inventory.build_inventory()
	
	_production_timer.one_shot = true
	_production_timer.autostart = false
	_production_timer.connect('timeout', _attempt_production)
	add_child(_production_timer)


func _attempt_production():
	if !on or _working or !_production_timer.is_stopped():
		return
	_working  =true
	var current_recipe:RecipeData
	for pr in recipes:
		var enough = true
		for r in pr.item_requirements:
			if !input_inventory.has_resource(r.resource.id, r.quantity):
				enough = false
				break
		if enough:
			current_recipe = pr
			break
	if !current_recipe:
		_working = false
		not_enough_resources.emit()
		return
	
	for r in current_recipe.item_requirements: 
		input_inventory.remove_resource_by_id(r.resource.id, r.quantity)
	for r in current_recipe.item_output:
		output_inventory.add_resource(r.resource, r.quantity)
	produced.emit()
	_production_timer.start()

func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	if _built:
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			GlobalInput._open_production_ui(self)
