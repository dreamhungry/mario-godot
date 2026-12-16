class_name OverheadInfo
extends CanvasLayer

const CHARACTER_STRING := "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ -*"
const GLYPH_RECTS := [
	[3, 230], [12, 230], [19, 230], [27, 230], [35, 230], [43, 230],
	[51, 230], [59, 230], [67, 230], [75, 230], [83, 230], [91, 230],
	[99, 230], [107, 230], [115, 230], [123, 230], [3, 238], [11, 238],
	[20, 238], [27, 238], [35, 238], [44, 238], [51, 238], [59, 238],
	[67, 238], [75, 238], [83, 238], [91, 238], [99, 238], [108, 238],
	[115, 238], [123, 238], [3, 246], [11, 246], [20, 246], [27, 246],
	[48, 248], [68, 249], [75, 247],
]

var state: String
var game_info: Dictionary
var time := 401
var current_time := 0
var coin_total := 0
var total_lives := 0
var top_score := 0
var score := 0
var mario: Object = null

var image_dict: Dictionary = {}
var score_images: Array = []
var label_list: Array = []
var center_labels: Array = []
var life_total_label: Array = []
var count_down_images: Array = []
var coin_count_images: Array = []
var main_menu_labels: Array = []
var game_over_label: Array = []
var time_out_label: Array = []
var flashing_coin_frames: Array = []
var flashing_coin: Sprite2D
var coin_frame_index := 0
var coin_first_half := true
var coin_timer := 0
var mario_image: Sprite2D
var life_times_image: Sprite2D


func _init(p_game_info: Dictionary, p_state: String) -> void:
	game_info = p_game_info
	state = p_state
	coin_total = game_info[C.COIN_TOTAL]
	total_lives = game_info[C.LIVES]
	top_score = game_info[C.TOP_SCORE]
	layer = 10
	_create_image_dict()
	score_images = create_label("000000", 75, 55)
	label_list = [
		create_label("MARIO", 75, 30), create_label("WORLD", 450, 30),
		create_label("TIME", 625, 30), create_label("1-1", 472, 55),
	]
	center_labels = [create_label("WORLD", 280, 200), create_label("1-1", 430, 200)]
	count_down_images = create_label(str(time), 645, 55)
	coin_count_images = create_label("*00", 300, 55)
	_create_flashing_coin()
	_create_load_screen_images()
	main_menu_labels = [
		create_label("1 PLAYER GAME", 272, 360), create_label("2 PLAYER GAME", 272, 405),
		create_label("TOP - ", 290, 465), create_label("000000", 400, 465),
	]
	game_over_label = [create_label("GAME", 280, 300), create_label("OVER", 400, 300)]
	time_out_label = [create_label("TIME OUT", 290, 310)]
	_apply_visibility()


func _create_image_dict() -> void:
	var glyph_sizes := []
	for i in range(36):
		glyph_sizes.append([7, 7])
	glyph_sizes.append([7, 7])   # space
	glyph_sizes.append([6, 2])   # -
	glyph_sizes.append([6, 6])   # *
	for i in range(CHARACTER_STRING.length()):
		var r: Array = GLYPH_RECTS[i]
		var s: Array = glyph_sizes[i]
		image_dict[CHARACTER_STRING[i]] = {
			"tex": Gfx.frame("text_images", r[0], r[1], s[0], s[1], Gfx.KEY_TEXT),
			"w": s[0], "h": s[1],
		}


func _make_sprite(entry: Dictionary) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = entry.tex
	var size := Gfx.scaled_size(entry.w, entry.h, C.TEXT_MULTIPLIER)
	s.scale = Vector2(size.x / float(entry.w), size.y / float(entry.h))
	add_child(s)
	return s


func create_label(text: String, x: float, y: float) -> Array:
	var result: Array = []
	for i in range(text.length()):
		var ch := text[i]
		var entry: Dictionary = image_dict[ch]
		var s := _make_sprite(entry)
		result.append({"sprite": s, "ch": ch, "entry": entry})
	set_label_rects(result, x, y)
	return result


func set_label_rects(label: Array, x: float, y: float) -> void:
	for i in range(label.size()):
		var item: Dictionary = label[i]
		var size := Gfx.scaled_size(item.entry.w, item.entry.h, C.TEXT_MULTIPLIER)
		var px := x + (size.x + 3.0) * i
		var py := y
		if item.ch == "-":
			py += 7
			px += 2
		(item.sprite as Sprite2D).position = Vector2(px, py)


func _free_label(label: Array) -> void:
	for item in label:
		(item.sprite as Sprite2D).queue_free()


func _create_flashing_coin() -> void:
	for x in [1, 9, 17]:
		flashing_coin_frames.append(Gfx.frame("item_objects", x, 160, 5, 8))
	flashing_coin = Sprite2D.new()
	flashing_coin.centered = false
	flashing_coin.texture = flashing_coin_frames[0]
	var size := Gfx.scaled_size(5, 8, C.BRICK_SIZE_MULTIPLIER)
	flashing_coin.scale = Vector2(size.x / 5.0, size.y / 8.0)
	flashing_coin.position = Vector2(280, 53)
	add_child(flashing_coin)


func _create_load_screen_images() -> void:
	life_total_label = create_label(str(total_lives), 450, 285)
	life_times_image = _make_sprite(image_dict["*"])
	life_times_image.position = Vector2(378, 295) - Gfx.scaled_size(6, 6, C.TEXT_MULTIPLIER) / 2.0
	mario_image = Sprite2D.new()
	mario_image.centered = false
	mario_image.texture = Gfx.frame("mario_bros", 178, 32, 12, 16, Gfx.KEY_TEXT)
	var size := Gfx.scaled_size(12, 16, C.TEXT_MULTIPLIER)
	mario_image.scale = Vector2(size.x / 12.0, size.y / 16.0)
	mario_image.position = Vector2(320, 290) - size / 2.0
	add_child(mario_image)


