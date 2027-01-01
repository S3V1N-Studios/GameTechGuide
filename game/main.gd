extends Node
## One fixed-step replay, two independent worlds, one framebuffer readback.
const Scenes = {
	"garden": preload("res://garden.gd"),
	"rig": preload("res://rig.gd"),
	"swarm": preload("res://swarm.gd"),
	"sound": preload("res://sound.gd"),
	"harbor": preload("res://harbor.gd"),
	"room": preload("res://room.gd"),
	"run": preload("res://run.gd"),
	"maze": preload("res://maze.gd"),
	"pixels": preload("res://pixels.gd"),
	"trace": preload("res://trace.gd"),
}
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
var warm := 30
var different := false
var started := false
var vendor := ""


func stop(reason):
	printerr("BEACON ERROR: ", reason)
	get_tree().quit(2)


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
	if args.size() > 0:
		item = int(args[0])
	if args.size() > 1:
		output = args[1]
		recording = true
	if not recording:
		Engine.max_fps = RATE
	var f = FileAccess.open("res://cases.tsv", FileAccess.READ)
	while not f.eof_reached():
		var line = f.get_line().split("\t")
		if line.size() == 6 and line[0].is_valid_int() and int(line[0]) == item:
			row = line
			break
	if row.is_empty() or not Scenes.has(row[1]):
		stop("No built-in replay for this entry")
		return
	count = int(row[2])
	initial = int(row[3])
	if item in [1, 2, 13, 14, 16, 27, 39, 279]:
		warm = 100
	print("BEACON setup ", vendor, " ", item, " ", row[4])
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
		add_child(vp)
		var view = TextureRect.new()
		view.position = Vector2(side * W, 48)
		view.size = Vector2(W, H)
		view.texture = vp.get_texture()
		view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(view)
		var bg = ColorRect.new()
		bg.color = Color("102431") if side else Color("242335")
		bg.position = Vector2(side * W, 0)
		bg.size = Vector2(W, 48)
		add_child(bg)
		var tag = Label.new()
		tag.text = "WITH" if side else "WITHOUT"
		tag.add_theme_color_override("font_color", Color("67eed1") if side else Color("ffcf80"))
		tag.add_theme_font_size_override("font_size", 15)
		tag.position = Vector2(16, 12)
		bg.add_child(tag)
		var title = Label.new()
		title.text = row[4]
		title.add_theme_font_size_override("font_size", min(18, int(750.0 / row[4].length())))
		title.size = Vector2(451, 48)
		title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title.position = Vector2(112, 0)
		bg.add_child(title)
		var level = Scenes[row[1]].new()
		vp.add_child(level)
		level.build(item, side == 1, vp)
		level.tick(0, {}, false)
		views.append(vp)
		levels.append(level)
	started = true


func _unhandled_key_input(e):
	if not (e is InputEventKey and e.pressed and not e.echo):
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
	if elapsed > 0 or take_control:
		for level in levels:
			level.tick(elapsed, keys, take_control)
	var now = elapsed
	elapsed += 1
	if recording and now >= initial and (now - initial) % STRIDE == 0:
		busy = true
		await RenderingServer.frame_post_draw
		var image = get_viewport().get_texture().get_image()
		if image == null or image.get_size() != Vector2i(2 * W, H + 48):
			stop("Window capture is not 1152 x 372. Check display scaling.")
			return
		var left = image.get_region(Rect2i(0, 48, W, H))
		var right = image.get_region(Rect2i(W, 48, W, H))
		different = different or left.get_data() != right.get_data()
		if image.save_png(output.path_join("%04d.png" % shot)) != OK:
			stop("Cannot write frame")
			return
		shot += 1
		if shot == count:
			started = false
			if not different:
				stop("The two views are identical. Capture rejected.")
				return
			print("BEACON complete ", item, " ", count)
			get_tree().quit()
		busy = false
