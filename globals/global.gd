extends Node

## Game vars
var current_stage:int = 0

var directors: Directors
var objectives_target:int = -1
var objectives_current:int = 0



## Player vars
var player_node: Player


## World Vars
var terrain_seed :int = "testing".hash()
var structure_seed = 0
var world_root: Node3D
var world_director: WorldDirector
var chunk_director: ChunkDirector


## Functions

func chunk_idx_to_chunk_coord(idx:int)->Vector2i:
	if idx == 0:
		return Vector2i.ZERO
		
	var ring_idx:int = ceili((sqrt(idx+1)-1)/2)

	var max_idx:int = (2*ring_idx+1)**2 - 1
	var offset:int = max_idx - idx
	var side:int = floori(offset / (2*ring_idx))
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

func global_to_chunk_coord(coord:Vector3)->Vector2i:
	var cx = int(coord.x / Global.world_director.chunk_side_length)
	var cy = int(coord.z / Global.world_director.chunk_side_length)
	return Vector2i(cx,cy)
	
