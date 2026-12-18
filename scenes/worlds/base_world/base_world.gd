extends Node3D


func _ready() -> void:
	Global.world_root = self
	print('initialising Directors')
	$Directors.initialise()
	Global.world_ground_rid = $World.get_rid()
	AudioManager.play_music(load("res://assets/audio/bgm/Sacred.mp3"))



	LimboConsole.register_command( _give_player_item, "give", "Give the player a resource")
	var resource_list := ResourceRegistry.list_resources()
	#var resource_ids = []
	#for resource in resource_list:
		#resource_ids.append(str(resource.id))
	LimboConsole.add_argument_autocomplete_source("give", 0,
		func(): return resource_list.map(func(resource):return resource.id)
	)

func _give_player_item(resource_id:String, amount:int):
	if Global.player_node:
		var r = ResourceRegistry.get_resource(resource_id)
		if r:
			var left = Global.player_node.inventory.add_resource(r, int(amount))
			if left>0:
				LimboConsole.print_line("[give] Player [%s %s]. Failed to give %s" % [r.name, amount, left])
			else:
				LimboConsole.print_line("[give] Player [%s %s]." % [r.name, amount])
			
		else:
			LimboConsole.error('[give] %s does not exist'%resource_id)
	else:
		LimboConsole.error('[give] not in game, cannot give')
