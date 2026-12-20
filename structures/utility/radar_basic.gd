extends Structure

var _power_consumer

@export var radar_radius = 30

var power_requirements:float=40.0

var on:= false

func _structure_ready() -> void:
	pass

func update_power(power:float):
	print('radar power update %s' % power)
	var tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	if power >= power_requirements:
		tween.tween_property($NoFog,"size",Vector3(radar_radius*2, 40, radar_radius*2),4)
	else:
		tween.tween_property($NoFog,"size",Vector3(0, 40, 0),4)

func toggle_radar():
	var tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	if on:
		# turn off
		tween.tween_property($NoFog,"size",Vector3(0, 40, 0),4)
	else:
		tween.tween_property($NoFog,"size",Vector3(radar_radius*2, 40, radar_radius*2),4)
	
	on = !on

func _process(delta: float) -> void:
	if on:
		$Meshes/Radar.rotation.y += delta*2

func _structure_left_clicked():
	pass
	#toggle_radar()
