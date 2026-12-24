extends Control

@export var resource_tab:ScrollContainer
@export var exit_btn :Button

func _ready() -> void:
	exit_btn.pressed.connect(func(): self.queue_free())
	var resource_list := ResourceRegistry.list_resources()
	for resource in resource_list:
		var b := Button.new()
		b.expand_icon = true
		b.icon = resource.icon
		b.text = resource.name
		resource_tab.add_child(b)
