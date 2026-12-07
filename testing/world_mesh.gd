extends MeshInstance3D

var wd: WorldDirector = WorldDirector.new()

func _ready() -> void:
	self.mesh = await wd._generate_terrain_mesh()
	create_trimesh_collision()
