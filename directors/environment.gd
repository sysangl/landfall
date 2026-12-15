extends Director
## Controls the Environment. [br]
## - Day/Night cycle [br]
## - Weather [br]
## - Temperature
class_name EnvironmentDirector

var environment := WorldEnvironment.new()
var sun_moon := DirectionalLight3D.new()

func _ready() -> void:
	priority = 0
	
func run():
	environment.environment = load('res://scenes/worlds/base_world/base_environment.tres')
	#environment.environment.volumetric_fog_enabled = false
	sun_moon.shadow_enabled = true
	sun_moon.rotation_degrees.x = -165
	sun_moon.light_volumetric_fog_energy = 0
	add_child(environment)
	add_child(sun_moon)
