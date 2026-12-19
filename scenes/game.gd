extends Node3D

func _ready() -> void:
	Global.directors_loaded.connect(func(): Global.spawn_player.emit())
	print('initialising Directors')
	$Directors.initialise()

	AudioManager.play_music(load("res://assets/audio/bgm/Sacred.mp3"))

	LimboConsole.register_command( _give_player_item, "give", "Give the player a resource")
	var resource_list := ResourceRegistry.list_resources()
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
		
func _exit_tree() -> void:
	LimboConsole.unregister_command("give")
