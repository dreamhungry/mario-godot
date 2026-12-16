extends Node

const MUSIC_DIR := "res://assets/music/"
const SOUND_DIR := "res://assets/sound/"
const POOL_SIZE := 12

var state: String = C.NORMAL
var overhead: Object = null
var mario: Object = null
var game_info: Dictionary = {}

var _music_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _count_down_player: AudioStreamPlayer
var _silent := false


func _ready() -> void:
	_silent = DisplayServer.get_name() == "headless"
	_music_player = AudioStreamPlayer.new()
	add_child(_music_player)
	_count_down_player = AudioStreamPlayer.new()
	add_child(_count_down_player)
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_pool.append(p)


func _exit_tree() -> void:
	_music_player.stop()
	_count_down_player.stop()
	for p in _sfx_pool:
		p.stop()
		p.stream = null
	_music_player.stream = null
	_count_down_player.stream = null
	_streams.clear()


func _stream(dir: String, key: String, ext: String) -> AudioStream:
	var cache_key := dir + key
	if not _streams.has(cache_key):
		_streams[cache_key] = load(dir + key + ext)
	return _streams[cache_key]


func sfx(key: String) -> void:
	if _silent:
		return
	var stream := _stream(SOUND_DIR, key, ".ogg")
	for p in _sfx_pool:
		if not p.playing:
			p.stream = stream
			p.play()
			return
	_sfx_pool[0].stream = stream
	_sfx_pool[0].play()


func play_music(key: String, new_state: String) -> void:
	state = new_state
	if _silent:
		return
	var ext := ".wav" if ["death", "flagpole", "out_of_time", "stage_clear", "world_clear"].has(key) else ".ogg"
	_music_player.stream = _stream(MUSIC_DIR, key, ext)
	_music_player.play()


func stop_music() -> void:
	_music_player.stop()


func music_busy() -> bool:
	return _music_player.playing


## Called when a Level1 or GameOver state starts (game_sound.Sound.__init__).
func setup_for(hud_state: String, p_overhead: Object, p_game_info: Dictionary) -> void:
	overhead = p_overhead
	game_info = p_game_info
	mario = null
	if hud_state == C.LEVEL:
		play_music("main_theme", C.NORMAL)
	elif hud_state == C.GAME_OVER:
		play_music("game_over", C.GAME_OVER)


func update_state(p_game_info: Dictionary, p_mario: Object) -> void:
	game_info = p_game_info
	mario = p_mario
	if mario == null:
		return
	_handle_state()


func _handle_state() -> void:
	match state:
		C.NORMAL:
			if mario.dead:
				play_music("death", "mario dead")
			elif mario.invincible and not mario.losing_invincibility:
				play_music("invincible", C.MARIO_INVINCIBLE)
			elif mario.state == C.FLAGPOLE:
				play_music("flagpole", C.FLAGPOLE)
			elif overhead != null and overhead.time == 100:
				play_music("out_of_time", C.TIME_WARNING)
		C.FLAGPOLE:
			if mario.state == C.WALKING_TO_CASTLE:
				play_music("stage_clear", C.STAGE_CLEAR)
		C.STAGE_CLEAR:
			if mario.in_castle:
				if not _silent:
					_count_down_player.stream = _stream(SOUND_DIR, "count_down", ".ogg")
					_count_down_player.play()
				state = C.FAST_COUNT_DOWN
		C.FAST_COUNT_DOWN:
			if overhead != null and overhead.time == 0:
				_count_down_player.stop()
				state = C.WORLD_CLEAR
		C.TIME_WARNING:
			if not music_busy():
				play_music("main_theme_sped_up", C.SPED_UP_NORMAL)
			elif mario.dead:
				play_music("death", "mario dead")
		C.SPED_UP_NORMAL:
			if mario.dead:
				play_music("death", "mario dead")
			elif mario.state == C.FLAGPOLE:
				play_music("flagpole", C.FLAGPOLE)
		C.MARIO_INVINCIBLE:
			if mario.current_time - mario.invincible_start_timer > 11000:
				play_music("main_theme", C.NORMAL)
			elif mario.dead:
				play_music("death", "mario dead")
