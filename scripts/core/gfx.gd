extends Node

const GRAPHICS_DIR := "res://assets/graphics/"

const KEY_BLACK := Color(0, 0, 0)
const KEY_TEXT := Color(92.0 / 255.0, 148.0 / 255.0, 252.0 / 255.0)
const KEY_TITLE := Color(255.0 / 255.0, 0, 220.0 / 255.0)

var _sheets: Dictionary = {}
var _textures: Dictionary = {}
var _frames: Dictionary = {}


func _exit_tree() -> void:
	_frames.clear()
	_textures.clear()
	_sheets.clear()


func sheet(key: String) -> Image:
	if not _sheets.has(key):
		var tex: Texture2D = load(GRAPHICS_DIR + key + ".png")
		_sheets[key] = tex.get_image()
	return _sheets[key]


func texture(key: String) -> Texture2D:
	if not _textures.has(key):
		_textures[key] = load(GRAPHICS_DIR + key + ".png")
	return _textures[key]


## Equivalent of get_image(x, y, w, h) in the pygame components:
## crop the sheet, apply the color key to alpha, and cache the result.
func frame(key: String, x: int, y: int, w: int, h: int, color_key: Color = KEY_BLACK) -> ImageTexture:
	var cache_key := "%s|%d,%d,%d,%d|%s" % [key, x, y, w, h, color_key]
	if _frames.has(cache_key):
		return _frames[cache_key]
	var img: Image = sheet(key).get_region(Rect2i(x, y, w, h))
	img.convert(Image.FORMAT_RGBA8)
	var kr := int(round(color_key.r * 255.0))
	var kg := int(round(color_key.g * 255.0))
	var kb := int(round(color_key.b * 255.0))
	for py in range(h):
		for px in range(w):
			var c := img.get_pixel(px, py)
			if c.a8 < 128 or (c.r8 == kr and c.g8 == kg and c.b8 == kb):
				img.set_pixel(px, py, Color(0, 0, 0, 0))
	var tex := ImageTexture.create_from_image(img)
	_frames[cache_key] = tex
	return tex


## pygame scales to int(w * mult), int(h * mult); the rect uses that size.
func scaled_size(w: int, h: int, mult: float) -> Vector2:
	return Vector2(int(w * mult), int(h * mult))
