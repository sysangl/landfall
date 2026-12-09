extends Director
## Generates the World[br]
## - Terrain[br]
## - Biomes[br]
class_name WorldDirector



signal finished(mesh:ArrayMesh)
signal progressed(progress:float)

## World Size in chunks
@export var world_chunk_size: Vector2i = Vector2i(3,3)
var chunk_count : int
var world_size : Vector2i
## Maximum height possible for terrain
@export var height_scale: float = 5

## Size of one chunk X by X
@export var chunk_side_length: int = 100
var chunk_size: Vector2i
## Terrain resolution per chunk (higher means smoother but may be resource intensive)
@export var subdivides: int = 25

var noise_width:= 1000
var noise_depth:= 1000

var biome_map       : Image
#var height_map      : Image
var height_noise	: FastNoiseLite
var temperature_map : Image
var surface_tool    : SurfaceTool = SurfaceTool.new()

var world_mesh := MeshInstance3D.new()

var height_map_size = Vector2(noise_width, noise_depth)

var biome_colour_map

func _ready() -> void:
	priority = 10
	Global.world_director = self
	
	chunk_count = world_chunk_size.x * world_chunk_size.y
	chunk_size = Vector2i(chunk_side_length, chunk_side_length)
	world_size = world_chunk_size * chunk_side_length

func run() -> void:
	var colours = [
		Color.RED,
		Color.ORANGE,
		Color.YELLOW,
		Color.GREEN,
		Color.BLUE,
		Color.PURPLE,
		Color.PINK,
		]
	await _generate_maps()
	#world_mesh.mesh = await generate_terrain_mesh()
	for i in range(chunk_count):
		var coords = chunk_idx_to_chunk_coord(i)
		var chunk_mesh = generate_terrain_mesh(coords.x, coords.y)
		var chunk_mesh_instance = MeshInstance3D.new()
		chunk_mesh_instance.mesh = chunk_mesh
		chunk_mesh_instance.create_trimesh_collision()
		Global.world_root.add_child(chunk_mesh_instance)
		chunk_mesh_instance.global_position = Vector3(coords.x * chunk_side_length, 0, coords.y * chunk_side_length)
		
		var label = Label3D.new()
		label.text = "(" + str(coords[0]) + "," + str(coords[1]) + ")"
		label.font_size = 32
		Global.world_root.add_child(label)
		label.global_position = Vector3(coords.x* chunk_side_length, 5, coords.y* chunk_side_length) 
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		
		print(label, label.position)
		
		var material = StandardMaterial3D.new()
		material.albedo_color = colours.pick_random()
		chunk_mesh_instance.set_surface_override_material(0, material)
		
	finished.emit()
	print('Finished')
	#var world_material = StandardMaterial3D.new()
	#world_material.albedo_texture = biome_colour_map
	#world_mesh.set_surface_override_material(0, world_material)

func chunk_idx_to_chunk_coord(idx:int)->Vector2i:
	if idx == 0:
		return Vector2i.ZERO
		
	var ring_idx:int = ceili((sqrt(idx+1)-1)/2)

	var max_idx:int = (2*ring_idx+1)**2 - 1
	var offset:int = max_idx - idx
	var side:int = floori(offset / (2**ring_idx))
	var pos:int = offset % (2 * ring_idx)

	var cx:int
	var cy:int

	if side == 0:
		cx = ring_idx - pos
		cy = -ring_idx
	elif side == 1:
		cx = -ring_idx
		cy = -ring_idx + pos
	elif side == 2:
		cx = -ring_idx + pos
		cy = ring_idx
	else:
		cx = ring_idx
		cy = ring_idx - pos
	
	return Vector2i(cx,cy)
	


func _generate_maps():
	print('Generating world maps')
	#var biome_noise := FastNoiseLite.new()
	##biome_noise.seed = seed
	#biome_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	#biome_noise.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	#var biome_colour_ramp := Gradient.new()
	#biome_colour_ramp.add_point(0.0, Color.RED)
	#biome_colour_ramp.add_point(0.125, Color.ORANGE)
	#biome_colour_ramp.add_point(0.250, Color.YELLOW)
	#biome_colour_ramp.add_point(0.375, Color.GREEN)
	#biome_colour_ramp.add_point(0.500, Color.BLUE)
	#biome_colour_ramp.add_point(0.625, Color.PURPLE)
	#biome_colour_ramp.add_point(0.750, Color.FLORAL_WHITE)
	#biome_colour_ramp.add_point(0.875, Color.BLACK)
	
	#biome_colour_map = NoiseTexture2D.new()
	#biome_colour_map.width = world_size.x
	#biome_colour_map.height = world_size.y
	#biome_colour_map.color_ramp = biome_colour_ramp
	#biome_colour_map.noise = biome_noise
#
	#biome_map = biome_noise.get_image(world_size.x, world_size.y)
	
	height_noise = FastNoiseLite.new()
	#height_noise.seed = seed
	height_noise.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	
	#var temperature_noise = FastNoiseLite.new()
	##temperature_noise.seed = seed
	#temperature_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	#temperature_map = temperature_noise.get_image(noise_width, noise_depth)

func generate_terrain_mesh(cx:int, cy:int)->ArrayMesh:
	var plane = PlaneMesh.new()
	plane.subdivide_depth = subdivides
	plane.subdivide_width = subdivides
	plane.size = chunk_size
	
	var array_mesh = ArrayMesh.new()
	var mesh_data = plane.get_mesh_arrays()
	var vertices = mesh_data[Mesh.ARRAY_VERTEX]
	
	var vertex_count = vertices.size()
	for i in range(vertex_count):
		var vertex = vertices[i]
		var vertex_x_normalised = (vertex.x / plane.size.x) + 0.5
		var vertex_z_normalised = (vertex.z / plane.size.y) + 0.5
		var pixel_x = clamp(int(vertex_x_normalised * height_map_size.x),0,height_map_size.x-1)
		var pixel_y = clamp(int(vertex_z_normalised * height_map_size.y),0,height_map_size.y-1)
		#var height_value = height_map.get_pixel(pixel_x, pixel_y).v
		var height_value = height_noise.get_noise_2d(pixel_x + chunk_side_length*cx, pixel_y + chunk_side_length*cy)
		vertex.y = clamp(height_value * height_scale, 0, height_scale + 1)
		vertices[i] = vertex
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	var st = SurfaceTool.new()
	st.create_from(array_mesh,0)
	st.generate_normals()
	var result_mesh = st.commit()

	return result_mesh
	

func get_height_at_chunk_coordinate(cx: int, cy:int, x:float, z:float):
	pass	

func get_height_at_coordinate(x:float, z:float) -> float:
	var vertex_x_normalised = (x / world_size.x) + 0.5
	var vertex_z_normalised = (z / world_size.y) + 0.5
	var pixel_x = clamp(int(vertex_x_normalised * height_map_size.x),0,height_map_size.x-1)
	var pixel_y = clamp(int(vertex_z_normalised * height_map_size.y),0,height_map_size.y-1)
	var height_value = height_noise.get_noise_2d(pixel_x, pixel_y)
	return clamp(height_value * height_scale, height_scale*0.5, height_scale + 1)


func generate_biomes():
	pass
