extends Director
## Generates the World[br]
## - Terrain[br]
## - Biomes[br]
class_name ThreadedWorldDirector

signal load_chunks(coords:Array[Vector2i])
signal update_chunks
signal rendering_chunks(amount:int)
signal rendered_chunk
signal finished_rendering_chunks
signal baking_nav_mesh

var loaded_chunks:Array[Vector2i] = []
var primed_chunks:Array[Vector2i] = []

var player_chunk_position : Vector2i = Vector2i.ZERO

var _chunk_bounds_shown:= false
var _chunk_bounds:MeshInstance3D

var world_radius = 3

@export var height_scale: float = 0

@export var chunk_side_length: int = 100
var chunk_size: Vector2i

@export var subdivides: int = 20

@export var nav_mesh := NavigationMesh.new()

var rng = RandomNumberGenerator.new()
var height_noise: FastNoiseLite = FastNoiseLite.new()
var biome_noise: FastNoiseLite = preload("res://assets/noise/biome_noise.tres")

var thread: Thread
var mutex: Mutex
var semaphore: Semaphore

var chunk_queue:Array[Vector2i]

var features = {
	"res://scenes/environment/rocky_outcrop_1.tscn" : 1,
	"res://scenes/environment/boulder_1.tscn": 0.6,
	"res://scenes/environment/tree_1.tscn": 0.2,
}
var feature_count:= 30 # per chunk
var feature_list = []
var feature_weights = []

var resources = {
	"res://scenes/deposits/small_iron_ore.tscn" : 1.0,
	"res://scenes/deposits/small_copper_ore.tscn" : 0.9,
	"res://scenes/deposits/large_copper_ore.tscn" : 0.1,
	"res://scenes/deposits/small_coal_deposit.tscn" : 0.6,
}
var resource_count:=20 # per chunk
var resource_list = []
var resource_weights = []


var nav_region := NavigationRegion3D.new()

var _chunks_to_generate:int=0


func _ready() -> void:
	priority = 11
	chunk_size = Vector2i(chunk_side_length, chunk_side_length)

	mutex = Mutex.new()
	semaphore = Semaphore.new()
	thread = Thread.new()
	
	for feature_path in features.keys():
		feature_list.append(load(feature_path))
	feature_weights = features.values()

	for resource_path in resources.keys():
		resource_list.append(load(resource_path))
	resource_weights = resources.values()
	
	Global.world_director = self
	nav_region.navigation_mesh = nav_mesh
	add_child(nav_region)

func run()->void:
	print('Running terrain generator')
	height_noise.seed = Global.terrain_seed
	height_noise.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
	
	_chunk_bounds = MeshInstance3D.new()
	_chunk_bounds.mesh = BoxMesh.new()
	_chunk_bounds.mesh.size = Vector3(chunk_side_length, 100,chunk_side_length)
	_chunk_bounds.set_surface_override_material(0,preload("res://assets/materials/chunk_boundary.tres"))
	_chunk_bounds.mesh.flip_faces = true
	add_child(_chunk_bounds)
	_chunk_bounds.hide()
	render_chunks(Vector2i(0,0), world_radius)
	
	var ground_plane := StaticBody3D.new()
	var ground_shape:= CollisionShape3D.new()
	ground_shape.shape = BoxShape3D.new()
	ground_shape.shape.size = Vector3(500,10,500)
	ground_shape.position.y = -5
	ground_plane.add_child(ground_shape)
	nav_region.add_child(ground_plane)
	Global.world_ground_rid = ground_plane.get_rid()
	
	await finished_rendering_chunks

func _exit_tree() -> void:
	thread.wait_to_finish()

func _process(_delta:float)->void:
	if not thread.is_alive() and chunk_queue.size() > 0:
		if thread.is_started():
			thread.wait_to_finish()
		var chunk = chunk_queue.pop_front()
		var idx = Global.chunk_coord_to_chunk_idx(chunk)
		thread.start(_thread_generate_chunk.bind(chunk,idx))

	if Global.player.node:
		var new_player_chunk_position = Vector2i(round(Global.player.node.global_position.x / chunk_size.x), round(Global.player.node.global_position.z / chunk_size.y))
		if player_chunk_position != new_player_chunk_position:
			player_chunk_position = new_player_chunk_position
			print('Moved into ', player_chunk_position)
			#render_chunks(player_chunk_position)
			_chunk_bounds.global_position = Vector3(new_player_chunk_position.x * chunk_side_length, 0, new_player_chunk_position.y * chunk_side_length)

