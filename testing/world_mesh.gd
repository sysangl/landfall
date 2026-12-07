@tool
extends MeshInstance3D

@export_tool_button("Generate Terrain") var generate = generate_terrain

var wd: WorldDirector = WorldDirector.new()

func generate_terrain():
	self.mesh = await wd._generate_terrain_mesh()
	create_trimesh_collision()
