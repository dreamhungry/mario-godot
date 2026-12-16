extends Node2D

var mode := C.LOAD_SCREEN
var next := C.LEVEL1
var start_time := 0
var game_info: Dictionary
var overhead: OverheadInfo
var backdrop: ColorRect


func _init() -> void:
	backdrop = ColorRect.new()
	backdrop.size = Vector2(C.SCREEN_WIDTH, C.SCREEN_HEIGHT)
	backdrop.color = Color.BLACK
	backdrop.z_index = 100
	add_child(backdrop)


func startup(info: Dictionary) -> void:
	game_info = info
	start_time = Time.get_ticks_msec()
	next = _next_state()
	var info_state := C.LOAD_SCREEN
	if mode == C.GAME_OVER:
		info_state = C.GAME_OVER
	elif mode == C.TIME_OUT:
		info_state = C.TIME_OUT
	overhead = OverheadInfo.new(game_info, info_state)
	add_child(overhead)
	if mode == C.GAME_OVER:
		SoundManager.setup_for(C.GAME_OVER, overhead, game_info)


func _next_state() -> String:
	if mode == C.GAME_OVER:
		return C.MAIN_MENU
	if mode == C.TIME_OUT:
		return C.GAME_OVER if game_info[C.LIVES] == 0 else C.LOAD_SCREEN
	return C.LEVEL1


func _physics_process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	game_info[C.CURRENT_TIME] = now
	var elapsed := now - start_time
	if mode == C.GAME_OVER:
		SoundManager.update_state(game_info, null)
	if mode == C.TIME_OUT:
		if elapsed < 2400:
			overhead.update(game_info)
			overhead.visible = true
			backdrop.color = Color.BLACK
		else:
			get_parent().change_state(next)
		return
	var first := 7000 if mode == C.GAME_OVER else 2400
	var second := 7200 if mode == C.GAME_OVER else 2600
	var third := 7235 if mode == C.GAME_OVER else 2635
	if elapsed < first:
		overhead.update(game_info)
		overhead.visible = true
		backdrop.color = Color.BLACK
	elif elapsed < second:
		overhead.visible = false
		backdrop.color = Color.BLACK
	elif elapsed < third:
		overhead.visible = false
		backdrop.color = Color(106.0 / 255.0, 150.0 / 255.0, 252.0 / 255.0)
	else:
		get_parent().change_state(next)
