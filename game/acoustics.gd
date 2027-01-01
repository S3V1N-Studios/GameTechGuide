extends Node2D
## The native experiments finish before Godot opens. The meter, live A/B
## switch, traces and downloads share the exact same 48 kHz PCM samples.
const RATE := 48000
const LENGTH := RATE * 4
const SITE := [
	2, 3, 1, 3, 2, 1, 2, 2, 5, 4,
	2, 1, 1, 2, 2, 3, 4, 4,
	5, 9, 5, 0, 1, 6, 9, 5,
	5, 2, 3, 3, 1, 1, 7, 7, 5, 7,
	0, 8, 5, 0, 4, 1,
	0, 8, 8, 1, 0, 6,
	5, 1, 2, 3, 3, 7, 5, 1
]
const GOLD := Color("ffbf58")
const GREEN := Color("60e6c2")
const PALE := Color("c4d4df")
const INK := Color("0b1926")
const WHITE := Color("fbfdff")
var source := ""
var pcm := PackedByteArray()
var peaks := PackedVector2Array()
var metrics := []
var side := 0
var number := 0
var moment := 0.
var recording := false
var view: ImageTexture
var offset := 0
var key_down := false
var player: Monitor

# Only live playback has audio streams. Give the mixer time to release the
# stream on its own thread before the main scene quits on Escape or close.
class Monitor extends Node:
	var voices: Array[AudioStreamPlayer] = []
	var selected := 0
	var closing := false

	# Both WAVs run on the audio thread, even if the GPU stalls. Start the
	# players on one mixer boundary and switch only their gains.
	func start(a: PackedByteArray, b: PackedByteArray):
		for data in [a, b]:
			var clip := AudioStreamWAV.new()
			clip.format = AudioStreamWAV.FORMAT_16_BITS
			clip.mix_rate = RATE
			clip.stereo = true
			clip.data = data
			clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
			clip.loop_end = LENGTH
			var voice := AudioStreamPlayer.new()
			voice.stream = clip
			voice.volume_linear = 1.0 if voices.is_empty() else 0.0
			voices.append(voice)
			add_child(voice)
		AudioServer.lock()
		for voice in voices:
			voice.play()
		AudioServer.unlock()

	func position() -> float:
		var target := int(Input.is_key_pressed(KEY_TAB))
		if selected != target:
			AudioServer.lock()
			voices[selected].volume_linear = 0.0
			voices[target].volume_linear = 1.0
			AudioServer.unlock()
			selected = target
		return voices[0].get_playback_position()

	func _ready():
		get_tree().auto_accept_quit = false
		get_window().close_requested.connect(_finish)

	func _input(event):
		if event is InputEventKey and event.pressed and (closing or event.keycode == KEY_ESCAPE):
			get_viewport().set_input_as_handled()
			_finish()

	func _finish():
		if closing:
			return
		closing = true
		for voice in voices:
			voice.stop()
			voice.stream = null
		await get_tree().create_timer(0.1).timeout
		get_tree().quit()

func _read(path: String) -> PackedByteArray:
	var data := FileAccess.get_file_as_bytes(path)
	# FFmpeg writes fixed, metadata-free, uncompressed stereo WAVs.
	if data.size() < LENGTH * 4 + 44 or data.decode_u32(24) != RATE or data.decode_u16(22) != 2:
		push_error("Invalid stereo recording " + path)
		return PackedByteArray()
	return data.slice(data.size() - LENGTH * 4)

