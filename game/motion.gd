extends Node2D
## Fixed-step animation workshop. Coordinates are in the 576 by 324 game view.
## The puppet uses a hip, shoulder, two ankle goals and two wrist goals.
const INK = Color("122539")
const DEEP = Color("0a192a")
const STEEL = Color("426786")
const SKY = Color("91b4cf")
const WHITE = Color("eff8ff")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const RED = Color("f0644b")
const ROSE = Color("b34542")
const WOOD = Color("975a3d")
const DOWN = Vector2.DOWN
const RIGHT = Vector2.RIGHT
var id: int
var enabled: bool
var t := 0
var stage := 0
var free_play := false
var controls := {}
var pressed := false
var accent: Color
var tracks := []
var markers := []
var velocity := Vector2.ZERO
var offset := Vector2.ZERO
var points := PackedVector2Array()
var prior := PackedVector2Array()
var links := []
var selected := 0
var fixed_time := -100
var event_time := -100
var output: AudioStreamPlayer
var wav = AudioStreamWAV.new()
var pcm := PackedByteArray()
var playback_start = -500
var tex: Image
var cloth := []
var gpu_meshes := []
var solve_count := 0
var input_dir := Vector2.ZERO
# The same pose samples feed the renderer and the headless replay checks.
var rig := {}
var metrics := {}
var weight := Vector3.ZERO
var splice := 0
var clip_pose := PackedVector2Array()
var marker := Vector2.ZERO
var rest := PackedVector2Array()
var target_shape := PackedVector2Array()
var contact := Vector2.ZERO
var hammer_tip := 504.0
var shock_angle := 0.0
var angular_speed := 0.0
var turn_request := -1
var wheel_y := Vector2.ZERO
var axle_speed := Vector2.ZERO
var road_angle := 0.0
var target_angle := 0.0
var chassis_y := 0.0
var lamp := Vector2.ZERO


func build(n, side, _vp):
	id = n
	enabled = side
	accent = MINT if enabled else GOLD
	match id:
		356: _crates_init()
		360: _record_reach()
		362: _skin_init()
		363: _flag_init()
		364: _step_audio()
		366: _capture_transition()
		482: _turn_library()
		484: _blend_clips()
		487: _vault_clip()
		496: _morph_init()
		500: _source_reach()
		490: _doll_init()
		498: _ear_init()
		509: _predict_fracture()
		512: _jelly_init()


func tick(f, keys, manual):
	free_play = manual
	controls = keys
	# Left and right jog a sampled clip. Physics stays on a fixed forward clock.
	var trigger = keys.get("jump", false)
	if manual and id not in [356, 364, 484, 485, 490, 491, 511, 512]:
		t = maxi(0, t + int(keys.x))
		if trigger:
			t = 0
	else:
		t = f
	match id:
		356: _crates_step()
		362: _skin_step()
		363: _flag_step()
		364: _step_tick()
		366: contact = _wrist(t)
		480: _reach_step()
		482: _select_turn()
		484:
			var angle_change = smoothstep(40, 95, t)
			var goal = Vector2(keys.x, -keys.z) if manual else Vector2(.72 * angle_change, smoothstep(0, 40, t) - .72 * angle_change)
			input_dir = input_dir.move_toward(goal, .065)
			_sample_blend()
		487: _vault_step()
		496: _morph_step()
		498: _light_step()
		500: _retarget()
		509: _fracture_step()
		485: _jump_step(trigger and not pressed if manual else t == 20)
		490: _doll_step()
		491: _push_step()
		511: _car_step()
		512: _jelly_step()
	pressed = trigger
	queue_redraw()


func _draw():
	draw_rect(Rect2(0, 0, 576, 324), INK)
	match id:
		356: _crates()
		360: _mocap()
		361: _elbow()
		362: _skins()
		363: _flag()
		364: _boot()
		366: _interruption()
		480: _reach()
		482: _turn()
		484: _blend()
		485: _jump()
		486: _stride()
		487: _vault()
		490: _doll()
		491: _push()
		496: _smile()
		500: _ladder()
		509: _glass()
		511: _car()
		512: _jelly()


func _txt(s: String, x: float, y: float, c = WHITE, px = 20):
	var font = ThemeDB.fallback_font
	var w = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(font, Vector2(round(x - w * .5), round(y)), s, HORIZONTAL_ALIGNMENT_LEFT, -1, px, c)


func _rect(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), c)


func _disc(p, r, c):
	draw_circle(p, r, c, true, -1, true)


func _ring(p, r, c, width = 3.0):
	draw_arc(p, r, 0, TAU, 48, c, width, true)


func _bar(a, b, width, c):
	if a.distance_squared_to(b) > .01:
		draw_line(a, b, c, width, true)
	_disc(a, width / 2.0, c)
	_disc(b, width / 2.0, c)


func _dash(a, b, c = SKY):
	if a.distance_squared_to(b) > 1.0:
		draw_dashed_line(a, b, c, 2.0, 6.0, true)


func _poly(poly, color):
	draw_colored_polygon(PackedVector2Array(poly), color)


func _burst(p, r, c):
	for i in 8:
		var d = RIGHT.rotated(i * TAU / 8)
		draw_line(p + d * r, p + d * (r + 11), c, 4, true)


func _check(p, r = 14):
	_disc(p, r, DEEP)
	_ring(p, r, MINT)
	draw_polyline(PackedVector2Array([p + Vector2(-7, 0), p + Vector2(-2, 5), p + Vector2(7, -5)]), MINT, 3.5, true)


func _dock(y = 258, shift = 0.0):
	# Railings, harbor lights and deck provide fixed references for foot contacts.
	_rect(0, 0, 576, y, Color("1b3853"))
	for i in range(-2, 12):
		var x = i * 68 - fposmod(shift * .3, 68)
		var h = 59 + posmod(i * 47, 66)
		_rect(x, y - h, 64, h, Color("142d47"))
		for j in 3:
			_rect(x + 12 + j * 14, y - h + 11, 6, 6, Color("45607a"))
	_rect(0, y - 47, 576, 5, STEEL)
	for i in range(-1, 8):
		var x = i * 96 - fposmod(shift, 96)
		_rect(x - 4, y - 53, 9, 55, INK)
		_rect(x - 4, y - 53, 9, 4, SKY)
	_rect(0, y, 576, 324 - y, DEEP)
	_rect(0, y, 576, 7, STEEL)
	for i in range(-1, 8):
		_rect(i * 96 - fposmod(shift, 96), y + 1, 3, 4, DEEP)


func _cap(p, face = 1.0):
	_disc(p, 24, DEEP)
	_disc(p, 21, GOLD)
	_disc(p + Vector2(face * 7, 4), 16, INK)
	_bar(p + Vector2(face * 5, 3), p + Vector2(face * 5, 8), 4, MINT)
	_bar(p + Vector2(face * 15, 3), p + Vector2(face * 15, 8), 4, MINT)
	_bar(p + Vector2(-19, -6), p + Vector2(23 * face, -6), 6, Color("ffe19a"))
	_disc(p + Vector2(-15 * face, 3), 6, WOOD)


func _bend(a: Vector2, b: Vector2, length: float, sign_dir: float) -> Vector2:
	var d = b - a
	return (a + b) * .5 + d.orthogonal().normalized() * sign_dir * sqrt(maxf(0, length * length - d.length_squared() * .25))


func _limb(a, b, c, tint, width):
	_bar(a, b, width + 5, DEEP)
	_bar(b, c, width + 3, DEEP)
	_bar(a, b, width, tint)
	_bar(b, c, width - 2, tint.darkened(.14))
	_disc(b, width * .32, SKY)


func _leg(h, ankle, near = true, face = 1.0, length = 44.0):
	var k = _bend(h, ankle, length, face)
	_limb(h, k, ankle, STEEL if near else Color("334866"), 16)
	_bar(ankle + Vector2(-4 * face, 0), ankle + Vector2(13 * face, 0), 16, DEEP)
	_bar(ankle + Vector2(-6 * face, 5), ankle + Vector2(16 * face, 5), 4, GOLD if near else SKY)


func _arm(s, w, near = true, face = 1.0, length = 35.0):
	var e = _bend(s, w, length, -face)
	_limb(s, e, w, RED if near else ROSE, 15)
	_disc(w, 11, DEEP)
	_disc(w, 8, GOLD if near else WOOD)


func _torso(h, s, face = 1.0):
	_bar(h, s, 40, DEEP)
	_bar(h, s, 34, RED)
	_bar(h + Vector2(-13, -3), h + Vector2(13, -3), 10, WOOD)
	_rect(h.x - 4, h.y - 8, 10, 10, GOLD)
	_cap(s + Vector2(3 * face, -27), face)
	_bar(s + Vector2(-16, -7), s + Vector2(17, -7), 9, MINT)


func _puppet(h, s, back, foot, far_hand, hand, face = 1.0):
	_arm(s, far_hand, false, face)
	_leg(h, back, false, face)
	_leg(h, foot, true, face)
	_torso(h, s, face)
	_arm(s, hand, true, face)


# Six boxes in two independent stacks. Sleep only after sustained support.
func _crates_init():
	for i in 6:
		tracks.append({"y": 193.0 - 62 * (i % 3), "v": 0.0, "rest": 0, "awake": true})


