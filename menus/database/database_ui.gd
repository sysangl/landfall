extends Control

@export var resource_tab:ScrollContainer

func _ready() -> void:
	var resource_list := ResourceRegistry.list_resources()
	for resource in resource_list:
		var b := Button.new()
		b.expand_icon = true
		b.icon = resource.icon
		b.text = resource.name
		resource_tab.add_child(b)
