extends Control

@export var resource_tab:VBoxContainer
@export var exit_btn :Button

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
		resource_tab.add_child(b)

func _exit_database():
	Global.update_view_mode(Global.previous_view_mode)
	self.queue_free()