func _crates_step():
	solve_count = 0
	var old_tip = hammer_tip
	hammer_tip = 504 - 146 * (smoothstep(68, 90, t) - smoothstep(90, 108, t))
	for i in 6:
		var box = tracks[i]
		var edge = (175 if i < 3 else 335) + 28.0 + 13.5
		# A beveled striker converts a horizontal impact into a vertical
		# impulse. Test the swept face before skipping sleeping bodies.
		if old_tip > edge and hammer_tip <= edge and absf(box.y - 133) <= 46:
			box.v -= (old_tip - hammer_tip) * 1.2
			box.awake = true
			box.rest = 0
			event_time = t
			metrics.struck = i
		if not box.awake:
			metrics.skips = metrics.get("skips", 0) + 1
			continue
		var floor_y = 242.0 if i % 3 == 0 else tracks[i - 1].y - 56
		box.v += .7
		box.y += box.v
		if box.y >= floor_y:
			box.y = floor_y
			box.v = -box.v * .19 if box.v > 2.1 else 0.0
		box.rest = box.rest + 1 if box.v == 0.0 else 0
		box.awake = not enabled or box.rest < 18
		solve_count += int(box.awake)
	if t == 60:
		metrics.before = solve_count
	if event_time == t:
		metrics.awakened = solve_count
	metrics.lift = maxf(metrics.get("lift", 0.0), 130.0 - tracks[5].y if event_time >= 0 else 0.0)


func _crates():
	_dock(270)
	for i in 6:
		var c = tracks[i]
		var x = 175 if i < 3 else 335
		var y = c.y
		_rect(x - 28, y - 28, 56, 56, DEEP)
		_rect(x - 26, y - 26, 52, 52, WOOD)
		_bar(Vector2(x - 20, y + 20), Vector2(x + 20, y - 20), 5, GOLD)
		draw_rect(Rect2(x - 22, y - 22, 44, 44), Color("e6a15c"), false, 4)
		_disc(Vector2(x, y), 10, DEEP)
		_disc(Vector2(x, y), 6, GOLD if c.awake else STEEL)
	var hammer = hammer_tip
	_bar(Vector2(hammer, 138), Vector2(580, 138), 16, SKY)
	_bar(Vector2(hammer, 115), Vector2(hammer, 151), 27, RED)
	if event_time >= 0 and t - event_time <= 10:
		_burst(Vector2(362, 138), 16 + t - event_time, WHITE)
	_txt("%d / 6 awake" % solve_count, 288, 307, GOLD if solve_count else MINT, 24)


# Sample an original simulated performer's reach. Keep the source visible so
# synthetic marker playback cannot be mistaken for measured human motion.
func _record_reach():
	var p = Vector2(22, 56)
	var v = Vector2.ZERO
	for i in 121:
		var u = smoothstep(15, 83, i)
		var goal = Vector2(22, 56).lerp(Vector2(61, -23), u)
		goal += Vector2(23, 5) * sin(PI * u)
		v += (goal - p) * .09 - v * .38
		p += v
		tracks.append(p)


func _mocap():
	_dock(266)
	var f = mini(t, 120)
	var s = Vector2(282, 126)
	var hand = s + (tracks[f] if enabled else tracks[0].lerp(tracks[120], smoothstep(15, 83, f)))
	var goal = s + tracks[120]
	_bar(goal + Vector2(8, 0), Vector2(590, goal.y), 11, STEEL)
	_ring(goal, 16, MINT, 5)
	var path = PackedVector2Array()
	for i in range(0, f + 1, 3):
		path.append(s + (tracks[i] if enabled else tracks[0].lerp(tracks[120], smoothstep(15, 83, i))))
	_puppet(Vector2(276, 181), s, Vector2(244, 258), Vector2(306, 258), s + Vector2(-25, 44), hand)
	if path.size() > 1:
		draw_polyline(path, DEEP, 7, true)
		draw_polyline(path, accent, 4, true)
	_ring(hand, 13, accent)
	_rect(14, 16, 172, 193, DEEP)
	_txt("Virtual actor", 100, 45, WHITE, 19)
	var q = Vector2(90, 109)
	var w = q + tracks[f]
	var e = _bend(q, w, 35, -1)
	_bar(q, q + Vector2(0, 72), 18, STEEL)
	_disc(q - Vector2(0, 23), 17, STEEL)
	_bar(q, e, 9, SKY)
	_bar(e, w, 9, SKY)
	for sample in range(15, f, 7):
		_disc(q + tracks[sample], 2.8, WHITE)
	for point in [q, e, w]:
		_disc(point, 6, MINT)
	_txt("Wrist track", 286, 304, accent)


# Weighted sleeve, two bones, same bind mesh and pose in both worlds.
func _skin_vertex(p: Vector2, angle: float, w: float) -> Vector2:
	return p.lerp(p.rotated(angle), w)


func _elbow():
	var a = -1.52 * smoothstep(8, 86, t)
	var center = Vector2(270, 201)
	var tip = center + RIGHT.rotated(a) * 148
	_disc(center - RIGHT * 153, 43, STEEL)
	_disc(tip, 33, GOLD)
	# Duplicated center seam exposes a split under rigid assignment.
	for i in range(-15, 15):
		var strip = []
		var colors = PackedColorArray()
		for j in [Vector2(0, -1), Vector2(1, -1), Vector2(1, 1), Vector2(0, 1)]:
			var x = (i + j.x) * 10.0
			var w = smoothstep(-72, 72, x) if enabled else float(i >= 0)
			strip.append(center + _skin_vertex(Vector2(x, j.y * 32), a, w))
			colors.append(GOLD.lerp(MINT, w))
		draw_polygon(PackedVector2Array(strip), colors)
		draw_line(strip[0], strip[3], Color(INK, .57), 1.7, true)
	_bar(center - RIGHT * 132, center, 7, DEEP)
	_bar(center, tip, 7, DEEP)
	for p in [center, tip, center - RIGHT * 132]:
		_disc(p, 11, INK)
		_disc(p, 6, WHITE)
	_txt("Upper arm", 124, 293, GOLD)
	_txt("Forearm", 452, 293, MINT)
	for i in 72:
		_rect(212 + i * 2, 278, 2, 16, GOLD.lerp(MINT, i / 71.0))


func _skin_init():
	# Draw identical indexed sleeve strips. The vertex shader gets a rest
	# position plus the forearm weight in UV.x for each vertex.
	for i in 4:
		var sleeve = Polygon2D.new()
		sleeve.position = Vector2(99 + 125 * i, 147)
		var bind = PackedVector2Array()
		var weights = PackedVector2Array()
		var colors = PackedColorArray()
		var faces = []
		for j in 33:
			var x = (j - 16) * 2.8
			var w = smoothstep(-23, 23, x)
			for side in [-1, 1]:
				bind.append(Vector2(x, 13 * side))
				weights.append(Vector2(w, 0))
				colors.append(RED.lerp(GOLD, w))
			if j > 0:
				faces.append(PackedInt32Array([2 * j - 2, 2 * j - 1, 2 * j + 1, 2 * j]))
		sleeve.polygon = bind
		sleeve.uv = weights
		sleeve.vertex_colors = colors
		sleeve.polygons = faces
		if enabled:
			var shader = ShaderMaterial.new()
			shader.shader = preload("res://shaders/motion_skin.gdshader")
			sleeve.material = shader
		add_child(sleeve)
		gpu_meshes.append([sleeve, bind, weights])


func _angle(i):
	return -.85 + .77 * cos(t * .068 + i * .67)


func _skin_step():
	solve_count = 0
	for i in gpu_meshes.size():
		var data = gpu_meshes[i]
		if enabled:
			data[0].material.set_shader_parameter("bend", _angle(i))
		else:
			var posed = PackedVector2Array()
			for j in data[1].size():
				posed.append(_skin_vertex(data[1][j], _angle(i), data[2][j].x))
				solve_count += 1
			data[0].polygon = posed


func _skins():
	_dock(227)
	for i in gpu_meshes.size():
		var s = gpu_meshes[i][0].position - RIGHT * 45
		var h = s + DOWN * 33
		_leg(h, h + Vector2(-17, 39), false, 1, 23)
		_leg(h, h + Vector2(16, 39), true, 1, 23)
		_torso(h, s)
		_disc(s + RIGHT * 45 + RIGHT.rotated(_angle(i)) * 48, 14, DEEP)
		_disc(s + RIGHT * 45 + RIGHT.rotated(_angle(i)) * 48, 11, MINT)
	_txt("4 sleeves   ×   66 vertices", 288, 40)
	_txt("CPU", 60, 268, WHITE)
	_txt("GPU", 60, 303, WHITE)
	for i in 2:
		var active = int(enabled) == i
		var total = 66 * gpu_meshes.size()
		var count = solve_count if i == 0 else total - solve_count
		for j in 4:
			_rect(107 + j * 87, 251 + i * 35, 79, 20, accent if active else INK)
		_txt(str(count), 493, 268 + i * 35, accent if active else SKY)


# Bake 120 samples of the CPU flag into a floating point position texture.
func _wind(x, y, f):
	var u = x / 16.0
	var w = u * 9 - TAU * f / 60.0 + y * .1
	return Vector2(x * 17 + u * 10 * sin(w), y * 19 + u * (27 * sin(w) + 8 * cos(w * 2 + y)))


