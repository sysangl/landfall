extends Director
class_name ChunkDirector

signal unload_chunks(coords:Array[Vector2i])
signal prime_chunks(coords:Array[Vector2i])
signal load_chunks(coords:Array[Vector2i])
signal update_chunks

var loaded_chunks:Array[Vector2i] = []
var primed_chunks:Array[Vector2i] = []

var player_chunk_position : Vector2i = Vector2i.ZERO


func _ready() -> void:
	priority = 10
	Global.chunk_director = self
	#Global.connect('player_loaded', _register_player)

func get_chunk(chunk_coord:Vector2i)->Chunk:

	return Chunk.new()

func render_chunks(chunk_coord:Vector2i, load_radius:int = 5, prime_radius:int= 6, unload_radius:int=7):
	var loaded_chunk_count = (2*load_radius + 1)**2
	var primed_chunk_end = (2*prime_radius + 1)**2
	var new_loaded_chunks:Array[Vector2i] = []
	for i in range(loaded_chunk_count):
		var chunk = Global.chunk_idx_to_chunk_coord(i) + chunk_coord
		if chunk not in primed_chunks and chunk not in loaded_chunks:
			Global.world_director.generate_chunk(chunk)
			loaded_chunks.append(chunk)
		
		elif chunk not in loaded_chunks:
			new_loaded_chunks.append(chunk)
			loaded_chunks.append(chunk)
		
	load_chunks.emit(new_loaded_chunks)
	
	var new_primed_chunks:Array[Vector2i] = []
	for i in range(loaded_chunk_count, primed_chunk_end):
		var chunk = Global.chunk_idx_to_chunk_coord(i) + chunk_coord
		if chunk not in primed_chunks:
			new_primed_chunks.append(chunk)
			primed_chunks = new_primed_chunks
		loaded_chunks.erase(chunk)
	prime_chunks.emit(primed_chunks)
	
	#update_chunks.emit()

func register_chunk(chunk:Chunk):
	pass
	chunk.generate_area()
	chunk.connect('player_enter', func(coords): render_chunks(coords))

func _process(delta: float) -> void:
	if Global.player_node:
		var new_player_chunk_position = Vector2i(round(Global.player_node.global_position.x / Global.world_director.chunk_size.x), round(Global.player_node.global_position.z / Global.world_director.chunk_size.y))
		if player_chunk_position != new_player_chunk_position:
			player_chunk_position == new_player_chunk_position
			render_chunks(player_chunk_position)
