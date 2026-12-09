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

func render_chunks(chunk_coord:Vector2i, load_radius:int = 4, prime_radius:int= 5, unload_radius:int=6):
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

var player_spawn = true

func _process(delta: float) -> void:
	if Global.player_node:
		var new_player_chunk_position = Vector2i(round(Global.player_node.global_position.x / Global.world_director.chunk_size.x), round(Global.player_node.global_position.z / Global.world_director.chunk_size.y))
		if player_chunk_position != new_player_chunk_position and not player_spawn:
			player_spawn = false
			player_chunk_position = new_player_chunk_position
			print('Moved into ', player_chunk_position)
			render_chunks(player_chunk_position)