func _flag_init():
	tex = Image.create(17 * 7, 120, false, Image.FORMAT_RGBAF)
	for f in 120:
		for y in 7:
			for x in 17:
				var p = _wind(x, y, f)
				tex.set_pixel(x + 17 * y, f, Color(p.x, p.y, 0, 1))
	var flag = Polygon2D.new()
	flag.position = Vector2(56, 73)
	var bind = PackedVector2Array()
	var uv = PackedVector2Array()
	var colors = PackedColorArray()
	var faces = []
	for y in 7:
		for x in 17:
			var j = x + 17 * y
			bind.append(Vector2(x * 17, y * 19))
			uv.append(Vector2(j, 0))
			colors.append(GOLD if abs(x - 8) + abs(y - 3) <= 2 else (RED if y in [0, 6] else MINT))
			if x and y:
				faces.append(PackedInt32Array([j - 18, j - 17, j, j - 1]))
	flag.polygon = bind
	flag.polygons = faces
	flag.uv = uv
	flag.vertex_colors = colors
	if enabled:
		var shader = ShaderMaterial.new()
		shader.shader = preload("res://shaders/motion_flag.gdshader")
		shader.set_shader_parameter("positions", ImageTexture.create_from_image(tex))
		flag.material = shader
	add_child(flag)
	cloth.append(flag)


func _flag_step():
	if enabled:
		cloth[0].material.set_shader_parameter("row", t % 120)
	else:
		var posed = PackedVector2Array()
		for y in 7:
			for x in 17:
				posed.append(_wind(x, y, t % 120))
		cloth[0].polygon = posed


func _flag():
	_dock(261)
	_bar(Vector2(50, 52), Vector2(50, 260), 13, SKY)
	_disc(Vector2(50, 50), 12, GOLD)
	_rect(373, 24, 184, 206, DEEP)
	var row = t % 120
	if enabled:
		_txt("Position map", 465, 56)
		for y in 120:
			for x in 40:
				var p = tex.get_pixel(x * 3, y)
				_rect(385 + x * 4, 72 + y, 4, 1, Color(.12 + .76 * p.r / 300, .23 + .55 * p.g / 160, .52))
		_rect(380, 71 + row, 170, 3, WHITE)
		_txt("Row %d" % row, 465, 219, MINT)
	else:
		_txt("Live grid", 465, 56)
		for y in 7:
			for x in 17:
				_disc(Vector2(387, 94) + cloth[0].polygon[x + y * 17] * .54, 2.9, GOLD)
		_txt("119 points", 465, 219, GOLD)
	_txt("Read saved positions" if enabled else "Recalculate the wave", 288, 302, accent)


# A real one-shot, with the same tick driving the visible pulse and playback.
func _step_audio():

	wav.mix_rate = 24000
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var samples = PackedByteArray()
	samples.resize(9600)
	var noise = RandomNumberGenerator.new()
	noise.seed = 9301
	for k in 4800:
		var time = k / 24000.0
		var thump = sin(TAU * (117 - time * 175) * time) * exp(-28 * time)
		var grit = noise.randf_range(-1, 1) * exp(-76 * time)
		samples.encode_s16(2 * k, int(9700 * (thump + grit)))
	wav.data = samples
	if DisplayServer.get_name() == "headless" or OS.get_cmdline_user_args().size() >= 2:
		return
	output = AudioStreamPlayer.new()
	output.stream = wav
	add_child(output)


func _step_tick():
	if free_play:
		if controls.jump and not pressed:
			playback_start = t
			event_time = -100
		t = maxi(0, t - playback_start)
	# The first 40-tick stride is at normal speed, the second lasts 80.
	stage = mini(80, t if t < 40 else 40 + (t - 40) / 2)
	if (t in [40, 120] if enabled else t in [40, 80]):
		event_time = t
		if free_play and output and Input.is_key_pressed(KEY_TAB) == enabled:
			output.play()
	if not free_play:
		var start = (t - event_time) * 800
		var block = PackedByteArray()
		if start < wav.data.size():
			block = wav.data.slice(start, start + 800)
		block.resize(800)
		pcm.append_array(block)


func save_audio(path):
	var stream = AudioStreamWAV.new()
	stream.format = wav.format
	stream.mix_rate = wav.mix_rate
	stream.data = pcm
	return stream.save_to_wav(path)


func _boot():
	_dock(242)
	var phase = (stage % 40) / 40.0
	var rise = sin(phase * PI) * 89
	var heel = Vector2(253 + 19 * sin(phase * TAU), 241 - rise)
	_bar(Vector2(215, -25), heel + Vector2(12, -45), 64, STEEL)
	_bar(heel + Vector2(9, -68), heel + Vector2(9, -21), 84, WOOD)
	_bar(heel + Vector2(0, -25), heel + Vector2(85, -25), 49, WOOD)
	_bar(heel + Vector2(-24, -9), heel + Vector2(105, -9), 16, GOLD)
	for i in 3:
		_bar(heel + Vector2(34 + i * 8, -66 + i * 9), heel + Vector2(51 + i * 8, -75 + i * 9), 6, WHITE)
	_txt("1×" if t < 40 else "½ speed", 462, 43, WHITE, 24)
	var hit = t - event_time
	if hit < 17:
		_burst(heel + Vector2(56, -7), 22 + hit * 2, accent)
		_txt("THUD", 452, 143, accent, 27)
	_txt("Sound", 65, 291)
	_bar(Vector2(138, 284), Vector2(517, 284), 5, STEEL)
	for f in [40, 120]:
		_rect(136 + f * 3, 264, 4, 39, WHITE)
	for f in ([40, 120] if enabled else [40, 80]):
		if t >= f:
			_disc(Vector2(138 + f * 3, 284), 11, accent)
	_disc(Vector2(138 + mini(t, 125) * 3, 284), 5, WHITE)


const SWITCH = 40


func _capture_transition():
	# Keep only the outgoing contact state and velocity error at the cut.
	# The source is free to stop evaluating as soon as that happens.
	for f in SWITCH + 1:
		var u = f / float(SWITCH)
		tracks.append(Vector2(252, 202).lerp(Vector2(313, 116), u) + Vector2(-11, 4) * sin(PI * u))
	var v = tracks[-1] - tracks[-2]
	offset = tracks[-1] - _destination(0.0)
	velocity = v - (_destination(1.0) - _destination(0.0))


func _destination(dt: float) -> Vector2:
	# The incoming clip also moves, even during the transition.
	return Vector2(337, 157) + Vector2(-7, 12) * sin(dt * .067)


func _wrist(f: float) -> Vector2:
	if f < SWITCH:
		return tracks[int(f)]
	var dt = f - SWITCH
	var target = _destination(dt)
	if not enabled:
		return target
	const DAMPING = .105
	var residual = (offset + (velocity + offset * DAMPING) * dt) * exp(-DAMPING * dt)
	return target + residual


func _interruption():
	_dock(270)
	var hand = contact
	var s = Vector2(275, 140)
	var h = Vector2(272, 192)
	_puppet(h, s, Vector2(239, 262), Vector2(304, 262), Vector2(229, 180), hand)
	_ring(_destination(maxf(0, t - SWITCH)), 17, MINT)
	for f in range(0, mini(t, 105) + 1, 5):
		_disc(_wrist(f), 4, WHITE if f < 40 else accent)
	_ring(hand, 11, accent)
	_txt("Switch" if t >= 40 else "Wind up", 112, 67, WHITE, 24)
	_txt("Wrist positions", 288, 309, accent)


const REACH_GOAL = Vector2(318, 156)
const REACH_HIP = Vector2(176, 193)
const BACK_BOOT = Vector2(147, 268)
const FRONT_BOOT = Vector2(214, 268)


# Damped least squares in the direction of the hand error. The columns of
# the Jacobian are hip x, hip y and spine rotation. Each iteration projects
# the pelvis back inside the reach circles of both pinned ankles. The final
# two-bone solves in _puppet choose the knee and elbow bend directions.
func _solve_pose(hip: Vector2, trunk: Vector2, boots: Array, goal: Vector2,
		arm_length: float, mobile: bool) -> Dictionary:
	var h = hip
	var shoulder = h + trunk
	var lean = 0.0
	if mobile:
		for iteration in 48:
			var d = goal - shoulder
			var error = d.length() - arm_length + .15
			if error <= .001:
				break
			var axis = d.normalized()
			var tangent = -(shoulder - h).orthogonal()
			var j = axis.dot(tangent)
			var step = error / (1.05 + .00042 * j * j)
			h += axis * step
			lean = clampf(lean + j * .00042 * step, -.4, 1.00)
			for boot in boots:
				h = boot + (h - boot).limit_length(87.8)
			shoulder = h + trunk.rotated(lean)
	var hand = shoulder + (goal - shoulder).limit_length(arm_length)
	return {"hip": h, "shoulder": shoulder, "hand": hand, "feet": boots}


func _reach_step():
	var target = (REACH_HIP + Vector2(22, -10)).lerp(REACH_GOAL, smoothstep(12, 92, t))
	rig = _solve_pose(REACH_HIP, Vector2(0, -59), [BACK_BOOT, FRONT_BOOT], target, 70, enabled)


