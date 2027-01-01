extends Node
## One fixed-step replay, two independent worlds, one framebuffer readback.
const W = 576
const H = 324
const RATE = 60
const STRIDE = 5
var views: Array[SubViewport] = []
var levels: Array = []
var elapsed := 0
var take_control := false
var recording := false
var output := ""
var item := 520
var row: PackedStringArray
var count := 0
var initial := 0
var shot := 0
var busy := false
var warm := 3
var different := false
var started := false
var vendor := ""
var jobs = []
var scene_root
var pixels
var full_rate := false
var total_jobs := 0
var labels := {}
var manifest := {}
var sounding := {}
var scene_script


static func scene_for(scene_name):
	if not scene_name.is_valid_identifier() or scene_name == "external":
		return null
	return load("res://%s.gd" % scene_name)


func stop(reason):
	printerr("BEACON ERROR: ", reason)
	get_tree().quit(2)


func _next_job():
	if pixels:
		pixels.close()
		pixels = null
	if is_instance_valid(scene_root):
		scene_root.free()
		scene_root = null
	views.clear()
	levels.clear()
	if jobs.is_empty():
		print("BEACON batch complete ",total_jobs)
		get_tree().quit(0) # Individual job errors are explicit in the log.
		return
	var job = jobs.pop_front()
	item = job[0]
	output = job[1]
	shot = 0
	elapsed = 0
	busy = false
	different = false
	started = false
	take_control = false
	warm = 3
	row = manifest.get(item, PackedStringArray())
	total_jobs += 1
	print("BEACON setup ", vendor, " ", item, " ", "Unknown" if row.is_empty() else row[4])
	scene_script = null if row.is_empty() else scene_for(row[1])
	if not scene_script or not scene_script.can_instantiate():
		printerr("BEACON ERROR: Cannot load replay ",item)
		call_deferred("_next_job")
		return
	scene_root = Node.new()
	add_child(scene_root)
	count = int(row[2])
	initial = int(row[3])
	# Let temporal techniques, GPU simulation and auto exposure see all intermediate frames.
	full_rate = item in [68, 69, 70, 75, 144, 200, 228, 1, 2, 11, 13, 14, 16, 27, 39, 213, 214, 216, 221, 222, 223, 224,
		279, 285, 286, 287, 444, 445, 452, 502]
	if item in [1, 2, 13, 14, 16, 27, 39, 279]:
		warm = 100
	elif full_rate:
		warm = 30
	if recording and count > 1:
		pixels = FileAccess.open(output.path_join("frames.rgb"), FileAccess.WRITE)
		if not pixels:
			stop("Cannot open raw capture file.")
			return
	_build_views()


func _ready():
	# Do this before constructing either game world, even on direct editor runs.
	vendor = RenderingServer.get_video_adapter_name()
	var device = RenderingServer.get_video_adapter_type()
	if (
		RenderingServer.get_current_rendering_method() != "forward_plus"
		or RenderingServer.get_rendering_device() == null
	):
		stop("Forward+ is required. No fallback rendering.")
		return
	if (
		device != RenderingDevice.DEVICE_TYPE_DISCRETE_GPU
		and device != RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU
	):
		stop("No physical GPU selected. Detected " + vendor)
		return
	var args = OS.get_cmdline_user_args()
	recording = args.size() > 1
	if recording:
		if args.size() % 2 != 0:
			stop("Expected ID and output directory pairs.")
			return
		for index in range(0, args.size(), 2):
			jobs.append([int(args[index]), args[index + 1]])
	else:
		Engine.max_fps = RATE
		jobs.append([int(args[0]) if args.size() else item, ""])
	var f = FileAccess.open("res://cases.tsv", FileAccess.READ)
	while not f.eof_reached():
		var line = f.get_line().split("\t")
		if line.size() == 6 and line[0].is_valid_int():
			manifest[int(line[0])] = line
	if FileAccess.file_exists("res://panels.tsv"):
		var caption_file = FileAccess.open("res://panels.tsv", FileAccess.READ)
		while not caption_file.eof_reached():
			var line = caption_file.get_line().split("\t")
			if line.size() == 8 and line[0].is_valid_int():
				labels[int(line[0])] = [line[1], line[2]]
				if line[6] == "audio":
					sounding[int(line[0])] = true
	_next_job()


