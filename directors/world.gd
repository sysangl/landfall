extends Director
## Generates the World[br]
## - Terrain[br]
## - Biomes[br]
class_name WorldDirector

func _ready() -> void:
	priority = 10
	Global.world_director = self

signal finished(mesh:ArrayMesh)
signal progressed(progress:float)

@export var world_size: Vector2i = Vector2i(10000,10000)
@export var subdivides: int = 1000
@export var height_scale: float = 50.0

var noise_width:= 1000
var noise_depth:= 1000

var biome_map       : Image
var height_map      : Image
var temperature_map : Image
var surface_tool    : SurfaceTool = SurfaceTool.new()

var world_mesh := MeshInstance3D.new()

var height_map_size = Vector2(noise_width, noise_depth)

var biome_colour_map

func run() -> void:
	await _generate_maps()
	world_mesh.mesh = await generate_terrain_mesh()
	world_mesh.create_trimesh_collision()

	var world_material = StandardMaterial3D.new()
	world_material.albedo_texture = biome_colour_map
	world_mesh.set_surface_override_material(0, world_material)
	Global.world_root.add_child(world_mesh)



func _generate_maps():
	print('Generating world maps')
	var biome_noise := FastNoiseLite.new()
	#biome_noise.seed = seed
	biome_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	biome_noise.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	var biome_colour_ramp := Gradient.new()
	biome_colour_ramp.add_point(0.0, Color.RED)
	biome_colour_ramp.add_point(0.125, Color.ORANGE)
	biome_colour_ramp.add_point(0.250, Color.YELLOW)
	biome_colour_ramp.add_point(0.375, Color.GREEN)
	biome_colour_ramp.add_point(0.500, Color.BLUE)
	biome_colour_ramp.add_point(0.625, Color.PURPLE)
	biome_colour_ramp.add_point(0.750, Color.FLORAL_WHITE)
	biome_colour_ramp.add_point(0.875, Color.BLACK)
	
	biome_colour_map = NoiseTexture2D.new()
	biome_colour_map.width = world_size.x
	biome_colour_map.height = world_size.y
	biome_colour_map.color_ramp = biome_colour_ramp
	biome_colour_map.noise = biome_noise

	biome_map = biome_noise.get_image(world_size.x, world_size.y)
	
	var height_noise = FastNoiseLite.new()
	#height_noise.seed = seed
	height_noise.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	height_map = height_noise.get_image(noise_width, noise_depth)
	
	var temperature_noise = FastNoiseLite.new()
	#temperature_noise.seed = seed
	temperature_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	temperature_map = temperature_noise.get_image(noise_width, noise_depth)

func generate_terrain_mesh()->ArrayMesh:
	print('Generating terrain')
	var plane = PlaneMesh.new()
	plane.subdivide_depth = subdivides
	plane.subdivide_width = subdivides
	plane.size = world_size
	
	var array_mesh = ArrayMesh.new()
	var mesh_data = plane.get_mesh_arrays()
	var vertices = mesh_data[Mesh.ARRAY_VERTEX]

	
	var vertex_count = vertices.size()
	for i in range(vertex_count):
		if i % 100 == 0:
			var progress = 100 * i / vertex_count
			progressed.emit(progress)
		var vertex = vertices[i]
		var vertex_x_normalised = (vertex.x / plane.size.x) + 0.5
		var vertex_z_normalised = (vertex.z / plane.size.y) + 0.5
		var pixel_x = clamp(int(vertex_x_normalised * height_map_size.x),0,height_map_size.x-1)
		var pixel_y = clamp(int(vertex_z_normalised * height_map_size.y),0,height_map_size.y-1)
		var height_value = height_map.get_pixel(pixel_x, pixel_y).v
		vertex.y = clamp(height_value * height_scale, height_scale*0.5, height_scale + 1)
		vertices[i] = vertex
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	var st = SurfaceTool.new()
	st.create_from(array_mesh,0)
	st.generate_normals()
	var result_mesh = st.commit()
	finished.emit(result_mesh)
	print('Finished')
	return result_mesh

func get_height_at_coordinate(x:float, z:float) -> float:
	var vertex_x_normalised = (x / world_size.x) + 0.5
	var vertex_z_normalised = (z / world_size.y) + 0.5
	var pixel_x = clamp(int(vertex_x_normalised * height_map_size.x),0,height_map_size.x-1)
	var pixel_y = clamp(int(vertex_z_normalised * height_map_size.y),0,height_map_size.y-1)
	var height_value = height_map.get_pixel(pixel_x, pixel_y).v
	return clamp(height_value * height_scale, height_scale*0.5, height_scale + 1)

func generate_biomes():
	pass