func _reach():
	_dock(276)
	var u = smoothstep(12, 92, t)
	var h = rig.hip
	var s = rig.shoulder
	var hand = rig.hand
	var goal = REACH_GOAL
	_rect(273, 181, 257, 16, WOOD)
	_rect(273, 181, 257, 5, GOLD)
	for x in [290, 492]:
		_rect(x, 197, 14, 79, WOOD)
	_bar(goal + RIGHT * 14, goal + RIGHT * 49, 25, RED)
	_ring(goal, 15, GOLD, 6)
	var back = rig.feet[0]
	var foot = rig.feet[1]
	_puppet(h, s, back, foot, s + Vector2(-34, 44), hand)
	_ring(Vector2(176, 193), 6, WHITE)
	_bar(Vector2(176, 193), h, 4, accent)
	_disc(h, 7, accent)
	for p in [back, foot]:
		_rect(p.x - 15, 277, 35, 6, MINT)
	if hand.distance_to(goal) < 3:
		_check(Vector2(355, 114))
	elif u > .8:
		_dash(hand + RIGHT * 12, goal - RIGHT * 17, GOLD)
	_txt("Hip travel    %d px" % roundi(h.distance_to(REACH_HIP)), 280, 311, accent)


# Search a small database of sampled character animation. Each candidate
# includes a root trajectory plus local feet and their first differences.
# Motion matching accepts authored clips as well as captured performances.
const PIVOT = 18


func _stride_pose(angle: float) -> PackedVector2Array:
	var p = cos(angle)
	return PackedVector2Array([Vector2(-34 * p, -21 * maxf(0, -p)), Vector2(34 * p, -21 * maxf(0, p))])


func _turn_library():
	for direction in [-1, 1]:
		for phase in [0.0, PI]:
			var samples = []
			var root_x = 0.0
			for frame in 85:
				var dt = frame - PIVOT
				var speed = lerpf(3, 3 * direction, smoothstep(-3, 4, dt))
				root_x += speed
				samples.append({"x": root_x, "feet": _stride_pose(phase + dt * .105)})
			tracks.append(samples)


func _outgoing(f, second):
	return _stride_pose(f * .105 + (PI + .19 if second else -.13))


func _nearest_pose(second: bool, direction: int) -> Dictionary:
	var pose = _outgoing(0, second)
	var previous = _outgoing(-1, second)
	var best = {"error": INF}
	for i in tracks.size():
		var clip = tracks[i]
		for frame in range(3, 39):
			var here = clip[frame]
			var error = 0.0
			for k in 2:
				var speed = here.feet[k] - clip[frame - 1].feet[k]
				error += pose[k].distance_squared_to(here.feet[k])
				error += 9 * speed.distance_squared_to(pose[k] - previous[k])
			for horizon in [10, 24]:
				var future = clip[frame + horizon].x - here.x
				error += .44 * pow(future - 3.0 * horizon * direction, 2)
			if error < best.error:
				best = {"clip": i, "frame": frame, "error": error}
	return best


func _select_turn():
	var second = t >= 90
	turn_request = 1 if free_play and controls.z < 0 else -1
	var result = _nearest_pose(second, turn_request) if enabled else {"clip": 0, "frame": PIVOT}
	selected = result.clip
	splice = result.frame
	var f = mini(89, t - (90 if second else 0))
	stage = mini(f - 30, 0) + maxi(f - 50, 0)
	var clip = tracks[selected]
	clip_pose = _outgoing(stage, second) if stage < 0 else clip[splice + stage].feet
	# Root travel comes from the selected sequence, reanchored at the splice.
	offset.x = 3 * stage if stage < 0 else clip[splice + stage].x - clip[splice].x
	if stage == 0:
		metrics["second" if second else "first"] = clip_pose[1].distance_to(_outgoing(0, second)[1])


func _turn():
	_dock(267)
	var second = t >= 90
	var held = stage == 0
	var pose = clip_pose
	var base = Vector2(233 + offset.x, 259)
	var h = base - DOWN * 71
	var face = turn_request if stage >= 5 else 1
	var s = h + Vector2(face * 11, -51)
	_puppet(h, s, base + pose[0], base + pose[1], s + Vector2(pose[1].x, 47), s + Vector2(pose[0].x, 47), face)
	_ring(base + pose[1], 11, GOLD)
	_rect(363, 27, 194, 207, DEEP)
	_txt("Turn %d" % (2 if second else 1), 458, 57)
	var old = _outgoing(0, second)
	var anchor = Vector2(458, 172)
	for i in 2:
		var old_p = anchor + old[i] * 1.6
		var new_p = anchor + tracks[selected][splice].feet[i] * 1.6
		var hip = anchor - DOWN * 87
		var old_knee = _bend(hip, old_p, 55, 1)
		var new_knee = _bend(hip, new_p, 55, 1)
		_bar(hip, old_knee, 14 if i else 7, SKY)
		_bar(old_knee, old_p, 14 if i else 7, SKY)
		_ring(old_p, 12 if i else 7, WHITE)
		_bar(hip, new_knee, 6 if i else 3, accent)
		_bar(new_knee, new_p, 6 if i else 3, accent)
		_disc(new_p, 8 if i else 4, GOLD if i else STEEL)
	_txt("Clip %d   Frame %d" % [selected + 1, splice], 458, 217, accent, 18)
	if held:
		var gap = old[1].distance_to(clip_pose[1])
		_txt("Foot shift at handoff   %.1f px" % gap, 284, 306, accent)
	else:
		_txt("Exit" if stage > 0 else "Approach", 284, 306, WHITE)


func _blend_clips():
	# Phase-aligned samples of both boots and both wrists at each corner.
	for i in 48:
		var a = TAU * i / 48.0
		var idle = PackedVector2Array()
		var run = PackedVector2Array()
		var side = PackedVector2Array()
		for sign_dir in [-1, 1]:
			var lift = -maxf(0, sign_dir * cos(a))
			idle.append(Vector2(sign_dir * 11, 0))
			run.append(Vector2(sign_dir * (11 + 34 * sin(a)), 27 * lift))
			side.append(Vector2(sign_dir * (41 + 18 * sin(a)), 16 * lift))
		for sign_dir in [1, -1]:
			idle.append(Vector2(sign_dir * 16, 59))
			run.append(Vector2(sign_dir * 33 * sin(a), 52))
			side.append(Vector2(sign_dir * (48 + 4 * cos(a)), 31))
		tracks.append([idle, run, side])


func _sample_blend():
	# In the triangle (idle, forward, sideways) the barycentric weights
	# follow directly from the two normalized input components.
	var v = input_dir.abs() / maxf(1, absf(input_dir.x) + absf(input_dir.y))
	var side = v.x if enabled else 0.0
	weight = Vector3(maxf(0, 1.0 - v.x - v.y), v.x + v.y - side, side)
	marker = v
	var clips = tracks[t % tracks.size()]
	clip_pose.clear()
	for j in 4:
		clip_pose.append(clips[0][j] * weight.x + clips[1][j] * weight.y + clips[2][j] * weight.z)
	if t == 40:
		metrics.forward = weight
	if t == 0:
		metrics.idle = weight


func _blend():
	var cycle = TAU * (t % 48) / 48.0
	_dock(261, t * 2.5)
	var h = Vector2(164, 179 + 4 * cos(cycle * 2) * (1 - weight.x))
	var s = h + Vector2(9, -57)
	var feet = [Vector2(h.x, 253) + clip_pose[0], Vector2(h.x, 253) + clip_pose[1]]
	_puppet(h, s, feet[0], feet[1], s + clip_pose[2], s + clip_pose[3])
	for f in feet:
		_ring(f, 12, accent)
	_rect(314, 20, 232, 209, DEEP)
	for i in 5:
		_rect(359, 58 + i * 33, 132, 1, STEEL)
		_rect(359 + i * 33, 58, 1, 132, STEEL)
	_txt("Forward", 418, 47, WHITE)
	_txt("Side", 500, 216, WHITE)
	_poly([Vector2(359, 58), Vector2(491, 190), Vector2(359, 190)], Color(STEEL, .5))
	_dash(Vector2(359,58), Vector2(491,190), SKY)
	var dot = Vector2(359 + 132 * marker.x, 190 - 132 * marker.y)
	_bar(Vector2(359, 190), dot, 4, WHITE)
	_disc(dot, 10, MINT)
	var weights = weight
	for i in 3:
		var col = 94 + 193 * i
		var label = ["Idle", "Forward", "Sidestep"][i]
		_txt(label, col, 299, accent if weights[i] > .001 else SKY)
		_rect(col - 70, 307, 140, 6, INK)
		_rect(col - 70, 307, 140 * weights[i], 6, accent)


func _jump_step(jump):
	if jump and offset.y >= 0.0:
		velocity.y = -5.9
	velocity.y += .2
	offset.y += velocity.y
	if offset.y >= 0:
		if stage == 1:
			fixed_time = t
		offset.y = 0
		velocity.y = 0
	stage = 1 if offset.y < 0 else (2 if t - fixed_time < 20 else 0)
	offset.x = clampf(offset.x + controls.x * 3, -42, 380) if free_play else minf(384, 2.8 * t)


