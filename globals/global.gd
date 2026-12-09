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


## 
