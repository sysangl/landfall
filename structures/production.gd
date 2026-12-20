extends Structure
class_name Production

signal produced
signal not_enough_resources
signal power_input_updated

@export var on := true

@export var recipes: Array[RecipeData] = []
var input_inventory:Inventory
var output_inventory:Inventory

@export var power_required :float = 0.0

@export var inventory_size :int = 20

var _working:= false

var _production_progress = 0.0

var _production_timer:=Timer.new()

var max_input:int = 0
var max_output:int = 0


func _structure_ready() -> void:
	for pr in recipes:
		max_input = max(max_input, pr.item_input.size())
		max_output = max(max_output, pr.item_output.size())
	input_inventory = Inventory.new()
	output_inventory = Inventory.new()
	input_inventory.max_stack_size = inventory_size
	input_inventory.max_slots = max_input
	input_inventory.build_inventory()
	output_inventory.max_stack_size = inventory_size
	output_inventory.max_slots = max_output
	output_inventory.build_inventory()
	input_inventory.item_added.connect(_attempt_production)
	input_inventory.item_updated.connect(_attempt_production)
	
	_production_timer.one_shot = true
	_production_timer.autostart = false
	_production_timer.timeout.connect(_attempt_production)
	add_child(_production_timer)


func _attempt_production(_args=null):
	if !on or _working:
		return
	_working  =true
	var current_recipe:RecipeData
	for pr in recipes:
		var enough = true
		for r in pr.item_input:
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
	print('recipe %s' % current_recipe.id)
	for r in current_recipe.item_input: 
		input_inventory.remove_resource_by_id(r.resource.id, r.quantity)
	await  get_tree().create_timer(current_recipe.time_to_produce).timeout
	for r in current_recipe.item_output:
		output_inventory.add_resource(r.resource, r.quantity)
	produced.emit()
	print('produced')
	_working = false
	_attempt_production()

func _on_input_event(_camera, event, _click_position, _click_normal, _shape_idx):
	if _built:
		var mouse_click = event as InputEventMouseButton
		if mouse_click and mouse_click.button_index == MOUSE_BUTTON_LEFT and mouse_click.pressed:
			GlobalInput._open_production_ui(self)