func _jump():
	_dock(249)
	var state = stage if enabled else 0
	var base = Vector2(95 + offset.x, 241 + offset.y)
	var swing = 30 * sin(t * .15)
	var h = base - DOWN * (48 if state == 2 else 69)
	var s = h + Vector2(9, -44)
	var foot = Vector2(swing, -maxf(0, cos(t * .15)) * 22)
	var back = Vector2(-swing, -maxf(0, -cos(t * .15)) * 22)
	if state == 1:
		foot = Vector2(31, -29)
		back = Vector2(-43, -24)
		swing = -34
	elif state == 2:
		foot = Vector2(26, 0)
		back = Vector2(-24, 0)
		swing = -10
	_puppet(h, s, base + back, base + foot, s + Vector2(swing, 45), s + Vector2(-swing, -20 if state == 1 else 45))
	if t - fixed_time < 13:
		_burst(Vector2(base.x, 244), 35 + t - fixed_time, WHITE)
	if fixed_time > 0:
		_txt("Contact tick   %d" % fixed_time, 127, 41, WHITE)
	for i in 3:
		_rect(37 + i * 172, 272, 157, 38, accent if i == state else INK)
		_txt(["Run", "Jump", "Land"][i], 115 + i * 172, 299, DEEP if i == state else SKY)


func _travel(f: int) -> float:
	return 128 + (2.0 if enabled else 2.93) * f


func _stride():
	_dock(258)
	var f = mini(120, t)
	var root = 128 + 2.0 * f
	var x = _travel(f)
	var cycle = f / 30.0
	for i in 8:
		var col = 38 + i * 60
		_rect(col - 3, 259, 6, 45, GOLD)
		_rect(col - 19, 259, 38, 5, WHITE)
	_dash(Vector2(128, 174), Vector2(370, 174), SKY)
	var feet = []
	for k in 2:
		var phase = fposmod(cycle + k, 2)
		var dx = 30 - phase * 60 if phase <= 1 else -30 + (phase - 1) * 60
		feet.append(Vector2(x + dx, 250 - 35 * maxf(0, -sin(phase * PI))))
	var h = Vector2(x, 174)
	var s = h + Vector2(8, -49)
	_puppet(h, s, feet[1], feet[0], s + Vector2(feet[0].x - x, 48), s + Vector2(x - feet[0].x, 48))
	_ring(Vector2(root, 174), 10, MINT, 4)
	_ring(feet[int(cycle) % 2], 12, accent)
	_txt("Clip root", root, 48, MINT)
	_dash(Vector2(root, 61), Vector2(root, 161), MINT)


func _vault_clip():
	# A single root track, with the landing boot expressed in root space.
	for frame in 57:
		var u = frame / 56.0
		var boot = Vector2(15, 51 - 19 * sin(PI * u))
		var root = Vector2(101 + u * 228, 277 - 87 * u - 234 * u * (1 - u)) - boot
		var distance = 0.0 if frame == 0 else tracks[-1].distance + root.distance_to(tracks[-1].root)
		tracks.append({"root": root, "boot": boot, "distance": distance})


func _warp_root(frame: int, landing: Vector2) -> Vector2:
	var last = tracks[-1]
	var error = landing - (last.root + last.boot)
	var alpha = tracks[frame].distance / last.distance
	return tracks[frame].root + error * smoothstep(0, 1, alpha)


func _vault_step():
	var second = t >= 90
	var frame = clampi(t - (90 if second else 0) - 8, 0, 56)
	stage = frame
	marker = Vector2(420 if second else 315, 198)
	var target = marker + Vector2(14, -8)
	offset = _warp_root(frame, target) if enabled else tracks[frame].root
	contact = offset + tracks[frame].boot
	if frame == 56:
		metrics["far" if second else "near"] = contact.distance_to(target)


func _vault():
	var second = t >= 90
	var lip = marker.x
	var u = stage / 56.0
	_rect(0, 285, 160, 39, STEEL)
	_rect(lip, 198, 576 - lip, 126, STEEL)
	_rect(lip, 198, 576 - lip, 6, GOLD)
	_txt("Far ledge" if second else "Near ledge", 491, 248, WHITE)
	_dash(Vector2(329, 176), Vector2(329, 223))
	_dash(Vector2(305, 198), Vector2(353, 198))
	for i in range(0, stage, 5):
		var original = tracks[i].root + tracks[i].boot
		_disc(original, 2.5, SKY)
	var h = offset
	var s = h + Vector2(9 + 22 * sin(PI * u), -42)
	_puppet(h, s, contact - Vector2(33, 20 * sin(PI * u)), contact, s + Vector2(-30, 41), s + Vector2(37, 28))
	if u == 1.0:
		_ring(contact, 15, MINT if contact.x >= lip else RED, 4)
		_txt("Contact" if contact.x >= lip else "Short", 120, 111, MINT if contact.x >= lip else GOLD, 24)


func _link(i, j):
	links.append([i, j, points[i].distance_to(points[j])])


func _constrain(pair, k):
	var a = pair[0]
	var b = pair[1]
	var d = points[b] - points[a]
	var move = (d - d.normalized() * pair[2]) * .5 * k
	points[a] += move
	points[b] -= move


func _doll_init():
	points = PackedVector2Array([
		Vector2(83, 93), Vector2(95, 56), Vector2(98, 33),
		Vector2(101, 117), Vector2(82, 141), Vector2(71, 116), Vector2(51, 140),
		Vector2(119, 68), Vector2(139, 50), Vector2(108, 82), Vector2(123, 97)
	])
	prior = points.duplicate()
	rest = points.duplicate()
	for i in points.size():
		prior[i] -= Vector2(2.65 + (92 - points[i].y) * .013, .02)
		if not enabled:
			for j in i:
				_link(i, j)
	if enabled:
		for pair in [[0,1],[1,2],[0,2],[0,3],[3,4],[0,5],[5,6],[1,7],[7,8],[1,9],[9,10]]:
			_link(pair[0], pair[1])


func _stair_y(x):
	return 150.0 + 28 * clampi(floori((x - 55) / 78), 0, 5)


func _doll_step():
	for i in points.size():
		var p = points[i]
		var v = (p - prior[i]).limit_length(6.0) * .998
		prior[i] = p
		points[i] += v + DOWN * .133
	for pass_idx in 10:
		for pair in links:
			_constrain(pair, 1.0)
		if enabled:
			# Limit knee and elbow flexion by bounding the chord across
			# each pair of links. Keep the hinge free below the limit.
			for limit in [[0, 4, 19.0], [0, 6, 19.0], [1, 8, 17.0], [1, 10, 17.0]]:
				if points[limit[0]].distance_to(points[limit[1]]) < limit[2]:
					_constrain(limit, .8)
		for i in points.size():
			# A riser blocks travel back into a higher tread. Lifting a
			# penetrating point by a whole stair would inject energy.
			var radius = 17 if i == 2 else 9
			if _stair_y(points[i].x) < _stair_y(prior[i].x) and points[i].y + radius > _stair_y(points[i].x):
				points[i].x = 55 + floorf((prior[i].x - 55) / 78) * 78
			var floor_y = _stair_y(points[i].x) - radius
			if points[i].y > floor_y:
				points[i].y = floor_y
				prior[i].x = lerpf(prior[i].x, points[i].x, .008)
			points[i].x = minf(points[i].x, 554)
	var span = points[0].distance_to(points[4])
	var original = rest[0].distance_to(rest[4])
	metrics.fold = maxf(metrics.get("fold", 0), absf(span - original))
	metrics.drop = maxf(metrics.get("drop", 0), points[0].y - rest[0].y)


func _doll():
	for i in 6:
		var x = 0 if i == 0 else 55 + i * 78
		var y = 150 + i * 28
		var edge = 576 if i == 5 else 55 + (i + 1) * 78
		_rect(x, y, edge - x, 324 - y, STEEL)
		_rect(x, y, edge - x, 6, SKY)
		_rect(edge - 6, y + 6, 6, 22, DEEP)
		_rect(edge - 18, y, 18, 6, GOLD)
	var p = points
	_limb(p[0], p[5], p[6], STEEL, 13)
	_limb(p[1], p[7], p[8], ROSE, 13)
	_bar(p[0], p[1], 32, DEEP)
	_bar(p[0], p[1], 27, RED)
	_limb(p[0], p[3], p[4], SKY, 13)
	_limb(p[1], p[9], p[10], RED, 13)
	draw_set_transform(p[2], (p[2] - p[1]).angle() + PI * .5, Vector2(.77, .77))
	_cap(Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)
	for i in [1,3,9]:
		_disc(p[i], 7, DEEP)
		_disc(p[i], 5, accent)
	_txt("Knee", 476, 39, accent)
	_dash(p[3] + Vector2(8, -6), Vector2(453, 44), SKY)
	_txt("Shoulder", 475, 86, accent)
	_dash(p[1] + Vector2(8, 0), Vector2(429, 88), SKY)


func _bumper():
	var d = smoothstep(18, 42, t) - smoothstep(46, 66, t)
	return 450.0 - 189 * d


const PUSH_HIP = Vector2(289, 194)
const TRUNK = Vector2(0, -55)


