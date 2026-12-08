extends Director
class_name PlayerSpawnDirector

func _ready() -> void:
	priority = 8

func run():
	print('Finding spawn coordinates')
	var world_size = Global.world_director.world_size
	var spawn_coordinates = Vector3(randi_range(0,world_size.x),0.0,randi_range(0, world_size.y))
	spawn_coordinates.y = Global.world_director.get_height_at_coordinate(spawn_coordinates.x, spawn_coordinates.z) + 1.0
	print('Spawning player at', spawn_coordinates)
	
	var player = load("res://entities/player/player.tscn").instantiate()
	Global.world_root.add_child(player)
	player.global_position = spawn_coordinates
