extends Control

var wd = WorldDirector.new()

var world_mesh = MeshInstance3D.new()

#@export var world_instance:PackedScene
@onready var world = $BaseWorld

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$BaseWorld.process_mode = Node.PROCESS_MODE_DISABLED
	wd.connect('finished',_wd_finished)
	wd.connect('progressed', _wd_progressed)
	await get_tree().create_timer(1).timeout
	wd.generate_terrain_mesh()


func _wd_finished(mesh):
	$ProgressBar.hide()
	world_mesh.mesh = mesh
	world_mesh.create_trimesh_collision()
	world.add_child(world_mesh)
	world.process_mode = Node.PROCESS_MODE_INHERIT
	
func _wd_progressed(value:float):
	$ProgressBar.value = value
	
