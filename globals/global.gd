extends Node

var is_in_game = false
var open_menus = []
var is_menu_open:
	get():return !open_menus.is_empty()

var main_root : Node

## Game vars
var game_root: GameRoot
var current_stage:int = 0

@warning_ignore("unused_signal")
signal directors_loaded
var directors: Directors
var objectives_director: ObjectivesDirector
var objectives_target:int = -1
var objectives_current:int = 0
var environment_director: EnvironmentDirector
var enemy_wave_director:EnemyWavesDirector

enum ViewModes {
	NORMAL,
	BUILD,
	GUI,
	MAP,
	EXTERNAL_UI
}
var previous_view_mode: ViewModes = ViewModes.EXTERNAL_UI
var view_mode: ViewModes = ViewModes.EXTERNAL_UI

signal view_mode_updated(mode: ViewModes)

var previous_mouse_mode : Input.MouseMode
func update_view_mode(mode: ViewModes):
	previous_view_mode = view_mode
	view_mode = mode
	view_mode_updated.emit(mode)

func exit_game():
	player.node.queue_free()
	player.node = null
	world_root.queue_free()
	world_root = null
	game_root.queue_free()
	game_root = null

## Player vars
@warning_ignore("unused_signal")
signal spawn_player
@warning_ignore("unused_signal")
signal player_loaded
var player:PlayerData
var player_base_position : Vector3 = Vector3.ZERO

## World Vars
var terrain_seed :int = randi()
var structure_seed = 0
var world_root: Node3D
var world_director: ThreadedWorldDirector
var chunk_director: ChunkDirector
var world_ground_rid:RID

## Production
var production_director: ProductionDirector

## Gameplay
enum FACTIONS {
	PLAYER,
	ENEMY_FACTION_1,
	ENEMY_FACTION_2
}

## Functions

func chunk_idx_to_chunk_coord(idx:int)->Vector2i:
	if idx == 0:
		return Vector2i.ZERO
		
	var ring_idx:int = ceili((sqrt(idx+1)-1)/2)

	var max_idx:int = (2*ring_idx+1)**2 - 1
	var offset:int = max_idx - idx
	var side:int = floori(offset / (2.0*ring_idx))
	var pos:int = offset % (2 * ring_idx)

	var cx:int
	var cy:int

	if side == 0:
		cx = ring_idx - pos
		cy = -ring_idx
	elif side == 1:
		cx = -ring_idx
		cy = -ring_idx + pos
	elif side == 2:
		cx = -ring_idx + pos
		cy = ring_idx
	else:
		cx = ring_idx
		cy = ring_idx - pos
	
	return Vector2i(cx,cy)

func chunk_coord_to_chunk_idx(coord:Vector2i):
	if coord == Vector2i.ZERO:
		return 0
	
	var ring_idx: int = max(abs(coord.x),abs(coord.y))
	var side:int
	var pos: int
	
	if coord.y == -ring_idx:
		side = 0
		pos = ring_idx -coord.x
	elif coord.x == -ring_idx:
		side = 1
		pos = coord.y + ring_idx
	elif coord.y == ring_idx:
		side = 2
		pos = coord.y + ring_idx
	else:
		side = 3
		pos = ring_idx -coord.y
	
	var max_idx:int = (2*ring_idx + 1)**2 - 1
	var offset:int = side * (2*ring_idx) + pos
	
	return max_idx - offset

func global_to_chunk_coord(coord:Vector3)->Vector2i:
	var cx = int(coord.x / Global.world_director.chunk_side_length)
	var cy = int(coord.z / Global.world_director.chunk_side_length)
	return Vector2i(cx,cy)
	

func get_selected_coords():
	if get_viewport().gui_get_hovered_control() or not player.node:
		return null
	
	var mouse_pos: Vector2
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_pos = GlobalInput._previous_mouse_position
	else:
		mouse_pos = get_viewport().get_mouse_position()
	var from = player.node._camera.project_ray_origin(mouse_pos)
	var to = from + player.node._camera.project_ray_normal(mouse_pos) * 1000
	
	var space_state = player.node.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to,1)
	var collision = space_state.intersect_ray(query)
	if collision:
		var cx = int(collision.position.x-0.5)
		var cz = int(collision.position.z-0.5)
		return Vector3i(cx, 0, cz)
	else:
		return null
	
func get_selected_world_coords():
	if get_viewport().gui_get_hovered_control() or not player.node:
		return null
	
	var mouse_pos: Vector2
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_pos = GlobalInput._previous_mouse_position
	else:
		mouse_pos = get_viewport().get_mouse_position()
	var from = player.node._camera.project_ray_origin(mouse_pos)
	var to = from + player.node._camera.project_ray_normal(mouse_pos) * 1000
	
	var space_state = player.node.get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to,1)
	var collision = space_state.intersect_ray(query)
	if collision:
		#var cx = snappedi(collision.position.x,1)
		#var cz = snappedi(collision.position.z,1)
		return collision.position
	else:
		return null


func get_selected_collider(ignore:Array[RID]=[]):
	if get_viewport().gui_get_hovered_control() or not player.node:
		return null
	
	var mouse_pos: Vector2
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_pos = GlobalInput._previous_mouse_position
	else:
		mouse_pos = get_viewport().get_mouse_position()
	var from = player.node._camera.project_ray_origin(mouse_pos)
	var to = from + player.node._camera.project_ray_normal(mouse_pos) * 1000
	
	var space_state = player.node.get_world_3d().direct_space_state
	ignore.append(world_ground_rid)
	var query = PhysicsRayQueryParameters3D.create(from, to, 0xFFFFFFFF, ignore)
	var collision = space_state.intersect_ray(query)
	if collision:
		#var cx = snappedi(collision.position.x,1)
		#var cz = snappedi(collision.position.z,1)
		return collision.collider
	else:
		return null

func get_nearest_node_in_group(group:StringName, position:Vector3):
	var nodes = get_tree().get_nodes_in_group(group)
	nodes.sort_custom( func(a,b): return a.global_position.distance_to_squared(position)<b.global_position.distance_to_squared(position) )
	return nodes[0]


func pause_game():
	pass
	#Global.game_root.process_mode = Node.PROCESS_MODE_PAUSABLE
