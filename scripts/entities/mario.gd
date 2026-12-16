class_name Mario
extends Entity

const SHEET := "mario_bros"

var frame_tables: Dictionary = {}
var right_frames: Array = []
var invincible_small_list: Array = []
var invincible_big_list: Array = []
var fire_frames: Array = []
var normal_big_frames: Array = []

var state := C.WALK
var facing_right := true
var allow_jump := true
var dead := false
var invincible := false
var big := false
var fire := false
var allow_fireball := true
var in_transition_state := false
var hurt_invincible := false
var in_castle := false
var crouching := false
var losing_invincibility := false

var x_vel := 0.0
var y_vel := 0.0
var max_x_vel := C.MAX_WALK_SPEED
var max_y_vel := C.MAX_Y_VEL
var x_accel := C.WALK_ACCEL
var gravity := C.GRAVITY
var frame_index := 0
var invincible_index := 0
var fireball_count := 0
var flag_pole_right := 0.0

var current_time := 0
var walking_timer := 0
var invincible_animation_timer := 0
var invincible_start_timer := 0
var fire_transition_timer := 0
var death_timer := 0
var transition_timer := 0
var last_fireball_time := 0
var hurt_invisible_timer := 0
var hurt_invisible_timer2 := 0
var flag_pole_timer := 0


func _init(p_host: Node2D) -> void:
	super._init(p_host, C.LAYER_MARIO_ENEMY)
	_load_frames()
	right_frames = frame_tables.normal_small
	_draw_frame(right_frames[frame_index])
	rect.size = Gfx.scaled_size(12, 16, C.SIZE_MULTIPLIER)


func _f(x: int, y: int, w: int, h: int) -> Dictionary:
	if w == 0 or h == 0:
		return {"tex": Gfx.frame(SHEET, 0, 0, 1, 1), "w": 1, "h": 1}
	return {"tex": Gfx.frame(SHEET, x, y, w, h), "w": w, "h": h}


func _build(rects: Array) -> Array:
	var result: Array = []
	for r in rects:
		result.append(_f(r[0], r[1], r[2], r[3]))
	return result


func _load_frames() -> void:
	frame_tables.normal_small = _build([
		[178, 32, 12, 16], [80, 32, 15, 16], [96, 32, 16, 16], [112, 32, 16, 16],
		[144, 32, 16, 16], [130, 32, 14, 16], [160, 32, 15, 16], [320, 8, 16, 24],
		[241, 33, 16, 16], [194, 32, 12, 16], [210, 33, 12, 16],
	])
	var small_variants := [
		[[178, 224, 12, 16], [80, 224, 15, 16], [96, 224, 16, 16], [112, 224, 15, 16], [144, 224, 16, 16], [130, 224, 14, 16]],
		[[178, 272, 12, 16], [80, 272, 15, 16], [96, 272, 16, 16], [112, 272, 15, 16], [144, 272, 16, 16], [130, 272, 14, 16]],
		[[178, 176, 12, 16], [80, 176, 15, 16], [96, 176, 16, 16], [112, 176, 15, 16], [144, 176, 16, 16], [130, 176, 14, 16]],
	]
	invincible_small_list = [frame_tables.normal_small]
	for v in small_variants:
		invincible_small_list.append(_build(v))

	normal_big_frames = _build([
		[176, 0, 16, 32], [81, 0, 16, 32], [97, 0, 15, 32], [113, 0, 15, 32],
		[144, 0, 16, 32], [128, 0, 16, 32], [336, 0, 16, 32], [160, 10, 16, 22],
		[272, 2, 16, 29], [193, 2, 16, 30], [209, 2, 16, 29],
	])
	var big_variants := [
		[[176, 192, 16, 32], [81, 192, 16, 32], [97, 192, 15, 32], [113, 192, 15, 32], [144, 192, 16, 32], [128, 192, 16, 32], [336, 192, 16, 32], [160, 202, 16, 22]],
		[[176, 240, 16, 32], [81, 240, 16, 32], [97, 240, 15, 32], [113, 240, 15, 32], [144, 240, 16, 32], [128, 240, 16, 32], [336, 240, 16, 32], [160, 250, 16, 22]],
		[[176, 144, 16, 32], [81, 144, 16, 32], [97, 144, 15, 32], [113, 144, 15, 32], [144, 144, 16, 32], [128, 144, 16, 32], [336, 144, 16, 32], [160, 154, 16, 22]],
	]
	invincible_big_list = [normal_big_frames]
	for v in big_variants:
		invincible_big_list.append(_build(v))
	frame_tables.green_big = invincible_big_list[1]
	frame_tables.red_big = invincible_big_list[2]
	frame_tables.black_big = invincible_big_list[3]

	fire_frames = _build([
		[176, 48, 16, 32], [81, 48, 16, 32], [97, 48, 15, 32], [113, 48, 15, 32],
		[144, 48, 16, 32], [128, 48, 16, 32], [336, 48, 16, 32], [160, 58, 16, 22],
		[0, 0, 0, 0], [193, 50, 16, 29], [209, 50, 16, 29],
	])


