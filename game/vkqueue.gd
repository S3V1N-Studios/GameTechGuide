extends Node2D
## Both panels use the same nanosecond scale. Show all six timestamps from
## a single measured run, never a reconstructed timeline of per-pass medians.
const WIDTH := 576
const HEIGHT := 168
const COUNT := 31
const NAVY := Color("122539")
const DARK := Color("0b1a2a")
const WHITE := Color("f6fbff")
const GREY := Color("b7d0e6")
const GOLD := Color("ffb83e")
const MINT := Color("39dfc6")
const SKY := Color("87bfff")
var picture: ImageTexture
var timeline: PackedFloat64Array
var span := 0.0


func _intersection(a: float, b: float, c: float, d: float) -> float:
	return maxf(0.0, minf(b, d) - maxf(a, c))


func _ordered(t: PackedFloat64Array, parallel: bool) -> bool:
	if t.size() != 6 or minf(t[0], t[2]) != 0.0:
		return false
	for i in [0, 2, 4]:
		if not is_finite(t[i]) or not is_finite(t[i + 1]) or t[i] >= t[i + 1]:
			return false
	return (parallel or t[1] <= t[2]) and t[4] >= maxf(t[1], t[3])


func _load_trace(path: String, side: bool) -> bool:
	var runs := [[], []]
	var source := FileAccess.open(path.path_join("traces.tsv"), FileAccess.READ)
	if not source:
		return false
	while not source.eof_reached():
		var row := source.get_line().split("\t")
		if row.size() == 1 and row[0].is_empty():
			continue
		if row.size() != 7 or row[0] not in ["0", "1"]:
			return false
		var t := PackedFloat64Array()
		for i in range(1, 7):
			if not row[i].is_valid_float():
				return false
			t.append(row[i].to_float())
		if not _ordered(t, row[0] == "1"):
			return false
		runs[row[0].to_int()].append(t)
	for index in runs.size():
		var group = runs[index]
		if group.size() != COUNT:
			return false
		# Select the first capture at the median total duration, including ties.
		var durations = group.map(func(t): return t[5])
		var ordered = durations.duplicate()
		ordered.sort()
		var median = ordered[COUNT / 2]
		span = maxf(span, median)
		if index == int(side):
			timeline = group[durations.find(median)]
	return true


func build(n, side, _vp):
	if DisplayServer.get_name() == "headless":
		return
	var path := OS.get_environment("BEACON_NATIVE_" + str(n))
	if path.is_empty() or not _load_trace(path, side):
		push_error("Missing or invalid native Vulkan timestamps for #229")
		return
	var raw := FileAccess.get_file_as_bytes(path.path_join("side%d.rgba" % int(side)))
	if raw.size() != WIDTH * HEIGHT * 4:
		push_error("Missing or truncated native Vulkan pixels for #229")
		return
	var frame := Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8, raw)
	picture = ImageTexture.create_from_image(frame)
	queue_redraw()


func tick(_frame, _keys, _manual):
	pass


func verify_implementation() -> bool:
	if DisplayServer.get_name() != "headless":
		return picture != null and timeline.size() == 6 and span >= timeline[5]
	# Independent CPU-only test for the display's interval arithmetic. Count
	# unit intervals common to every pair of ranges, including nested jobs.
	# Native image equality and dependency checks run in native/vkqueue/main.cpp.
	for a in range(6):
		for b in range(a + 1, 7):
			for c in range(6):
				for d in range(c + 1, 7):
					var count := 0
					for unit in range(6):
						count += int(unit >= a and unit < b and unit >= c and unit < d)
					if _intersection(a, b, c, d) != count:
						return false
	return true


func _text(x, y, label, size, color):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _ms(ns: float) -> String:
	if ns > 0.0 and ns < 1000.0:
		return "<0.001 ms"
	return "%.3f ms" % (ns * 0.000001)


func _draw():
	if not picture:
		return
	draw_rect(Rect2(0, 0, WIDTH, 324), NAVY)
	draw_texture(picture, Vector2.ZERO)
	var left := 112.0
	var length := 334.0
	var scale_ns := length / span
	var overlap := _intersection(timeline[0], timeline[1], timeline[2], timeline[3])
	if overlap > 0.0:
		var overlap_start := left + maxf(timeline[0], timeline[2]) * scale_ns
		draw_rect(Rect2(overlap_start, 174, overlap * scale_ns, 57), Color(MINT, 0.16))
	for i in 3:
		var y := 180 + i * 30
		var tint: Color = [GOLD, MINT, SKY][i]
		var duration := timeline[i * 2 + 1] - timeline[i * 2]
		var start := left + timeline[i * 2] * scale_ns
		_text(15, y + 14, ["Hills", "Dust", "Combine"][i], 18, tint)
		draw_rect(Rect2(left, y, length, 16), DARK)
		draw_rect(Rect2(start, y, duration * scale_ns, 16), tint)
		_text(461, y + 14, _ms(duration), 17, WHITE)
	draw_rect(Rect2(0, 265, WIDTH, 59), DARK)
	_text(15, 290, "Overlap   " + _ms(overlap), 20, MINT if overlap > 0.0 else WHITE)
	_text(305, 290, "Total   " + _ms(timeline[5]), 20, WHITE)
	_text(15, 314, "GPU timestamps    ·    Median total from %d runs" % COUNT, 16, GREY)
