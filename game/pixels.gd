extends Node2D
## A second, 2D platformer. Original sprite patterns are decoded to textures at startup.
const HERO = [
	"....kkkkkk......",
	"...kgyyyygk.....",
	"..kgyyyygygk....",
	"..kyykkkkkkk....",
	".kgggkkwkkwkk...",
	".kkkkkkkkkkkk...",
	"...kggkkkkk.....",
	".ttkttttttk.....",
	"tt.krrrrrrk.....",
	"..kgrryyrrgk....",
	"..kkrrrrrrkk....",
	"...kggggggk.....",
	"...kkkkkkkk.....",
	"....knk.knk.....",
	"...kkkk.kkkk....",
	"................"
]
const GEM = ["..kkk..", ".kyyyk.", "kywwwyk", "ktgygtk", ".ktttk.", "..kkk.."]
const PALETTE = {
	"k": "172337", "g": "ee8923", "y": "ffdf62", "w": "fffdeb", "n": "2c546e", "t": "28dbbd", "r": "da3946"
}
const BLUE = {"y": "8df7ff", "g": "398cef", "r": "6d55cd"}
const INK = Color("122539")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const WHITE = Color("fff8ea")
const SKY = Color("8acddf")
const PINE = Color("16575c")
const RED = Color("f46957")
const ROAD = Color("eec079")
const FLOOR_Y = 255
const TARGET_RADIUS = 104.0
var id: int
var enabled: bool
var frame: int
var spr_a: Texture2D
var spr_b: Texture2D
var gem: Texture2D
var panel: Control
var instruction: Label
var x = 74.0
var y = 0.0
var vy = 0.0
var moving = false
var pressed = false
var running = false
var collected = false
var mapped_key = "Space"
var strokes = {}
var timeline = []
var shift = 0.0
var raw_x = 52.0
var slow_x = 52.0
var pull_y = 0.0
var strength = 0.75
var trails = [PackedVector2Array(), PackedVector2Array()]
const RATE = 12000
const BLOCK = RATE / 60
var voice = PackedByteArray()
var pcm = PackedByteArray()
var output: AudioStreamGeneratorPlayback
var view_angle = 0.0
var aim_angle = 0.0
var last_ring = -500
var shot_angle = 0.0
var shot_age = -1
var hit_red = false
var pressed_w = false
var menu = false


func pattern_image(pattern, alt = false) -> Image:
	var pixels = Image.create_empty(pattern[0].length(), pattern.size(), false, Image.FORMAT_RGBA8)
	for row in pattern.size():
		for col in pattern[row].length():
			var key = pattern[row][col]
			if key in PALETTE:
				var tint = BLUE.get(key, PALETTE[key]) if alt else PALETTE[key]
				pixels.set_pixel(col, row, Color(tint))
	return pixels


func decode(pattern, alt = false):
	return ImageTexture.create_from_image(pattern_image(pattern, alt))


func build(n, side, vp):
	id = n
	if id == 396:
		x = 288
	enabled = side
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr_a = decode(HERO, enabled and id == 308)
	var stride = HERO.duplicate()
	stride[7] = "..tkttttttk....."
	stride[8] = "tttkrrrrrrk....."
	stride[13] = "..knk....knk...."
	stride[14] = ".kkkk....kkkk..."
	spr_b = decode(stride)
	gem = decode(GEM)
	if (id == 256 and not enabled) or (id == 257 and enabled):
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if id in [312, 404]:
		build_panel()
	if id == 305:
		build_boots()
	if id == 403:
		setup_device_input(vp)
	if id in [406, 407]:
		if id == 406:
			voice = Marshalls.base64_to_raw(preload("res://sound_voice.gd").PCM)
		if enabled and DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() < 2:
			# Play one copy of the shared events. Both captures keep their own identical PCM.
			var player = AudioStreamPlayer.new()
			var channel = AudioStreamGenerator.new()
			channel.mix_rate = RATE
			channel.buffer_length = 0.18
			player.stream = channel
			add_child(player)
			player.play()
			output = player.get_stream_playback()


func sound_step(f):
	# The replay, WAV and live mix all share the same 60 Hz event clock.
	var record = f <= 200
	var offset = pcm.size()
	if record:
		pcm.resize(offset + BLOCK * 4)
	for i in BLOCK:
		var t = ((f - last_ring) * BLOCK + i) / float(RATE)
		var level = 0.0
		if t < 0.8:
			var strike = sin(TAU * 660 * t) + 0.45 * sin(TAU * 1459 * t) + 0.2 * sin(TAU * 2358 * t)
			level = strike * 0.25 * exp(-5.4 * t) * minf(1.0, (0.8 - t) * 10)
		var address = ((f - 48) * BLOCK + i) * 2
		if address >= 0 and address < voice.size():
			level += voice.decode_s16(address) * 0.65 / 32768.0
		if output:
			output.push_frame(Vector2(level, level))
		if record:
			var sample = roundi(clampf(level, -1, 1) * 32767)
			pcm.encode_s16(offset + 4 * i, sample)
			pcm.encode_s16(offset + 4 * i + 2, sample)