func _draw_frame(entry: Dictionary) -> void:
	set_frame(entry.tex, entry.w, entry.h, C.SIZE_MULTIPLIER, not facing_right)


func _frame_with_rect(entry: Dictionary, keep_center: bool = false) -> void:
	var size := Gfx.scaled_size(entry.w, entry.h, C.SIZE_MULTIPLIER)
	var old_bottom := rect.end.y
	var old_x := rect.position.x
	var old_center := rect.get_center().x
	_draw_frame(entry)
	rect.size = size
	if keep_center:
		rect.position = Vector2(old_center - size.x / 2.0, old_bottom - size.y)
	else:
		rect.position = Vector2(old_x, old_bottom - size.y)


func update(game_info: Dictionary, powerups: Array) -> void:
	current_time = game_info[C.CURRENT_TIME]
	handle_state(powerups)
	check_for_special_state()
	animation()


func handle_state(powerups: Array) -> void:
	match state:
		C.STAND: standing(powerups)
		C.WALK: walking(powerups)
		C.JUMP: jumping(powerups)
		C.FALL: falling(powerups)
		C.DEATH_JUMP: jumping_to_death()
		C.SMALL_TO_BIG: changing_to_big()
		C.BIG_TO_FIRE: changing_to_fire()
		C.BIG_TO_SMALL: changing_to_small()
		C.FLAGPOLE: flag_pole_sliding()
		C.BOTTOM_OF_POLE: sitting_at_bottom_of_pole()
		C.WALKING_TO_CASTLE: walking_to_castle()
		C.END_OF_LEVEL_FALL: falling_at_end_of_level()


func standing(powerups: Array) -> void:
	check_to_allow_jump()
	check_to_allow_fireball()
	frame_index = 0
	x_vel = 0
	y_vel = 0
	if Input.is_action_pressed("action") and fire and allow_fireball:
		shoot_fireball(powerups)
	if Input.is_action_pressed("down"):
		crouching = true
	if Input.is_action_pressed("left"):
		facing_right = false
		get_out_of_crouch()
		state = C.WALK
	elif Input.is_action_pressed("right"):
		facing_right = true
		get_out_of_crouch()
		state = C.WALK
	elif Input.is_action_pressed("jump"):
		if allow_jump:
			SoundManager.sfx("big_jump" if big else "small_jump")
			state = C.JUMP
			y_vel = C.JUMP_VEL
	else:
		state = C.STAND
	if not Input.is_action_pressed("down"):
		get_out_of_crouch()


func get_out_of_crouch() -> void:
	_frame_with_rect(right_frames[0])
	crouching = false


func check_to_allow_jump() -> void:
	if not Input.is_action_pressed("jump"):
		allow_jump = true


