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
var new_state: STATE

var area: Area3D

func _ready() -> void:
	Global.chunk_director.connect('update_chunks', _on_update)
	Global.chunk_director.connect('load_chunks', _on_load)


func generate_area()->Area3D:
	var area := Area3D.new()
	var collision_shape := CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	var side_length = Global.world_director.chunk_side_length
	shape.size = Vector3(side_length, Global.world_director.height_scale*2, side_length)
	#shape.position.y = -Global.world_director.height_scale
	collision_shape.shape = shape
	
	area.collision_mask = 2**1
	area.add_child(collision_shape)
	add_child(area)
	self.area = area
	area.connect('body_entered', _on_body_enter)
	return area
	
func _on_body_enter(body):
	return
	if body == Global.player_node:
		print('Moved into ', coordinates)
		player_enter.emit(self.coordinates)
func _on_load(coords:Array[Vector2i]):
	if self.coordinates in coords:
		self.show()
		new_state = STATE.LOADED
		
func _on_prime(coords:Array[Vector2i]):
	if self.coordinates in coords:
		self.hide()
		new_state = STATE.PRIMED
		
func _on_unload(coords:Array[Vector2i]):
	if self.coordinates in coords:
		self.hide()
		self.queue_free()
		

func _on_update():
	if new_state == STATE.UNLOADED:
		self.queue_free()
	current_state = new_state
	new_state == STATE.UNLOADED

func unload_chunk():
	pass

func hide_chunk():
	pass

func load_chunk():
	pass
