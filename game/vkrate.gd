extends Node2D
## The native renderer supplies the harbor pixels, the rates returned by the
## fragment shader and the pipeline statistics query for each individual draw.
const SIZE := Vector2i(576, 224)
const GRID := Vector2i(36, 14)
const INK := Color("122539")
const GOLD := Color("ffb83e")
const MINT := Color("39dfc6")
const WHITE := Color("f6fbff")
const DETAIL := Rect2(448, 180, 48, 24)

var id: int
var enabled: bool
var cursor := 0
var crop := DETAIL
var pictures := {}
var maps := {}
var counts: Array[int] = []
var centers: Array[Vector2] = []
var ready_to_draw := false


func build(n, side, _vp):
	id = n
	enabled = side
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if DisplayServer.get_name() == "headless":
		return
	var folder = OS.get_environment("BEACON_NATIVE_" + str(id))
	ready_to_draw = not folder.is_empty() and read_frames(folder)
	if not ready_to_draw:
		push_error("Missing or invalid Vulkan shading rate capture for %d" % id)


func read_frames(folder: String) -> bool:
	var file = FileAccess.open(folder.path_join("rates.tsv"), FileAccess.READ)
	if not file:
		return false
	# Image 0 is the uniform-rate reference for the entire replay. The
	# remaining images each have an independently rendered rate attachment.
	for i in range(26 if id == 299 else 2):
		var row = file.get_line().split("\t")
		if row.size() != 5 or int(row[0]) != i or row[4].length() != GRID.x * GRID.y:
			return false
		var invocations = int(row[1])
		if invocations <= 0 or (i > 0 and invocations >= counts[0]):
			return false
		counts.append(invocations)
		centers.append(Vector2(int(row[2]), int(row[3])))
		if enabled != (i > 0):
			continue
		var bytes = FileAccess.get_file_as_bytes(folder.path_join("pier-%d.rgb" % i))
		if bytes.size() != SIZE.x * SIZE.y * 3:
			return false
		var view = Image.create_from_data(SIZE.x, SIZE.y, false, Image.FORMAT_RGB8, bytes)
		pictures[i] = ImageTexture.create_from_image(view)
		var rates = Image.create(GRID.x, GRID.y, false, Image.FORMAT_RGB8)
		for y in GRID.y:
			for x in GRID.x:
				var rate = row[4][x + GRID.x * y]
				if rate != "1" and rate != "4":
					return false
				rates.set_pixel(x, y, MINT if rate == "1" else GOLD)
		maps[i] = ImageTexture.create_from_image(rates)
	return true


func tick(f, keys, manual):
	if id == 299:
		if manual:
			cursor = clampi(cursor + keys.x - keys.z, 0, 120)
		else:
			cursor = clampi(f, 0, 120)
	elif manual:
		# Inspect a different patch at the same coordinates on both sides.
		var delta = Vector2(keys.x, keys.z) * 2.
		crop.position = (crop.position + delta).clamp(Vector2.ZERO, Vector2(SIZE) - crop.size)
	if ready_to_draw:
		queue_redraw()


func caption(x, y, words, size, color = WHITE):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), words, HORIZONTAL_ALIGNMENT_CENTER, 210, size, color)


func _draw():
	if not ready_to_draw:
		return
	var step = 1 + floori(cursor / 5.)
	var index = step if enabled else 0
	var scene = pictures[index]
	draw_texture(scene, Vector2.ZERO)
	if id == 299:
		# Both panels show the same scripted focus, even on the uniform image.
		var point = centers[step]
		draw_arc(point, 80, 0, TAU, 88, INK, 5., true)
		draw_arc(point, 80, 0, TAU, 88, WHITE, 2.2, true)
		draw_circle(point, 6., INK, true, -1., true)
		draw_circle(point, 3.5, WHITE, true, -1., true)
	draw_rect(crop.grow(1.), INK, false, 4.)
	draw_rect(crop.grow(1.), WHITE, false, 2.)

	draw_rect(Rect2(0, 224, 576, 100), INK)
	caption(-20, 246, "GPU rate map", 17)
	draw_texture_rect(maps[index], Rect2(13, 255, 144, 56), false)
	caption(183, 246, "Fragment shader runs", 17)
	caption(183, 281, str(counts[index]), 30)
	draw_rect(Rect2(209, 296, 14, 14), MINT)
	caption(148, 310, "1 × 1", 18)
	draw_rect(Rect2(299, 296, 14, 14), GOLD)
	caption(238, 310, "4 × 4", 18)
	var zoom = Rect2(418, 238, 144, 72)
	draw_rect(zoom.grow(1.), WHITE, false, 2.)
	draw_texture_rect_region(scene, zoom, crop)
	draw_rect(Rect2(418, 238, 38, 25), INK)
	caption(332, 257, "3×", 16)