func check_to_allow_fireball() -> void:
	if not Input.is_action_pressed("action"):
		allow_fireball = true


func shoot_fireball(powerups: Array) -> void:
	SoundManager.sfx("fireball")
	fireball_count = 0
	for p in powerups:
		if p.alive and p.name == C.FIREBALL:
			fireball_count += 1
	if current_time - last_fireball_time > 200 and fireball_count < 2:
		allow_fireball = false
		var level = host
		level.spawn_fireball(rect.end.x, rect.position.y, facing_right)
		last_fireball_time = current_time
		frame_index = 6
		var entry: Dictionary = right_frames[frame_index]
		_draw_frame(entry)


func walking(powerups: Array) -> void:
	check_to_allow_jump()
	check_to_allow_fireball()
	if frame_index == 0:
		frame_index += 1
		walking_timer = current_time
	elif current_time - walking_timer > calculate_animation_speed():
		if frame_index < 3:
			frame_index += 1
		else:
			frame_index = 1
		walking_timer = current_time
	if Input.is_action_pressed("action"):
		max_x_vel = C.MAX_RUN_SPEED
		x_accel = C.RUN_ACCEL
		if fire and allow_fireball:
			shoot_fireball(powerups)
	else:
		max_x_vel = C.MAX_WALK_SPEED
		x_accel = C.WALK_ACCEL
	if Input.is_action_pressed("jump") and allow_jump:
		SoundManager.sfx("big_jump" if big else "small_jump")
		state = C.JUMP
		y_vel = C.JUMP_VEL - 0.5 if absf(x_vel) > 4.5 else C.JUMP_VEL
	if Input.is_action_pressed("left"):
		get_out_of_crouch()
		facing_right = false
		if x_vel > 0:
			frame_index = 5
			x_accel = C.SMALL_TURNAROUND
		else:
			x_accel = C.WALK_ACCEL
		if x_vel > -max_x_vel:
			x_vel -= x_accel
			if x_vel > -0.5:
				x_vel = -0.5
		elif x_vel < -max_x_vel:
			x_vel += x_accel
	elif Input.is_action_pressed("right"):
		get_out_of_crouch()
		facing_right = true
		if x_vel < 0:
			frame_index = 5
			x_accel = C.SMALL_TURNAROUND
		else:
			x_accel = C.WALK_ACCEL
		if x_vel < max_x_vel:
			x_vel += x_accel
			if x_vel < 0.5:
				x_vel = 0.5
		elif x_vel > max_x_vel:
			x_vel -= x_accel
	else:
		if facing_right:
			if x_vel > 0:
				x_vel -= x_accel
			else:
				x_vel = 0
				state = C.STAND
		else:
			if x_vel < 0:
				x_vel += x_accel
			else:
				x_vel = 0
				state = C.STAND


func calculate_animation_speed() -> float:
	if x_vel == 0:
		return 130.0
	return 130.0 - absf(x_vel) * 13.0


func jumping(powerups: Array) -> void:
	allow_jump = false
	frame_index = 4
	gravity = C.JUMP_GRAVITY
	y_vel += gravity
	check_to_allow_fireball()
	if y_vel >= 0 and y_vel < max_y_vel:
		gravity = C.GRAVITY
		state = C.FALL
	if Input.is_action_pressed("left"):
		if x_vel > -max_x_vel:
			x_vel -= x_accel
	elif Input.is_action_pressed("right"):
		if x_vel < max_x_vel:
			x_vel += x_accel
	if not Input.is_action_pressed("jump"):
		gravity = C.GRAVITY
		state = C.FALL
	if Input.is_action_pressed("action") and fire and allow_fireball:
		shoot_fireball(powerups)


