class_name FloatingScore
extends RefCounted

const DIGIT_RECTS := {
	"0": [1, 3], "1": [5, 3], "2": [8, 4], "4": [12, 4],
	"5": [16, 5], "8": [20, 4], "3": [32, 5], "7": [37, 6],
	"9": [43, 5],
}

var x := 0.0
var y := 0.0
var y_vel := -3.0
var score_string := ""
var flag_pole_score := false
var digit_list: Array = []


func _init(parent: Node, layer: int, px: float, py: float, value: int, is_flag: bool = false) -> void:
	x = px
	y = py
	flag_pole_score = is_flag
	if is_flag:
		y_vel = -4
	score_string = str(value)
	for i in range(score_string.length()):
		var r: Array = DIGIT_RECTS[score_string[i]]
		var s := Sprite2D.new()
		s.centered = false
		s.texture = Gfx.frame("item_objects", r[0], 168, r[1], 8)
		var size := Gfx.scaled_size(r[1], 8, C.BRICK_SIZE_MULTIPLIER)
		s.scale = Vector2(size.x / float(r[1]), size.y / 8.0)
		s.position = Vector2(x + i * 10, y)
		s.z_index = layer
		parent.add_child(s)
		digit_list.append(s)


func update() -> void:
	for s in digit_list:
		(s as Sprite2D).position.y += y_vel
	if flag_pole_score and (digit_list[0] as Sprite2D).position.y <= 120:
		y_vel = 0


func digit_y() -> float:
	return (digit_list[0] as Sprite2D).position.y


func kill() -> void:
	for s in digit_list:
		if is_instance_valid(s):
			(s as Sprite2D).queue_free()
	digit_list.clear()
