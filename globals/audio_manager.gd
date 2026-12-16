extends Node

var buses = ['Master', 'SFX', 'Music']

var _music_player:= AudioStreamPlayer.new()

var _sfx_pool_size : int = 5
var _sfx_pool : Array[AudioStreamPlayer]

var _volumes = {
	'Master':1.0,
	'SFX':1.0,
	'Music':1.0
}

func _ready() -> void:
	for i in _sfx_pool_size:
		var p = AudioStreamPlayer.new()
		p.bus = 'SFX'
		_sfx_pool.append(p)
		add_child(p)
	
	_music_player.bus = 'Music'
	add_child(_music_player)

func play_sfx(stream: AudioStream):
	if stream == null:
		return
	var p = _get_free_player()
	p.stream = stream
	p.play()
	
	
func play_music(stream: AudioStream):
	_music_player.stream = stream
	_music_player.play()


func _get_free_player():
	for p in _sfx_pool:
		if not p.playing:
			return p
	var new_p := AudioStreamPlayer.new()
	_sfx_pool.append(new_p)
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
