class_name Entity
extends RefCounted

var host: Node2D
var rect: Rect2
var sprite: Sprite2D
var alive := true
var visible := true
var name := ""


func _init(p_host: Node2D, layer: int = 0) -> void:
	host = p_host
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.z_index = layer
	host.add_child(sprite)


## pygame keeps Sprite.rect independent from the image, so frame changes do
## not resize the collision rect unless a component explicitly does it.
func set_frame(tex: Texture2D, w: int, h: int, mult: float, flip: bool = false) -> void:
	var size := Gfx.scaled_size(w, h, mult)
	sprite.texture = tex
	sprite.flip_h = flip
	sprite.scale = Vector2(size.x / float(w), size.y / float(h))


func frame_at(sheet: String, x: int, y: int, w: int, h: int, mult: float = C.SIZE_MULTIPLIER) -> Dictionary:
	return {
		"tex": Gfx.frame(sheet, x, y, w, h),
		"w": w, "h": h, "mult": mult,
	}


func draw_entry(entry: Dictionary, flip: bool = false) -> void:
	set_frame(entry.tex, entry.w, entry.h, entry.mult, flip)


func size_of(entry: Dictionary) -> Vector2:
	return Gfx.scaled_size(entry.w, entry.h, entry.mult)


func sync() -> void:
	if sprite != null and is_instance_valid(sprite):
		sprite.position = rect.position
		sprite.visible = visible


## pygame Sprite.kill() removes the sprite from every group but keeps the
## object; the level may add it to another group afterwards.
func kill() -> void:
	alive = false


func destroy() -> void:
	if is_instance_valid(sprite):
		sprite.queue_free()
	sprite = null


func set_rect_size_from_frame(w: int, h: int, mult: float) -> void:
	rect.size = Gfx.scaled_size(w, h, mult)
