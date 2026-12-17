extends MeshInstance3D

var radius : float = 0.0
var running : bool = false

@export var origin_node:Node3D
@export var speed:float = 5.0
@export var max_radius : float = 50.0

@onready var shader:ShaderMaterial=self.get_active_material(0)

func _ready() -> void:
	shader.set_shader_parameter('start_point', origin_node.global_transform)
	radius = 0.0
	shader.set_shader_parameter('radius', 0.0)
	sorting_use_aabb_center=false
	
func _process(delta: float) -> void:
	if running:
		radius += delta * speed
		if radius > max_radius:
			running = false
			radius = 0.0
			mesh.flip_faces = false
		shader.set_shader_parameter('radius', radius)

func start():
	shader.set_shader_parameter('start_point', origin_node.global_transform)
	running = true
	radius = 0.0
	mesh.flip_faces = true