func _push_step():
	# The torso is a rigid link pivoted at the pelvis. Compute a torque
	# from the padded striker and an angular motor tracking the animation.
	var goal = .23 + .15 * sin(t * .087) * (1 - smoothstep(68, 96, t))
	var residual = shock_angle - target_angle
	target_angle = goal
	if t == 0 or not enabled:
		shock_angle = goal
		angular_speed = 0.0
	else:
		var r = TRUNK.rotated(shock_angle)
		var penetration = maxf(0, PUSH_HIP.x + r.x + 22 - _bumper())
		var force = Vector2(-penetration * .405, 0)
		var torque = r.cross(force)
		# Integrate only the error relative to the moving animation.
		var motor = -.043 * residual - .16 * angular_speed
		angular_speed += motor + torque / TRUNK.length_squared()
		shock_angle = goal + residual + angular_speed
	marker = PUSH_HIP + TRUNK.rotated(goal)
	contact = PUSH_HIP + TRUNK.rotated(shock_angle)
	if t < 25:
		metrics.early = maxf(metrics.get("early", 0), contact.distance_to(marker))
	metrics.deflection = maxf(metrics.get("deflection", 0), contact.distance_to(marker))


func _push():
	_dock(274)
	var s = contact
	var h = PUSH_HIP
	var point = marker
	_bar(Vector2(_bumper() + 24, 141), Vector2(604, 141), 18, SKY)
	_bar(h, point, 34, Color(SKY, .38))
	_ring(point - DOWN * 27, 23, SKY)
	_puppet(h, s, Vector2(254, 266), Vector2(320, 266), s + Vector2(-18, 56), s + Vector2(-41, 37))
	_ring(point, 12, WHITE)
	_disc(s, 8, accent)
	_bar(Vector2(_bumper() + 21, 117), Vector2(_bumper() + 21, 163), 42, Color(RED, .81))
	_rect(_bumper() + 7, 118, 5, 45, WHITE)
	_txt("Shoulder offset    %d px" % roundi(s.distance_to(point)), 288, 311, accent)


func _morph_init():
	# Both outlines have the same topology. The target stores per-vertex
	# displacements, so the neutral mesh can be reused at every weight.
	for edge in [-1, 1]:
		for i in 25:
			var u = edge * (12 - i) / 12.0
			var neutral = Vector2(u * 34, 50 + edge * 3.5)
			var smile = Vector2(u * 47, 55 - 24 * u * u + edge * (3 + 6 * (1 - u * u)))
			rest.append(neutral)
			target_shape.append(smile - neutral)


func _morph_step():
	weight.x = smoothstep(10, 110, t) if enabled else 0.0
	points = rest.duplicate()
	for i in points.size():
		points[i] += target_shape[i] * weight.x
	if t == 60:
		metrics.half = points.duplicate()


func _smile():
	var w = weight.x
	var p = Vector2(288, 136)
	var skin = Color("ce8056")
	_bar(p + Vector2(-48, 129), p + Vector2(48, 129), 78, MINT)
	for side in [-1, 1]:
		_disc(p + RIGHT * side * 96, 22, skin)
	_disc(p - DOWN * 20, 111, DEEP)
	_disc(p, 98, skin)
	_disc(p - DOWN * 5, 94, Color("f3ae76"))
	for side in [-1, 1]:
		var eye = p + Vector2(side * 39, -16)
		_disc(eye, 10, INK)
		_disc(eye + Vector2(-3, -3), 3, WHITE)
		_bar(eye + Vector2(-12, -16), eye + Vector2(10, -18), 6, WOOD)
		_bar(eye + Vector2(-7, 32), eye + Vector2(15, 32), 11, Color("f29068"))
	_bar(p + Vector2(-91, -59), p + Vector2(91, -59), 22, GOLD)
	_bar(p + Vector2(-5, -1), p + Vector2(-10, 19), 7, skin)
	_bar(p + Vector2(-10, 19), p + Vector2(4, 19), 7, skin)
	var mouth = PackedVector2Array()
	for v in points:
		mouth.append(p + v)
	_poly(mouth, Color("69322d"))
	for i in [0, 24]:
		_disc((mouth[i] + mouth[49 - i]) * .5, 3.6, Color("69322d"))
	_rect(0, 255, 576, 69, DEEP)
	_txt("Smile   %d%%" % roundi(w * 100), 132, 299, WHITE, 22)
	_bar(Vector2(248, 291), Vector2(495, 291), 6, STEEL)
	_bar(Vector2(248, 291), Vector2(248 + w * 247, 291), 6, accent)
	_disc(Vector2(248 + w * 247, 291), 11, accent)


func _ear_init():
	# Exponential transmission lookup for optical path lengths 0..8.
	# The three extinction coefficients are artist controls in scene units.
	tex = Image.create(256, 1, false, Image.FORMAT_RGBAF)
	for i in 256:
		var depth = 8.0 * i / 255.0
		tex.set_pixel(i, 0, Color(exp(-.37 * depth), exp(-1.4 * depth), exp(-2.45 * depth)))
	var surface = ColorRect.new()
	var shader = ShaderMaterial.new()
	shader.shader = preload("res://shaders/motion_ear.gdshader")
	shader.set_shader_parameter("transmit", enabled)
	shader.set_shader_parameter("attenuation", ImageTexture.create_from_image(tex))
	surface.material = shader
	surface.size = Vector2(576, 324)
	add_child(surface)
	gpu_meshes.append(surface)


func _light_step():
	var u = smoothstep(4, 98, t)
	lamp = Vector2(500 - 32 * u, 8 + 126 * u)
	gpu_meshes[0].material.set_shader_parameter("lamp", lamp)
	gpu_meshes[0].material.set_shader_parameter("power", .34 + .66 * u)


const RUNG = Vector2(320, 117)
const LADDER_HIP = Vector2(232, 195)
const LADDER_SPINE = Vector2(7, -46)
const SOURCE_LINK = 44.45
const TARGET_LINK = 32.0


func _source_reach():
	# Author the long rig's clip once and store parent-relative rotations.
	for frame in 95:
		var u = smoothstep(12, 94, frame)
		var delta = Vector2(30, 79).lerp(RUNG - LADDER_HIP - LADDER_SPINE, u)
		var e = _bend(Vector2.ZERO, delta, SOURCE_LINK, -1)
		tracks.append(Vector2(e.angle(), e.angle_to(delta - e)))


func _forward_arm(angles: Vector2, length: float) -> PackedVector2Array:
	var upper = Vector2.from_angle(angles.x) * length
	return PackedVector2Array([upper, upper + Vector2.from_angle(angles.x + angles.y) * length])


func _retarget():
	var angles = tracks[mini(t, 94)]
	clip_pose = _forward_arm(angles, SOURCE_LINK)
	var local = _forward_arm(angles, TARGET_LINK)
	var bind = LADDER_HIP + LADDER_SPINE
	var desired = bind + local[1]
	if enabled:
		# Weight the source hand contact as it approaches the climb point.
		var grip = 1.0 - smoothstep(0, 84, (bind + clip_pose[1]).distance_to(RUNG))
		desired = desired.lerp(bind + clip_pose[1], grip)
	rig = _solve_pose(LADDER_HIP, LADDER_SPINE, [Vector2(198, 268), Vector2(264, 268)],
			desired, 2 * TARGET_LINK, enabled)
	rig.elbow = _bend(rig.shoulder, rig.hand, TARGET_LINK, -1)


func _ladder():
	_dock(276)
	var rung = RUNG
	for x in [317, 408]:
		_rect(x, 0, 15, 276, WOOD)
	for i in 6:
		_rect(317, 15 + i * 51, 106, 10, GOLD if i == 2 else SKY)
	_ring(rung, 14, GOLD, 4)
	var h = rig.hip
	var s = rig.shoulder
	var goal = rig.hand
	var elbow = rig.elbow
	_leg(h, rig.feet[0], false)
	_leg(h, rig.feet[1])
	_torso(h, s)
	_limb(s, elbow, goal, RED, 15)
	_disc(goal, 10, GOLD)
	_ring(goal, 12, accent)
	_rect(16, 21, 146, 176, DEEP)
	_txt("Source", 89, 49)
	var q = Vector2(62, 100)
	_bar(q, q + Vector2(-8, 62), 18, STEEL)
	_disc(q - DOWN * 18, 13, SKY)
	_bar(q + Vector2(63, -25), q + Vector2(89, -25), 7, GOLD)
	_limb(q, q + clip_pose[0] * .78, q + clip_pose[1] * .78, MINT, 9)
	if goal.distance_to(rung) < 3:
		_check(rung - DOWN * 28)
	_txt("Short arm", 264, 311, WHITE)


const PANE = Rect2(89, 47, 330, 219)
const SHOT_START = Vector3(13, 165, 280)
const SHOT_SPEED = Vector3(8.714286, -1.9, -10)


func _projectile(dt: float) -> Vector2:
	var pos = SHOT_START + SHOT_SPEED * dt + Vector3(0, .05, 0) * dt * dt
	return Vector2(pos.x, pos.y)


func _predict_fracture():
	event_time = roundi(-SHOT_START.z / SHOT_SPEED.z)
	var strike = _projectile(event_time)
	if PANE.has_point(strike):
		_cut_panel(strike)


