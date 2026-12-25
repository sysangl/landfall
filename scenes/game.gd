extends Node3D
class_name GameRoot

@export var loading_screen:PackedScene
@export var directors : Directors

func _ready() -> void:
	Global.game_root = self
	Global.directors_loaded.connect(_on_directors_loaded)
	print('initialising Directors')
	
	var ls = loading_screen.instantiate()
	add_child(ls)
	ls.setup()
	directors.initialise()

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
	
	LimboConsole.register_command(_fog_of_war, "cheats fog_of_war", "Toggle the fog of war")
	LimboConsole.add_argument_autocomplete_source("cheats fog_of_war", 0,
		func(): return ['toggle','on','off']
	)
	
	LimboConsole.register_command(_chunk_boundaries, "debug toggle_chunk_boundaries")

	LimboConsole.register_command(_spawn_entity, "spawn")
	var entity_list := EnemyRegistry.list_enemies()
	LimboConsole.add_argument_autocomplete_source("spawn", 0,
		func(): return entity_list.map(func(entity):return entity.id)
	)

func _on_directors_loaded():
	Global.spawn_player.emit()

func _give_player_item(resource_id:String, amount:int):
	if Global.player.node:
		var r = ResourceRegistry.get_resource(resource_id)
		if r:
			var left = Global.player.inventory.add_resource(r, int(amount))
			if left>0:
				LimboConsole.print_line("[give] Player [%s %s]. Failed to give %s" % [r.name, amount, left])
			else:
				LimboConsole.print_line("[give] Player [%s %s]." % [r.name, amount])
			
		else:
			LimboConsole.error('[give] %s does not exist'%resource_id)
	else:
		LimboConsole.error('[give] not in game, cannot give')

func _spawn_entity(enemy_id:String, x:int, y:int, z:int):
	var enemy_data :EnemyData= EnemyRegistry.get_enemy(enemy_id)
	if !enemy_data:
		LimboConsole.error("[spawn] %s is not a valid enemy id" % enemy_id)
	var e:Enemy=enemy_data.scene.instantiate()
	Global.world_root.add_child(e)
	e.global_position = Vector3(x,y,z)
	LimboConsole.print_line("[spawn] spawned %s at (%s,%s,%s)" % [enemy_id,x,y,z])

func _change_insta_build(option:String):
	match option:
		'toggle':
			Settings.instant_build = !Settings.instant_build
		'on':
			Settings.instant_build = true
		'off':
			Settings.instant_build = false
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
			Settings.no_build_reqs = false
		_:
			LimboConsole.error("[cheats no_build_requirements] %s is not a valid option" % option)
			return
	LimboConsole.print_line("[cheats no_build_requirements] set to %s" % Settings.no_build_reqs)

func _fog_of_war(option:String):
	if !Global.environment_director:
		LimboConsole.print_line("[cheats fog_of_war] not in game")
		
	match option:
		'toggle':
			Global.environment_director.wenvironment.environment.volumetric_fog_enabled =  !Global.environment_director.wenvironment.environment.volumetric_fog_enabled
		'on':
			Global.environment_director.wenvironment.environment.volumetric_fog_enabled =  true
		'off':
			Global.environment_director.wenvironment.environment.volumetric_fog_enabled =  false
		_:
			LimboConsole.error("[cheats fog_of_war] %s is not a valid option" % option)
			return
	LimboConsole.print_line("[cheats fog_of_war] set to %s" % Global.environment_director.wenvironment.environment.volumetric_fog_enabled)

func _chunk_boundaries():
	# chunk_director
	Global.world_director._toggle_chunk_boundaries()
	LimboConsole.print_line("[debug toggle_chunk_boundaries] toggled")

func _exit_tree() -> void:
	Global.directors_loaded.disconnect(_on_directors_loaded)
	LimboConsole.unregister_command("give")
	LimboConsole.unregister_command("cheats instant_build")
	LimboConsole.unregister_command("cheats no_build_requirements")
	LimboConsole.unregister_command("cheats fog_of_war")
	LimboConsole.unregister_command("debug toggle_chunk_boundaries")
	LimboConsole.unregister_command("spawn")
