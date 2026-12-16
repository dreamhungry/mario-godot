class_name Brick
extends Entity

var frames: Array = []
var frame_index := 0
var state := C.RESTING
var contents := ""
var rest_height := 0.0
var y_vel := 0.0
var gravity := 1.2
var coin_total := 0
var powerup_in_box := true


func _init(p_host: Node2D, x: float, y: float, p_contents: String = "") -> void:
	super._init(p_host, C.LAYER_BRICK)
	contents = p_contents
	rest_height = y
	if contents == C.SIXCOINS:
		coin_total = 6
	frames.append(frame_at("tile_set", 16, 0, 16, 16, C.BRICK_SIZE_MULTIPLIER))
	frames.append(frame_at("tile_set", 432, 0, 16, 16, C.BRICK_SIZE_MULTIPLIER))
	draw_entry(frames[0])
	rect = Rect2(x, y, size_of(frames[0]).x, size_of(frames[0]).y)


func update() -> void:
	handle_states()
	draw_entry(frames[frame_index])


func handle_states() -> void:
	match state:
		C.RESTING: resting()
		C.BUMPED: bumped()
		C.OPENED: opened()


func resting() -> void:
	pass


func bumped() -> void:
	rect.position.y += y_vel
	y_vel += gravity
	if rect.position.y >= rest_height + 5:
		rect.position.y = rest_height
		if contents == C.STAR:
			state = C.OPENED
		elif contents == C.SIXCOINS:
			state = C.OPENED if coin_total == 0 else C.RESTING
		else:
			state = C.RESTING


func start_bump() -> void:
	y_vel = -6
	if contents == C.SIXCOINS:
		SoundManager.sfx("coin")
		if coin_total > 0:
			var level = host
			level.spawn_coin(rect.get_center().x, rect.position.y)
			coin_total -= 1
			if coin_total == 0:
				frame_index = 1
	elif contents == C.STAR:
		SoundManager.sfx("powerup_appears")
		frame_index = 1
	state = C.BUMPED


func opened() -> void:
	frame_index = 1
	if contents == C.STAR and powerup_in_box:
		var level = host
		level.spawn_powerup(C.STAR, rect.get_center().x, rest_height)
		powerup_in_box = false


class BrickPiece:
	extends Entity

	var frames: Array = []
	var x_vel := 0.0
	var y_vel := 0.0
	var gravity := 0.8

	func _init(p_host: Node2D, x: float, y: float, vx: float, vy: float) -> void:
		super._init(p_host, C.LAYER_BRICK_PIECES)
		x_vel = vx
		y_vel = vy
		frames.append(frame_at("item_objects", 68, 20, 8, 8, C.BRICK_SIZE_MULTIPLIER))
		draw_entry(frames[0])
		rect = Rect2(x, y, size_of(frames[0]).x, size_of(frames[0]).y)

	func update() -> void:
		rect.position.x += x_vel
		rect.position.y += y_vel
		y_vel += gravity
		if rect.position.y > C.SCREEN_HEIGHT:
			kill()
