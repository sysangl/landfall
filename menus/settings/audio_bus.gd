extends Panel

@export var bus:String = 'Master'

func _ready() -> void:
	$MarginContainer/Label.text = bus
	$MarginContainer/VSlider.connect("drag_ended", _update_volume)
	update_values()

func update_values():
	$MarginContainer/VSlider.value = AudioManager.get_volume(bus) * 100.0

func _update_volume(_args):
	AudioManager.set_volume(bus, $MarginContainer/VSlider.value/100.0)
