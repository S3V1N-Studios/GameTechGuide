extends Node2D
## A is the game's framebuffer. Every frame, thumbnail and event number on B
## comes from replaying the same frame with the RenderDoc Python API.
const INK := Color("102339")
const PALE := Color("bdd8e8")
const GOLD := Color("ffbb55")
const MINT := Color("49e3ca")
const FRAME := Vector2i(576, 224)
const TILE := Vector2i(192, 112)

var enabled: bool
var images: Array[ImageTexture] = []
var textures: Array[ImageTexture] = []
var events: Array[int] = []
var bindings: Array[int] = []
var cursor := 0
var held := 0
var visited := 0


func build(n, side, vp):
	enabled = side
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if DisplayServer.get_name() == "headless":
		return
	var directory := OS.get_environment("BEACON_NATIVE_" + str(n))
	if directory.is_empty() or not _read_capture(directory):
		images.clear()
		push_error("Missing or inconsistent RenderDoc replay for comparison 324")


func _load_image(path: String, size: Vector2i) -> ImageTexture:
	if not FileAccess.file_exists(path):
		return null
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() != size.x * size.y * 4:
		return null
	var image := Image.create_from_data(size.x, size.y, false, Image.FORMAT_RGBA8, bytes)
	return ImageTexture.create_from_image(image)


func _read_capture(directory: String) -> bool:
	if not enabled:
		images.append(_load_image(directory.path_join("final.rgba"), FRAME))
		return images[0] != null
	var path := directory.path_join("events.tsv")
	if not FileAccess.file_exists(path):
		return false
	for line in FileAccess.get_file_as_string(path).split("\n", false):
		var fields := line.split("\t")
		if fields.size() != 2 or not fields[0].is_valid_int() or not fields[1].is_valid_int():
			return false
		var event := int(fields[0])
		var texture_index := int(fields[1])
		if event <= 0 or (not events.is_empty() and events.back() >= event):
			return false
		if texture_index != int(events.size() == 4):
			return false
		bindings.append(texture_index)
		events.append(event)
	if events.size() != 6:
		return false
	for i in 6:
		var shot := _load_image(directory.path_join("draw%d.rgba" % (i + 1)), FRAME)
		if not shot:
			return false
		images.append(shot)
	for i in 2:
		var bound := _load_image(directory.path_join("tex%d.rgba" % i), TILE)
		if not bound:
			return false
		textures.append(bound)
	return true


func tick(frame, keys, manual):
	if not enabled:
		return
	if manual:
		var direction := int(keys.x)
		if direction != 0 and direction != held:
			cursor = clampi(cursor + direction, 0, 5)
		held = direction
	else:
		# Linger on the incorrect draw for a second, then finish the frame.
		cursor = 5 if frame >= 145 else mini(4, int(frame) / 20)
	visited |= 1 << cursor
	queue_redraw()


func verify_implementation() -> bool:
	# The windowless test checks traversal only. The native helper independently
	# verifies all six readbacks and bindings against the original GPU frame.
	return (visited == 63 and cursor == 5) if enabled else (visited == 0 and cursor == 0)


func _text(x: float, y: float, words: String, size: int, ink: Color):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)


func _draw():
	if images.is_empty():
		return
	draw_texture(images[cursor], Vector2.ZERO)
	draw_rect(Rect2(0, 224, 576, 100), INK)
	if not enabled:
		_text(19, 265, "Loading dock", 26, GOLD)
		_text(19, 301, "One crate has the wrong texture.", 22, Color.WHITE)
		return
	var slot := Rect2(192 * (cursor % 3) + 2, 112 * (cursor / 3) + 2, 188, 108)
	var index := bindings[cursor]
	var highlight := GOLD if index == 1 else MINT
	draw_rect(slot, highlight, false, 4)
	_text(18, 264, "Draw %d of 6" % (cursor + 1), 25, highlight)
	_text(18, 301, "Event %d" % events[cursor], 21, PALE)
	draw_rect(Rect2(205, 240, 2, 68), Color("315374"))
	_text(231, 263, "Bound texture", 20, PALE)
	_text(231, 301, "Checkerboard" if index else "Wood", 24, Color.WHITE)
	draw_texture_rect(textures[index], Rect2(435, 239, 120, 70), false)