func save_audio(path: String) -> Error:
	var wav = AudioStreamWAV.new()
	wav.mix_rate = RATE
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = true
	wav.data = pcm
	return wav.save_to_wav(path)


func build_panel():
	# A zero-margin NinePatchRect stretches the entire source, including the corners.
	if id == 312:
		var tile = Image.create_empty(108, 108, false, Image.FORMAT_RGBA8)
		for row in 108:
			for col in 108:
				var d = ((Vector2(col, row) - Vector2(53.5, 53.5)).abs() - Vector2(25, 25)).max(Vector2.ZERO).length()
				if d < 29:
					var tint = INK if d < 17 or d > 25 else GOLD
					if Vector2(mini(col, 107 - col), mini(row, 107 - row)).distance_to(Vector2(22, 22)) < 6:
						tint = MINT
					tile.set_pixel(col, row, tint)
		panel = NinePatchRect.new()
		panel.texture = ImageTexture.create_from_image(tile)
		if enabled:
			for e in 4:
				panel.set_patch_margin(e, 30)
		panel.size = Vector2(144, 108)
	else:
		panel = ColorRect.new()
		panel.color = INK
		panel.size = Vector2(484, 124)
	add_child(panel)
	instruction = Label.new()
	instruction.name = "Instruction"
	panel.add_child(instruction)
	instruction.add_theme_font_size_override("font_size", (30 if enabled else 18) if id == 404 else 24)
	instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instruction.position = Vector2(16, 12)
	instruction.size = panel.size - 2 * instruction.position
	instruction.text = "Deliver" if id == 312 else "Bring three gems back before the tide comes in."
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	instruction.size.y = maxf(instruction.size.y, instruction.get_minimum_size().y)
	panel.size.y = instruction.size.y + 24
	assert(instruction.get_visible_line_count() == instruction.get_line_count())
	panel.position = (Vector2(576, 240) - panel.size) * 0.5


func tick(f, keys, manual):
	frame = f
	var move = keys.x if manual else 1.0
	var key = keys.jump if manual else false
	match id:
		301, 304, 305:
			shift += move * (2.0 if id == 304 else 1.35)
			moving = move != 0
			if id == 305:
				place_boot()
		303:
			if f % 15 == 0 and f / 15 < PATH.size():
				paint(PATH[f / 15])
		312:
			panel.size.x = roundf(144 + 360 * smoothstep(10, 110, f))
			panel.position.x = roundf((576 - panel.size.x) / 2)
			instruction.size.x = panel.size.x - 32
		396:
			mapped_key = "W" if enabled and (manual or f >= 35) else "Space"
			var w = (Input.is_key_pressed(KEY_W) or (keys.z < 0 and not Input.is_key_pressed(KEY_UP))) if manual else f >= 95 and f < 118
			key = w if mapped_key == "W" else key
			move = move if manual else 0
			pressed_w = w
			menu = not manual and f < 75
		400:
			if manual:
				strength = clampf(strength - keys.z * 0.015, 0, 1)
			aim_step(move * (3.4 if manual else (3.0 if f > 0 and f <= 154 else 0.0)))
		401:
			key = key if manual else (f >= 15 and f < 48) or (f >= 122 and f < 143)
			if not enabled:
				running = key
			elif key and not pressed:
				running = not running
			if timeline.size() >= 165:
				timeline.pop_front()
			timeline.append(key)
			move = move if running else 0
			if manual and running and move == 0:
				move = 1.0
		402:
			key = key if manual else f == 89
			move = move if manual else (1 if f < 60 or f > 99 else 0)
			if key and not pressed and absf(x - 310) <= 96:
				collected = true
		403:
			if not manual and not live_controls:
				replay_device_input(f)
			# Allow the device label to settle briefly before replacing the hint.
			if frame - device_since >= 10:
				controller_hint = enabled and active_device == Device.CONTROLLER
			key = jump_pending or key
			jump_pending = false
			if not manual:
				move = keyboard_axis
			if active_device == Device.CONTROLLER and pad_axis != 0.0:
				move = pad_axis
		406, 407:
			if id == 407:
				view_angle = clampf(view_angle + move * 0.007, 0, 1.12)
			if f == 10 or (id == 407 and f in [58, 106, 154]) or (manual and key and not pressed):
				last_ring = f
			sound_step(f)
		536:
			aim_angle = aim_angle + move * 0.02 if manual else sin(maxi(0, f - 60) * 0.026) * 0.28
			var lock_on = enabled and f >= 60
			view_angle = enemy_angle() if lock_on else aim_angle
			if (not manual and f == 10) or (manual and key and not pressed):
				shot_age = 0
				hit_red = false
				shot_angle = view_angle
				# A soft target only steers the shot partway toward a nearby bearing.
				var offset = angle_difference(view_angle, enemy_angle())
				if enabled and not lock_on and absf(offset) < 0.38:
					shot_angle += 0.72 * offset
			elif shot_age >= 0:
				shot_age += 1
			if shot_age == 24:
				hit_red = absf(angle_difference(shot_angle, enemy_angle())) * TARGET_RADIUS <= 24
	if id in [301, 304, 396, 401, 402, 403]:
		if id in [396, 401, 402, 403]:
			x = clampf(x + move * (3.5 if id == 401 else 2.6), 42, 530)
			moving = move != 0
		if key and not pressed and y == 0 and id not in [401, 402]:
			vy = -9.2
			if id == 403 and not live_controls:
				jump_sources.append(active_device)
		vy += 0.39
		y = minf(0, y + vy)
		if y == 0:
			vy = 0
	pressed = key
	queue_redraw()


