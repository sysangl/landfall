extends Director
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

func run() -> void:
	world_mesh.mesh = await generate_terrain_mesh()
	world_mesh.create_trimesh_collision()
	Global.world_root.add_child(world_mesh)


func _generate_maps():
	print('Generating world maps')
	var biome_noise = FastNoiseLite.new()
	#biome_noise.seed = seed
	biome_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	biome_noise.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	biome_map = biome_noise.get_image(noise_width, noise_depth)
	
	var height_noise = FastNoiseLite.new()
	#height_noise.seed = seed
	height_noise.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	height_map = height_noise.get_image(noise_width, noise_depth)
	
	var temperature_noise = FastNoiseLite.new()
	#temperature_noise.seed = seed
	temperature_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	temperature_map = temperature_noise.get_image(noise_width, noise_depth)

func generate_terrain_mesh()->ArrayMesh:
	await _generate_maps()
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
