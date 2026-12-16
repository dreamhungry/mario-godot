extends Node2D

var overhead: OverheadInfo
var game_info: Dictionary
var cursor: Sprite2D
var cursor_state := C.PLAYER1


func _init() -> void:
	var background := Sprite2D.new()
	background.centered = false
	background.texture = Gfx.texture("level_1")
	background.scale = Vector2(C.BACKGROUND_MULTIPLIER, C.BACKGROUND_MULTIPLIER)
	background.z_index = C.LAYER_BACKGROUND
	add_child(background)

	var title := Sprite2D.new()
	title.centered = false
	title.texture = Gfx.frame("title_screen", 1, 60, 176, 88, Gfx.KEY_TITLE)
	var title_size := Gfx.scaled_size(176, 88, C.SIZE_MULTIPLIER)
	title.scale = Vector2(title_size.x / 176.0, title_size.y / 88.0)
	title.position = Vector2(170, 100)
	add_child(title)

	var mario := Sprite2D.new()
	mario.centered = false
	mario.texture = Gfx.frame("mario_bros", 178, 32, 12, 16)
	var mario_size := Gfx.scaled_size(12, 16, C.SIZE_MULTIPLIER)
	mario.scale = Vector2(mario_size.x / 12.0, mario_size.y / 16.0)
	mario.position = Vector2(110, C.GROUND_HEIGHT - mario_size.y)
	add_child(mario)

	cursor = Sprite2D.new()
	cursor.centered = false
	cursor.texture = Gfx.frame("item_objects", 24, 160, 8, 8)
	var cursor_size := Gfx.scaled_size(8, 8, 3.0)
	cursor.scale = Vector2(cursor_size.x / 8.0, cursor_size.y / 8.0)
	cursor.position = Vector2(220, 358)
	add_child(cursor)


func startup(info: Dictionary) -> void:
	game_info = info
	overhead = OverheadInfo.new(game_info, C.MAIN_MENU)
	add_child(overhead)


func _physics_process(_delta: float) -> void:
	var now := Time.get_ticks_msec()
	game_info[C.CURRENT_TIME] = now
	_update_cursor()
	overhead.update(game_info)


func _update_cursor() -> void:
	if cursor_state == C.PLAYER1:
		cursor.position.y = 358
		if Input.is_action_pressed("down"):
			cursor_state = C.PLAYER2
		if Input.is_action_just_pressed("start") or Input.is_action_just_pressed("jump") \
				or Input.is_action_just_pressed("action"):
			_reset_game_info()
			get_parent().change_state(C.LOAD_SCREEN)
	elif cursor_state == C.PLAYER2:
		cursor.position.y = 403
		if Input.is_action_pressed("up"):
			cursor_state = C.PLAYER1


func _reset_game_info() -> void:
	game_info[C.COIN_TOTAL] = 0
	game_info[C.SCORE] = 0
	game_info[C.LIVES] = 3
	game_info[C.CURRENT_TIME] = 0
	game_info[C.LEVEL_STATE] = null