func box(px, py, w, h, tint):
	draw_rect(Rect2(px, py, w, h), tint)


func text_at(px, py, message, size = 21, tint = WHITE):
	var font = ThemeDB.fallback_font
	var width = font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2(roundf(px - width * 0.5), py + roundf(size * 0.36)), message, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _draw():
	box(0, 0, 576, 324, INK)
	match id:
		256, 257, 308:
			portrait()
		302:
			tilemap()
		303:
			terrain()
		305:
			boots()
		400:
			range_view()
		405:
			gems()
		406, 407:
			harbor()
		536:
			arena()
		_:
			platformer()


func portrait():
	if id == 308:
		box(26, 26, 282, 272, SKY)
		draw_texture_rect(spr_a, Rect2(62, 42, 256, 256), false)
		for i in 3:
			var k = ["y", "g", "r"][i]
			var tint = Color(BLUE[k] if enabled else PALETTE[k])
			box(346, 61 + i * 76, 60, 50, tint)
			text_at(481, 86 + i * 76, ["Helmet", "Trim", "Coat"][i], 23)
		return
	box(0, 0, 576, 324, SKY)
	# The same 16x16 source in both lessons. The helmet fills the viewport.
	draw_texture_rect(spr_a, Rect2(8, 8, 640, 640), false)
	if id == 257:
		# A corner between the helmet, outline and sky. Mark texel centers.
		for j in 2:
			for i in 2:
				var p = Vector2(128 + 40 * i + 20, 28 + 40 * j)
				draw_circle(p, 9, INK)
				draw_circle(p, 6, WHITE)
				draw_circle(p, 4, MINT if enabled or (i == 1 and j == 1) else INK)


func ridge(cx, level, width, height):
	var a = Vector2(cx, level)
	var b = Vector2(cx - width, level + height)
	var c = Vector2(cx + width, level + height)
	draw_colored_polygon([a, b, c], Color("638da5"))
	draw_colored_polygon([a, c, Vector2(cx + 29, level + height)], Color("47708f"))
	draw_colored_polygon([a, a.lerp(b, 0.28), a + Vector2(-9, 31), a + Vector2(8, 43), a.lerp(c, 0.28)], WHITE)


func landscape(scroll):
	box(0, 0, 576, 324, SKY)
	box(0, 126, 576, 150, Color("c2e5d7"))
	draw_circle(Vector2(109, 71), 34, Color("ffe994"))
	for i in 4:
		var cloud = fposmod(175 + 179 * i - scroll * 0.06, 760) - 75
		box(cloud, 55 + 27 * (i % 2), 85, 10, Color("dcf6ee"))
		box(cloud + 12, 42 + 27 * (i % 2), 35, 13, Color("dcf6ee"))
	var bg = scroll * (1.0 if id == 304 and not enabled else 0.22)
	for i in range(-1, 3):
		ridge(144 + 558 * i - fposmod(bg, 558), 117, 199, 145)
		ridge(424 + 558 * i - fposmod(bg, 558), 54, 205, 208)
	box(0, 210, 576, 47, PINE)
	for i in range(-1, 3):
		var tx = 512 + i * 628 - fposmod(scroll, 628)
		box(tx - 10, 125, 20, 136, Color("613843"))
		box(tx - 10, 125, 5, 136, Color("ad644a"))
		for tier in 4:
			var w = 59 - tier * 10
			var apex = Vector2(tx, 120 - 30 * tier)
			draw_colored_polygon([apex, apex + Vector2(-w, 64), apex + Vector2(w, 64)], [PINE, Color("166963"), Color("21835d"), Color("70ab52")][tier])
	box(0, FLOOR_Y, 576, 69, Color("754551"))
	box(0, FLOOR_Y, 576, 15, Color("409360"))
	box(0, FLOOR_Y, 576, 6, Color("c2e36b"))
	for i in 15:
		var left = i * 44 - fposmod(scroll, 44)
		box(left, 278, 15, 8, Color("a56258"))
		box(left + 19, 299, 21, 8, Color("a56258"))
		box(left + 2, 266, 11, 8, Color("409360"))


func runner(cx, foot, zoom):
	var art = spr_b if moving and int(frame / 10) % 2 else spr_a
	draw_texture_rect(art, Rect2(roundf(cx) - 7 * zoom, roundf(foot) - 15 * zoom, zoom * 16, zoom * 16), false)


