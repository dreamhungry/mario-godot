extends Node

var current: Node
var _frames := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--state"):
		var i := args.find("--state")
		if i + 1 < args.size():
			change_state(args[i + 1])
			return
	if _has_arg("--start-level"):
		change_state(C.LEVEL1)
	else:
		change_state(C.MAIN_MENU)


func _physics_process(_delta: float) -> void:
	_frames += 1
	if _frames == 60 and _has_arg("--screenshot"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://.debug_shot.png")


static func _has_arg(value: String) -> bool:
	return OS.get_cmdline_args().has(value) or OS.get_cmdline_user_args().has(value)


func change_state(state_name: String) -> void:
	if current != null:
		remove_child(current)
		current.queue_free()
	current = _make(state_name)
	add_child(current)
	if current.has_method("startup"):
		current.startup(GameInfo.data)


func _make(state_name: String) -> Node:
	match state_name:
		C.MAIN_MENU:
			return preload("res://scripts/ui/menu.gd").new()
		C.LEVEL1:
			return preload("res://scripts/level/level1.gd").new()
		C.LOAD_SCREEN, C.GAME_OVER, C.TIME_OUT:
			var screen := preload("res://scripts/ui/load_screen.gd").new()
			screen.mode = state_name
			return screen
	return Node.new()
