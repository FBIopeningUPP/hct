extends Node

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var muted: bool = false
func _ready() -> void:
	_player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 0.2
	_player.stream = gen
	_player.volume_db = -12
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback()
	
	GameState.org_level_changed.connect(func(_l, _n): play_tone(660, 0.14))

func play_tone(freq: float, duration: float) -> void:
	if _playback == null:
		return
	var sample_rate := 22050
	var frames := int(sample_rate * duration)
	var phase := 0
	var inc := freq / sample_rate
	for i in frames:
		var env := 1 - (float(i) / float(frames))
		var sample := sin(phase * TAU) * env * 0.4
		_playback.push_frame(Vector2(sample, sample))
		phase = fmod(phase + inc, 1)

func play_click() -> void:
	play_tone(520, 0.05)

func play_cash() -> void:
	play_tone(880, 0.07)
	play_tone(1320, 0.07)

func toggle_mute() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0, muted)
