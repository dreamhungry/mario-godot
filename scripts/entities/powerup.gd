class_name Powerup
extends Entity

var kind := C.MUSHROOM
var frames: Array = []
var frame_index := 0
var state := C.REVEAL
var x_vel := 0.0
var y_vel := -1.0
var direction := C.RIGHT
var box_height := 0.0
var gravity := 1.0
var max_y_vel := 8.0
var animate_timer := 0
var animation_timer := 0
var current_time := 0


func _init(p_host: Node2D, p_kind: String, x: float, y: float, facing_right: bool = true) -> void:
	super._init(p_host, C.LAYER_POWERUP)
	kind = p_kind
	name = p_kind
	box_height = y
	direction = C.RIGHT if facing_right else C.LEFT
	match kind:
		C.MUSHROOM:
			frames.append(frame_at("item_objects", 0, 0, 16, 16))
		C.LIFE_MUSHROOM:
			frames.append(frame_at("item_objects", 16, 0, 16, 16))
		C.FIREFLOWER:
			for px in [0, 16, 32, 48]:
				frames.append(frame_at("item_objects", px, 32, 16, 16))
		C.STAR:
			for px in [1, 17, 33, 49]:
				frames.append(frame_at("item_objects", px, 48, 15, 16))
			gravity = 0.4
		C.FIREBALL:
			for r in [[96, 144, 8, 8], [104, 144, 8, 8], [96, 152, 8, 8], [104, 152, 8, 8],
					[112, 144, 16, 16], [112, 160, 16, 16], [112, 176, 16, 16]]:
				frames.append(frame_at("item_objects", r[0], r[1], r[2], r[3]))
			x_vel = 12.0 if facing_right else -12.0
			y_vel = 10.0
			gravity = 0.9
			state = C.FLYING
	draw_entry(frames[0])
	var size := size_of(frames[0])
	if kind == C.FIREBALL:
		rect = Rect2(x - size.x, y, size.x, size.y)
	else:
		rect = Rect2(x - size.x / 2.0, y, size.x, size.y)
	if kind == C.STAR:
		rect.position.y += 1


func update(game_info: Dictionary, viewport_x: float = 0.0) -> void:
	current_time = game_info[C.CURRENT_TIME]
	handle_state()
	if kind == C.FIREBALL:
		check_if_off_screen(viewport_x)


func handle_state() -> void:
	match kind:
		C.MUSHROOM, C.LIFE_MUSHROOM:
			match state:
				C.REVEAL: revealing()
				C.SLIDE: sliding()
				C.FALL: falling()
		C.FIREFLOWER:
			if state == C.REVEAL:
				revealing()
			elif state == C.RESTING:
				animation()
		C.STAR:
			if state == C.REVEAL:
				revealing()
			elif state == C.BOUNCE:
				bouncing()
		C.FIREBALL:
			animation()


func revealing() -> void:
	rect.position.y += y_vel
	if rect.end.y <= box_height:
		rect.position.y = box_height - rect.size.y
		if kind == C.STAR:
			start_bounce(-2)
			state = C.BOUNCE
		elif kind == C.FIREFLOWER:
			state = C.RESTING
		else:
			y_vel = 0
			state = C.SLIDE
	if kind == C.FIREFLOWER or kind == C.STAR:
		animation()


func sliding() -> void:
	x_vel = 3.0 if direction == C.RIGHT else -3.0


func falling() -> void:
	if y_vel < max_y_vel:
		y_vel += gravity


func start_bounce(vel: float) -> void:
	y_vel = vel


func bouncing() -> void:
	animation()
	x_vel = -5.0 if direction == C.LEFT else 5.0


func animation() -> void:
	if kind == C.FIREBALL:
		if state == C.FLYING or state == C.BOUNCING:
			if current_time - animation_timer > 200:
				frame_index = 0 if frame_index >= 3 else frame_index + 1
				animation_timer = current_time
				draw_entry(frames[frame_index])
		elif state == C.EXPLODING:
			if current_time - animation_timer > 50:
				if frame_index < 6:
					frame_index += 1
					draw_entry(frames[frame_index])
					animation_timer = current_time
				else:
					kill()
		return
	if current_time - animate_timer > 30:
		frame_index = 0 if frame_index >= frames.size() - 1 else frame_index + 1
		animate_timer = current_time
		draw_entry(frames[frame_index])


func explode_transition() -> void:
	frame_index = 4
	draw_entry(frames[frame_index])
	state = C.EXPLODING


func check_if_off_screen(viewport_x: float) -> void:
	if rect.position.x > viewport_x + C.SCREEN_WIDTH or rect.position.y > C.SCREEN_HEIGHT \
			or rect.end.x < viewport_x:
		kill()
