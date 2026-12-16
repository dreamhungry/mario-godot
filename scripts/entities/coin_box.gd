class_name CoinBox
extends Entity

var frames: Array = []
var frame_index := 0
var state := C.RESTING
var contents := C.COIN
var rest_height := 0.0
var gravity := 1.2
var y_vel := 0.0
var animation_timer := 0
var first_half := true
var current_time := 0


func _init(p_host: Node2D, x: float, y: float, p_contents: String = C.COIN) -> void:
	super._init(p_host, C.LAYER_COIN_BOX)
	contents = p_contents
	rest_height = y
	for px in [384, 400, 416, 432]:
		frames.append(frame_at("tile_set", px, 0, 16, 16, C.BRICK_SIZE_MULTIPLIER))
	draw_entry(frames[0])
	rect = Rect2(x, y, size_of(frames[0]).x, size_of(frames[0]).y)


func update(game_info: Dictionary) -> void:
	current_time = game_info[C.CURRENT_TIME]
	handle_states()
	draw_entry(frames[frame_index])


func handle_states() -> void:
	match state:
		C.RESTING: resting()
		C.BUMPED: bumped()
		C.OPENED: pass


func resting() -> void:
	if first_half:
		if frame_index == 0:
			if current_time - animation_timer > 375:
				frame_index += 1
				animation_timer = current_time
		elif frame_index < 2:
			if current_time - animation_timer > 125:
				frame_index += 1
				animation_timer = current_time
		elif frame_index == 2:
			if current_time - animation_timer > 125:
				frame_index -= 1
				first_half = false
				animation_timer = current_time
	elif frame_index == 1:
		if current_time - animation_timer > 125:
			frame_index -= 1
			first_half = true
			animation_timer = current_time


func bumped() -> void:
	rect.position.y += y_vel
	y_vel += gravity
	if rect.position.y > rest_height + 5:
		rect.position.y = rest_height
		state = C.OPENED
		if contents != C.COIN:
			var level = host
			level.spawn_powerup(contents, rect.get_center().x, rect.position.y)
	frame_index = 3


func start_bump() -> void:
	y_vel = -6
	state = C.BUMPED
	if contents == C.COIN:
		var level = host
		level.spawn_coin(rect.get_center().x, rect.position.y)
		SoundManager.sfx("coin")
	else:
		SoundManager.sfx("powerup_appears")