# Clip a convex polygon to the points closer to site a than to site b.
func _bisect(poly: PackedVector2Array, a: Vector2, b: Vector2) -> PackedVector2Array:
	var normal = b - a
	var mid = (a + b) * .5
	var out = PackedVector2Array()
	var prev = poly[-1]
	var d = (prev - mid).dot(normal)
	for cur in poly:
		var e = (cur - mid).dot(normal)
		if (d <= 0) != (e <= 0):
			out.append(prev.lerp(cur, d / (d - e)))
		if e <= 0:
			out.append(cur)
		prev = cur
		d = e
	return out


func _cell_area(poly: PackedVector2Array) -> float:
	var sum = 0.0
	for i in poly.size():
		sum += poly[i - 1].cross(poly[i])
	return sum * .5


func _cut_panel(hit: Vector2):
	marker = hit
	var random = RandomNumberGenerator.new()
	random.seed = 4826
	# Extra sites near the impact create finer shards there. Their clipped
	# Voronoi cells form a partition, including at the window frame.
	var sites = PackedVector2Array([hit])
	for i in (27 if enabled else 0):
		var radius = random.randf_range(15, 49) if i < 10 else random.randf_range(72, 151)
		var ray = Vector2.from_angle(i * 2.39996 + random.randf_range(-.14,.14))
		sites.append((hit + ray * radius).clamp(PANE.position + Vector2.ONE, PANE.end - Vector2.ONE))
	for site in sites:
		var cell = PackedVector2Array([PANE.position, Vector2(PANE.end.x, PANE.position.y),
				PANE.end, Vector2(PANE.position.x, PANE.end.y)])
		for other in sites:
			if other != site:
				cell = _bisect(cell, site, other)
		var center = Vector2.ZERO
		for v in cell:
			center += v / cell.size()
		var mass = _cell_area(cell)
		var arm = site - center
		var impulse = (center - hit).normalized() * (1.15 + minf(1.6, 22 / sqrt(mass)))
		if not enabled:
			impulse = Vector2.ZERO
		var spin = arm.cross(impulse) / maxf(100, mass * .17)
		tracks.append({"shape": cell, "site": site, "center": center, "velocity": impulse,
				"spin": clampf(spin, -.06, .06), "mass": mass})


func _fracture_step():
	# Scrubbing evaluates the same closed-form rigid fragment trajectories.
	var age = t - event_time
	var dt = minf(6, maxf(0, age + 1)) + maxf(0, age - 40) * .7
	offset = DOWN * .10 * dt * dt
	for chip in tracks:
		var polygon = PackedVector2Array()
		for p in chip.shape:
			polygon.append(chip.center + (p - chip.center).rotated(chip.spin * dt) +
					chip.velocity * dt + offset)
		chip.transformed = polygon


func _glass():
	var hit = marker
	var gravity = offset
	_rect(76, 35, 356, 243, DEEP)
	_rect(85, 43, 338, 227, STEEL)
	if not enabled or t < event_time:
		_rect(89, 47 + gravity.y, 330, 219, Color("7bb5cc"))
		draw_rect(Rect2(89, 47 + gravity.y, 330, 219), WHITE, false, 3)
		_poly([Vector2(120, 245) + gravity, Vector2(243, 67) + gravity, Vector2(280, 67) + gravity, Vector2(157, 245) + gravity], Color(WHITE, .33))
	if enabled and t >= event_time:
		for i in tracks.size():
			var pane = tracks[i].transformed.duplicate()
			_poly(pane, Color("7bb5cc").lightened(.12 * (i % 3)))
			pane.append(pane[0])
			draw_polyline(pane, WHITE, 2.0, true)
	# Keep the plan legible while the scattered pieces pass behind it.
	_rect(436, 41, 129, 124, DEEP)
	if enabled:
		for piece in tracks:
			var inset = PackedVector2Array()
			for p in piece.shape:
				inset.append(Vector2(500, 86) + (p - hit) * .335)
			inset.append(inset[0])
			draw_polyline(inset, MINT, 1.5, true)
	else:
		draw_rect(Rect2(444, 51, 111, 73), GOLD, false, 3)
	_txt("Cut plan", 500, 153, accent)
	if t <= event_time + 12:
		var p = _projectile(mini(t, event_time))
		_disc(p, 18, RED)
		_disc(p - Vector2(4, 6), 6, WHITE)
	if t >= event_time and t < event_time + 20:
		_burst(hit, 23 + t - event_time, GOLD)


func _road(x):
	return 251.0 - 47 * exp(-pow((x - 365) / 48.0, 2))


func _car_step():
	var move = 2.75 * controls.x if free_play else 2.75
	input_dir.x = clampf(input_dir.x + move, 0, 480)
	var old_y = wheel_y
	wheel_y = Vector2(_road(input_dir.x + 22), _road(input_dir.x + 186)) - Vector2.ONE * 28
	axle_speed = wheel_y - old_y if t > 0 else Vector2.ZERO
	var rigid = wheel_y - Vector2.ONE * 41
	if t == 0 or not enabled:
		offset = rigid
		road_angle = asin((rigid.y - rigid.x) / 164.0)
		chassis_y = (rigid.x + rigid.y) * .5
	else:
		# Height-field suspension. Apply the forces at both ends of one rigid
		# chassis to update vertical speed and angular velocity about its
		# center. The static spring preload balances gravity at rest.
		var radius = 82 * cos(road_angle)
		var end_speeds = Vector2(velocity.x - radius * angular_speed, velocity.x + radius * angular_speed)
		var support = (rigid - offset) * .006 + (axle_speed - end_speeds) * .035
		velocity.x += support.x + support.y
		chassis_y += velocity.x
		angular_speed += radius * (support.y - support.x) / 5400.0
		road_angle += angular_speed
		var rise = 82 * sin(road_angle)
		offset = Vector2(chassis_y - rise, chassis_y + rise)
	metrics.compression = maxf(metrics.get("compression", 0), offset.y - rigid.y)
	metrics.pitch = maxf(metrics.get("pitch", 0), absf(road_angle))


func _car():
	_dock(252, input_dir.x)
	var shift = input_dir.x - 182
	var road = PackedVector2Array()
	for x in range(-2, 581, 2):
		road.append(Vector2(x, _road(shift + x)))
	draw_polyline(road, GOLD, 5, true)
	road.append(Vector2(581, 324))
	road.append(Vector2(-2, 324))
	_poly(road, DEEP)
	var y = (offset.x + offset.y) * .5
	var pitch = road_angle
	draw_set_transform(Vector2(286, y), pitch)
	_rect(-88, -63, 136, 68, RED)
	_poly([Vector2(48, -63), Vector2(88, -11), Vector2(48, -11)], RED)
	_rect(-72, -53, 53, 36, INK)
	_rect(-6, -53, 45, 36, INK)
	_poly([Vector2(48, -53), Vector2(76, -17), Vector2(48, -17)], SKY)
	_rect(-126, -17, 252, 60, RED)
	_rect(-126, 17, 252, 12, GOLD)
	_rect(107, -7, 21, 16, WHITE)
	_rect(-131, 35, 265, 12, STEEL)
	for i in [-1, 1]:
		_disc(Vector2(i * 82, 43), 38, DEEP)
	draw_set_transform(Vector2.ZERO)
	for hub_x in [204, 368]:
		var v = Vector2(hub_x, wheel_y.y if hub_x == 368 else wheel_y.x)
		_disc(v, 29, DEEP)
		_ring(v, 26, STEEL, 5)
		_disc(v, 15, SKY)
		for k in 4:
			var d = RIGHT.rotated(k * PI * .5 + input_dir.x / 28)
			_bar(v + d * 4, v + d * 11, 4, INK)
		if hub_x == 368:
			var top = Vector2(368, offset.y - 14)
			var spring = PackedVector2Array([top])
			for k in 7:
				spring.append(top.lerp(v, (k + 1.0) / 8) + Vector2(7 if k % 2 else -7, 0))
			spring.append(v)
			if enabled:
				draw_polyline(spring, accent, 3.5, true)
			else:
				_bar(top, v, 4, accent)
			for p in [top, v]:
				_bar(p - Vector2(10, 0), p + Vector2(10, 0), 5, accent)
			_txt("Mount to hub    %d px" % roundi(v.y - top.y), 290, 43, WHITE)


func _jelly_init():
	for i in 32:
		points.append(Vector2(288, 84) + RIGHT.rotated(i * TAU / 32) * 63)
	prior = points.duplicate()
	for i in 32:
		_link(i, (i + 1) % 32)
		_link(i, (i + 3) % 32)
		if i < 16:
			_link(i, i + 16)
	offset = Vector2(288, 84)
	metrics.rest_area = _cell_area(points)


func _pressure():
	# Project the area error along the gradient of the polygon's signed
	# area. This resists collapse while edges can still bend over the bar.
	var grad = PackedVector2Array()
	var norm = 0.0
	for i in points.size():
		var g = (points[(i + 1) % points.size()] - points[i - 1]).orthogonal() * .5
		grad.append(g)
		norm += g.length_squared()
	var scale = (metrics.rest_area - _cell_area(points)) / maxf(.001, norm)
	for i in points.size():
		points[i] += grad[i] * .16 * scale