func build(n, right, _vp):
	side = int(right)
	number = n
	var headless := DisplayServer.get_name() == "headless"
	var root := ProjectSettings.globalize_path("res://").get_base_dir().get_base_dir()
	var folder := OS.get_environment("BEACON_NATIVE_" + str(n))
	var trial := folder.path_join("measurements.tsv")
	source = folder.path_join("b.wav" if right else "a.wav")
	if headless:
		source = root.path_join("comparisons/audio/%d-%s.wav" % [n, "b" if right else "a"])
		trial = root.path_join("comparisons/measurements/%d.tsv" % n)
	pcm = _read(source)
	var f := FileAccess.open(trial, FileAccess.READ)
	if not f or pcm.is_empty():
		push_error("Missing measurements or samples for %d" % n)
		return
	f.get_line()
	while not f.eof_reached():
		var fields := f.get_line().split("\t")
		if fields.size() < 6 or fields[1] not in ["median", "value"]:
			break
		var label := fields[2] + (" · median" if fields[1] == "median" else "")
		var unit := "µs" if fields[3] == "us" else fields[3]
		var value := fields[4+side].to_float()
		var digits := str(int(value)) if value == roundf(value) else String.num(value, 3)
		metrics.append([label, digits + ("" if unit == "count" else " " + unit)])
	if not verify_implementation():
		push_error("Missing sound metrics")
		return
	if headless:
		return
	recording = get_tree().current_scene.recording
	var site := int(SITE[n-624])
	var scene := OS.get_environment("BEACON_SOUND_VIEWS").path_join("%d.rgb" % site)
	var raw := FileAccess.get_file_as_bytes(scene)
	if raw.size() != 576*324*3:
		push_error("Invalid voxel view")
		return
	view = ImageTexture.create_from_image(Image.create_from_data(576, 324, false, Image.FORMAT_RGB8, raw))
	# Each column shows peak amplitude of both channels over 375 sample frames.
	peaks.resize(512)
	for x in 512:
		var l := 0
		var r := 0
		for i in range(x*375, (x+1)*375):
			l = maxi(l, absi(pcm.decode_s16(i*4)))
			r = maxi(r, absi(pcm.decode_s16(i*4+2)))
		peaks[x] = Vector2(sqrt(l/32768.), sqrt(r/32768.))
	if not recording and not right:
		var other := _read(folder.path_join("b.wav"))
		if other.is_empty():
			return
		get_tree().current_scene.take_control = true
		get_window().title = ("Beacon Run   /   %d   %s   /   Hold Tab for B, Up/Down for meters, R to replay" % [n, get_tree().current_scene.row[4]])
		player = Monitor.new()
		get_tree().current_scene.add_child(player)
		player.start(pcm, other)
	queue_redraw()

func tick(t, keys, _manual):
	if not view:
		return
	if player and not player.closing:
		get_tree().current_scene.set_meta("sound_time", player.position())
	if recording:
		moment = minf(4., t/60.)
	else:
		moment = get_tree().current_scene.get_meta("sound_time", 0.)
		var z = int(keys.get("z", 0))
		if z != 0 and not key_down:
			offset = posmod(offset+z, metrics.size())
		key_down = z != 0
	queue_redraw()

func save_audio(path: String) -> Error:
	return DirAccess.copy_absolute(source, path)

func verify_implementation() -> bool:
	return pcm.size() == 4 * LENGTH and metrics.size() >= 3 and metrics[-2][0] == "Loudness" and metrics[-1][0] == "True peak"

func _label(x, y, value, color, size, limit=252):
	var font := ThemeDB.fallback_font
	while size>12 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT,-1, size).x>limit:
		size -= 1
	draw_string(font, Vector2(x, y), value, HORIZONTAL_ALIGNMENT_LEFT,-1, size, color)

func _draw():
	if not view:
		return
	var ink := GREEN if side else GOLD
	draw_rect(Rect2(0, 0, 576, 324), INK)
	draw_texture_rect_region(view, Rect2(0, 0, 576, 132), Rect2(0, 92, 576, 132))
	var active := not recording and int(Input.is_key_pressed(KEY_TAB)) == side
	draw_rect(Rect2(13, 13, 128, 30), Color("061424ee"))
	_label(24, 34, "LISTENING" if active else "48 kHz stereo", ink if active else WHITE, 16)
	for k in 5:
		var x := 41+k*128
		draw_line(Vector2(x, 143), Vector2(x, 218), Color("34475a"))
		_label(x-7, 237, str(k)+"s", PALE, 14)
	_label(15, 161, "L", PALE, 15)
	_label(15, 211, "R", PALE, 15)
	var cursor_x := 41+128*moment
	for i in 512:
		var stripe := ink if i+41<=cursor_x else ink.darkened(.39)
		var l := maxf(1., 40*peaks[i].x)
		var r := maxf(1., 40*peaks[i].y)
		draw_rect(Rect2(41+i, 179-l, 1, l), stripe)
		draw_rect(Rect2(41+i, 182, 1, r), stripe)
	draw_line(Vector2(cursor_x, 142), Vector2(cursor_x, 219), WHITE, 2)
	draw_circle(Vector2(cursor_x, 142), 3, WHITE)
	draw_rect(Rect2(0, 247, 576, 77), Color("122735"))
	for i in 2:
		var m = metrics[(i+offset)%metrics.size()]
		var x := 19+i*281
		_label(x, 271, m[0], PALE, 17)
		_label(x, 305, m[1], ink, 26)
