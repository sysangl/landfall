extends MeshInstance3D
class_name Chunk

@warning_ignore("unused_signal")
signal player_enter(coords: Vector2i)

enum STATE {
	UNLOADED,
	PRIMED,
	LOADED
}

var idx : int
var coordinates: Vector2i
var distance_from_player: int
var current_state : STATE = STATE.PRIMED
var new_state: STATE = STATE.UNLOADED

var area: Area3D

var colours = [
	Color.RED,
	Color.ORANGE,
	Color.YELLOW,
	Color.GREEN,
	Color.BLUE,
	Color.PURPLE,
	Color.PINK,
	]

var features = []

func _ready() -> void:
	self.add_to_group('savable_terrain')
	
	Global.chunk_director.connect('update_chunks', _on_update)
	Global.chunk_director.connect('load_chunks', _on_load)
	self.global_position = Vector3(coordinates.x * Global.world_director.chunk_side_length, 0, coordinates.y * Global.world_director.chunk_side_length)

	var label = Label3D.new()
	label.text = "(" + str(coordinates[0]) + "," + str(coordinates[1]) + ")"
	label.font_size = 32
	Global.world_root.add_child(label)
	label.global_position = Vector3(coordinates.x * Global.world_director.chunk_side_length, 5, coordinates.y * Global.world_director.chunk_side_length)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	
	var fog = FogVolume.new()
	fog.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	fog.size = Vector3(Global.world_director.chunk_side_length,20,Global.world_director.chunk_side_length)
	fog.material = preload("res://assets/materials/fog_of_war.tres")
	self.add_child(fog)
	#
	#var sb = StaticBody3D.new()
	#var c = CollisionShape3D.new()
	#var s = Shape3D.new()
	
	
	var material = StandardMaterial3D.new()
	seed(Global.terrain_seed + idx)
	material.albedo_color = Color.DARK_OLIVE_GREEN
	self.set_surface_override_material(0, material)

	
func _on_load(coords:Array[Vector2i]):
	if self.coordinates in coords:
		call_deferred('show')
		new_state = STATE.LOADED
		
func _on_prime(coords:Array[Vector2i]):
	if self.coordinates in coords:
		call_deferred('hide')
		new_state = STATE.PRIMED

func _on_update():
	if new_state == STATE.UNLOADED:
		self.queue_free()
	current_state = new_state
	new_state = STATE.UNLOADED
