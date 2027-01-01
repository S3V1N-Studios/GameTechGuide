extends "res://rtx_view.gd"
## NVIDIA DLSS, DLAA and Ray Reconstruction. The magnifier samples the same
## output image that is visible above it, with no smoothing or added detail.
const CROP := Vector2i(80, 40)
var home := Vector2i.ZERO
var corner := Vector2i.ZERO


func build(id: int, side: bool, viewport: SubViewport):
	open_pair(id, side, viewport, OS.get_environment("BEACON_NATIVE_" + str(id)), 17 if id == 292 else 24)
	match id:
		215:
			home = Vector2i(276, 108)
			caption = "288 × 144  →  576 × 288"
		291:
			home = Vector2i(244, 32)
			caption = "576 × 288  •  Native size"
		292:
			caption = "576 × 288  •  One reflection ray per water pixel"
	corner = home


func tick(frame, keys, manual):
	super.tick(frame, keys, manual)
	if manual and n != 292:
		corner = (corner + Vector2i(keys.x, keys.z)).clamp(Vector2i.ZERO, Vector2i(WIDTH, HEIGHT) - CROP)
		if keys.jump:
			corner = home
		queue_redraw()


func _draw():
	super._draw()
	if not texture or n == 292:
		return
	var region := Rect2(Vector2(corner), Vector2(CROP))
	var zoom := Rect2(325, 195, 240, 120)
	if region.intersects(zoom.grow(6)):
		zoom.position = Vector2(10, 6)
	var accent := MINT if enabled else GOLD
	draw_rect(region.grow(1), DARK, false, 3)
	draw_rect(region.grow(1), accent, false, 1.5)
	draw_rect(zoom.grow(4), DARK)
	draw_rect(zoom.grow(2), accent)
	draw_texture_rect_region(texture, zoom, region)
	draw_string(ThemeDB.fallback_font, Vector2(231, 313), "3× detail",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)
