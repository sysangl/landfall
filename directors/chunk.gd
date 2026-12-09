extends Director
class_name ChunkDirector

signal unload_chunks
signal prime_chunks
signal load_chunks
signal update_chunks

func _ready() -> void:
	priority = 10

func get_chunk(chunk_coord:Vector2i)->Chunk:

	return Chunk.new()

func render_chunks(chunk_coord:Vector2i, load_radius:int = 5, prime_radius:int= 6, unload_radius:int=7):
	var loaded_chunk_count = (2*load_radius + 1)**2
	var primed_chunk_end = (2*prime_radius + 1)**2
	for i in range(loaded_chunk_count, primed_chunk_end):
		var chunk = Global.chunk_idx_to_chunk_coord(i) + chunk_coord
	for i in range(loaded_chunk_count, primed_chunk_end):
		var chunk = Global.chunk_idx_to_chunk_coord(i) + chunk_coord
	
	update_chunks.emit()
