extends TextureRect

var world_director : WorldDirector = WorldDirector.new()

func _ready() -> void:
	await world_director.generate_maps()
	var biomeimage = world_director.biome_map.get_image(1000,1000)
	self.texture = ImageTexture.new().create_from_image(biomeimage)
	
	
	
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
