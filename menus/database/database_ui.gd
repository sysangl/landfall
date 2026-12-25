extends Control

@export var resource_tab:VBoxContainer
@export var structure_tabs:VBoxContainer
@export var exit_btn :Button
@export var name_label:Label
@export var id_label: Label
@export var info_content: ScrollContainer

var resource_list:Array[ResourceData]
var recipe_list:Array[RecipeData]
var structure_list:Array[StructureData]

var _inv_slot_ui = preload("res://menus/inventory/inventory_slot.tscn")

var currently_displayed_id : StringName = &""

func _ready() -> void:
	exit_btn.pressed.connect(_exit_database)
	
	recipe_list = RecipeRegistry.list_recipes()
	
	resource_list = ResourceRegistry.list_resources()
	for resource in resource_list:
		var b := Button.new()
		b.expand_icon = true
		b.icon = resource.icon
		b.text = resource.name
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment =HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_display_resource.bind(resource))
		resource_tab.add_child(b)

	structure_list = StructureRegistry.list_structures()
	
	for structure in structure_list:
		var b := Button.new()
		b.expand_icon = true
		b.icon = structure.icon
		b.text = structure.name
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_display_structure.bind(structure))
		structure_tabs.add_child(b)

func _exit_database():
	Global.update_view_mode(Global.previous_view_mode)
	self.queue_free()


func _display_resource(resource : ResourceData):
	if currently_displayed_id == resource.id:
		return
	currently_displayed_id = resource.id
	
	print('Displaying %s' % resource.name)
	name_label.text = resource.name
	id_label.text = "id:%s" % resource.id
	
	for c in info_content.get_children():
		c.queue_free()
	
	var content = VBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_content.add_child(content)
	
	var description := RichTextLabel.new()
	description.text = resource.description
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(description)
	
	var recipe_container:=HBoxContainer.new()
	content.add_child(recipe_container)
	
	var recipes := RecipeRegistry.filter_recipes_by_output(recipe_list, resource.id)	
	for recipe in recipes:
		for i in recipe.item_input.size():
			var r_btn : InventorySlotUI = _inv_slot_ui.instantiate()
			var r_data : InventoryData = InventoryData.new()
			r_data.resource = recipe.item_input[i].resource
			r_data.quantity = recipe.item_input[i].quantity
			recipe_container.add_child(r_btn)
			r_btn.setup(-1, r_data)
			r_btn.slot_clicked.connect(func(_idx,_mbtn):_display_resource(recipe.item_input[i].resource))

		var arrow = TextureRect.new()
		arrow.custom_minimum_size = Vector2(120,120)
		arrow.custom_maximum_size = Vector2(120,120)
		arrow.update_minimum_size()
		arrow.update_maximum_size()
		arrow.texture = preload("res://assets/icons/right-long-solid-full.svg")
		recipe_container.add_child(arrow)

		for i in recipe.item_output.size():
			var r_btn : InventorySlotUI = _inv_slot_ui.instantiate()
			var r_data : InventoryData = InventoryData.new()
			r_data.resource = recipe.item_output[i].resource
			r_data.quantity = recipe.item_output[i].quantity
			recipe_container.add_child(r_btn)
			r_btn.setup(-1, r_data)
			r_btn.slot_clicked.connect(func(_idx,_mbtn):_display_resource(recipe.item_output[i].resource))

func _display_structure(structure:StructureData):
	pass
