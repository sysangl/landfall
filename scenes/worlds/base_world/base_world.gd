extends Node3D


func _ready() -> void:
	Global.world_root = self
	print('initialising Directors')
	$Directors.initialise()
	Global.world_ground_rid = $World.get_rid()
	AudioManager.play_music(load("res://assets/audio/bgm/Sacred.mp3"))



	Console.add_command('give', _give_player_item, ['resource_id', 'amount'], 2)
	var resource_list := ResourceRegistry.list_resources()
	var resource_ids = []
	for resource in resource_list:
		resource_ids.append(str(resource.id))
	Console.add_command_autocomplete_list('give', resource_ids, 1)


func _give_player_item(resource_id:String, amount:int):
	if Global.player_node:
		var r = ResourceRegistry.get_resource(resource_id)
		if r:
			var left = Global.player_node.inventory.add_resource(r, int(amount))
			if left>0:
				Console.print_line("[give] Player [%s %s]. Failed to give %s" % [r.name, amount, left])
			else:
				Console.print_line("[give] Player [%s %s]." % [r.name, amount])
			
		else:
			Console.print_error('[give] %s does not exist'%resource_id)
	else:
		Console.print_error('[give] not in game, cannot give')