func queue_generate_chunk(chunk:Vector2i):
	chunk_queue.append(chunk)

func _thread_generate_chunk(coords:Vector2i, idx:int):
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
		vertex.y = height_value * height_scale
		vertices[i] = vertex
	
	mesh_data[Mesh.ARRAY_VERTEX] = vertices
	
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	var st = SurfaceTool.new()
	st.create_from(array_mesh,0)
	st.generate_normals()
	var chunk_mesh = st.commit()
	
	var chunk = Chunk.new()
	chunk.idx = idx
	chunk.coordinates = coords
	chunk.mesh = chunk_mesh
	#chunk.call_deferred("create_convex_collision",false)
	chunk.current_state = Chunk.STATE.LOADED
	
	# generate chunk features
	for i in range(feature_count):
		seed(Global.terrain_seed + (idx+1) * i)
		var feature = feature_list[rng.rand_weighted(feature_weights)].instantiate()
		chunk.call_deferred("add_child",feature)
		seed(Global.terrain_seed + (idx+1) * i)
		var pos_x = int(randi_range(-chunk_side_length,chunk_side_length)/2.0)
		seed(Global.terrain_seed - (idx+1) * i)
		var pos_y = int(randi_range(-chunk_side_length,chunk_side_length)/2.0)
		feature.position = Vector3i(pos_x, floori(get_height_at_coordinate(chunk_side_length*coords.x+pos_x, chunk_side_length*coords.y+pos_y)), pos_y )
		seed(Global.terrain_seed - i**2)
		feature.rotation.y = PI/2 * randi_range(-3,3)

	for i in range(resource_count):
		seed(Global.terrain_seed * (idx-1) * i)
		var resource = resource_list[rng.rand_weighted(resource_weights)].instantiate()
		chunk.call_deferred("add_child", resource)
		seed(Global.terrain_seed * (idx-2) * i + feature_count)
		var pos_x = int(randi_range(-chunk_side_length,chunk_side_length)/2.0)
		seed(Global.terrain_seed * (idx-i) * i - feature_count)
		var pos_y = int(randi_range(-chunk_side_length,chunk_side_length)/2.0)
		resource.position = Vector3i(pos_x, floori(get_height_at_coordinate(chunk_side_length*coords.x+pos_x, chunk_side_length*coords.y+pos_y)), pos_y )
		seed(Global.terrain_seed * i**2)
		resource.rotation.y = PI/2 * randi_range(-3,3)
	
	call_deferred('chunk_generation_finished', chunk)

func chunk_generation_finished(chunk:Chunk):
	nav_region.add_child(chunk)
	rendered_chunk.emit()
	_chunks_to_generate -= 1
	#print("%s chunks to go" % _chunks_to_generate)
	if _chunks_to_generate == 0:
		baking_nav_mesh.emit()
		nav_region.bake_navigation_mesh()
		await get_tree().create_timer(1).timeout
		finished_rendering_chunks.emit()


func get_height_at_coordinate(x:float, z:float) -> float:
	var height_value = height_noise.get_noise_2d(x,z)
	return height_value * height_scale

func render_chunks(chunk_coord:Vector2i, load_radius:int = 3):
	var loaded_chunk_count = (2*load_radius + 1)**2
	var new_loaded_chunks:Array[Vector2i] = []
	_chunks_to_generate = (2*load_radius+1)**2
	print('Generating %s chunks' % _chunks_to_generate)
	rendering_chunks.emit(_chunks_to_generate)
	for i in range(loaded_chunk_count):
		var chunk = Global.chunk_idx_to_chunk_coord(i) + chunk_coord
		if chunk not in primed_chunks and chunk not in loaded_chunks:
			queue_generate_chunk(chunk)
		new_loaded_chunks.append(chunk)
	load_chunks.emit(new_loaded_chunks)
	loaded_chunks = new_loaded_chunks
	
	update_chunks.emit()

func _toggle_chunk_boundaries():
	if _chunk_bounds_shown:
		_chunk_bounds.hide()
	else:
		_chunk_bounds.show()
