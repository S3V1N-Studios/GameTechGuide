extends Node2D
## The native Vulkan pass checks the shared input and both outputs before
## saving. The magnifier uses nearest sampling to show the actual output pixels.

const OUTPUT := Vector2i(576, 288)
const INITIAL := Vector2i(252, 38)
const CROP := Vector2i(80, 40)
const DETAIL := Rect2(245, 122, 320, 160)
const NAVY := Color("122539")
const MINT := Color("39dfc6")
var result: ImageTexture
var corner := INITIAL


func build(n, side, vp):
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if DisplayServer.get_name() == "headless":
		return
	var directory = OS.get_environment("BEACON_NATIVE_" + str(n))
	if directory.is_empty():
		push_error("Run example 289 through capture to generate the two Vulkan scaler outputs.")
		return
	var path = directory.path_join("nis.rgba" if side else "linear.rgba")
	var pixels = FileAccess.get_file_as_bytes(path)
	if pixels.size() != 4 * OUTPUT.x * OUTPUT.y:
		push_error("Missing or incomplete Vulkan image at " + path)
		return
	var img = Image.create_from_data(OUTPUT.x, OUTPUT.y, false, Image.FORMAT_RGBA8, pixels)
	result = ImageTexture.create_from_image(img)
	queue_redraw()


func tick(_frame, keys, manual):
	if manual:
		corner = (corner + Vector2i(keys.x, keys.z)).clamp(Vector2i.ZERO, OUTPUT - CROP)
		if keys.jump:
			corner = INITIAL
		queue_redraw()


func _draw():
	if not result:
		return
	draw_texture(result, Vector2.ZERO)
	var area = Rect2(Vector2(corner), Vector2(CROP))
	# Keep the magnifier on the other side when inspecting the lower right.
	var zoom = DETAIL
	if area.intersects(zoom.grow(5)):
		zoom.position.y = 6
		if area.intersects(zoom.grow(5)):
			zoom.position = Vector2(10, 122)
	draw_line(area.position + Vector2(0, area.size.y), zoom.position, MINT, 1.75, true)
	draw_rect(area.grow(1.5), MINT, false, 2.)
	draw_rect(zoom.grow(4), NAVY)
	draw_rect(zoom.grow(2), MINT)
	draw_texture_rect_region(result, zoom, area)
	draw_rect(Rect2(0, 288, 576, 36), NAVY)
	draw_string(ThemeDB.fallback_font, Vector2(16,313), "288 × 144   →   576 × 288",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(247,313), "4× detail",
		HORIZONTAL_ALIGNMENT_CENTER, 316, 18, MINT)
