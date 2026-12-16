extends Director
class_name ProductionDirector

signal tick

@export_range(1, 50, 1) var production_tick_rate:float = 20
var _production_tick_timer:=Timer.new()

func _ready() -> void:
	priority = 10
	Global.production_director = self

func run():
	_production_tick_timer.wait_time = 1/production_tick_rate
	_production_tick_timer.autostart = true
	_production_tick_timer.one_shot = false
	_production_tick_timer.connect('timeout', func(): tick.emit())
	add_child(_production_tick_timer)
	
	
