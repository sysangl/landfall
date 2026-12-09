extends MeshInstance3D
class_name Chunk

signal player_enter(coords: Vector2i)

enum STATE {
	UNLOADED,
	PRIMED,
	LOADED
}

var id : int
var coordinates: Vector2i
var distance_from_player: int
var current_state : STATE = STATE.PRIMED
var new_state: STATE = STATE.UNLOADED

var area: Area3D

func _ready() -> void:
	Global.chunk_director.connect('update_chunks', _on_update)
	Global.chunk_director.connect('load_chunks', _on_load)

	
func _on_load(coords:Array[Vector2i]):
	if self.coordinates in coords:
		self.show()
		new_state = STATE.LOADED
		
func _on_prime(coords:Array[Vector2i]):
	if self.coordinates in coords:
		self.hide()
		new_state = STATE.PRIMED

func _on_update():
	if new_state == STATE.UNLOADED:
		self.queue_free()
	current_state = new_state
	new_state = STATE.UNLOADED
