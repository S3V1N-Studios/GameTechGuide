extends Node2D
## The native helper finishes both trials before the game opens. Replay, readback
## and captions are untimed. Both views share the same summary and bar scale.
const SIZE := Vector2i(576, 324)
const STRIDE := 5
const PANEL := Color("0c1c2af7")
const WHITE := Color("f3f9fe")
const SOFT := Color("bfcedb")
const GOLD := Color("ffca73")
const MINT := Color("68edd1")
var frames: Array[ImageTexture] = []
var metrics: Array = []
var side := 0
var frame := 0
var offset := 0
var last_z := 0
var show_hud := false
var last_jump := false
var headless := false
var item := 0

func _read_report(path: String) -> bool:
	var table := FileAccess.open(path, FileAccess.READ)
	if not table or table.get_line() != "case\tstatistic\tmetric\tunit\tA\tB":
		return false
	while not table.eof_reached():
		var row := table.get_line().split("\t")
		if row.size() != 6:
			return false
		if row[1] not in ["median", "value"]:
			break
		if row[0].to_int() != item or not row[4].is_valid_float() or not row[5].is_valid_float():
			return false
		var a := row[4].to_float()
		var b := row[5].to_float()
		if not is_finite(a) or not is_finite(b) or minf(a, b) < 0:
			return false
		var unit := row[3]
		if unit == "ms" and minf(a, b) < 0.1:
			a *= 1000
			b *= 1000
			unit = "us"
		if unit == "us":
			unit = "µs"
		elif unit == "B":
			unit = "bytes"
		elif unit == "count":
			unit = ""
		metrics.append([row[2], unit, a, b, row[1]])
	return metrics.size() >= 2

func build(n, right, _vp):
	item = n
	side = int(right)
	show_hud = item <= 597 or (item >= 611 and item not in [618, 619])
	headless = DisplayServer.get_name() == "headless"
	if headless:
		var root := ProjectSettings.globalize_path("res://").get_base_dir().get_base_dir()
		if not _read_report(root.path_join("comparisons/measurements/%d.tsv" % n)):
			push_error("Cannot read published voxel measurements for %d" % n)
		return
	var folder := OS.get_environment("BEACON_NATIVE_" + str(n))
	if folder.is_empty() or not _read_report(folder.path_join("measurements.tsv")):
		push_error("Invalid voxel measurements for %d" % n)
		return
	var source := FileAccess.open(folder.path_join("side%d.rgba" % side), FileAccess.READ)
	var frame_bytes := SIZE.x * SIZE.y * 4
	if not source or source.get_length() == 0 or source.get_length() % frame_bytes != 0:
		push_error("Truncated voxel frames for %d" % n)
		return
	while source.get_position() < source.get_length():
		var image := Image.create_from_data(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8, source.get_buffer(frame_bytes))
		frames.append(ImageTexture.create_from_image(image))
	if side == 0:
		var driver = get_tree().current_scene
		if driver and "recording" in driver and not driver.recording:
			var controls := "Space toggles meters, Up/Down change metrics"
			if frames.size() > 1:
				controls += ", Left/Right step frames"
			DisplayServer.window_set_title(
				"Beacon Run    /    %03d    %s    /    %s, R replays" % [item, driver.row[4], controls]
			)
	queue_redraw()

func tick(t, keys, manual):
	if headless or frames.is_empty():
		return
	var next := mini(int(t / STRIDE), frames.size() - 1)
	if manual:
		var jump := bool(keys.get("jump", false))
		if jump and not last_jump:
			show_hud = not show_hud
			queue_redraw()
		last_jump = jump
		var z := int(keys.get("z", 0))
		if z != 0 and last_z == 0:
			offset = posmod(offset + z, metrics.size())
			show_hud = true
			queue_redraw()
		last_z = z
		next = frame
		if t % STRIDE == 0:
			next = posmod(frame + int(keys.get("x", 0)), frames.size())
	if frame != next:
		frame = next
		queue_redraw()

func _value(num: float) -> String:
	if num == roundf(num):
		var digits := str(int(num))
		var i := digits.length() - 3
		while i > 0:
			digits = digits.insert(i, ",")
			i -= 3
		return digits
	return String.num(num, 3 if num < 10 else 2 if num < 100 else 1)

func _label(x, y, text, size, color):
	var font := ThemeDB.fallback_font
	while size > 12 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 250:
		size -= 1
	draw_string(font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw():
	if frames.is_empty():
		return
	draw_texture(frames[frame], Vector2.ZERO)
	if not show_hud:
		return
	draw_rect(Rect2(0, 245, SIZE.x, 79), PANEL)
	var ink := MINT if side else GOLD
	for i in 2:
		var m = metrics[(i + offset) % metrics.size()]
		var x := 20 + i * 284
		var value: float = m[2 + side]
		var fraction := value / maxf(0.0000001, maxf(m[2], m[3]))
		_label(x, 268, m[0] + (" · median" if m[4] == "median" else ""), 16, SOFT)
		var unit: String = m[1]
		if value == 1.0 and unit in ["calls", "buffers", "maps", "cells", "bytes", "tris"]:
			unit = unit.trim_suffix("s")
		_label(x, 299, _value(value) + (" " if not unit.begins_with("/") else "") + unit, 26, WHITE)
		draw_rect(Rect2(x, 310, 244, 4), Color("334755"))
		draw_rect(Rect2(x, 310, 244 * fraction, 4), ink)

func verify_implementation() -> bool:
	if metrics.size() < 2 or _value(131072) != "131,072":
		return false
	var timed := false
	for m in metrics:
		if m[4] == "median" and m[1] in ["ms", "µs"]:
			timed = true
	return timed and (headless or frames.size() > 0)
