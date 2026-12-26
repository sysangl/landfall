extends Node3D

var flicker_noise := FastNoiseLite.new()
var _d := 0.0
var light_origin :=Vector3.ZERO

func _ready() -> void:
	$FlameParticles.emitting = true
	light_origin = $OmniLight3D.global_position

func _process(delta: float) -> void:
	_d += delta*10
	var v = flicker_noise.get_noise_1d(_d)
	$OmniLight3D.light_energy = 0.2+abs(0.5*v)
	$OmniLight3D.global_position = light_origin + Vector3(v/8,v/8,v/8)
	
	var mouse_pos := get_viewport().get_mouse_position()-Vector2(get_window().size)/2
	$Node3D/Camera3D.rotation_degrees.x = -(mouse_pos.y)/500
	$Node3D/Camera3D.rotation_degrees.y = -(mouse_pos.x)/500