func platformer():
	landscape(shift)
	match id:
		301:
			if enabled:
				runner(267, FLOOR_Y + y, 12)
			else:
				box(195, FLOOR_Y + y - 180, 144, 180, INK)
				box(200, FLOOR_Y + y - 175, 134, 170, RED)
				text_at(267, FLOOR_Y + y - 90, "Placeholder", 20, INK)
		304:
			runner(162, FLOOR_Y + y, 5)
		312, 404:
			runner(144, FLOOR_Y, 4)
			for i in 3:
				draw_texture_rect(gem, Rect2(265 + 61 * i, 205, 42, 36), false)
		396:
			runner(x, FLOOR_Y + y, 6)
			if menu:
				box(70, 23, 436, 114, INK)
				text_at(288, 49, "Controls", 20, MINT)
				text_at(194, 95, "Jump", 32)
				box(301, 70, 168, 53, GOLD if mapped_key == "W" else WHITE)
				text_at(385, 96, mapped_key, 30, INK)
			else:
				box(24, 31, 162, 54, GOLD if pressed_w else INK)
				text_at(105, 58, "W down" if pressed_w else "W up", 25, INK if pressed_w else WHITE)
		401:
			runner(x, FLOOR_Y, 5)
			box(0, 0, 576, 119, INK)
			text_at(64, 31, "Space", 22)
			box(125, 19, 426, 23, Color("34536a"))
			for i in timeline.size():
				if timeline[i]:
					box(125 + i * 2.56, 19, 3, 23, GOLD)
			box(125 + (timeline.size() - 1) * 2.56, 13, 4, 35, WHITE)
			text_at(128, 79, "Button down" if pressed else "Released", 22, GOLD)
			text_at(413, 79, "RUNNING" if running else "STOPPED", 27, MINT if running else WHITE)
		402:
			if not collected:
				draw_texture_rect(gem, Rect2(282, 195, 56, 48), false)
			else:
				box(190, 33, 196, 52, INK)
				text_at(288, 59, "Gem collected", 22, MINT)
			if enabled and not collected and absf(x - 310) <= 96:
				box(148, 81, 294, 62, INK)
				text_at(295, 112, "Space    Pick up gem", 24)
				draw_colored_polygon([Vector2(298, 142), Vector2(322, 142), Vector2(310, 156)], INK)
			runner(x, FLOOR_Y, 5)
		403:
			runner(x, FLOOR_Y + y, 5)
			device_prompt()


# These SubViewports are shown through TextureRects, so the root viewport
# needs a passive event relay during live play. It never consumes input.
class DeviceRelay extends Node:
	signal received(event: InputEvent)

	func _input(event: InputEvent):
		if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
			received.emit(event)


enum Device { NONE, KEYBOARD, CONTROLLER }
signal device_changed(device: Device)
var active_device := Device.NONE
var device_since := 0
var controller_hint := false
var live_controls := false
var routing_event := false
var accepted_event := false
var pad_axis := 0.0
var keyboard_axis := 0.0
var jump_pending := false
var jump_held := false
var jump_sources: Array[Device] = []


func setup_device_input(vp: SubViewport):
	device_changed.connect(_on_device_changed)
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() < 2:
		attach_device_relay(vp.get_parent())


func attach_device_relay(parent: Node):
	var relay := DeviceRelay.new()
	relay.received.connect(_on_live_event)
	parent.add_child(relay)


func _on_live_event(event: InputEvent):
	if route_event(event):
		live_controls = true
		# Stop the driver's automatic replay reset on controller takeover too.
		var driver = get_tree().current_scene
		if driver and "take_control" in driver:
			driver.take_control = true


func route_event(event: InputEvent) -> bool:
	# Each view receives its own events without changing the global Input state.
	accepted_event = false
	routing_event = true
	get_viewport().push_input(event, true)
	routing_event = false
	return accepted_event


func _input(event: InputEvent):
	if not routing_event:
		return
	var device: Device
	var jump := false
	if event is InputEventKey:
		if event.echo:
			return
		device = Device.KEYBOARD
		jump = event.keycode == KEY_SPACE
		if event.keycode == KEY_RIGHT:
			keyboard_axis = 1.0 if event.pressed else 0.0
	elif event is InputEventJoypadButton:
		device = Device.CONTROLLER
		jump = event.button_index == JOY_BUTTON_A
	elif event is InputEventJoypadMotion:
		var motion = absf(event.axis_value) > 0.35
		if event.axis == JOY_AXIS_LEFT_X:
			pad_axis = event.axis_value if motion else 0.0
		if not motion:
			return
		device = Device.CONTROLLER
	else:
		return
	if not (event is InputEventJoypadMotion) and not event.pressed:
		if jump and active_device == device:
			jump_held = false
		return
	accepted_event = true
	if device != active_device:
		device_changed.emit(device)
	if jump:
		jump_held = true
		jump_pending = true


func _on_device_changed(device: Device):
	active_device = device
	device_since = frame
	jump_held = false
	if device == Device.KEYBOARD:
		pad_axis = 0.0


