extends Node2D
## Both images come from one compute dispatch on a physical Vulkan adapter.
## Files only live for this invocation of ./capture or ./capture --play.
const SIZE := Vector2i(576, 280)
const BYTES := SIZE.x * SIZE.y * 4
var enabled := false
var image: ImageTexture
var caption := ""


func build(id: int, side: bool, _vp: SubViewport):
	enabled = side
	if DisplayServer.get_name() == "headless":
		return
	var folder := OS.get_environment("BEACON_NATIVE_" + str(id))
	if folder.is_empty():
		push_error("Run ./capture --play %d to build both views." % id)
		return
	var pair := FileAccess.get_file_as_bytes(folder.path_join("rays.rgba"))
	var numbers := FileAccess.get_file_as_string(folder.path_join("hits.txt")).strip_edges().split(" ")
	if pair.size() != 2 * BYTES or numbers.size() != 2 or int(numbers[1]) <= 0:
		push_error("Invalid Vulkan ray-query readback")
		return
	var start := BYTES if side else 0
	image = ImageTexture.create_from_image(Image.create_from_data(
		SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8, pair.slice(start, start + BYTES)
	))
	if id == 79:
		caption = numbers[1] + " reflection rays hit the island" if side else "Water shows the sky alone"
	else:
		caption = numbers[1] + " paths to the sun blocked" if side else "No check for blockers"


func tick(_frame, _keys, _manual):
	queue_redraw()


func _draw():
	if image:
		draw_texture(image, Vector2.ZERO)
		draw_rect(Rect2(0, 280, 576, 44), Color("122539"))
		draw_string(ThemeDB.fallback_font, Vector2(0, 309), caption,
			HORIZONTAL_ALIGNMENT_CENTER, 576, 21, Color("39dfc6" if enabled else "ffb83e"))
