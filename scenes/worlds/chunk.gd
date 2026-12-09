extends MeshInstance3D
class_name Chunk

enum STATE {
	UNLOADED,
	HIDDEN,
	LOADED
}

var id : int
var coordinates: Vector2i
var distance_from_player: int

func unload_chunk():
	pass

func hide_chunk():
	pass

func load_chunk():
	pass