func replay_device_input(f: int):
	# Synthetic events follow the exact same viewport handler as live devices.
	if f in [0, 5, 12, 28]:
		var event := InputEventKey.new()
		event.keycode = KEY_RIGHT if f < 12 else KEY_SPACE
		event.pressed = f == 0 or f == 12
		route_event(event)
	elif f in [55, 70]:
		var event := InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_LEFT_X
		event.axis_value = 0.65 if f == 55 else 0.0
		route_event(event)
	elif f in [100, 116]:
		var event := InputEventJoypadButton.new()
		event.button_index = JOY_BUTTON_A
		event.pressed = f == 100
		route_event(event)


func device_prompt():
	var source = "Live input" if live_controls else "Synthetic input"
	var device = "Controller" if active_device == Device.CONTROLLER else "Keyboard"
	box(0, 0, 576, 56, INK)
	text_at(288, 28, "%s     %s" % [source, device], 24, MINT)
	# Keep the prompt away from the player during manual movement.
	draw_set_transform(Vector2(-188 if x > 288 else 50, 0), 0)
	box(202, 95, 304, 104, INK)
	if controller_hint:
		draw_circle(Vector2(286, 147), 38, GOLD if jump_held else MINT)
		text_at(286, 147, "A", 39, INK)
	else:
		box(223, 121, 126, 54, GOLD if jump_held and active_device == Device.KEYBOARD else WHITE)
		text_at(286, 147, "Space", 26, INK)
	text_at(422, 147, "Jump", 30)
	draw_set_transform(Vector2.ZERO, 0)


func verify_implementation() -> bool:
	match id:
		305:
			return check_boots()
		403:
			return (jump_sources == [Device.KEYBOARD, Device.CONTROLLER]
				and active_device == Device.CONTROLLER and controller_hint == enabled
				and is_equal_approx(x, 74.0 + (5.0 + 15 * 0.65) * 2.6)
				and keyboard_axis == 0.0 and pad_axis == 0.0 and not jump_held)
	return true


# Explicit stamps on one side, reusable tile indices on the other.
const STAMPS = [
	Vector3i(0,0,0), Vector3i(1,0,0), Vector3i(2,0,1), Vector3i(3,0,0), Vector3i(4,0,0), Vector3i(5,0,0),
	Vector3i(0,1,0), Vector3i(1,1,0), Vector3i(2,1,1), Vector3i(3,1,0), Vector3i(4,1,0), Vector3i(5,1,0),
	Vector3i(0,2,1), Vector3i(1,2,1), Vector3i(2,2,1), Vector3i(3,2,1), Vector3i(4,2,1), Vector3i(5,2,1),
	Vector3i(0,3,0), Vector3i(1,3,2), Vector3i(2,3,2), Vector3i(3,3,0), Vector3i(4,3,0), Vector3i(5,3,0),
	Vector3i(0,4,2), Vector3i(1,4,2), Vector3i(2,4,2), Vector3i(3,4,2), Vector3i(4,4,0), Vector3i(5,4,0)
]
const GRID = ["001000", "001000", "111111", "022000", "222200"]


func tile(px, py, size, value):
	var unit = size / 12.0
	box(px, py, size, size, [Color("32866a"), ROAD, Color("247caa")][value])
	for i in 2:
		var a = px + unit * (2 + i * 5)
		var b = py + unit * (3 + i * 5)
		match value:
			0:
				box(a, b, unit, 2 * unit, Color("87c96a"))
				box(a + unit, b + unit, unit * 2, unit, Color("87c96a"))
			1:
				box(a, b, unit * 2, unit, Color("c78a58"))
				box(a + unit, b - unit, unit * 2, unit, Color("f9d68c"))
			2:
				box(a - unit, b, unit * 4, unit, SKY)
				box(a + unit * 3, b - unit, unit * 2, unit, SKY)


func tilemap():
	text_at(122, 27, "Tile palette", 20)
	for i in 3:
		tile(27 + 74 * i, 49, 42, i)
		text_at(82 + 74 * i, 69, str(i), 20)
	text_at(122, 119, "Tile indices" if enabled else "Placed tiles", 20, MINT)
	if enabled:
		for row in GRID.size():
			for col in GRID[row].length():
				var value = int(GRID[row][col])
				box(24 + col * 33, 144 + row * 33, 31, 31, [PINE, Color("865036"), Color("245382")][value])
				text_at(39 + col * 33, 159 + row * 33, str(value), 20)
				tile(255 + col * 50, 50 + row * 50, 50, value)
	else:
		for cell in STAMPS:
			tile(24 + cell.x * 33, 144 + cell.y * 33, 31, cell.z)
			tile(255 + cell.x * 50, 50 + cell.y * 50, 50, cell.z)
	text_at(405, 27, "Level", 20)
	draw_texture_rect(spr_a, Rect2(355, 140, 48, 48), false)
	draw_texture_rect(gem, Rect2(514, 160, 35, 30), false)