func update(level_info: Dictionary, p_mario: Object = null) -> void:
	game_info = level_info
	mario = p_mario
	match state:
		C.MAIN_MENU:
			score = level_info[C.SCORE]
			update_score_images(score_images, score)
			update_score_images(main_menu_labels[3], top_score)
			update_coin_total(level_info)
			_update_flashing_coin(level_info[C.CURRENT_TIME])
		C.LOAD_SCREEN:
			score = level_info[C.SCORE]
			update_score_images(score_images, score)
			update_coin_total(level_info)
		C.LEVEL:
			score = level_info[C.SCORE]
			update_score_images(score_images, score)
			if level_info[C.LEVEL_STATE] != C.FROZEN and mario != null \
					and mario.state != C.WALKING_TO_CASTLE \
					and mario.state != C.END_OF_LEVEL_FALL and not mario.dead:
				update_count_down_clock(level_info)
			update_coin_total(level_info)
			_update_flashing_coin(level_info[C.CURRENT_TIME])
		C.TIME_OUT, C.GAME_OVER:
			score = level_info[C.SCORE]
			update_score_images(score_images, score)
			update_coin_total(level_info)
		C.FAST_COUNT_DOWN:
			level_info[C.SCORE] += 50
			score = level_info[C.SCORE]
			update_count_down_clock(level_info)
			update_score_images(score_images, score)
			update_coin_total(level_info)
			_update_flashing_coin(level_info[C.CURRENT_TIME])
			if time == 0:
				state = C.END_OF_LEVEL
		C.END_OF_LEVEL:
			_update_flashing_coin(level_info[C.CURRENT_TIME])
	_apply_visibility()


func update_score_images(images: Array, value: int) -> void:
	var index := images.size() - 1
	var text := str(value)
	for i in range(text.length() - 1, -1, -1):
		if index < 0:
			break
		var item: Dictionary = images[index]
		var entry: Dictionary = image_dict[text[i]]
		(item.sprite as Sprite2D).texture = entry.tex
		item.entry = entry
		item.ch = text[i]
		images[index] = item
		index -= 1


func update_count_down_clock(level_info: Dictionary) -> void:
	var changed := false
	if state == C.FAST_COUNT_DOWN:
		time -= 1
		changed = true
	elif level_info[C.CURRENT_TIME] - current_time > 400:
		current_time = level_info[C.CURRENT_TIME]
		time -= 1
		changed = true
	if not changed:
		return
	_free_label(count_down_images)
	var text := str(time)
	for i in range(3 - text.length()):
		text = "0" + text
	count_down_images = create_label(text, 645, 55)


func update_coin_total(level_info: Dictionary) -> void:
	coin_total = level_info[C.COIN_TOTAL]
	var text := str(coin_total)
	if text.length() < 2:
		text = "*0" + text
	elif text.length() > 2:
		text = "*00"
	else:
		text = "*" + text
	var x := (coin_count_images[0].sprite as Sprite2D).position.x
	var y := (coin_count_images[0].sprite as Sprite2D).position.y
	_free_label(coin_count_images)
	coin_count_images = create_label(text, x, y)


func _update_flashing_coin(now: int) -> void:
	if coin_first_half:
		if coin_frame_index == 0:
			if now - coin_timer > 375:
				coin_frame_index += 1
				coin_timer = now
		elif coin_frame_index < 2:
			if now - coin_timer > 125:
				coin_frame_index += 1
				coin_timer = now
		elif coin_frame_index == 2:
			if now - coin_timer > 125:
				coin_frame_index -= 1
				coin_first_half = false
				coin_timer = now
	elif coin_frame_index == 1:
		if now - coin_timer > 125:
			coin_frame_index -= 1
			coin_first_half = true
			coin_timer = now
	flashing_coin.texture = flashing_coin_frames[coin_frame_index]


func _apply_visibility() -> void:
	var groups: Array = []
	var show_flashing := true
	match state:
		C.MAIN_MENU:
			groups = [score_images, coin_count_images]
			for l in main_menu_labels: groups.append(l)
			for l in label_list: groups.append(l)
		C.LOAD_SCREEN:
			groups = [score_images, life_total_label, coin_count_images]
			for l in center_labels: groups.append(l)
			for l in label_list: groups.append(l)
		C.LEVEL, C.FAST_COUNT_DOWN, C.END_OF_LEVEL:
			groups = [score_images, count_down_images, coin_count_images]
			for l in label_list: groups.append(l)
		C.GAME_OVER:
			groups = [score_images, coin_count_images]
			for l in game_over_label: groups.append(l)
			for l in label_list: groups.append(l)
		C.TIME_OUT:
			groups = [score_images, coin_count_images]
			for l in time_out_label: groups.append(l)
			for l in label_list: groups.append(l)
	var all: Array = [score_images, count_down_images, coin_count_images, life_total_label]
	for l in label_list: all.append(l)
	for l in center_labels: all.append(l)
	for l in main_menu_labels: all.append(l)
	for l in game_over_label: all.append(l)
	for l in time_out_label: all.append(l)
	for g in all:
		_set_group_visible(g, groups.has(g))
	flashing_coin.visible = show_flashing
	var load_screen := state == C.LOAD_SCREEN
	mario_image.visible = load_screen
	life_times_image.visible = load_screen


func _set_group_visible(group: Array, value: bool) -> void:
	for item in group:
		(item.sprite as Sprite2D).visible = value
