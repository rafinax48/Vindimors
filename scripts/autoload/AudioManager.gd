extends Node
## Global singleton for playing background music (with crossfade) and SFX.

const MUSIC_BUS: StringName = &"Music"
const SFX_BUS: StringName = &"SFX"
const SILENCE_DB: float = -40.0

var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _music_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_music_a = AudioStreamPlayer.new()
	_music_a.bus = MUSIC_BUS
	add_child(_music_a)

	_music_b = AudioStreamPlayer.new()
	_music_b.bus = MUSIC_BUS
	add_child(_music_b)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = SFX_BUS
	_sfx_player.max_polyphony = 8
	add_child(_sfx_player)


func play_music(stream: AudioStream, fade_secs: float = 0.8) -> void:
	if stream == null:
		return
	if _music_a.stream == stream and _music_a.playing:
		return

	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()

	_music_b.stream = stream
	_music_b.volume_db = SILENCE_DB if fade_secs > 0.0 else 0.0
	_music_b.play()

	if fade_secs <= 0.0:
		_music_a.stop()
		_swap_music_players()
		return

	_music_tween = create_tween().set_parallel(true)
	_music_tween.tween_property(_music_a, "volume_db", SILENCE_DB, fade_secs)
	_music_tween.tween_property(_music_b, "volume_db", 0.0, fade_secs)
	_music_tween.chain().tween_callback(_music_a.stop)
	_swap_music_players()


func stop_music(fade_secs: float = 0.5) -> void:
	if not _music_a.playing:
		return
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()

	if fade_secs <= 0.0:
		_music_a.stop()
		return

	_music_tween = create_tween()
	_music_tween.tween_property(_music_a, "volume_db", SILENCE_DB, fade_secs)
	_music_tween.tween_callback(_music_a.stop)


func play_sfx(stream: AudioStream, pitch_variance: float = 0.0) -> void:
	if stream == null:
		return
	_sfx_player.stream = stream
	if pitch_variance > 0.0:
		_sfx_player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	else:
		_sfx_player.pitch_scale = 1.0
	_sfx_player.play()


func set_bus_volume(bus_name: StringName, linear_value: float) -> void:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		push_error("AudioManager: No audio bus named '%s'" % bus_name)
		return
	var clamped: float = clampf(linear_value, 0.0, 1.0)
	AudioServer.set_bus_mute(bus_idx, clamped <= 0.0)
	if clamped > 0.0:
		AudioServer.set_bus_volume_linear(bus_idx, clamped)


func _swap_music_players() -> void:
	var old_a: AudioStreamPlayer = _music_a
	_music_a = _music_b
	_music_b = old_a
