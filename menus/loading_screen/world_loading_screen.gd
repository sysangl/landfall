extends Control

@onready var label: Label = $Label
@onready var pbar : ProgressBar = $ProgressBar

var _chunk_target:int = 0

func setup():
	Global.world_director.rendering_chunks.connect(_start_chunk_render)
	Global.world_director.rendered_chunk.connect(_on_chunk_render)
	Global.world_director.baking_nav_mesh.connect(_on_baking_nav_mesh)
	Global.spawn_player.connect(_on_player_spawn)
	
func _start_chunk_render(amount:int):
	_chunk_target = amount
	label.text = "Rendering Chunks"
	pbar.max_value = amount

func _on_chunk_render():
	var chunks = _chunk_target - Global.world_director._chunks_to_generate
	label.text = "Rendering Chunk %s/%s" % [chunks, _chunk_target]
	pbar.value = chunks

func _on_baking_nav_mesh():
	label.text = "Baking Navigation Mesh"

func _on_player_spawn():
	self.queue_free()
