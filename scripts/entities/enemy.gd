class_name Enemy
extends Entity

var type := C.GOOMBA
var frames: Array = []
var frame_index := 0
var state := C.WALK
var direction := C.LEFT
var x_vel := -2.0
var y_vel := 0.0
var gravity := 1.5
var animate_timer := 0
var death_timer := 0
var current_time := 0


func _init(p_host: Node2D, p_type: String, x: float, y: float, p_direction: String = C.LEFT) -> void:
	super._init(p_host, C.LAYER_MARIO_ENEMY)
	type = p_type
	name = p_type
	direction = p_direction
	if type == C.GOOMBA:
		frames.append(frame_at("smb_enemies_sheet", 0, 4, 16, 16))
		frames.append(frame_at("smb_enemies_sheet", 30, 4, 16, 16))
		frames.append(frame_at("smb_enemies_sheet", 61, 0, 16, 16))
	else:
		frames.append(frame_at("smb_enemies_sheet", 150, 0, 16, 24))
		frames.append(frame_at("smb_enemies_sheet", 180, 0, 16, 24))
		frames.append(frame_at("smb_enemies_sheet", 360, 5, 16, 15))
	draw_entry(frames[0])
	var size := size_of(frames[0])
	rect = Rect2(x, y - size.y, size.x, size.y)
	set_velocity()


func set_velocity() -> void:
	x_vel = -2.0 if direction == C.LEFT else 2.0
	y_vel = 0


func update(game_info: Dictionary) -> void:
	current_time = game_info[C.CURRENT_TIME]
	handle_state()
	animation()


func handle_state() -> void:
	match state:
		C.WALK: walking()
		C.FALL: falling()
		C.JUMPED_ON: jumped_on()
		C.SHELL_SLIDE: shell_sliding()
		C.DEATH_JUMP: death_jumping()


func walking() -> void:
	if current_time - animate_timer > 125:
		frame_index = 1 if frame_index == 0 else 0
		animate_timer = current_time


func falling() -> void:
	if y_vel < 10:
		y_vel += gravity


func jumped_on() -> void:
	if type == C.GOOMBA:
		frame_index = 2
		if current_time - death_timer > 500:
			kill()
	else:
		x_vel = 0
		frame_index = 2
		var bottom := rect.end.y
		var x := rect.position.x
		var size := size_of(frames[2])
		rect = Rect2(x, bottom - size.y, size.x, size.y)


func shell_sliding() -> void:
	x_vel = 10.0 if direction == C.RIGHT else -10.0


func start_death_jump(dir: String) -> void:
	y_vel = -8
	x_vel = 2.0 if dir == C.RIGHT else -2.0
	gravity = 0.5
	frame_index = 3
	state = C.DEATH_JUMP


func death_jumping() -> void:
	rect.position.y += y_vel
	rect.position.x += x_vel
	y_vel += gravity
	if rect.position.y > 600:
		kill()


func animation() -> void:
	if frame_index == 3:
		var base := 1 if type == C.GOOMBA else 2
		draw_entry(frames[base])
		sprite.flip_v = true
	else:
		draw_entry(frames[frame_index])
		sprite.flip_v = false
