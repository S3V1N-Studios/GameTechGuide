extends Node2D
## Show the two offscreen Vulkan renders alongside the fragment counters.
## The native runner checks every counter, color and depth before saving.

const W := 576
const H := 236
const INK := Color("122539")
const MINT := Color("39dfc6")
const GOLD := Color("ffb83e")
const PALE := Color("c7dbeb")
const MAP := Rect2(369, 241, 192, 78)

var id: int
var enabled: bool
var picture: ImageTexture
var workload: ImageTexture
var total: int
var probe: Vector2i
var probe_runs: int


func build(n, side, _viewport):
	id = n
	enabled = side
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if DisplayServer.get_name() == "headless":
		return
	var directory := OS.get_environment("BEACON_NATIVE_" + str(id))
	if directory.is_empty() or not _read_frame(directory):
		push_error("Missing or invalid Vulkan depth comparison for #%d" % id)


func _read_frame(directory: String) -> bool:
	var path := directory.path_join("counts.tsv")
	if not FileAccess.file_exists(path):
		return false
	var fields := FileAccess.get_file_as_string(path).strip_edges().split("\t")
	if fields.size() != 5 or int(fields[0]) != id:
		return false
	var prefix := directory.path_join("b" if enabled else "a")
	var rgba := FileAccess.get_file_as_bytes(prefix + ".rgba")
	var counts := FileAccess.get_file_as_bytes(prefix + ".work")
	if rgba.size() != W * H * 4 or counts.size() != W * H:
		return false
	probe = Vector2i(int(fields[3]), int(fields[4]))
	if not Rect2i(0, 0, W, H).has_point(probe):
		return false
	probe_runs = counts[probe.y * W + probe.x]
	total = 0
	var shaded := PackedByteArray()
	shaded.resize(W * H * 3)
	for i in counts.size():
		var count := counts[i]
		if count == 0 or (enabled and count != 1):
			return false
		total += count
		# The game image supplies the light and dark detail in this map.
		# Its colors encode measured single and repeated invocations.
		var color := MINT if count == 1 else GOLD
		var value := .44 + .56 * rgba[4 * i + 1] / 255.
		shaded[3 * i] = int(color.r8 * value)
		shaded[3 * i + 1] = int(color.g8 * value)
		shaded[3 * i + 2] = int(color.b8 * value)
	if total != int(fields[2 if enabled else 1]) or (not enabled and probe_runs < 2):
		return false
	picture = ImageTexture.create_from_image(Image.create_from_data(W, H, false, Image.FORMAT_RGBA8, rgba))
	workload = ImageTexture.create_from_image(Image.create_from_data(W, H, false, Image.FORMAT_RGB8, shaded))
	return true


func tick(_frame, _keys, _manual):
	pass


func _marker(p: Vector2, radius: float):
	var rect := Rect2(p - Vector2.ONE * radius, Vector2.ONE * radius * 2.)
	draw_rect(rect, INK, false, 5.)
	draw_rect(rect, Color.WHITE, false, 2.)
	draw_circle(p, 1.5, Color.WHITE)


func _label(p: Vector2, text: String, size: int, color: Color):
	draw_string(ThemeDB.fallback_font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw():
	if not picture:
		return
	draw_texture(picture, Vector2.ZERO)
	draw_rect(Rect2(0, H, W, 324 - H), INK)
	draw_texture_rect(workload, MAP, false)
	var number := "%d,%03d" % [total / 1000, total % 1000]
	_label(Vector2(15, 273), number, 31, MINT if enabled else GOLD)
	_label(Vector2(152, 271), "shader runs", 20, Color.WHITE)
	if id == 247:
		var text := "One extra depth draw" if enabled else "No extra depth draw"
		_label(Vector2(15, 306), text, 21, PALE)
	else:
		var text := "Wall pixel     %d %s" % [probe_runs, "run" if probe_runs == 1 else "runs"]
		_label(Vector2(15, 306), text, 21, PALE)
		_marker(Vector2(probe), 8.)
		_marker(MAP.position + Vector2(probe) * MAP.size / Vector2(W, H), 4.)
	for i in 2:
		draw_rect(Rect2(289, 256 + 31 * i, 16, 16), GOLD if i else MINT)
		_label(Vector2(314, 272 + 31 * i), "2+" if i else "1", 19, Color.WHITE)
