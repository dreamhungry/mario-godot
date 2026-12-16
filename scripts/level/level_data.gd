class_name LevelData
extends RefCounted

## Geometry ported 1:1 from data/states/level1.py setup_* functions.
## Coordinates live in the 9087x600 scaled background space.

const LEVEL_WIDTH := 9087
const GROUND_HEIGHT := 538


static func ground() -> Array[Rect2]:
	return [
		Rect2(0, GROUND_HEIGHT, 2953, 60),
		Rect2(3048, GROUND_HEIGHT, 635, 60),
		Rect2(3819, GROUND_HEIGHT, 2735, 60),
		Rect2(6647, GROUND_HEIGHT, 2300, 60),
	]


static func pipes() -> Array[Rect2]:
	return [
		Rect2(1202, 452, 83, 82),
		Rect2(1631, 409, 83, 140),
		Rect2(1973, 366, 83, 170),
		Rect2(2445, 366, 83, 170),
		Rect2(6989, 452, 83, 82),
		Rect2(7675, 452, 83, 82),
	]


static func steps() -> Array[Rect2]:
	return [
		Rect2(5745, 495, 40, 44),
		Rect2(5788, 452, 40, 44),
		Rect2(5831, 409, 40, 44),
		Rect2(5874, 366, 40, 176),
		Rect2(6001, 366, 40, 176),
		Rect2(6044, 408, 40, 40),
		Rect2(6087, 452, 40, 40),
		Rect2(6130, 495, 40, 40),
		Rect2(6345, 495, 40, 40),
		Rect2(6388, 452, 40, 40),
		Rect2(6431, 409, 40, 40),
		Rect2(6474, 366, 40, 40),
		Rect2(6517, 366, 40, 176),
		Rect2(6644, 366, 40, 176),
		Rect2(6687, 408, 40, 40),
		Rect2(6728, 452, 40, 40),
		Rect2(6771, 495, 40, 40),
		Rect2(7760, 495, 40, 40),
		Rect2(7803, 452, 40, 40),
		Rect2(7845, 409, 40, 40),
		Rect2(7888, 366, 40, 40),
		Rect2(7931, 323, 40, 40),
		Rect2(7974, 280, 40, 40),
		Rect2(8017, 237, 40, 40),
		Rect2(8060, 194, 40, 40),
		Rect2(8103, 194, 40, 360),
		Rect2(8488, 495, 40, 40),
	]


## Each entry: {"x", "y", "contents"}.
static func bricks() -> Array[Dictionary]:
	var raw := [
		[858, 365, ""], [944, 365, ""], [1030, 365, ""],
		[3299, 365, ""], [3385, 365, ""], [3430, 193, ""],
		[3473, 193, ""], [3516, 193, ""], [3559, 193, ""],
		[3602, 193, ""], [3645, 193, ""], [3688, 193, ""],
		[3731, 193, ""], [3901, 193, ""], [3944, 193, ""],
		[3987, 193, ""], [4030, 365, C.SIXCOINS], [4287, 365, ""],
		[4330, 365, C.STAR], [5058, 365, ""], [5187, 193, ""],
		[5230, 193, ""], [5273, 193, ""], [5488, 193, ""],
		[5574, 193, ""], [5617, 193, ""], [5531, 365, ""],
		[5574, 365, ""], [7202, 365, ""], [7245, 365, ""],
		[7331, 365, ""],
	]
	var result: Array[Dictionary] = []
	for b in raw:
		result.append({"x": b[0], "y": b[1], "contents": b[2]})
	return result


static func coin_boxes() -> Array[Dictionary]:
	var raw := [
		[685, 365, C.COIN], [901, 365, C.MUSHROOM], [987, 365, C.COIN],
		[943, 193, C.COIN], [3342, 365, C.MUSHROOM], [4030, 193, C.COIN],
		[4544, 365, C.COIN], [4672, 365, C.COIN], [4672, 193, C.MUSHROOM],
		[4800, 365, C.COIN], [5531, 193, C.COIN], [7288, 365, C.COIN],
	]
	var result: Array[Dictionary] = []
	for b in raw:
		result.append({"x": b[0], "y": b[1], "contents": b[2]})
	return result


## 10 spawn groups: each is a list of {"type", "y"}.
static func enemy_groups() -> Array:
	return [
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}],
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}],
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}, {"type": C.GOOMBA, "y": GROUND_HEIGHT}],
		[{"type": C.GOOMBA, "y": 193}, {"type": C.GOOMBA, "y": 193}],
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}, {"type": C.GOOMBA, "y": GROUND_HEIGHT}],
		[{"type": C.KOOPA, "y": GROUND_HEIGHT}],
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}, {"type": C.GOOMBA, "y": GROUND_HEIGHT}],
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}, {"type": C.GOOMBA, "y": GROUND_HEIGHT}],
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}, {"type": C.GOOMBA, "y": GROUND_HEIGHT}],
		[{"type": C.GOOMBA, "y": GROUND_HEIGHT}, {"type": C.GOOMBA, "y": GROUND_HEIGHT}],
	]


static func checkpoints() -> Array[Dictionary]:
	var raw := [
		[510, "1", 0, 10, 600],
		[1400, "2", 0, 10, 600],
		[1740, "3", 0, 10, 600],
		[3080, "4", 0, 10, 600],
		[3750, "5", 0, 10, 600],
		[4150, "6", 0, 10, 600],
		[4470, "7", 0, 10, 600],
		[4950, "8", 0, 10, 600],
		[5100, "9", 0, 10, 600],
		[6800, "10", 0, 10, 600],
		[8504, "11", 5, 6, 600],
		[8775, "12", 0, 10, 600],
		[2740, "secret_mushroom", 360, 40, 12],
	]
	var result: Array[Dictionary] = []
	for cp in raw:
		result.append({
			"x": cp[0], "name": cp[1], "y": cp[2], "w": cp[3], "h": cp[4],
		})
	return result


static func pole_y_positions() -> Array[int]:
	return [97, 137, 177, 217, 257, 297, 337, 377, 417, 450]
