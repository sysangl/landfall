extends MeshInstance3D
class_name Chunk

enum STATE {
	PRIMED,
	LOADED
}

var id : int
var coordinates: Vector2i
var distance_from_player: int
var current_state : STATE = STATE.PRIMED
var new_state: STATE

func _ready() -> void:
	Global.chunk_director.connect('update_chunks', _on_update)

func _on_update():
	if not new_state:
		self.queue_free()
	current_state = new_state
	if new_state == STATE.PRIMED:
		self.hide()
	elif new_state == STATE.LOADED:
		self.show()

func unload_chunk():
	pass

func hide_chunk():
	pass

func load_chunk():
	pass
