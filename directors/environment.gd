extends Director
## Controls the Environment. [br]
## - Day/Night cycle [br]
## - Weather [br]
## - Temperature
class_name EnvironmentDirector

@export var environment: Environment

var wenvironment := WorldEnvironment.new()
var sun_moon := DirectionalLight3D.new()

func _ready() -> void:
	priority = 0
	Global.environment_director = self
	
func run():
	wenvironment.environment = environment
	#environment.environment.volumetric_fog_enabled = false
	sun_moon.shadow_enabled = true
	sun_moon.rotation_degrees.x = -165

	#sun_moon.light_volumetric_fog_energy = 0
	add_child(wenvironment)
	add_child(sun_moon)

func _process(delta: float) -> void:
	sun_moon.rotation.x += delta/1000
