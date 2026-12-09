extends Director
## Generates the World[br]
## - Terrain[br]
## - Biomes[br]
class_name WorldDirector


signal progressed(progress:float)

## World Size in chunks
@export var world_chunk_size: Vector2i = Vector2i(20,20)
var chunk_count : int
var world_size : Vector2i
## Maximum height possible for terrain
@export var height_scale: float = 10

## Size of one chunk X by X
@export var chunk_side_length: int = 100
var chunk_size: Vector2i
## Terrain resolution per chunk (higher means smoother but may be resource intensive)
@export var subdivides: int = 25

var noise_width:= 50
var noise_depth:= 50

var height_noise	: FastNoiseLite = FastNoiseLite.new()

var height_map_size = Vector2(noise_width, noise_depth)

var colours = [
	Color.RED,
	Color.ORANGE,
	Color.YELLOW,
	Color.GREEN,
	Color.BLUE,
	Color.PURPLE,
	Color.PINK,
	]


func _ready() -> void:
	priority = 9
	Global.world_director = self
	
	chunk_count = world_chunk_size.x * world_chunk_size.y
	chunk_size = Vector2i(chunk_side_length, chunk_side_length)
	world_size = world_chunk_size * chunk_side_length
	await _generate_maps()

func run() -> void:

	#world_mesh.mesh = await generate_terrain_mesh()
	print("Generating terrain")
	for i in range(chunk_count):
		var coords = Global.chunk_idx_to_chunk_coord(i)
		var chunk_mesh = generate_terrain_mesh(coords.x, coords.y)
		var chunk = Chunk.new()
		chunk.id = i
		chunk.coordinates = coords
		chunk.mesh = chunk_mesh
		chunk.create_trimesh_collision()
		Global.world_root.add_child(chunk)
		chunk.global_position = Vector3(coords.x * chunk_side_length, 0, coords.y * chunk_side_length)
		
		var label = Label3D.new()
		label.text = "(" + str(coords[0]) + "," + str(coords[1]) + ")"
		label.font_size = 32
		Global.world_root.add_child(label)
		label.global_position = Vector3(coords.x* chunk_side_length, 5, coords.y* chunk_side_length) 
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		
		var material = StandardMaterial3D.new()
		seed(Global.terrain_seed + i)
		material.albedo_color = colours.pick_random()
		chunk.set_surface_override_material(0, material)
		
	finished.emit()
	print('Finished')
	#var world_material = StandardMaterial3D.new()
	#world_material.albedo_texture = biome_colour_map
	#world_mesh.set_surface_override_material(0, world_material)




func chunk_coord_to_chunk_idx(cx:int, cy:int)->int:
	if abs(cx) > world_chunk_size.x/2:
		return -1
	if abs(cy) > world_chunk_size.y/2:
		return -1

	var idx = 0
	return idx




func _generate_maps():
	print('Generating world maps')

	height_noise.seed = Global.terrain_seed
	height_noise.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC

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
		var height_value = height_noise.get_noise_2d(chunk_side_length*cx +vertex.x ,chunk_side_length*cy+ vertex.z)
		vertex.y = clamp(height_value * height_scale, 0, height_scale)
		vertices[i] = vertex
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	var st = SurfaceTool.new()
	st.create_from(array_mesh,0)
	st.generate_normals()
	var result_mesh = st.commit()

	return result_mesh
	

func generate_chunk(coords:Vector2i):
	print('Generating chunk at ', coords)
	var i = Global.chunk_coord_to_chunk_idx(coords)
	var chunk_mesh = generate_terrain_mesh(coords.x, coords.y)
	var chunk = Chunk.new()
	chunk.coordinates = coords
	chunk.mesh = chunk_mesh
	chunk.create_trimesh_collision()
	chunk.current_state = Chunk.STATE.LOADED
	Global.world_root.add_child(chunk)
	chunk.global_position = Vector3(coords.x * chunk_side_length, 0, coords.y * chunk_side_length)
	
	var label = Label3D.new()
	label.text = "(" + str(coords[0]) + "," + str(coords[1]) + ")"
	label.font_size = 32
	Global.world_root.add_child(label)
	label.global_position = Vector3(coords.x* chunk_side_length, 5, coords.y* chunk_side_length) 
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	
	var material = StandardMaterial3D.new()
	seed(Global.terrain_seed + i)
	material.albedo_color = colours.pick_random()
	chunk.set_surface_override_material(0, material)


func get_height_at_coordinate(x:float, z:float) -> float:
	var vertex_x_normalised = (x / world_size.x) + 0.5
	var vertex_z_normalised = (z / world_size.y) + 0.5
	var pixel_x = clamp(int(vertex_x_normalised * height_map_size.x),0,height_map_size.x-1)
	var pixel_y = clamp(int(vertex_z_normalised * height_map_size.y),0,height_map_size.y-1)
	var height_value = height_noise.get_noise_2d(pixel_x, pixel_y)
	return clamp(height_value * height_scale, height_scale*0.5, height_scale + 1)


func generate_biomes():
	pass
