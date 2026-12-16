class_name Coin
extends Entity

var frames: Array = []
var frame_index := 0
var state := C.SPIN
var animation_timer := 0
var current_time := 0
var gravity := 1.0
var y_vel := -15.0
var initial_height := 0.0


func _init(p_host: Node2D, x: float, y: float) -> void:
	super._init(p_host, C.LAYER_COIN)
	for px in [52, 4, 20, 36]:
		frames.append(frame_at("item_objects", px, 113, 8, 14))
	draw_entry(frames[0])
	var size := size_of(frames[0])
	rect = Rect2(x - size.x / 2.0, y - 5 - size.y, size.x, size.y)
	initial_height = rect.end.y - 5


func update(game_info: Dictionary, viewport_x: float) -> void:
	current_time = game_info[C.CURRENT_TIME]
	if state == C.SPIN:
		spinning(viewport_x)


func spinning(viewport_x: float) -> void:
	draw_entry(frames[frame_index])
	rect.position.y += y_vel
	y_vel += gravity
	if current_time - animation_timer > 80:
		frame_index = 0 if frame_index >= 3 else frame_index + 1
		animation_timer = current_time
	if rect.end.y > initial_height:
		var level = host
		level.spawn_score(rect.get_center().x - viewport_x, rect.position.y, 200)
		kill()