func falling(powerups: Array) -> void:
	check_to_allow_fireball()
	if y_vel < C.MAX_Y_VEL:
		y_vel += gravity
	if Input.is_action_pressed("left"):
		if x_vel > -max_x_vel:
			x_vel -= x_accel
	elif Input.is_action_pressed("right"):
		if x_vel < max_x_vel:
			x_vel += x_accel
	if Input.is_action_pressed("action") and fire and allow_fireball:
		shoot_fireball(powerups)


func jumping_to_death() -> void:
	if death_timer == 0:
		death_timer = current_time
	elif current_time - death_timer > 500:
		rect.position.y += y_vel
		y_vel += gravity


func start_death_jump(game_info: Dictionary) -> void:
	dead = true
	game_info[C.MARIO_DEAD] = true
	y_vel = -11
	gravity = 0.5
	frame_index = 6
	var entry: Dictionary = right_frames[frame_index]
	_draw_frame(entry)
	state = C.DEATH_JUMP
	in_transition_state = true


func _between(start: int, end: int, timer: int) -> bool:
	var elapsed := current_time - timer
	return elapsed >= start and elapsed < end


func changing_to_big() -> void:
	in_transition_state = true
	if transition_timer == 0:
		transition_timer = current_time
		return
	var windows := [
		[135, 200, 1], [200, 365, 0], [365, 430, 1], [430, 495, 0],
		[495, 560, 1], [560, 625, 2], [625, 690, 0], [690, 755, 1],
		[755, 820, 2], [820, 885, 0], [885, 950, 3],
	]
	for w in windows:
		if _between(w[0], w[1], transition_timer):
			var which: int = w[2]
			if which == 1:
				_frame_with_rect(frame_tables.normal_small[7], true)
			elif which == 0:
				_frame_with_rect(frame_tables.normal_small[0], true)
			else:
				_frame_with_rect(normal_big_frames[0], true)
			if which == 3:
				state = C.WALK
				in_transition_state = false
				transition_timer = 0
				become_big()
			break


func changing_to_fire() -> void:
	in_transition_state = true
	var frames := [
		fire_frames[3], frame_tables.green_big[3],
		frame_tables.red_big[3], frame_tables.black_big[3],
	]
	if fire_transition_timer == 0:
		fire_transition_timer = current_time
		return
	var elapsed := current_time - fire_transition_timer
	var bounds := [130, 195, 260, 325, 390, 455, 520, 585, 650, 715, 780, 845, 910, 975, 1040]
	if elapsed > 65:
		for i in range(bounds.size()):
			if elapsed < bounds[i]:
				_draw_frame(frames[i % 4])
				if i == bounds.size() - 1:
					fire = true
					in_transition_state = false
					state = C.WALK
					transition_timer = 0
				break


func changing_to_small() -> void:
	in_transition_state = true
	hurt_invincible = true
	state = C.BIG_TO_SMALL
	var frames := [normal_big_frames[4], normal_big_frames[8], frame_tables.normal_small[8]]
	if transition_timer == 0:
		transition_timer = current_time
		return
	var elapsed := current_time - transition_timer
	var bounds := [265, 330, 395, 460, 525, 590, 655, 720, 785, 850, 915]
	for i in range(bounds.size()):
		if elapsed < bounds[i]:
			var idx: int = [0, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2][i]
			_frame_with_rect(frames[idx])
			if i < bounds.size() - 1:
				hurt_invincible_check()
			else:
				in_transition_state = false
				state = C.WALK
				big = false
				transition_timer = 0
				hurt_invisible_timer = 0
				become_small()
			break


func become_big() -> void:
	big = true
	right_frames = normal_big_frames
	_frame_with_rect(right_frames[0])


func become_small() -> void:
	big = false
	right_frames = frame_tables.normal_small
	_frame_with_rect(right_frames[0])


