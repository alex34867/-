extends Node
## 本地程序化音频管理器。
##
## 不依赖任何音频文件：
## - 打字机“嗒”声由 16-bit PCM 小波形实时生成并装入播放器池；
## - 三个环境循环（小巷风声、码头水声、书店底噪）在启动时合成；
## - 场景切换通过两个环境播放器交叉淡入淡出。
##
## 所有声音都在本机内存中生成，无网络请求。

const SAMPLE_RATE := 22050
const AMBIENT_DB := -18.0
const SILENT_DB := -60.0
const TYPE_TICK_MIN_MS := 30

var _ambient_streams: Dictionary = {}
var _ambient_players: Array[AudioStreamPlayer] = []
var _active_ambient := 0
var _current_track := ""
var _ambient_tween: Tween

var _click_stream: AudioStreamWAV
var _click_players: Array[AudioStreamPlayer] = []
var _click_index := 0
var _last_click_ms := 0
var _audio_enabled := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# headless 环境没有真实音频设备，跳过合成与播放，避免 CI 中的残留播放实例。
	if DisplayServer.get_name() == "headless":
		_audio_enabled = false
		return
	_build_streams()
	_build_players()


func _exit_tree() -> void:
	# 主动停止并释放程序化音频，避免退出时残留播放实例。
	if _ambient_tween != null and _ambient_tween.is_valid():
		_ambient_tween.kill()

	for player in _ambient_players:
		player.stop()
		player.stream = null
	for player in _click_players:
		player.stop()
		player.stream = null

	_ambient_streams.clear()
	_click_stream = null


func play_ambience(track_name: String) -> void:
	if not _audio_enabled or track_name == _current_track:
		return

	var stream: Variant = _ambient_streams.get(track_name)
	_current_track = track_name

	if stream == null:
		_fade_out_ambient()
		return

	var old_player := _ambient_players[_active_ambient]
	_active_ambient = 1 - _active_ambient
	var new_player := _ambient_players[_active_ambient]

	new_player.stream = stream
	new_player.volume_db = SILENT_DB
	new_player.play()

	if _ambient_tween != null and _ambient_tween.is_valid():
		_ambient_tween.kill()

	_ambient_tween = create_tween()
	_ambient_tween.tween_property(old_player, "volume_db", SILENT_DB, 1.2)
	_ambient_tween.parallel().tween_property(new_player, "volume_db", AMBIENT_DB, 1.2)
	_ambient_tween.tween_callback(old_player.stop)


func play_typewriter_tick() -> void:
	if not _audio_enabled:
		return
	var now := Time.get_ticks_msec()
	if now - _last_click_ms < TYPE_TICK_MIN_MS:
		return
	_last_click_ms = now

	if _click_players.is_empty() or _click_stream == null:
		return

	var player := _click_players[_click_index]
	_click_index = (_click_index + 1) % _click_players.size()
	player.stream = _click_stream
	player.pitch_scale = randf_range(0.92, 1.08)
	player.play()


func get_current_ambience() -> String:
	return _current_track


func _fade_out_ambient() -> void:
	var old_player := _ambient_players[_active_ambient]
	if _ambient_tween != null and _ambient_tween.is_valid():
		_ambient_tween.kill()
	_ambient_tween = create_tween()
	_ambient_tween.tween_property(old_player, "volume_db", SILENT_DB, 0.8)
	_ambient_tween.tween_callback(old_player.stop)


func _build_players() -> void:
	for i in range(2):
		var player := AudioStreamPlayer.new()
		player.name = "Ambience%d" % i
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		player.volume_db = SILENT_DB
		add_child(player)
		_ambient_players.append(player)

	for i in range(4):
		var click := AudioStreamPlayer.new()
		click.name = "TypeTick%d" % i
		click.process_mode = Node.PROCESS_MODE_ALWAYS
		click.volume_db = -13.0
		add_child(click)
		_click_players.append(click)


func _build_streams() -> void:
	_click_stream = _make_click_stream()
	_ambient_streams["alley_wind"] = _make_ambient_stream("wind", 1101, 3.0, 0.55)
	_ambient_streams["dock_water"] = _make_ambient_stream("water", 2202, 3.0, 0.5)
	_ambient_streams["bookstore_quiet"] = _make_ambient_stream("quiet", 3303, 3.0, 0.35)


func _make_click_stream() -> AudioStreamWAV:
	var duration := 0.045
	var frames := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 771

	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var envelope := exp(-t * 70.0)
		var tone := sin(TAU * (1350.0 - t * 9000.0) * t) * 0.55
		var noise := rng.randf_range(-1.0, 1.0) * 0.23
		var sample := clampf((tone + noise) * envelope * 0.5, -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


func _make_ambient_stream(kind: String, seed_value: int, duration: float, amplitude: float) -> AudioStreamWAV:
	var frames := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var low := 0.0
	var low2 := 0.0

	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var white := rng.randf_range(-1.0, 1.0)
		var sample := 0.0

		match kind:
			"wind":
				low = low * 0.996 + white * 0.004
				low2 = low2 * 0.999 + white * 0.001
				var gust := 0.55 + 0.45 * sin(TAU * 0.08 * t + sin(TAU * 0.021 * t) * 1.4)
				sample = (low * 2.6 + low2 * 1.2) * gust
			"water":
				low = low * 0.993 + white * 0.007
				var swell := 0.65 + 0.35 * sin(TAU * 0.14 * t)
				var ripple := sin(TAU * (85.0 + 12.0 * sin(TAU * 0.07 * t)) * t) * 0.02
				sample = low * 2.2 * swell + ripple
			"quiet":
				low = low * 0.998 + white * 0.002
				sample = low * 2.0 + sin(TAU * 55.0 * t) * 0.008
			_:
				sample = white * 0.1

		# 循环边缘淡入淡出，避免 PCM 接缝产生爆音。
		var fade := minf(1.0, minf(t, duration - t) / 0.12)
		sample = clampf(sample * amplitude * fade, -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = frames
	return wav