const PATH = [
	Vector2i(2, 1), Vector2i(2, 2), Vector2i(2, 3), Vector2i(2, 4), Vector2i(2, 5),
	Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5),
	Vector2i(8, 5), Vector2i(9, 5)
]
const CARDINAL = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]


func paint(cell):
	strokes[cell] = 0
	# Only the new stamp and its immediate neighbors can change their joins.
	for offset in [Vector2i.ZERO] + CARDINAL:
		var near = cell + offset
		if not strokes.has(near):
			continue
		var mask = 0
		for i in 4:
			if enabled and strokes.has(near + CARDINAL[i]):
				mask |= 1 << i
		strokes[near] = mask


func terrain():
	for row in 7:
		for col in 12:
			tile(col * 48, row * 48 - 6, 48, 0)
	for cell in strokes:
		var left = cell.x * 48
		var top = cell.y * 48 - 6
		var mask = strokes[cell]
		box(left, top, 48, 48, ROAD)
		for i in 4:
			if mask & (1 << i):
				continue
			var direction = Vector2(CARDINAL[i])
			var p = Vector2(left + 24, top + 24) + direction * 21
			draw_line(p - direction.orthogonal() * 24, p + direction.orthogonal() * 24, Color("864532"), 6)
	# Cursor stays on the freshly painted tile.
	if strokes.size():
		var cursor = Vector2(strokes.keys()[-1]) * 48 + Vector2(34, 23)
		draw_colored_polygon([cursor, cursor + Vector2(9, 33), cursor + Vector2(17, 21), cursor + Vector2(34, 17)], INK)
		draw_colored_polygon([cursor + Vector2(5, 6), cursor + Vector2(11, 24), cursor + Vector2(16, 17), cursor + Vector2(25, 16)], WHITE)
	draw_texture_rect(spr_a, Rect2(18, 27, 64, 64), false)
	draw_texture_rect(gem, Rect2(492, 238, 49, 42), false)


# The preview enlarges actual image samples eightfold. In the moving row
# both worlds use the same three-pixel zoom, so one game pixel spans 24 px.
const BOOTS = ["ktwk..ktwk..", "kyyk..kyyk..", "krrgk.krrgk.", "kkkkk.kkkkk."]
const PREVIEW = 8
const BOOT_GRID = 3 * PREVIEW
var boot_zoom: float
var boot_raster: Image
var scaled_boot: Sprite2D
var moving_boot: Sprite2D
var boot_world: Node2D
var off_grid_positions := 0


