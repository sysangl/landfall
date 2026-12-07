extends Resource
class_name WorldDirector

var width:=1000
var depth:=1000
var subdivides=50
var height_scale = 20

var biome_map       : Image
var height_map      : Image
var temperature_map : Image
var surface_tool    : SurfaceTool = SurfaceTool.new()


func _ready() -> void:
	pass

func generate_maps():
	var biome_noise = FastNoiseLite.new()
	biome_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	biome_map = biome_noise.get_image(width, depth)
	
	var height_noise = FastNoiseLite.new()
	height_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	height_map = height_noise.get_image(width, depth)
	
	var temperature_noise = FastNoiseLite.new()
	temperature_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	temperature_map = temperature_noise.get_image(width, depth)




func generate_terrain_mesh():
	var plane = PlaneMesh.new()
	plane.subdivide_depth = subdivides
	plane.subdivide_width = subdivides
	plane.size = Vector2(width, depth)
	
	var array_mesh = ArrayMesh.new()
	var mesh_data = plane.get_mesh_arrays()
	var vertices = mesh_data[Mesh.ARRAY_VERTEX]
	var height_map_size = height_map.get_size()
	
	for i in range(vertices.size()):
		var vertex = vertices[i]
		var vertex_x_normalised = (vertex.x / plane.size.x) + 0.5
		var vertex_z_normalised = (vertex.z / plane.size.y) + 0.5
		var pixel_x = clamp(int(vertex_x_normalised * height_map_size.x),0,height_map_size.x-1)
		var pixel_y = clamp(int(vertex_z_normalised * height_map_size.y),0,height_map_size.y-1)
		var height_value = height_map.get_pixel(pixel_x, pixel_y).v
		vertex.y = height_value * height_scale
		vertices[i] = vertex
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	var st = SurfaceTool.new()
	st.create_from(array_mesh,0)
	st.generate_normals()
	var result_mesh = st.commit()
	return result_mesh
