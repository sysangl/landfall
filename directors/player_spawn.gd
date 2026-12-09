extends Director
## Spawns the Player and starting Structures
class_name PlayerSpawnDirector

var ignore_spawn_checks: bool =true

func _ready() -> void:
	priority = 8

func run():
	print('Finding spawn coordinates')
	var collision_ray = RayCast3D.new()
	var world_size = Global.world_director.world_size
	var spawn_coordinates
	collision_ray.collision_mask = 1
	Global.world_director.add_child(collision_ray)
	while true:
		spawn_coordinates = Vector3(randi_range(-world_size.x/2,world_size.x/2),0.0,randi_range(-world_size.y/2, world_size.y/2))
		spawn_coordinates.y = Global.world_director.get_height_at_coordinate(spawn_coordinates.x, spawn_coordinates.z) + 20
		collision_ray.position = spawn_coordinates
		collision_ray.position.y += 10.0
		collision_ray.target_position = Vector3(0,-10,0)
		print('Attempting spawn ', spawn_coordinates)
		collision_ray.force_raycast_update()
		collision_ray.force_update_transform()
		if collision_ray.is_colliding() or ignore_spawn_checks:
			break
		await get_tree().create_timer(0.5).timeout
	
	
	print('Spawning player at ', spawn_coordinates)
	
	var spawn_chunk = Global.global_to_chunk_coord(spawn_coordinates)
	
	Global.chunk_director.render_chunks(spawn_chunk,2,3,4)
	
	print('Player spawn chunk ', spawn_chunk)
	
	var player = load("res://entities/player/player.tscn").instantiate()
	Global.world_root.add_child(player)
	player.global_position = spawn_coordinates
