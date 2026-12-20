extends Production
class_name PowerProduction

@export var max_power_output:float=0.0

signal power_output_updated(power:float)

var _previous_power = 0.0

func _ready() -> void:
	super._ready()
	not_enough_resources.connect(_power_production_halted)
	produced.connect(_power_produced)

func _power_production_halted():
	power_output_updated.emit(0)

func _power_produced(_args=null):
	print('producing %s power' % max_power_output)
	power_output_updated.emit(max_power_output)
