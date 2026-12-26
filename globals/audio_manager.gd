extends Node

var buses = ['Master', 'SFX', 'Music', 'UI']

var _music_player: AudioStreamPlayer
var _music_player_1 := AudioStreamPlayer.new()
var _music_player_2 := AudioStreamPlayer.new()

var _sfx_pool_size : int = 5
var _sfx_pool : Array[AudioStreamPlayer]

var _ui_pool_size : int = 3
var _ui_pool : Array[AudioStreamPlayer]

var _volumes = {
	'Master':1.0,
	'SFX':1.0,
	'Music':1.0,
	'UI':1.0
}

var _default_music_db := 0.0
var _mute_db:= -80.0
var fade_time := 2.0

func _ready() -> void:

	get_tree().node_added.connect(_on_node_added)
	for i in _sfx_pool_size:
		var p = AudioStreamPlayer.new()
		p.bus = 'SFX'
		_sfx_pool.append(p)
		add_child(p)
	
	for i in _ui_pool_size:
		var p = AudioStreamPlayer.new()
		p.bus = 'UI'
		_ui_pool.append(p)
		add_child(p)
	
	_music_player_1.bus = 'Music'
	_music_player_2.bus = 'Music'
	_music_player = _music_player_1
	add_child(_music_player_1)
	add_child(_music_player_2)
	
	_load_settings()

func play_sfx(stream: AudioStream):
	if stream == null:
		return
	var p = _get_free_sfx_player()
	p.stream = stream
	p.play()

func play_ui_sfx(stream: AudioStream):
	if stream == null:
		return
	var p = _get_free_ui_player()
	p.stream = stream
	p.play()
	
func play_music(stream: AudioStream, fade:bool=true):
	if fade:
		var fade_out_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		fade_out_tween.tween_property(_music_player, "volume_db", _mute_db, fade_time)
		_music_player = _music_player_1 if _music_player == _music_player_2 else _music_player_2
		_music_player.volume_db = _mute_db
	else:
		_music_player.volume_db = _default_music_db
	_music_player.stream = stream
	_music_player.play()
	
	if fade:
		var fade_in_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
		fade_in_tween.tween_property(_music_player,"volume_db", _default_music_db, fade_time)
	


func _get_free_sfx_player():
	for p in _sfx_pool:
		if not p.playing:
			return p
	var new_p := AudioStreamPlayer.new()
	_sfx_pool.append(new_p)
	add_child(new_p)
	return new_p
	
func _get_free_ui_player():
	for p in _ui_pool:
		if not p.playing:
			return p
	var new_p := AudioStreamPlayer.new()
	_ui_pool.append(new_p)
	add_child(new_p)
	return new_p

func get_volume(bus:String)->float:
	return _volumes.get(bus, -1.0)

func set_volume(bus:String, volume:float):
	_volumes.set(bus, volume)
	_apply_volume(bus)
	print('%s volume set to %s' % [bus, volume])

func _apply_volume(bus:String):
	var bus_idx = AudioServer.get_bus_index(bus)
	if bus_idx < 0:
		return
	AudioServer.set_bus_volume_linear(bus_idx, get_volume(bus))

func _load_settings():
	for bus in Settings.config.get_section_keys("Audio"):
		var volume = Settings.config.get_value("Audio", bus, 1.0)
		set_volume(bus, volume)

func _update_settings():
	for bus in _volumes.keys():
		Settings.config.set_value("Audio", bus, _volumes[bus])

func _on_node_added(node:Node)->void:
	if not (node is BaseButton or node is Slider) or node.has_meta('_ui_sounds'):
		return
	node.set_meta('_ui_sounds', true)
	node.mouse_entered.connect(_on_mouse_entered.bind(node))
	node.focus_entered.connect(_on_focus_entered.bind(node))
	node.gui_input.connect(_on_gui_input.bind(node))
	if node is Slider:
		node.value_changed.connect(_on_value_changed.bind(node))
	else:
		node.pressed.connect(_on_pressed.bind(node))
		
func _on_mouse_entered(_node:Node)->void:
	pass
		
func _on_focus_entered(_node:Node)->void:
	pass

func _on_gui_input(_mbtn, _node:Node)->void:
	pass
	
func _on_value_changed(_value,_node:Node)->void:
	pass
func _on_pressed(_node:Node)->void:
	play_ui_sfx(preload("res://assets/audio/ui/Toom Click.wav"))
