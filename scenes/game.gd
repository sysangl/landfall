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
	LimboConsole.register_command(_change_insta_build, "cheats instant_build", "Bypass the build time")
	LimboConsole.add_argument_autocomplete_source("cheats instant_build", 0,
		func(): return ['toggle','on','off']
	)

	LimboConsole.register_command(_change_build_reqs, "cheats no_build_requirements", "Bypass the build material requirements")
	LimboConsole.add_argument_autocomplete_source("cheats no_build_requirements", 0,
		func(): return ['toggle','on','off']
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

func _change_insta_build(option:String):
	match option:
		'toggle':
			Settings.instant_build = !Settings.instant_build
		'on':
			Settings.instant_build = true
		'off':
			Settings.instant_build = true
		_:
			LimboConsole.error("[cheats instant_build] %s is not a valid option" % option)
			return
	LimboConsole.print_line("[cheats instant_build] set to %s" % Settings.instant_build)


func _change_build_reqs(option:String):
	match option:
		'toggle':
			Settings.no_build_reqs = !Settings.no_build_reqs
		'on':
			Settings.no_build_reqs = true
		'off':
			Settings.no_build_reqs = true
		_:
			LimboConsole.error("[cheats no_build_requirements] %s is not a valid option" % option)
			return
	LimboConsole.print_line("[cheats no_build_requirements] set to %s" % Settings.no_build_reqs)
