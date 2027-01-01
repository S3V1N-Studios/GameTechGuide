extends Node2D
## Two reads of the same GDeflate pack. The artwork is a real D3D12 readback.
## The tile reveal is a synchronized replay, independent of the queue timings.
const TILES := 12
const W := 576
const H := 192
const SCALE := 4
const TILE_BYTES := W * H * SCALE * SCALE * 4 / TILES
const CPU := Color("ffbe61")
const GPU := Color("56efd1")
const INK := Color("102136")
const PAPER := Color("f3f8ff")
const MUTED := Color("bdd0e4")
const RAIL := Color("3b536f")

var enabled := false
var art: ImageTexture
var sizes := PackedInt32Array()
var payload := 0
var median_ms := 0.0
var cursor := 0
var held := 0
var visited := 0
var phase := 0.0


func _path_ok(flags: int, gpu: bool) -> bool:
	# IDStorageQueue2 support bits. The low three indicate optimized GPU,
	# built-in GPU shader or CPU. Compute and copy queue flags are separate.
	var mode := flags & 7
	return flags >= 0 and (mode in [1, 2] if gpu else mode == 4)


func _median(values: PackedStringArray) -> float:
	if values.size() != 5:
		return 0.0
	var times := PackedFloat64Array()
	for sample in values:
		if not sample.is_valid_float():
			return 0.0
		var ms := sample.to_float()
		if not is_finite(ms) or ms <= 0.0:
			return 0.0
		times.append(ms)
	times.sort()
	return times[2]


func _read_stats(folder: String, gpu: bool) -> bool:
	var stem := "gpu" if gpu else "cpu"
	var f := FileAccess.open(folder.path_join(stem + ".tsv"), FileAccess.READ)
	if not f:
		return false
	var fields := f.get_line().split("\t")
	if fields.size() != TILES + 3 or fields[0] != stem:
		return false
	if not fields[1].is_valid_int() or not _path_ok(fields[1].to_int(), gpu):
		return false
	if fields[2] != str(TILE_BYTES):
		return false
	for i in TILES:
		if not fields[i + 3].is_valid_int() or fields[i + 3].to_int() != sizes[i]:
			return false
	var ms := _median(f.get_line().split("\t"))
	if gpu == enabled:
		median_ms = ms
	return ms > 0 and f.get_position() == f.get_length()


func _read_capture(folder: String) -> bool:
	var pack := FileAccess.open(folder.path_join("coast.gdf"), FileAccess.READ)
	if not pack or pack.get_length() <= 4 * TILES:
		return false
	for i in TILES:
		var size := pack.get_32()
		if size <= 0 or size >= TILE_BYTES:
			return false
		sizes.append(size)
		payload += size
	if pack.get_length() != payload + 4 * TILES:
		return false
	if not _read_stats(folder, false) or not _read_stats(folder, true):
		return false
	var cpu_pixels := FileAccess.get_file_as_bytes(folder.path_join("cpu.rgba"))
	var gpu_pixels := FileAccess.get_file_as_bytes(folder.path_join("gpu.rgba"))
	if cpu_pixels.size() != TILES * TILE_BYTES or cpu_pixels != gpu_pixels:
		return false
	var pixels := gpu_pixels if enabled else cpu_pixels
	var image := Image.create_from_data(W * SCALE, H * SCALE, false, Image.FORMAT_RGBA8, pixels)
	image.resize(W, H, Image.INTERPOLATE_LANCZOS)
	art = ImageTexture.create_from_image(image)
	return art != null


func build(n, side, vp):
	enabled = side
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if DisplayServer.get_name() == "headless":
		return
	var folder := OS.get_environment("BEACON_NATIVE_" + str(n))
	if folder.is_empty() or not _read_capture(folder):
		push_error("Comparison 329 requires matching DirectStorage CPU and GPU readbacks")


func tick(frame, keys, manual):
	if manual:
		var direction := int(keys.x)
		if direction != 0 and direction != held:
			cursor = clampi(cursor + direction, 0, TILES - 1)
		held = direction
	else:
		cursor = clampi(int(frame) / 10, 0, TILES - 1)
	phase = float(int(frame) % 30) / 30.0
	visited |= 1 << cursor
	queue_redraw()


func verify_implementation() -> bool:
	# Headless tests cover playback, path checks and median selection. The
	# native executable verifies all bytes after every submission on each side.
	return (
		visited == (1 << TILES) - 1 and cursor == TILES - 1
		and _path_ok(25, true) and _path_ok(10, true) and _path_ok(4, false)
		and not _path_ok(4, true) and not _path_ok(25, false) and not _path_ok(5, true)
		and _median(PackedStringArray(["8", "5", "12", "2", "6"])) == 6.0
		and _median(PackedStringArray(["8", "5", "-1", "2", "6"])) == 0.0
	)


func _text(x: float, y: float, words: String, size: int, ink: Color):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)


func _arrow(x: float, tone: Color):
	var y := 33.0
	draw_rect(Rect2(x, y - 2, 28, 4), RAIL)
	draw_rect(Rect2(x + 20 * phase, y - 4, 8, 8), tone)
	draw_colored_polygon(
		PackedVector2Array([Vector2(x + 27, y - 8), Vector2(x + 37, y), Vector2(x + 27, y + 8)]),
		tone
	)


func _stage(x: float, title: String, amount: String, active: bool, tone: Color):
	if active:
		draw_rect(Rect2(x - 10, 5, 160, 57), Color(tone, 0.11))
	_text(x, 26, title, 18, tone if active else MUTED)
	_text(x, 53, amount, 23, PAPER)


func _draw():
	if not art:
		return
	var tone := GPU if enabled else CPU
	draw_rect(Rect2(0, 0, W, 324), INK)
	var packed := "%.1f KiB" % (payload / 1024.0)
	var full := "%.2f MiB" % (TILES * TILE_BYTES / 1048576.0)
	_stage(16, "GDeflate tiles", packed, false, tone)
	_arrow(154, tone)
	_stage(213, "GPU input" if enabled else "CPU unpacks", packed if enabled else full, not enabled, tone)
	_arrow(355, tone)
	_stage(414, "GPU unpacks" if enabled else "GPU input", full, enabled, tone)

	draw_texture(art, Vector2(0, 68))
	var tile_w := W / TILES
	var edge := (cursor + 1) * tile_w
	if edge < W:
		draw_rect(Rect2(edge, 68, W - edge, H), Color(INK, .79))
		for i in range(cursor + 2, TILES):
			draw_rect(Rect2(i * tile_w, 68, 1, H), Color(MUTED, .18))
		draw_rect(Rect2(edge - 2, 68, 3, H), tone)
	for i in TILES:
		draw_rect(Rect2(i * tile_w + 1, 261, tile_w - 2, 5), tone if i <= cursor else RAIL)
	_text(16, 289, "Tile replay   %02d / %d" % [cursor + 1, TILES], 17, MUTED)
	_text(16, 315, "%.1f KiB to %d KiB" % [sizes[cursor] / 1024.0, TILE_BYTES / 1024], 21, PAPER)
	draw_rect(Rect2(282, 274, 2, 42), RAIL)
	_text(306, 289, "Queue median   ·   5 runs", 17, MUTED)
	_text(306, 315, "%.2f ms" % median_ms, 22, tone)
