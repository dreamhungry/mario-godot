class_name FlagPole
extends RefCounted


class PoleFlag:
	extends Entity

	var state := C.TOP_OF_POLE
	var frame: Dictionary

	func _init(p_host: Node2D, x: float, y: float) -> void:
		super._init(p_host, C.LAYER_FLAG_POLE)
		frame = frame_at("item_objects", 128, 32, 16, 16, C.BRICK_SIZE_MULTIPLIER)
		draw_entry(frame)
		var size := size_of(frame)
		rect = Rect2(x - size.x, y, size.x, size.y)

	func update() -> void:
		if state == C.SLIDE_DOWN:
			rect.position.y += 5
			if rect.end.y >= 485:
				state = C.BOTTOM_OF_POLE


class Pole:
	extends Entity

	func _init(p_host: Node2D, x: float, y: float) -> void:
		super._init(p_host, C.LAYER_FLAG_POLE)
		var frame := frame_at("tile_set", 263, 144, 2, 16, C.BRICK_SIZE_MULTIPLIER)
		draw_entry(frame)
		var size := size_of(frame)
		rect = Rect2(x, y, size.x, size.y)


class Finial:
	extends Entity

	func _init(p_host: Node2D, x: float, y: float) -> void:
		super._init(p_host, C.LAYER_FLAG_POLE)
		var frame := frame_at("tile_set", 228, 120, 8, 8)
		draw_entry(frame)
		var size := size_of(frame)
		rect = Rect2(x - size.x / 2.0, y - size.y, size.x, size.y)


class CastleFlag:
	extends Entity

	var state := "rising"
	var y_vel := -2.0
	var target_height := 0.0

	func _init(p_host: Node2D, x: float, y: float) -> void:
		super._init(p_host, C.LAYER_FLAG_POLE)
		target_height = y
		var frame := frame_at("item_objects", 129, 2, 14, 14)
		draw_entry(frame)
		var size := size_of(frame)
		rect = Rect2(x, y, size.x, size.y)

	func update() -> void:
		if state == "rising":
			rect.position.y += y_vel
			if rect.end.y <= target_height:
				state = "resting"
