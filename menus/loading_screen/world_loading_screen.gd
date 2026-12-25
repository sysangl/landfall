extends Control

@onready var dlabel : Label = $DirectorsLabel
@onready var plabel: Label = $ProgressLabel
@onready var dpbar: ProgressBar = $Directors
@onready var pbar : ProgressBar = $Progress

var _chunk_target:int = 0

func setup():
	dpbar.max_value = Global.game_root.directors.director_list.size()
	dpbar.value = 0
	Global.game_root.directors.loading_director.connect(_on_director_load)
	Global.world_director.rendering_chunks.connect(_start_chunk_render)
	Global.world_director.rendered_chunk.connect(_on_chunk_render)
	Global.world_director.baking_nav_mesh.connect(_on_baking_nav_mesh)
	Global.spawn_player.connect(_on_player_spawn)

func _on_director_load(director:Director):
	dlabel.text = "Loading %s" % director.name
	plabel.text = ''
	dpbar.value += 1
	pbar.value = 0

func _start_chunk_render(amount:int):
	_chunk_target = amount
	plabel.text = "Generating %s Chunks" % amount
	pbar.max_value = amount

func _on_chunk_render():
	var chunks = _chunk_target - Global.world_director._chunks_to_generate
	plabel.text = "Generating Chunk %s/%s" % [chunks+1, _chunk_target]
	pbar.value = chunks

func _on_baking_nav_mesh():
	plabel.text = "Baking Navigation Mesh"

func _on_player_spawn():
	self.queue_free()
