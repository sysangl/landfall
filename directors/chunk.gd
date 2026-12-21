extends Director
class_name ChunkDirector

signal load_chunks(coords:Array[Vector2i])
signal update_chunks

var loaded_chunks:Array[Vector2i] = []
var primed_chunks:Array[Vector2i] = []

var player_chunk_position : Vector2i = Vector2i.ZERO

var _chunk_bounds_shown:= false
var _chunk_bounds:MeshInstance3D


func _ready() -> void:
	priority = 10
	Global.chunk_director = self
	#Global.connect('player_loaded', _register_player)

func run():
	_chunk_bounds = MeshInstance3D.new()
	_chunk_bounds.mesh = BoxMesh.new()
	_chunk_bounds.mesh.size = Vector3(Global.world_director.chunk_side_length, 100,Global.world_director.chunk_side_length)
	_chunk_bounds.set_surface_override_material(0,preload("res://assets/materials/chunk_boundary.tres"))
	_chunk_bounds.mesh.flip_faces = true
	add_child(_chunk_bounds)
	_chunk_bounds.hide()
	render_chunks(Vector2i(0,0), 1)

func render_chunks(chunk_coord:Vector2i, load_radius:int = 3):
	var loaded_chunk_count = (2*load_radius + 1)**2
	var new_loaded_chunks:Array[Vector2i] = []
	for i in range(loaded_chunk_count):
		var chunk = Global.chunk_idx_to_chunk_coord(i) + chunk_coord
		if chunk not in primed_chunks and chunk not in loaded_chunks:
			Global.world_director.queue_generate_chunk(chunk)
		new_loaded_chunks.append(chunk)
	load_chunks.emit(new_loaded_chunks)
	loaded_chunks = new_loaded_chunks
	
	update_chunks.emit()

func _process(_delta: float) -> void:
	if Global.player_node:
		var new_player_chunk_position = Vector2i(round(Global.player_node.global_position.x / Global.world_director.chunk_size.x), round(Global.player_node.global_position.z / Global.world_director.chunk_size.y))
		if player_chunk_position != new_player_chunk_position:
			player_chunk_position = new_player_chunk_position
			print('Moved into ', player_chunk_position)
			#render_chunks(player_chunk_position)
			_chunk_bounds.global_position = Vector3(new_player_chunk_position.x * Global.world_director.chunk_side_length, 0, new_player_chunk_position.y * Global.world_director.chunk_side_length)
			
func _toggle_chunk_boundaries():
	if _chunk_bounds_shown:
		_chunk_bounds.hide()
	else:
		_chunk_bounds.show()
