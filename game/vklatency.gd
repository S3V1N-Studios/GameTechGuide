extends Node2D
## Slow playback aligned to the trigger sample in each real Vulkan trace.
## Advance the scene only when the GPU completed that particular image.
const WIDTH := 576
const HEIGHT := 200
const FRAME_BYTES := WIDTH * HEIGHT * 4
const FRAMES := 16
const TRIALS := 5
const FIRE := 6
const SAMPLE_TICK := 20
const LONGEST_TICK := 80
const NAVY := Color("122539")
const DARK := Color("091b2c")
const GOLD := Color("ffb83e")
const MINT := Color("39dfc6")
const WHITE := Color("f6fbff")
const PALE := Color("b0ccdf")
var images: Array[ImageTexture] = []
var ends := PackedInt64Array()
var before_gpu := 0
var latency := 0
var longest := 0
var cursor := 0
var visited := 0


func _load_reports(path: String, side: int) -> bool:
	var file := FileAccess.open(path.path_join("latency.tsv"), FileAccess.READ)
	if not file:
		return false
	# The native helper sorts whole trials by trigger latency. Retain the
	# complete sequence belonging to the median, including older GPU jobs.
	for panel in 2:
		var previous := 0
		for trial in TRIALS:
			var last_id := -1
			var last_end := 0
			var rows := []
			for frame in FRAMES:
				var fields := file.get_line().split("\t")
				if fields.size() != 8 or not fields[7].is_valid_float() or fields[7].to_float() <= 0.0:
					return false
				for column in 7:
					if not fields[column].is_valid_int():
						return false
				if int(fields[0]) != panel or int(fields[1]) != trial or int(fields[2]) != frame:
					return false
				var present_id := int(fields[3])
				var sample := int(fields[4])
				var start := int(fields[5])
				var end := int(fields[6])
				if sample <= 0 or start < sample or end <= start or end <= last_end:
					return false
				if last_id >= 0 and present_id != last_id + 1:
					return false
				last_id = present_id
				last_end = end
				rows.append([sample, start, end])
			var origin: int = rows[FIRE][0]
			var duration: int = rows[FIRE][2] - origin
			if duration < previous:
				return false
			previous = duration
			if trial == TRIALS / 2:
				longest = maxi(longest, duration)
				if panel == side:
					before_gpu = rows[FIRE][1] - origin
					latency = duration
					for row in rows:
						ends.append(row[2] - origin)
	return ends.size() == FRAMES and ends[FIRE] == latency and ends[0] <= _time(0) and ends[-1] >= _time(120)


func _load_frames(path: String, side: int) -> bool:
	var data := FileAccess.get_file_as_bytes(path.path_join("side%d.rgba" % side))
	if data.size() != FRAME_BYTES * FRAMES:
		return false
	for i in FRAMES:
		var bytes := data.slice(i * FRAME_BYTES, (i + 1) * FRAME_BYTES)
		var image := Image.create_from_data(WIDTH, HEIGHT, false, Image.FORMAT_RGBA8, bytes)
		images.append(ImageTexture.create_from_image(image))
	return true


func build(n, side, vp):
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if DisplayServer.get_name() == "headless":
		return
	var folder := OS.get_environment("BEACON_NATIVE_" + str(n))
	if folder.is_empty() or not _load_reports(folder, int(side)) or not _load_frames(folder, int(side)):
		push_error("Missing or invalid VK_NV_low_latency2 recording for #322")
		images.clear()


func tick(f, keys, manual):
	if manual:
		cursor = clampi(cursor + int(keys.x), 0, 120)
	else:
		cursor = mini(f, 120)
	if cursor % 5 == 0:
		visited |= 1 << (cursor / 5)
	queue_redraw()


func _time(step: int) -> float:
	return float(step - SAMPLE_TICK) * longest / (LONGEST_TICK - SAMPLE_TICK)


func _completed(elapsed: float) -> int:
	var index := -1
	for time in ends:
		if time > elapsed:
			break
		index += 1
	return index


func verify_implementation() -> bool:
	# Native checks validate every input marker and image. The headless
	# replay verifies the same scrub range and cue placement as capture.
	if cursor != 120 or visited != (1 << 25) - 1:
		return false
	if DisplayServer.get_name() == "headless":
		return true
	return (
		images.size() == FRAMES and _completed(latency - 1) == FIRE - 1
		and _completed(latency) == FIRE and _time(SAMPLE_TICK) == 0
		and _time(LONGEST_TICK) == longest
	)


func _text(x, y, words, size, tint):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _draw():
	if images.is_empty():
		return
	var elapsed := _time(cursor)
	var index := _completed(elapsed)
	draw_texture(images[index], Vector2.ZERO)
	draw_rect(Rect2(0, HEIGHT, WIDTH, 324 - HEIGHT), NAVY)
	var status := "READY" if elapsed < 0 else ("FIRE" if elapsed < latency else "GPU DONE")
	var tint := PALE if elapsed < 0 else (GOLD if elapsed < latency else MINT)
	draw_circle(Vector2(25, 224), 7, tint, true, -1, true)
	_text(42, 231, status, 19, tint)
	_text(194, 231, "Input to GPU end", 19, WHITE)
	_text(420, 232, "%.2f ms" % (latency / 1000.0), 24, WHITE)
	var scale_us := 536.0 / longest
	var waiting := scale_us * before_gpu
	var drawing := scale_us * (latency - before_gpu)
	draw_rect(Rect2(20, 248, 536, 20), DARK)
	draw_rect(Rect2(20, 248, waiting, 20), GOLD)
	draw_rect(Rect2(20 + waiting, 248, drawing, 20), MINT)
	# The white hand advances at the same speed on both panels.
	var hand := 20.0 + clampf(elapsed * scale_us, 0.0, 536.0)
	draw_rect(Rect2(hand - 2, 242, 4, 32), WHITE)
	_text(19, 302, "Before GPU    %.2f ms" % (before_gpu / 1000.0), 18, GOLD)
	_text(313, 302, "GPU interval    %.2f ms" % ((latency - before_gpu) / 1000.0), 18, MINT)
