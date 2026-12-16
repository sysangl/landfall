
extends Label

@export var action_selector : String

@onready var button := $HBoxContainer/Button
@onready var reset := $HBoxContainer/Reset

var capture = false

func _ready() -> void:
	if InputMap.has_action(action_selector):
		if !InputMap.has_action("_default_"+action_selector):
			InputMap.add_action("_default_"+action_selector)
			var event = InputMap.action_get_events(action_selector)[0]
			InputMap.action_erase_events("_default_"+action_selector)
			InputMap.action_add_event("_default_"+action_selector, event)
		_setup_button()
		button.connect("pressed", _capture_keybind)
		reset.connect("pressed", _reset_keybind)
		reset.hide()
		return
	
	print("Invalid action name: %s" % action_selector)
	button.disabled = true

func _input(event: InputEvent):
	if !capture:
		return
	if !event.is_action_type():
		return
		
	capture = false
	if !event.is_action_pressed("cancel_keybind_set"):
		
		InputMap.action_erase_events(action_selector)
		InputMap.action_add_event(action_selector, event)
		if InputMap.action_get_events("_default_"+action_selector)[0] != event:
			reset.show()
	_setup_button()

func _capture_keybind()->void:
	if capture:
		return
	capture = true
	button.text = "Press Key"

	

func _setup_button():
	var keybind = InputMap.action_get_events(action_selector)[0]
	
	var key_string = keybind.as_text().trim_suffix(" - Physical").to_upper().replace("LEFT MOUSE BUTTON", "LMB").replace("RIGHT MOUSE BUTTON", "RMB").replace("MIDDLE MOUSE BUTTON", "MMB")
	button.text = key_string
	print('%s bound to %s' % [key_string, action_selector])
	button.button_pressed = false

func _reset_keybind():
	reset.hide()
	var event = InputMap.action_get_events("_default_"+action_selector)[0]
	InputMap.action_erase_events(action_selector)
	InputMap.action_add_event(action_selector, event)

	_setup_button()
