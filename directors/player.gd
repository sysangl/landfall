extends Director
## Manages the player, such spawns and inventory, etc.
class_name PlayerDirector

var ignore_spawn_checks: bool =true
var starter_base = load("res://structures/nexus/nexus_starter.tscn")

var _spawn_coordinates: Vector3

func _ready() -> void:
	priority = 8
	Global.spawn_player.connect(spawn_player)
	Global.player = PlayerData.new()
	Global.player.inventory = Inventory.new(6,40)
func _exit_tree() -> void:
	Global.spawn_player.disconnect(spawn_player)

func run():
	print('Finding spawn coordinates')
	var collision_ray = RayCast3D.new()
	var spawn_coordinates
	collision_ray.collision_mask = 1
	Global.world_director.add_child(collision_ray)
	while true:
		spawn_coordinates = Vector3(randi_range(-100,-100),0.0,randi_range(-100, 100))
		#spawn_coordinates.y = Global.world_director.get_height_at_coordinate(spawn_coordinates.x, spawn_coordinates.z)
		collision_ray.position = spawn_coordinates
		collision_ray.position.y += 10.0
		collision_ray.target_position = Vector3(0,-10,0)
		print('Attempting spawn ', spawn_coordinates)
		collision_ray.force_raycast_update()
		collision_ray.force_update_transform()
		if collision_ray.is_colliding() or ignore_spawn_checks:
			break
		await get_tree().create_timer(0.5).timeout
	
	Global.player_base_position = spawn_coordinates
	_spawn_coordinates = spawn_coordinates
	
func spawn_player():	
	print('spawning player %s' % get_instance_id())
	var sb = starter_base.instantiate()
	Global.world_root.add_child(sb)
	sb.global_position= _spawn_coordinates
	
	var player = load("res://entities/player/player.tscn").instantiate()
	Global.world_root.add_child(player)
	var p_spawn_x = randi_range(4,6)*[-1,1].pick_random()
	var p_spawn_z = randi_range(4,6)*[-1,1].pick_random()
	var p_spawn_y = Global.world_director.get_height_at_coordinate(p_spawn_x, p_spawn_z) + 10
	player.global_position = _spawn_coordinates + Vector3(p_spawn_x, p_spawn_y ,p_spawn_z)
	Global.player.node = player