func _jelly_step():
	if t >= 34 and t < 54:
		return
	if not enabled:
		velocity.y += .24
		offset += velocity
		if offset.y > 169:
			offset.y = 169
			if velocity.y > .5:
				velocity.y *= -.73
				metrics.bounces = metrics.get("bounces", 0) + 1
			else:
				velocity.y = 0.0
		return
	for i in points.size():
		var p = points[i]
		points[i] += (p - prior[i]) * .996 + DOWN * .24
		prior[i] = p
	for j in 4:
		for pair in links:
			_constrain(pair, .38 if pair[2] < 70 else .059)
		_pressure()
		for i in points.size():
			var p = points[i]
			if p.y > 232 and absf(p.x - 288) < 29:
				points[i].y = 232
	offset = Vector2.ZERO
	for p in points:
		offset += p / 32.0
	var diameter = points[8].distance_to(points[24])
	metrics.dent = maxf(metrics.get("dent", 0), 126.0 - diameter)
	if t > 55:
		metrics.rebound = maxf(metrics.get("rebound", 0), diameter - 126.0)
	metrics.min_area = minf(metrics.get("min_area", INF), _cell_area(points))


func _jelly():
	_rect(0, 291, 576, 33, DEEP)
	_rect(269, 232, 38, 66, STEEL)
	_rect(257, 232, 62, 14, GOLD)
	if enabled:
		_poly(points, Color("2cbcab"))
		var outline = points.duplicate()
		outline.append(points[0])
		draw_polyline(outline, WHITE, 4, true)
		for i in range(0, points.size(), 4):
			_disc(points[i], 3.8, GOLD if points[i].y >= 231.9 else WHITE)
	else:
		_disc(offset, 63, Color("2cbcab"))
		_ring(offset, 63, WHITE, 4)
	for i in [-1, 1]:
		_disc(offset + Vector2(i * 19, 3), 7, DEEP)
	_bar(offset + Vector2(-8, 21), offset + Vector2(8, 21), 4, INK)
	_bar(offset + Vector2(-36, -23), offset + Vector2(-24, -35), 9, Color(WHITE, .7))
	if t >= 34 and t < 54:
		_txt("Impact", 121, 209, accent, 23)
		_dash(Vector2(163, 208), Vector2(242, 226), accent)


# Replays advance without drawing under the headless test runner. Check
# actual solver state and sampled history rather than any visible labels.
func verify_implementation() -> bool:
	match id:
		356:
			if metrics.struck != 5 or metrics.lift < 30 or tracks[5].y != 130.0:
				return false
			if enabled:
				return metrics.before == 0 and metrics.awakened == 1 and solve_count == 0 and metrics.skips > 300
			return metrics.before == 6 and metrics.awakened == 6 and solve_count == 6 and not metrics.has("skips")
		360:
			# Only the synthetic playback path can be checked here.
			return tracks.size() == 121 and tracks[50].distance_to(tracks[0].lerp(tracks[-1], .5)) > 14
		361:
			var v = Vector2(0, 32)
			var w = .5 if enabled else 1.0
			var radius = _skin_vertex(v, -1.52, w).length()
			return absf(radius - 32 * cos(.76)) < .01 if enabled else absf(radius - 32) < .01
		362:
			return gpu_meshes.size() == 4 and solve_count == (0 if enabled else 264) and (
					gpu_meshes[0][0].material != null if enabled else gpu_meshes[0][0].polygon != gpu_meshes[0][1])
		363:
			var p = tex.get_pixel(118, t % 120)
			return Vector2(p.r, p.g).is_equal_approx(_wind(16, 6, t % 120)) and (
					cloth[0].material != null if enabled else cloth[0].polygon[118].is_equal_approx(Vector2(p.r, p.g)))
		364:
			return event_time == (120 if enabled else 80) and abs(pcm.decode_s16(800 * event_time + 8)) > 1
		366:
			var p = _wrist(SWITCH)
			var v = (_wrist(SWITCH + .01) - p) * 100.0
			if not enabled:
				return p.distance_to(tracks[-1]) > 40 and p.is_equal_approx(_destination(0))
			return (p.is_equal_approx(tracks[-1]) and v.distance_to(tracks[-1] - tracks[-2]) < .03
					and contact.distance_to(_destination(t - SWITCH)) < .3)
		480:
			if not _rig_lengths(59, 35) or rig.feet != [BACK_BOOT, FRONT_BOOT]:
				return false
			var miss = rig.hand.distance_to(REACH_GOAL)
			if not enabled:
				return rig.hip == REACH_HIP and miss > 60
			var target = REACH_GOAL - Vector2(24, 13)
			var other = _solve_pose(REACH_HIP, Vector2(0, -59), rig.feet, target, 70, true)
			return (miss < .1 and rig.hip.x > REACH_HIP.x + 20 and other.hand.distance_to(target) < .1
					and other.hip.distance_to(rig.hip) > 4)
		482:
			if not enabled:
				return metrics.first < 1 and metrics.second > 50
			var straight = _nearest_pose(true, 1)
			var future = tracks[straight.clip][straight.frame + 24].x - tracks[straight.clip][straight.frame].x
			return metrics.first < 1 and metrics.second < 1 and future > 60 and offset.x < -90
		484:
			if metrics.idle != Vector3.RIGHT or metrics.forward != Vector3.UP:
				return false
			var expected = Vector3(0, .28, .72) if enabled else Vector3(0, 1, 0)
			var clips = tracks[t % tracks.size()]
			for j in 4:
				if not clip_pose[j].is_equal_approx(clips[1][j].lerp(clips[2][j], expected.z)):
					return false
			return weight.is_equal_approx(expected)
		485:
			return fixed_time > 70 and fixed_time < 85 and stage == 0 and offset.y == 0
		486:
			var heel_slide = (_travel(30) - 30) - (_travel(0) + 30)
			return is_zero_approx(heel_slide) if enabled else heel_slide > 20
		487:
			if not enabled:
				return metrics.near < .1 and metrics.far > 100
			var test_landing = Vector2(384, 158)
			return (metrics.near < .1 and metrics.far < .1 and _warp_root(0, test_landing) == tracks[0].root
					and (_warp_root(56, test_landing) + tracks[-1].boot).is_equal_approx(test_landing))
		490:
			for link in links:
				if absf(points[link[0]].distance_to(points[link[1]]) - link[2]) > 1.5:
					return false
			for p in points:
				if not p.is_finite() or p.y > _stair_y(p.x) - 8.99:
					return false
			return metrics.drop > 100 and (metrics.fold > 20 if enabled else metrics.fold < 2)
		491:
			return (metrics.early < .01 and contact.distance_to(marker) < 1
					and (metrics.deflection > 45 if enabled else metrics.deflection == 0))
		496:
			for i in points.size():
				if not metrics.half[i].is_equal_approx(rest[i].lerp(points[i], .5)):
					return false
			return points[0].y < rest[0].y - 15 if enabled else points == rest
		498:
			var near = tex.get_pixel(31, 0)
			var far = tex.get_pixel(180, 0)
			var mat = gpu_meshes[0].material
			return (near.r > near.g and near.g > near.b and far.r < near.r * .25 and far.g < far.r * .1
					and mat.get_shader_parameter("attenuation") != null and mat.get_shader_parameter("transmit") == enabled
					and mat.get_shader_parameter("lamp") == lamp and lamp.y > 120)
		500:
			var original = LADDER_HIP + LADDER_SPINE + clip_pose[1]
			if original.distance_to(RUNG) > .1 or not _rig_lengths(LADDER_SPINE.length(), TARGET_LINK):
				return false
			return rig.hand.distance_to(RUNG) < .1 if enabled else rig.hand.distance_to(RUNG) > 20
		509:
			var area = 0.0
			for chip in tracks:
				if chip.mass <= 0 or absf(_cell_area(chip.transformed) - chip.mass) > .2:
					return false
				area += chip.mass
				if not Geometry2D.is_point_in_polygon(chip.site, chip.shape):
					return false
			return (absf(area - PANE.get_area()) < .5 and tracks.size() == (28 if enabled else 1)
					and tracks[0].transformed[0].y > tracks[0].shape[0].y + 40)
		511:
			var ground = _road(input_dir.x + 186)
			return (absf(wheel_y.y + 28 - ground) < .01 and metrics.pitch > .2
					and (metrics.compression > 12 if enabled else metrics.compression < .01))
		512:
			if not enabled:
				return metrics.bounces >= 2 and offset.y <= 169
			return (metrics.dent > 20 and metrics.rebound > 3 and metrics.min_area > metrics.rest_area * .85
					and not Geometry2D.triangulate_polygon(points).is_empty())
	return false


func _rig_lengths(trunk: float, arm: float) -> bool:
	if absf(rig.hip.distance_to(rig.shoulder) - trunk) > .01:
		return false
	var elbow = rig.get("elbow", _bend(rig.shoulder, rig.hand, arm, -1))
	if absf(elbow.distance_to(rig.hand) - arm) > .01 or absf(elbow.distance_to(rig.shoulder) - arm) > .01:
		return false
	for foot in rig.feet:
		var knee = _bend(rig.hip, foot, 44, 1)
		if absf(knee.distance_to(foot) - 44) > .01 or absf(knee.distance_to(rig.hip) - 44) > .01:
			return false
	return true
