extends Node

## Game vars
var current_stage:int = 0

class directors:
	var active = []
	var inactive = []
	var periodic = []
	var event = []

var objectives_target:int = -1
var objectives_current:int = 0



## Player vars
var player_node: Player


## World Vars
var world_root: Node3D
var world_director: WorldDirector


## 
