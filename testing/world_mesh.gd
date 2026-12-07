@tool
extends MeshInstance3D

@export_tool_button("Generate Terrain") var generate = generate_terrain

var wd = WorldDirector.new()

func generate_terrain():
	wd.generate_maps()
	self.mesh = wd.generate_terrain_mesh()
