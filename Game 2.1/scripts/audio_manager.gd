extends Node
## Creates small placeholder tones in memory, with saved master-volume settings.

const SETTINGS_PATH: String = "user://run_and_gun_settings.cfg"
const MIX_RATE: int = 22050
const SFX_VOICE_COUNT: int = 12

var master_volume: float = 0.8
var fullscreen_enabled: bool = false
var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_streams: Dictionary = {}
var _music_streams: Dictionary = {}
var _next_voice: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_settings()
	_create_players()
	_create_placeholder_audio()
	_apply_volume()
	if fullscreen_enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func play_sfx(sound_name: String) -> void:
	if not _sfx_streams.has(sound_name) or _sfx_players.is_empty():
		return
	var voice: AudioStreamPlayer = _sfx_players[_next_voice]
	_next_voice = (_next_voice + 1) % _sfx_players.size()
	voice.stream = _sfx_streams[sound_name] as AudioStream
	voice.play()


func play_music(track_name: String) -> void:
	if not _music_streams.has(track_name):
		return
	var stream: AudioStream = _music_streams[track_name] as AudioStream
	if _music_player.stream == stream and _music_player.playing:
		return
	_music_player.stream = stream
	_music_player.play()


func set_master_volume(volume: float) -> void:
	master_volume = clampf(volume, 0.0, 1.0)
	_apply_volume()
	_save_settings()


func set_fullscreen(enabled: bool) -> void:
	fullscreen_enabled = enabled
	var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	_save_settings()


func _create_players() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_player)
	for voice_index in range(SFX_VOICE_COUNT):
		var voice := AudioStreamPlayer.new()
		voice.name = "SFXVoice%d" % voice_index
		voice.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voice)
		_sfx_players.append(voice)


func _create_placeholder_audio() -> void:
	# Swap these generated WAV streams for imported audio files whenever ready.
	_sfx_streams["shoot"] = _make_tone(920.0, 0.075, 0.16, 440.0)
	_sfx_streams["jump"] = _make_tone(330.0, 0.16, 0.18, 660.0)
	_sfx_streams["explosion"] = _make_tone(125.0, 0.42, 0.34, 48.0)
	_sfx_streams["pickup"] = _make_tone(760.0, 0.16, 0.16, 1180.0)
	_sfx_streams["hit"] = _make_tone(270.0, 0.09, 0.13, 110.0)
	_sfx_streams["cannon"] = _make_tone(105.0, 0.24, 0.28, 65.0)
	_music_streams["menu"] = _make_music(110.0, 146.83)
	_music_streams["level"] = _make_music(98.0, 130.81)


func _make_tone(start_frequency: float, duration: float, amplitude: float, end_frequency: float) -> AudioStreamWAV:
	return _make_wave(start_frequency, duration, amplitude, end_frequency, false)


func _make_music(root_frequency: float, harmony_frequency: float) -> AudioStreamWAV:
	var seconds: float = 4.0
	var sample_count: int = roundi(float(MIX_RATE) * seconds)
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var time: float = float(sample_index) / float(MIX_RATE)
		var beat_position: float = fposmod(time, 0.5)
		var beat_pulse: float = 1.0 - smoothstep(0.0, 0.12, beat_position)
		var melody: float = sin(TAU * root_frequency * time)
		melody += 0.38 * sin(TAU * harmony_frequency * time)
		melody += 0.22 * sin(TAU * root_frequency * 2.0 * time)
		var sample: float = melody * (0.045 + beat_pulse * 0.025)
		_write_sample(bytes, sample_index, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = sample_count
	return stream


func _make_wave(start_frequency: float, duration: float, amplitude: float, end_frequency: float, should_loop: bool) -> AudioStreamWAV:
	var sample_count: int = maxi(1, roundi(float(MIX_RATE) * duration))
	var bytes := PackedByteArray()
	bytes.resize(sample_count * 2)
	for sample_index in range(sample_count):
		var progress: float = float(sample_index) / float(sample_count)
		var time: float = progress * duration
		var phase: float = TAU * (start_frequency * time + (end_frequency - start_frequency) * time * time / (2.0 * duration))
		var envelope: float = pow(1.0 - progress, 1.7)
		_write_sample(bytes, sample_index, sin(phase) * amplitude * envelope)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	if should_loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = sample_count
	return stream


func _write_sample(bytes: PackedByteArray, sample_index: int, sample: float) -> void:
	var pcm: int = clampi(roundi(sample * 32767.0), -32768, 32767)
	var unsigned_pcm: int = pcm & 0xffff
	bytes[sample_index * 2] = unsigned_pcm & 0xff
	bytes[sample_index * 2 + 1] = (unsigned_pcm >> 8) & 0xff


func _apply_volume() -> void:
	var master_bus: int = AudioServer.get_bus_index("Master")
	if master_bus < 0:
		return
	var volume_db: float = -80.0 if master_volume <= 0.001 else linear_to_db(master_volume)
	AudioServer.set_bus_volume_db(master_bus, volume_db)


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	master_volume = clampf(float(config.get_value("audio", "master_volume", master_volume)), 0.0, 1.0)
	fullscreen_enabled = bool(config.get_value("display", "fullscreen", false))


func _save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("audio", "master_volume", master_volume)
	config.set_value("display", "fullscreen", fullscreen_enabled)
	config.save(SETTINGS_PATH)
