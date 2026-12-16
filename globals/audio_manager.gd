extends Node

var buses = ['master', 'sfx', 'music']

var _music_player:= AudioStreamPlayer.new()

var _sfx_pool_size : int = 5
var _sfx_pool : Array[AudioStreamPlayer]


func _ready() -> void:
	for i in _sfx_pool_size:
		var p = AudioStreamPlayer.new()
		p.bus = 'sfx'
		_sfx_pool.append(p)
		add_child(p)
	
	_music_player.bus = 'master'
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
	