func _build_views():
	DisplayServer.window_set_title(
		(
			"Beacon Run    /    %03d    %s    /    Arrow keys to play, Space to jump, R to replay"
			% [item, row[4]]
		)
	)
	for side in 2:
		var vp = SubViewport.new()
		vp.size = Vector2i(W, H)
		vp.own_world_3d = true
		vp.world_2d = World2D.new()
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		scene_root.add_child(vp)
		var view = TextureRect.new()
		view.position = Vector2(side * W, 48)
		view.size = Vector2(W, H)
		view.texture = vp.get_texture()
		view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		scene_root.add_child(view)
		var bg = ColorRect.new()
		bg.color = Color("102431") if side else Color("242335")
		bg.position = Vector2(side * W, 0)
		bg.size = Vector2(W, 48)
		scene_root.add_child(bg)
		var tag = Label.new()
		tag.text = "B" if side else "A"
		tag.add_theme_color_override("font_color", Color("67eed1") if side else Color("ffcf80"))
		tag.add_theme_font_size_override("font_size", 26)
		tag.position = Vector2(16, 5)
		bg.add_child(tag)
		var title = Label.new()
		title.text = labels.get(item, ["Without  ·  " + row[4], "With  ·  " + row[4]])[side]
		title.add_theme_font_size_override("font_size", min(25, int(870.0 / max(1, title.text.length()))))
		title.size = Vector2(517, 48)
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.position = Vector2(49, 0)
		bg.add_child(title)
		var level = scene_script.new()
		vp.add_child(level)
		level.build(item, side == 1, vp)
		level.tick(0, {}, false)
		views.append(vp)
		levels.append(level)
	started = true


func _unhandled_key_input(e):
	if recording or not (e is InputEventKey and e.pressed and not e.echo):
		return
	if e.keycode == KEY_ESCAPE:
		get_tree().quit(2 if recording else 0)
	elif not recording:
		if e.keycode == KEY_R:
			get_tree().reload_current_scene()
		elif e.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_SPACE, KEY_A, KEY_D, KEY_W, KEY_S]:
			take_control = true


func _process(_dt):
	if not started or busy:
		return
	if warm > 0:
		warm -= 1
		return
	if not recording and not take_control and elapsed > max(240, initial + count * STRIDE + 30):
		started = false
		get_tree().reload_current_scene()
		return
	var keys = {}
	if take_control:
		keys = {
			"x":
			(
				int(Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D))
				- int(Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A))
			),
			"z":
			(
				int(Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S))
				- int(Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W))
			),
			"jump": Input.is_key_pressed(KEY_SPACE)
		}
	# Always simulate every tick. Skip drawing unsampled ticks for stateless rendering.
	var now = initial + shot * STRIDE if recording and not full_rate else elapsed
	while elapsed <= now:
		if elapsed > 0 or take_control:
			for level in levels:
				level.tick(elapsed, keys, take_control)
		elapsed += 1
	if recording and now >= initial and (now - initial) % STRIDE == 0:
		busy = true
		await RenderingServer.frame_post_draw
		var image = get_viewport().get_texture().get_image()
		if image == null or image.get_size() != Vector2i(2 * W, H + 48):
			stop("Window capture is not 1152 x 372. Check display scaling.")
			return
		if not different:
			var left = image.get_region(Rect2i(0, 48, W, H))
			var right = image.get_region(Rect2i(W, 48, W, H))
			different = left.get_data() != right.get_data()
		if count == 1:
			if image.save_png(output.path_join("0000.png")) != OK:
				stop("Cannot write frame")
				return
		else:
			image.convert(Image.FORMAT_RGB8)
			pixels.store_buffer(image.get_data())
			if pixels.get_error() != OK:
				stop("Cannot write frame stream")
				return
		shot += 1
		if shot == count:
			started = false
			if pixels:
				pixels.close()
				pixels = null
			var saved = true
			if sounding.has(item):
				for side in 2:
					var dest = output.path_join("b.wav" if side else "a.wav")
					if not levels[side].has_method("save_audio") or levels[side].save_audio(dest) != OK:
						saved = false
						printerr("BEACON ERROR: Could not save corresponding audio")
			if not different:
				printerr("BEACON ERROR: The two views are identical. Capture rejected.")
			elif saved:
				print("BEACON complete ", item, " ", count)
			call_deferred("_next_job")
		busy = false
