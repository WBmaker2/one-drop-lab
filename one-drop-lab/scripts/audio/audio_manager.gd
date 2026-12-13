extends Node

const MUSIC_PATH := "res://audio/music/lab_loop.wav"
const SFX_DIR := "res://audio/sfx/"

var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _sfx_cache: Dictionary = {}
var _music_stream: AudioStream
var _music_enabled := true
var _sfx_enabled := true


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.name = "Music"
	_music.bus = "Master"
	_music.volume_db = -10.0
	add_child(_music)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.name = "SFX%d" % i
		p.bus = "Master"
		p.volume_db = -4.0
		add_child(p)
		_sfx.append(p)
	if ResourceLoader.exists(MUSIC_PATH):
		_music_stream = load(MUSIC_PATH)
		_prepare_loop(_music_stream)
	_sync_settings()
	GameState.state_changed.connect(_sync_settings)


func _prepare_loop(stream: AudioStream) -> void:
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if wav.loop_end <= 0:
			wav.loop_end = int(wav.get_length() * wav.mix_rate)


func _sync_settings() -> void:
	_music_enabled = bool(GameState.setting("music", true))
	_sfx_enabled = bool(GameState.setting("sfx", true))
	if not _music_enabled:
		_music.stop()


func play_music() -> void:
	if not _music_enabled or _music_stream == null:
		return
	if not _music.playing:
		_music.stream = _music_stream
		_music.play()


func stop_music() -> void:
	_music.stop()


func play_sfx(sfx_name: String, volume_db: float = -4.0) -> void:
	if not _sfx_enabled:
		return
	var path := SFX_DIR + sfx_name + ".wav"
	if not _sfx_cache.has(path):
		if not ResourceLoader.exists(path):
			_sfx_cache[path] = null
		else:
			_sfx_cache[path] = load(path)
	var stream: AudioStream = _sfx_cache[path]
	if stream == null:
		return
	for p in _sfx:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume_db
			p.play()
			return
	# All players busy: reuse the first.
	_sfx[0].stream = stream
	_sfx[0].volume_db = volume_db
	_sfx[0].play()
