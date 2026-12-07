extends Resource
class_name WorldDirector

var width:=1000
var height:=1000
var subdivides=10
var height_scale = 5

var biome_map       : Image
var height_map      : Image
var temperature_map : Image
var surface_tool    : SurfaceTool = SurfaceTool.new()


func _ready() -> void:
	pass

func generate_maps():
	var biome_noise = FastNoiseLite.new()
	biome_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	biome_map = biome_noise.get_image(width, height)
	
	var height_noise = FastNoiseLite.new()
	height_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	height_map = height_noise.get_image(width, height)
	
	var temperature_noise = FastNoiseLite.new()
	temperature_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	temperature_map = temperature_noise.get_image(width, height)




func generate_terrain_mesh():
	var plane = PlaneMesh.new()
	plane.subdivide_depth = subdivides
	plane.subdivide_width = subdivides
	plane.size = Vector2(width, height)
	
	var array_mesh = ArrayMesh.new()
	var mesh_data = plane.get_mesh_arrays()
	var vertices = mesh_data[Mesh.ARRAY_VERTEX]
	
	for i in range(vertices.size()):
		var vertex = vertices[i]
		var pixel_x = vertex.x
		var pixel_y = vertex.z
		var height = height_map.get_pixel(pixel_x, pixel_y).v
		vertex.y = height * height_scale
		vertices[i] = vertex
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	var st = SurfaceTool.new()
	st.create_from(array_mesh,0)
	st.generate_normals()
	var result_mesh = st.commit()
	return result_mesh
		



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