func boot_sprite(image: Image, parent: Node2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(image)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	parent.add_child(sprite)
	return sprite


func build_boots():
	var source := pattern_image(BOOTS)
	# Fit an available height of 11 game pixels. Whole zoom uses the largest
	# integer scale that fits. The raster is enlarged only after resampling.
	var fit := 11.0 / source.get_height()
	boot_zoom = floorf(fit) if enabled else fit
	boot_raster = source.duplicate()
	boot_raster.resize(roundi(source.get_width() * boot_zoom),
			roundi(source.get_height() * boot_zoom), Image.INTERPOLATE_NEAREST)
	scaled_boot = boot_sprite(boot_raster, self)
	scaled_boot.scale = Vector2.ONE * PREVIEW
	scaled_boot.position = Vector2(
		floorf((576.0 / PREVIEW - boot_raster.get_width()) * 0.5) * PREVIEW,
		149 - boot_raster.get_height() * PREVIEW
	)
	boot_world = Node2D.new()
	boot_world.scale = Vector2.ONE * BOOT_GRID
	boot_world.position.y = 311 - source.get_height() * BOOT_GRID
	add_child(boot_world)
	moving_boot = boot_sprite(source, boot_world)


func place_boot():
	# Keep simulation coordinates continuous even when rendering on the grid.
	var logical_x := 1.25 + fposmod(shift / 20.0, 10.0)
	moving_boot.position.x = roundf(logical_x) if enabled else logical_x
	if not is_equal_approx(moving_boot.position.x, roundf(moving_boot.position.x)):
		off_grid_positions += 1


func boots():
	for lane in 2:
		var top = lane * 162
		var label = "Zoom    %s×" % str(boot_zoom).trim_suffix(".0")
		if lane:
			label = "Position    Snapped" if enabled else "Position    Free"
		text_at(288, top + 21, label, 21)
		box(0, top + 43, 576, 106, SKY)
		var step = BOOT_GRID if lane else PREVIEW
		for i in range(0, 576, step):
			box(i, top + 43, 2 if lane else 1, 106, Color("5ba4bf") if lane else Color("79bbd0"))
		box(0, top + 149, 576, 5, MINT)


func check_boots() -> bool:
	# Count the first four color runs in the image uploaded to the upper sprite.
	var widths: Array[int] = []
	var cursor := 0
	for i in 4:
		var expected := Color(PALETTE[BOOTS[0][i]])
		var start := cursor
		while cursor < boot_raster.get_width() and boot_raster.get_pixel(cursor, 0).is_equal_approx(expected):
			cursor += 1
		widths.append(cursor - start)
	if scaled_boot.texture.get_size() != Vector2(boot_raster.get_size()):
		return false
	if moving_boot.position.x <= 10 or moving_boot.global_scale.x != BOOT_GRID:
		return false
	if enabled:
		return widths == [2, 2, 2, 2] and off_grid_positions == 0
	return widths.min() == 2 and widths.max() == 3 and off_grid_positions > 0


func aim_step(dx):
	# Top lane integrates reduced sensitivity. Bottom lane applies only a vertical pull.
	var nearby = 1 - smoothstep(30, 126, absf(slow_x - 288))
	raw_x = clampf(raw_x + dx, 32, 544)
	slow_x = clampf(slow_x + dx * (1.0 - nearby * strength if enabled else 1.0), 32, 544)
	var influence = 1 - smoothstep(15, 122, absf(raw_x - 288))
	pull_y = lerpf(pull_y, -42 * influence * strength if enabled else 0.0, 0.2)
	trails[0].append(Vector2(slow_x, 91))
	trails[1].append(Vector2(raw_x, 277 + pull_y))
	for lane in trails:
		if lane.size() > 220:
			lane.remove_at(0)


func crosshair(p, tint):
	draw_circle(p, 17, tint, false, 4)
	for d in CARDINAL:
		draw_line(p + 8 * Vector2(d), p + 25 * Vector2(d), tint, 4)
	draw_circle(p, 3, tint)


func range_view():
	for lane in 2:
		var center = Vector2(288, 91 + lane * 144)
		var pos = trails[lane][-1]
		box(0, lane * 162 + 40, 576, 118, Color("203e55"))
		text_at(288, lane * 162 + 20, "Slowdown" if not lane else "Attraction", 22)
		for i in 4:
			draw_circle(center, 38 - 10 * i, RED if not i % 2 else WHITE)
		var height = 91 + lane * 186
		draw_dashed_line(Vector2(12, height), Vector2(564, height), WHITE, 2, 6)
		draw_circle(Vector2(raw_x, height), 10, WHITE, false, 3)
		if trails[lane].size() >= 2:
			draw_polyline(trails[lane], MINT, 4)
		draw_circle(pos, 21, INK, false, 7)
		crosshair(pos, MINT)


func mark(p, hazard, tint, radius):
	if hazard:
		for sign_dir in [-1, 1]:
			var v = Vector2(radius * 0.74, radius * 0.74 * sign_dir)
			draw_line(p - v, p + v, tint, radius * 0.44)
	else:
		var points = PackedVector2Array()
		for i in 10:
			points.append(p + Vector2.UP.rotated(i * PI / 5) * radius * (0.5 if i % 2 else 1.0))
		draw_colored_polygon(points, tint)


func gems():
	for i in 2:
		var hazard = i == 1
		var pos = Vector2(113 + i * 260, 34)
		if enabled:
			mark(pos, hazard, WHITE, 21)
		else:
			draw_circle(pos, 16, Color("f26859") if hazard else Color("23a067"))
		text_at(pos.x + 85, pos.y, "Avoid" if hazard else "Collect", 23)
	for row in 2:
		var cy = 124 + row * 134
		box(0, cy - 53, 576, 106, Color("29455a") if row == 0 else Color("444444"))
		text_at(76, cy, "Grayscale" if row else "Color", 20)
		for i in 4:
			var p = Vector2(195 + i * 107, cy)
			var hazard = i in [1, 3]
			var tint = Color("f26859") if hazard else Color("23a067")
			if row:
				var value = tint.get_luminance()
				tint = Color(value, value, value)
			draw_colored_polygon([p + Vector2(-43, -9), p + Vector2(-22, -37), p + Vector2(22, -37), p + Vector2(43, -9), p + Vector2(0, 43)], tint)
			draw_line(p + Vector2(-18, -31), p + Vector2(18, -31), WHITE, 5)
			if enabled:
				mark(p + Vector2(0, -4), hazard, INK, 26)


func harbor():
	box(0, 0, 576, 324, SKY)
	var pan = (view_angle - 0.56) * 470 if id == 407 else 0
	draw_circle(Vector2(110 - pan, 56), 34, Color("ffe994"))
	for i in range(-2, 4):
		ridge(270 * i - pan, 132 + 20 * abs(i % 3), 160, 109)
	box(0, 208, 576, 116, Color("2879a1"))
	for i in 31:
		box(fposmod(i * 97 - pan + frame * 0.45, 692) - 58, 214 + i * 13 % 100, 54, 5, Color("65bdca"))
	var origin = Vector2(375, 139) if id == 406 else Vector2(288 - tan(view_angle - 0.56) * 430, 139)
	var age = frame - last_ring
	# Draw the bell, cabin and hull relative to the same world-space source.
	draw_set_transform(origin, 0)
	box(-91, 8, 182, 61, WHITE)
	box(-97, 1, 194, 12, RED)
	for i in 5:
		box(-79 + 33 * i, 22, 24, 25, INK)
	draw_colored_polygon([Vector2(-115, 58), Vector2(129, 58), Vector2(93, 96), Vector2(-95, 96)], INK)
	box(-92, 74, 188, 7, RED)
	box(-8, -84, 16, 88, INK)
	box(-44, -83, 88, 7, INK)
	var swing = sin(age * 0.43) * exp(-age * 0.075) if age >= 0 else 0
	draw_set_transform(origin + Vector2(0, -77), swing)
	draw_circle(Vector2(0, 56), 10, INK)
	draw_circle(Vector2(0, 28), 24, GOLD)
	box(-24, 25, 48, 25, GOLD)
	box(-33, 44, 66, 11, Color("c76d32"))
	box(-17, 19, 8, 23, WHITE)
	draw_set_transform(Vector2.ZERO, 0)
	if id == 406:
		box(0, 209, 207, 25, Color("824943"))
		for i in 3:
			box(i * 74 + 9, 147, 14, 62, Color("6a443d"))
		box(0, 147, 171, 12, RED)
		runner(89, 207, 6)
		if frame >= 48 and frame <= 110:
			for i in 2:
				draw_arc(Vector2(131, 151), 12 + i * 10 + frame % 4, -0.7, 0.7, 14, INK, 4)
		if enabled and frame >= 10:
			box(0, 235, 576, 89, INK)
			text_at(288, 258, "[Ferry bell rings]", 22, GOLD)
			if frame >= 48:
				text_at(288, 298, "Guard    “Watch the gate!”", 26)
	else:
		box(144, 310, 288, 14, Color("824943"))
		box(144, 310, 288, 5, ROAD)
		runner(288, 310, 5)
		if enabled and age < 48:
			var direction = (origin + Vector2(0, -41) - Vector2(288, 266)).normalized()
			box(195, 8, 186, 42, INK)
			text_at(288, 29, "Ferry bell", 22)
			draw_set_transform(Vector2(288, 266) + direction * 110, direction.angle())
			var arrow = PackedVector2Array([Vector2(-24,-7), Vector2(2,-7), Vector2(2,-19), Vector2(31,0), Vector2(2,19), Vector2(2,7), Vector2(-24,7)])
			draw_colored_polygon(arrow, GOLD)
			arrow.append(arrow[0])
			draw_polyline(arrow, INK, 4)
			draw_set_transform(Vector2.ZERO, 0)


func enemy_angle():
	return -0.34 + maxi(0, frame - 60) * 0.025


func opponent(p, tint):
	box(p.x - 22, p.y - 9, 44, 29, INK)
	box(p.x - 18, p.y - 12, 36, 25, tint)
	for d in [-1, 1]:
		box(p.x + d * 15 - 4, p.y - 22, 8, 13, WHITE)
		box(p.x + d * 7 - 3, p.y - 5, 6, 8, INK)
		box(p.x + d * 14 - 5, p.y + 15, 10, 10, INK)


func arena():
	# Top-down camera orbits the courier. The red enemy remains the selected target.
	var center = Vector2(288, 146)
	draw_set_transform(center, -view_angle)
	for i in range(-8, 8):
		for j in range(-8, 8):
			box(54 * i, 54 * j, 51, 51, Color("2b495b") if (i + j) % 2 else Color("315465"))
	draw_circle(Vector2.ZERO, 161, Color("89b4ab"), false, 3)
	for i in 8:
		var crate = Vector2.UP.rotated(i * TAU / 8 + 0.36) * 216
		box(crate.x - 22, crate.y - 22, 44, 44, Color("9d5f3e"))
		draw_rect(Rect2(crate - Vector2(20, 20), Vector2(40, 40)), ROAD, false, 4)
		draw_line(crate - Vector2(17, 17), crate + Vector2(17, 17), ROAD, 5)
	draw_set_transform(Vector2.ZERO, 0)
	var red = center + Vector2.UP.rotated(enemy_angle() - view_angle) * TARGET_RADIUS
	var blue = center + Vector2.UP.rotated(enemy_angle() + 1.34 - view_angle) * (90 + 10 * cos(frame * 0.05))
	opponent(red.round(), RED)
	opponent(blue.round(), Color("77c4ff"))
	var target = center + Vector2.UP * TARGET_RADIUS
	draw_dashed_line(center, target, MINT, 3, 8)
	runner(center.x, center.y + 22, 4)
	crosshair(target, GOLD)
	if enabled and frame >= 60:
		draw_circle(red, 35, GOLD, false, 3)
	if shot_age >= 0 and shot_age < 50:
		var axis = Vector2.UP.rotated(shot_angle - view_angle)
		var tip = center + axis * mini(shot_age, 24 if hit_red else 44) * (TARGET_RADIUS / 24)
		draw_line(center + axis * 17, tip, GOLD, 4)
		draw_circle(tip, 7, WHITE)
		if hit_red:
			draw_circle(red, 22 + (shot_age - 24) * 0.8, GOLD, false, 5)
	box(0, 278, 576, 46, INK)
	if frame < 60:
		text_at(288, 301, "Soft targeting" if enabled else "Free shot", 22)
	else:
		text_at(288, 301, "Camera locked on red" if enabled else "Free camera", 22)
