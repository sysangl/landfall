extends Director
## Generates the World[br]
## - Terrain[br]
## - Biomes[br]
class_name WorldDirector


signal progressed(progress:float)
signal chunk_generated()

## World Size in chunks
@export var world_chunk_size: Vector2i = Vector2i(3,3)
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

var thread: Thread
var mutex: Mutex
var semaphore: Semaphore

var chunk_queue:Array[Vector2i]
var generated_chunk:Chunk = Chunk.new()
var coords_to_generate : Vector2i

func _ready() -> void:
	priority = 11
	#Global.world_director = self
	
	chunk_count = world_chunk_size.x * world_chunk_size.y
	chunk_size = Vector2i(chunk_side_length, chunk_side_length)
	world_size = world_chunk_size * chunk_side_length
	
	_generate_maps()
	
	self.connect('chunk_generated', _on_chunk_generated)

func run() -> void:
	mutex = Mutex.new()
	semaphore = Semaphore.new()
	thread = Thread.new()
	print('Starting terrain generator')
	thread.start(_terrain_generator)
	#_generate_terrain()

func _generate_terrain()->void:
	#world_mesh.mesh = await generate_terrain_mesh()
	print("Generating terrain")
	for i in range(chunk_count):
		var coords = Global.chunk_idx_to_chunk_coord(i)
		queue_generate_chunk(coords)
		
	print('Finished')
	#var world_material = StandardMaterial3D.new()
	#world_material.albedo_texture = biome_colour_map
	#world_mesh.set_surface_override_material(0, world_material)

func _terrain_generator():
	while true:
		semaphore.wait()
		mutex.lock()
		var coords:Vector2i = coords_to_generate
		mutex.unlock()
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
			var height_value = height_noise.get_noise_2d(chunk_side_length*coords.x +vertex.x ,chunk_side_length*coords.y+ vertex.z)
			vertex.y = clamp(height_value * height_scale, 0, height_scale)
			vertices[i] = vertex
		
		array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
		var st = SurfaceTool.new()
		st.create_from(array_mesh,0)
		st.generate_normals()
		var chunk_mesh = st.commit()
		
		var chunk = Chunk.new()
		chunk.coordinates = coords
		chunk.mesh = chunk_mesh
		chunk.create_trimesh_collision()
		chunk.current_state = Chunk.STATE.LOADED
		mutex.lock()
		generated_chunk = chunk
		mutex.unlock()
		call_deferred('emit_signal','chunk_generated')


func _generate_maps():
	print('Generating world maps')

	height_noise.seed = Global.terrain_seed
	height_noise.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC

func _process(delta: float) -> void:
	if chunk_queue.size() > 0 and generated_chunk:

		print('attempting generate')
		coords_to_generate = chunk_queue.pop_front()
		semaphore.post()
		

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
	
func queue_generate_chunk(coords:Vector2i):
	print('Queued ', coords)
	chunk_queue.append(coords)
	#while true:
		#await self.chunk_generated
		#var gc = get_generated_chunk()
		#if gc.coordinates == coords:
			#print('Generated ', coords)
			#return gc
			

func get_generated_chunk():
	mutex.lock()
	var gc = generated_chunk
	mutex.unlock()
	return gc
	
func generate_chunk(coords:Vector2i = Vector2i.ZERO, i:int=-1)->Chunk:
	print('Generating chunk at ', coords)
	if i < 0:
		i = Global.chunk_coord_to_chunk_idx(coords)
	semaphore.post()
	var chunk = thread.wait_to_finish()
	Global.world_root.add_child(chunk)
	return chunk
	
func _on_chunk_generated():
	var gc = get_generated_chunk()
	if gc:
		print('Generate ', gc)
		Global.world_root.add_child(gc)
		generated_chunk = null

func _threaded_generate_chunk(coords:Vector2i, i:int)->Chunk:
	var chunk_mesh = generate_terrain_mesh(coords.x, coords.y)
	var chunk = Chunk.new()
	chunk.coordinates = coords
	chunk.mesh = chunk_mesh
	chunk.create_trimesh_collision()
	chunk.current_state = Chunk.STATE.LOADED
	return chunk


func get_height_at_coordinate(x:float, z:float) -> float:
	var vertex_x_normalised = (x / world_size.x) + 0.5
	var vertex_z_normalised = (z / world_size.y) + 0.5
	var pixel_x = clamp(int(vertex_x_normalised * height_map_size.x),0,height_map_size.x-1)
	var pixel_y = clamp(int(vertex_z_normalised * height_map_size.y),0,height_map_size.y-1)
	var height_value = height_noise.get_noise_2d(pixel_x, pixel_y)
	return clamp(height_value * height_scale, height_scale*0.5, height_scale + 1)


func generate_biomes():
	pass

func generate_features(chunk):
	pass
