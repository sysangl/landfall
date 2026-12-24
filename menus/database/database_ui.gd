extends Control

@export var resource_tab:VBoxContainer
@export var exit_btn :Button
@export var name_label:Label
@export var id_label: Label
@export var info_content: ScrollContainer

func _ready() -> void:
	exit_btn.pressed.connect(_exit_database)
	var resource_list := ResourceRegistry.list_resources()
	for resource in resource_list:
		var b := Button.new()
		b.expand_icon = true
		b.icon = resource.icon
		b.text = resource.name
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment =HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_display_resource.bind(resource))
		resource_tab.add_child(b)

func _exit_database():
	Global.update_view_mode(Global.previous_view_mode)
	self.queue_free()


func _display_resource(resource : ResourceData):
	name_label.text = resource.name
	id_label.text = "id:%s" % resource.id
	
	for c in info_content.get_children():
		c.queue_free()
	
	var description := RichTextLabel.new()
	description.text = resource.description
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_content.add_child(description)
	
