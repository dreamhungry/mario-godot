class_name Physics
extends RefCounted

## Python 2 round(): halfway cases away from zero. The pygame code runs on
## Python 2.7, so round(0.5) == 1 and round(-0.5) == -1.
static func snapi(value: float) -> int:
	if value >= 0.0:
		return int(floor(value + 0.5))
	return int(ceil(value - 0.5))


## pygame Rect collision uses half-open intervals [left, right) / [top, bottom).
static func overlaps(a: Rect2, b: Rect2) -> bool:
	return a.position.x < b.end.x and a.end.x > b.position.x \
		and a.position.y < b.end.y and a.end.y > b.position.y


static func first_overlap_index(rect: Rect2, rects: Array) -> int:
	for i in range(rects.size()):
		if overlaps(rect, rects[i]):
			return i
	return -1


static func any_overlap(rect: Rect2, rects: Array) -> bool:
	return first_overlap_index(rect, rects) >= 0