func flag_pole_sliding() -> void:
	state = C.FLAGPOLE
	in_transition_state = true
	x_vel = 0
	y_vel = 0
	if flag_pole_timer == 0:
		flag_pole_timer = current_time
	elif rect.end.y < 493:
		if current_time - flag_pole_timer < 65:
			_draw_frame(right_frames[9])
		elif current_time - flag_pole_timer < 130:
			_draw_frame(right_frames[10])
		else:
			flag_pole_timer = current_time
		rect.position.x = flag_pole_right - rect.size.x
		y_vel = 5
		rect.position.y += y_vel
		if rect.end.y >= 488:
			flag_pole_timer = current_time
	elif rect.end.y >= 493:
		_draw_frame(right_frames[10])


func sitting_at_bottom_of_pole() -> void:
	if flag_pole_timer == 0:
		flag_pole_timer = current_time
		_draw_frame(right_frames[10])
	elif current_time - flag_pole_timer < 210:
		_draw_frame(right_frames[10])
	else:
		in_transition_state = false
		state = C.END_OF_LEVEL_FALL if rect.end.y < 485 else C.WALKING_TO_CASTLE


func set_state_to_bottom_of_pole() -> void:
	var right := rect.end.x
	rect.position.x = right - (10 if big else 0)
	flag_pole_timer = 0
	state = C.BOTTOM_OF_POLE


func walking_to_castle() -> void:
	max_x_vel = 5
	x_accel = C.WALK_ACCEL
	if x_vel < max_x_vel:
		x_vel += x_accel
	if walking_timer == 0 or current_time - walking_timer > 200:
		walking_timer = current_time
	elif current_time - walking_timer > calculate_animation_speed():
		frame_index = frame_index + 1 if frame_index < 3 else 1
		walking_timer = current_time


func falling_at_end_of_level() -> void:
	y_vel += C.GRAVITY


func check_for_special_state() -> void:
	check_if_invincible()
	check_if_fire()
	check_if_hurt_invincible()
	check_if_crouching()


func check_if_invincible() -> void:
	if invincible:
		var elapsed := current_time - invincible_start_timer
		if elapsed < 10000:
			losing_invincibility = false
			change_frame_list(30)
		elif elapsed < 12000:
			losing_invincibility = true
			change_frame_list(100)
		else:
			losing_invincibility = false
			invincible = false
	elif big:
		right_frames = normal_big_frames
	else:
		right_frames = invincible_small_list[0]


func change_frame_list(speed: int) -> void:
	if current_time - invincible_animation_timer > speed:
		var list := invincible_big_list if big else invincible_small_list
		invincible_index = 0 if invincible_index >= list.size() - 1 else invincible_index + 1
		right_frames = list[invincible_index]
		invincible_animation_timer = current_time


func check_if_fire() -> void:
	if fire and not invincible:
		right_frames = fire_frames


func check_if_hurt_invincible() -> void:
	if hurt_invincible and state != C.BIG_TO_SMALL:
		if hurt_invisible_timer2 == 0:
			hurt_invisible_timer2 = current_time
		elif current_time - hurt_invisible_timer2 < 2000:
			hurt_invincible_check()
		else:
			hurt_invincible = false
			hurt_invisible_timer = 0
			hurt_invisible_timer2 = 0
			visible = true


func hurt_invincible_check() -> void:
	if hurt_invisible_timer == 0:
		hurt_invisible_timer = current_time
	elif current_time - hurt_invisible_timer < 35:
		visible = false
	elif current_time - hurt_invisible_timer < 70:
		visible = true
		hurt_invisible_timer = current_time


func check_if_crouching() -> void:
	if crouching and big:
		_frame_with_rect(right_frames[7])


func animation() -> void:
	var skip := [C.DEATH_JUMP, C.SMALL_TO_BIG, C.BIG_TO_FIRE, C.BIG_TO_SMALL,
		C.FLAGPOLE, C.BOTTOM_OF_POLE]
	if skip.has(state) or crouching:
		return
	if frame_index < right_frames.size():
		_draw_frame(right_frames[frame_index])
