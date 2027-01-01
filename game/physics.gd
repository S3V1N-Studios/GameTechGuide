extends "res://base.gd"
## Side view of the courier workshop. Units are pixels and 60 Hz replay ticks.
## The collision examples use small, explicit solvers so the queries can be drawn.
const NAVY = Color("122539")
const DARK = Color("08182b")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const RED = Color("ff655c")
const WHITE = Color("fff7e3")
const MUTED = Color("a8c6da")
const STEEL = Color("446484")
const ORIGIN = Vector2(288, 0)
const STONE = 1
const PLAYER = 2
const SWARM = 900
var ink: Node2D
var puck: Node2D  # Barrier is at local x = 0.
var f := 0
var x := 65.0
var y := 252.0
var vx := 0.0
var vy := 0.0
var drive := 1.0
var facing := 1.0
var phase := 0.0
var stamp := -1
var marker := -1.0
var crossing := -1.0
var pivot := Vector2(288, 67)
var proxy: CapsuleShape2D
var p := Vector2.ZERO
var v := Vector2.ZERO
var q := Vector2.ZERO
var w := Vector2.ZERO
var history: Array[Vector2] = []
var trail := []
var pieces := []
var lanes := []
var animation_blend := 0.0
var angle := 0.0
var spin := 0.0
var rotation_b := 0.0
var spin_b := 0.0
var swarm: MultiMesh
var motion: ShaderMaterial
var cpu_cost := 0.0
var measured := 0


func build(n, side, vp):
	super.build(n, side, vp)
	ink = Node2D.new()
	add_child(ink)
	ink.draw.connect(_paint)
	puck = Node2D.new()
	ink.add_child(puck)
	match id:
		313:
			x = 73
		343, 344:
			p = Vector2(54, 133)
			v = Vector2(208, -201)
			q = p
			history.append(p)
		345, 348, 350:
			puck.position = Vector2(-216, 142 if id == 350 else 163)
			history.append(puck.position)
		346:
			p = Vector2(288, 62)
			if enabled:
				proxy = CapsuleShape2D.new()
				proxy.height = 96.
				proxy.radius = 25.
		351, 352:
			for layer in ([PLAYER] if id == 351 else [STONE, PLAYER]):
				lanes.append({"layer":layer, "x":60., "open":0., "inside":false, "signal":0})
		353:
			y = 224
		354:
			p = Vector2(48, 235)
			v = Vector2(3.4, 0)
			q = Vector2(427, 83)
		355:
			p = pivot + Vector2(-153, 36)
			history.append(p)
		358:
			x = 97
			# Start the turn at the same speed and location on both sides.
			vx = 5.
		369:
			_emit(Vector2(248, 70), 34, "rain")
		483, 488, 489, 499:
			x = 182 if id == 499 else 132
		502:
			_make_swarm()
		510:
			p = Vector2(71, 138)
			q = Vector2(300, 178)
			v = Vector2(3.28, 0)


func tick(frame, keys, manual):
	f = frame
	clock = f / 60.
	drive = float(keys.x) if manual else 1.
	if drive != 0:
		facing = signf(drive)
	match id:
		313:
			if not manual:
				drive = 1. if f >= 15 and f < 83 else 0.
			_move(6.3)
			if absf(vx) > 0. and (trail.is_empty() or absf(x - trail.back()[0]) >= 82.):
				trail.append([x, f, phase, facing])
			while not trail.is_empty() and f - trail.front()[1] > 56:
				trail.pop_front()
		314:
			angle = lerpf(-2.60, .22, smoothstep(12., 76., f))
			var tip = Vector2.from_angle(angle) * 157. + _blade_grip()
			if f <= 76 and (trail.is_empty() or trail.back()[0].distance_to(tip) > .18):
				trail.append([tip, f])
			while not trail.is_empty() and f - trail.front()[1] > 43:
				trail.pop_front()
		343, 344:
			_timing()
		345, 348, 350:
			_crossing()
		346:
			v.y += .0515
			p.y += v.y
			if proxy:
				# Distance from the lower cap center to the horizontal deck.
				var lower = p.y + proxy.height * .5 - proxy.radius
				var depth = proxy.radius - (172. - lower)
				if depth > 0:
					p.y -= depth
					v.y = 0
		351, 352:
			_sensors()
		353:
			_steps(manual and keys.jump)
		354:
			_materials()
		355:
			if f >= 15:
				v.y += .040
				p += v
				if enabled:
					var normal = (p - pivot).normalized()
					p = pivot + normal * Vector2(-153, 36).length()
					v -= normal * v.dot(normal)
				if f % 5 == 0 and p.y <= 320:
					history.append(p)
		358:
			if not manual:
				drive = 1. if f < 62 else -1.
			if drive * vx < 0. and crossing < 0:
				crossing = x
			var prev = vx
			vx = move_toward(vx, drive * 5., .22) if enabled else drive * 5.
			if prev * vx <= 0 and prev != 0 and crossing >= 0 and marker < 0:
				marker = x
			if vx != 0:
				facing = signf(vx)
			_move(0., true)
		483, 488, 489, 499:
			_animate(manual)
		369, 501, 508, 513, 514:
			_breakage()
		502:
			_update_swarm()
		510:
			_rigid()
		526:
			var t = clampf((f - 10.) / 120., 0., 1.)
			x = lerpf(56., 520., smoothstep(0., 1., t) if enabled else t)
			if f >= 10 and f <= 130 and (f - 10) % 10 == 0:
				history.append(Vector2(x, 161))
	ink.queue_redraw()


func _move(speed, keep_velocity = false):
	if not keep_velocity:
		vx = drive * speed
	x = clampf(x + vx, 49., 531.)
	phase += absf(vx) * .038


func _timing():
	# Always compare complete 20-tick pairs. No side gets an extra slice of time.
	if id == 343 and f > 0 and f % 20 == 0 and f <= 120:
		for ticks in ([10, 10] if enabled else [17, 3]):
			var dt = ticks / 60.
			v.y += 410. * dt
			p += dt * v
			if p.y > 239.:
				p.y = 239.
				v.y = -absf(v.y) * .82
			history.append(p)
	if id == 344:
		if f > 0 and f % 30 == 0 and f <= 150:
			q = p
			p.x += 91
			p.y = 201. - sin((p.x - 54) / 455. * PI) * 102.
			history.append(p)
		elif f == 0:
			p.y = 201
			q = p
			history[0] = p
		if f >= 180:
			q = p


func _crossing():
	if id == 350:
		# A vertical capsule sweeps horizontally. Its upper cap grazes the lower
		# corner of the lintel. The centre ray is below the lintel throughout.
		var previous = puck.position.x
		var next = minf(215., previous + 4.)
		var reach = 0.
		var separation = puck.position.y - 29. - 96.
		if enabled and separation < 33.:
			reach = sqrt(33. * 33. - separation * separation)
		if (reach > 0. or puck.position.y <= 96.) and next >= -11. - reach:
			next = -11. - reach
			if stamp == -1:
				stamp = f
		puck.position.x = next
		return
	if id == 345:
		# Replay one coarse 160 px move slowly enough to see every overlap test.
		if f <= 25:
			puck.position.x = lerpf(-216., -80., f / 25.)
			if f == 25:
				history.append(puck.position)
		elif stamp < 0 and f <= 75:
			var count = 10 if enabled else 1
			var index = (f - 25.) * count / 50.
			puck.position.x = -80. + 160. * index / count
			if (f - 25) % (50 / count) == 0:
				history.append(puck.position)
				if absf(puck.position.x) <= 18.:
					stamp = f
		elif stamp < 0:
			puck.position.x = minf(213., 80. + (f - 75) * 5.)
		return
	# Sweep the entire 160 px displacement, then play back the contact and rebound.
	# The painted stripe is wider than the 2 px solid core.
	var start = -80.
	var end = 80.
	var touch = -1. - 17.
	var hit_fraction = (touch - start) / (end - start)
	if f < 25:
		puck.position.x = lerpf(-216., start, f / 25.)
	else:
		var progress = (f - 25.) / 60.
		var to = lerpf(start, end, progress)
		if enabled and progress >= hit_fraction and end >= touch and start < touch:
			stamp = 25 + ceili(hit_fraction * 60.)
			to = touch - maxf(0., f - stamp - 12.) * 2.85
		puck.position.x = clampf(to, -216., 216.)


func _sensors():
	var mask = PLAYER if id == 352 and enabled else PLAYER | STONE
	for lane in lanes:
		var old = lane.x
		lane.x = clampf(lane.x + drive * 3.95, 38., 538.)
		var inside = lane.x >= 165. and lane.x <= 268.
		if inside and not lane.inside and (id == 352 or enabled) and (mask & lane.layer) != 0:
			lane.signal = 1
		if lane.inside and not inside and lane.signal == 1:
			lane.signal = 2
		lane.inside = inside
		if lane.signal > 0:
			lane.open = minf(1., lane.open + .05)
		var stop = 327. if id == 351 else 337.
		if lane.open < 1. and lane.x > stop:
			lane.x = stop
		if lane.layer == PLAYER:
			phase += absf(lane.x - old) * .046
			vx = lane.x - old


func _steps(jump):
	var next = clampf(x + drive * 4., 42., 523.)
	var ground = 224. if x < 159. else (198. if x < 363. else 270.)
	if jump and y >= ground:
		vy = -6.8
	var rise = y - 198.
	if x < 159. and next >= 159. and rise > 0:
		if enabled and rise <= 28.:
			y -= rise
		else:
			next = x
	if next < 363. and x >= 363. and y > 198.:
		next = x
	# Resolve the wall normal independently so motion down the wall survives.
	next = minf(next, 390.)
	vx = next - x
	x = next
	phase += absf(vx) * .04
	vy += .30
	y += vy
	ground = 224. if x < 159. else (198. if x < 363. else 270.)
	if y >= ground:
		y = ground
		vy = 0


func _materials():
	if f < 12:
		return
	p.x += v.x
	v.x = move_toward(v.x, 0., .075 if enabled else .025)
	w.y += .23
	q += w
	if q.y >= 235.:
		q.y = 235.
		w.y *= -.84 if enabled else -.36
		if stamp < 0:
			stamp = f
	if stamp >= 0 and (marker < 0 or q.y < marker):
		marker = q.y


func _rigid():
	# Two equal, solid discs. Inertia = m*r^2/2. An off-centre collision
	# transfers momentum through normal and friction impulses at the contact.
	if f > 126:
		return
	p += v
	q += w
	angle += spin
	rotation_b += spin_b
	if stamp < 0 and p.distance_to(q) <= 76.:
		stamp = f
		if enabled:
			var n = (p - q).normalized()
			var tangent = Vector2(-n.y, n.x)
			var rel = v - w
			var jn = -(1. + .84) * rel.dot(n) / 2.
			var jt = clampf(-rel.dot(tangent) / 6., -.4 * jn, .4 * jn)
			var impulse = n * jn + tangent * jt
			v += impulse
			w -= impulse
			spin = -2. * jt / 38.
			spin_b = spin
	if f % 4 == 0:
		history.append(p)
		trail.append(q)


# Walk and run are two looping clips. Channels are near shoulder angle,
# elbow flexion, near hip angle and vertical lift.
const WALK = [Vector4(.34,.19,-.35,0), Vector4(.11,.25,-.09,2),
	Vector4(-.32,.28,.38,0), Vector4(-.05,.23,.11,2)]
const RUN = [Vector4(.91,1.06,-.9,5), Vector4(.37,1.20,-.38,1),
	Vector4(-1.20,1.07,.96,5), Vector4(-.54,.95,.31,1)]


func _clip(clip, time):
	var key = fposmod(time, TAU) * 4. / TAU
	return clip[floori(key)].lerp(clip[(floori(key) + 1) % 4], fmod(key, 1.))


func _animate(manual):
	if id == 488 and not manual:
		drive = .19 + .81 * smoothstep(15., 94., f)
	var pace = (4. if id == 488 else 2.3) * drive
	x = clampf(x + pace, 90., 506.)
	phase += absf(pace) * (.048 if id == 488 else TAU / 92.)
	if id == 483:
		animation_blend = smoothstep(36., 84., f) if enabled else float(f >= 60)
	if id == 499:
		# Record the actual scarf attachment; each successive link follows
		# an older position, preserving the cadence along the cloth.
		history.push_front(Vector2(x, 264. - 120. - 14. * sin(phase * 2.)))
		if history.size() > 26:
			history.pop_back()


func _emit(at, count, kind):
	for i in count:
		var radius = rng.randf_range(2., 4.)
		var speed = Vector2(rng.randf_range(-4., 4.), rng.randf_range(-5.5, -.6))
		var life = rng.randi_range(47, 80)
		var color = GOLD if i % 2 else WHITE
		if kind == "rain":
			at = Vector2(rng.randf_range(161., 414.), rng.randf_range(31., 91.))
			speed = Vector2(rng.randf_range(-1.2, 1.2), rng.randf_range(-.7, 2.))
			life = 180
		elif kind == "chip":
			speed *= .81
			radius = rng.randf_range(5., 12.)
			life = 999999
			color = Color("cd7347") if i % 2 else Color("ffd284")
		elif kind == "puff":
			speed *= .55
			radius = rng.randf_range(6., 11.)
			color = MUTED
		pieces.append({"p":at, "v":speed, "r":radius, "born":f, "life":life, "kind":kind,
			"spin":rng.randf_range(-.22,.22), "color":color, "angle":0., "rest":false})


func _breakage():
	if id == 508:
		_move(3.7)
		if x >= 525.:
			vx = 0.
		if x >= 225.:
			if stamp < 0:
				stamp = f
				if enabled:
					_emit(Vector2(307, 195), 16, "chip")
			if not enabled:
				x = 225.
				vx = 0
	elif id == 514 and f == 33:
		stamp = f
		_emit(Vector2(145, 225), 20, "chip" if enabled else "puff")
		_emit(Vector2(431, 225), 40 if enabled else 20, "spark" if enabled else "puff")
	elif id in [501, 513] and f == 33:
		stamp = f
		if enabled:
			_emit(Vector2(285, 181), 64 if id == 501 else 17, "spark" if id == 501 else "chip")
	for piece in pieces:
		if piece.rest or f - piece.born >= piece.life:
			continue
		var rain = piece.kind == "rain"
		piece.v.y += .08 if rain else (.15 if piece.kind == "chip" else .047)
		piece.p += piece.v
		piece.angle += piece.spin
		var ledge = 225. if id == 514 else (205. if rain else 252.)
		var normal = Vector2.UP
		if rain:
			normal = Vector2(-.074, -1.).normalized()
		var depth = piece.r - (piece.p - Vector2(288, ledge)).dot(normal)
		if depth > 0 and piece.v.dot(normal) < 0 and ((rain and enabled) or piece.kind == "chip"):
			piece.p += normal * depth
			piece.v = piece.v.bounce(normal) * (.74 if rain else .42)
			if rain and stamp < 0:
				stamp = f
				p = piece.p - normal * piece.r
			if not rain and absf(piece.v.y) < .7:
				piece.rest = true
				piece.angle = 0.
				piece.p.y = ledge - piece.r * .47


func _make_swarm():
	# Both draws use the same quads and ballistic equation. B evaluates the
	# equation per vertex on the GPU instead of uploading 900 transforms.
	var sparks = MultiMeshInstance2D.new()
	swarm = MultiMesh.new()
	swarm.transform_format = MultiMesh.TRANSFORM_2D
	swarm.use_colors = true
	var quad = QuadMesh.new()
	quad.size = Vector2(3.8, 3.8)
	swarm.mesh = quad
	swarm.instance_count = SWARM
	swarm.custom_aabb = AABB(Vector3(0, 0, -1), Vector3(576, 324, 2))
	for i in SWARM:
		swarm.set_instance_transform_2d(i, Transform2D.IDENTITY)
		swarm.set_instance_color(i, [WHITE, GOLD, MINT][i % 3])
	sparks.multimesh = swarm
	if enabled:
		motion = ShaderMaterial.new()
		motion.shader = preload("res://shaders/physics_swarm.gdshader")
		sparks.material = motion
	# The same viewport clip applies after either simulation path, so
	# the CPU meter remains legible at the top of the fountain.
	var chute = Control.new()
	chute.position = Vector2(0,51)
	chute.size = Vector2(576,213)
	chute.clip_contents = true
	chute.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ink.add_child(chute)
	chute.add_child(sparks)
	sparks.position = -chute.position


func _update_swarm():
	var start = Time.get_ticks_usec()
	if enabled:
		motion.set_shader_parameter("step_index", f)
	else:
		for i in SWARM:
			var t = float((i * 13 + f) % 96)
			var dx = float((i * 47) % 113 - 56) * .042
			var dy = float((i * 83) % 103) * .031 + 3.7
			var pos = Vector2(288. + dx * t, 261. + (.044 * t - dy) * t)
			swarm.set_instance_transform_2d(i, Transform2D(0., pos))
	var cost = Time.get_ticks_usec() - start
	measured += 1
	cpu_cost += (cost - cpu_cost) / measured


# Drawing helpers use local coordinates, with one transform per animated joint.
func _line(a, b, color, width = 2.):
	ink.draw_line(a, b, color, width, true)


func _disc(center, radius, color):
	ink.draw_circle(center, radius, color, true, -1., true)


func _ring(center, radius, color, width = 2.):
	ink.draw_arc(center, radius, 0, TAU, 60, color, width, true)


func _rect(left, top, wide, high, color):
	ink.draw_rect(Rect2(left, top, wide, high), color)


func _text(message, left, baseline, color = WHITE, size = 20, center = false):
	var font = ThemeDB.fallback_font
	var start = left - font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * .5 if center else left
	ink.draw_string(font, Vector2(start,baseline), message, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _poly(points, color):
	ink.draw_colored_polygon(PackedVector2Array(points), color)


func _dashes(a, b, color = STEEL):
	ink.draw_dashed_line(a,b,color,2.,8.)


func _marker(at, color = GOLD, radius = 18.):
	_disc(at,radius+3,DARK)
	_disc(at,radius,color)
	_disc(at + Vector2(-.33, -.34)*radius, radius*.24, WHITE)
	ink.draw_arc(at, radius - 3., .23, 2.17, 18, Color(DARK, .25), 3., true)


func _deck(height, left = 0., right = 576.):
	_rect(left, height, right-left, 324.-height, DARK)
	_rect(left, height, right-left, 5, Color("91bcc5"))
	_rect(left, height+5, right-left, 12, Color("375675"))
	for i in range(int(left+12), int(right-6), 47):
		_disc(Vector2(i,height+11), 2.6, DARK)


func _paint():
	_rect(0,0,576,324,NAVY)
	# Recessed, low-contrast wall panels keep the motion silhouettes legible.
	for i in 6:
		var left = i * 101. - 12.
		_rect(left,0,3,324,Color("0e2032"))
		for h in [35, 285]:
			_disc(Vector2(left+12,h),2.7,Color("203952"))
	match id:
		313, 314:
			_paint_trail()
		343, 344:
			_paint_timing()
		345, 348, 350:
			_paint_crossing()
		346:
			# Leave enough room below the platform to see the full missed landing.
			_rect(0,172,576,17,STEEL)
			_rect(0,172,576,5,MUTED)
			for i in range(12,571,47):
				_disc(Vector2(i,183),2.6,DARK)
			_runner(p + Vector2(0,48),.90, Vector4(.25,.17,-.13,0))
			if proxy:
				_capsule(p, proxy.height*.5-proxy.radius, proxy.radius)
		351, 352:
			_paint_sensors()
		353:
			_deck(224,0,183)
			_deck(198,183,339)
			_deck(270,339,576)
			_rect(415,77,161,193,STEEL)
			_rect(415,77,6,193,MUTED)
			for h in [95,151,207]:
				_rect(433,h,124,36,Color("35546d"))
			_runner(Vector2(x,y),.95,_gait())
			_text("STEP",182,288,MUTED,18,true)
			_text("WALL",495,62,MUTED,18,true)
		354:
			_paint_materials()
		355:
			ink.draw_arc(pivot, Vector2(-153,36).length(), .23, PI-.23, 60, STEEL, 3., true)
			_line(Vector2(288,0),pivot,STEEL,13.)
			if enabled:
				_line(pivot,p,MINT,4.)
			_disc(pivot,13.,DARK)
			_ring(pivot,12.,MUTED,4.)
			_disc(pivot,4.,GOLD)
			_text("PIVOT",314,73,MUTED)
			for at in history:
				_disc(at,3.,MUTED)
			_marker(p,GOLD,23.)
		358:
			_paint_reverse()
		369,501,508,513,514:
			_paint_breakage()
		502:
			_rect(0,0,576,51,DARK)
			_text("%s    %d sparks" % ["GPU" if enabled else "CPU", swarm.instance_count],18,32,MINT)
			_text("CPU work    %.1f µs/tick" % cpu_cost,302,32,WHITE,18)
			_deck(264)
			_rect(256,251,64,13,STEEL)
			_rect(266,248,44,7,GOLD)
		483,488,489,499:
			_paint_animation()
		510:
			_paint_rigid()
		526:
			_line(Vector2(56,161),Vector2(520,161),STEEL,5.)
			for at in history:
				_disc(at,5.,MINT)
			_ring(Vector2(520,161),27.,MINT)
			_marker(Vector2(x,161),GOLD)
			_text("START",56,218,MUTED,18,true)
			_text("FINISH",520,218,MUTED,18,true)
			_text("One dot every 10 ticks",288,80,WHITE,21,true)


func _gait():
	return Vector4(sin(phase) * .68, .32, -sin(phase) * .63, 3.*absf(sin(phase))) if vx != 0 else Vector4.ZERO


func _runner(at, size, pose, opacity = 1., face = 0., wave = 0.):
	# Feet are the local origin. Far arm, boots, pack, jacket, helmet, then
	# the near arm. A coloured cuff keeps the raised glove in silhouette.
	var sign_x = facing if face == 0 else face
	ink.draw_set_transform(at - Vector2(0,pose.w)*size, 0., Vector2(size*sign_x,size))
	var sleeve = Color("ea5137",opacity)
	var boot = Color("463646",opacity)
	var rim = Color(GOLD,opacity)
	var trim = Color(MINT,opacity)
	var shade = Color("263c56",opacity)
	var belt = Color("5b3a39",opacity)
	var shoulder = Vector2(7 if id == 489 else 0,-60)
	var back = shoulder + Vector2.DOWN.rotated(pose.x) * 27.
	_line(shoulder,back,Color("a02e31",opacity),12.)
	_disc(back,7.,boot)
	for side in [-1.,1.]:
		var knee = Vector2(0,-34) + Vector2.DOWN.rotated(side*pose.z) * 15.
		var foot = knee + Vector2.DOWN.rotated(side*pose.z + .17) * 14.
		_line(Vector2(0,-34),knee,shade,12.)
		_line(knee,foot,shade,11.)
		_line(foot-Vector2(5,0),foot+Vector2(11,0),boot,10.)
		_line(foot-Vector2(6,-4),foot+Vector2(11,4),Color("bc8263",opacity),2.4)
	_rect(-24,-65,17,28,belt)
	_rect(-23,-61,9,4,rim)
	_poly([Vector2(-12,-66), Vector2(12,-66),Vector2(18,-32), Vector2(-17,-32)],sleeve)
	_rect(-17,-37,35,6,belt)
	_rect(9,-37,6,6,rim)
	if id != 499:
		_line(Vector2(-10,-65), Vector2(-38,-58+3*sin(pose.x)),trim,7.)
	_disc(Vector2(0,-84),22.,rim)
	_disc(Vector2(9,-83),16.,shade)
	_rect(14,-92,11,17,shade)
	_rect(12,-87,4,7,trim)
	_rect(21,-87,3,7,trim)
	_rect(-23,-98,49,5,Color("ffda72",opacity))
	_rect(-17,-70,35,8,trim)
	var elbow = shoulder + Vector2.DOWN.rotated(-pose.x - wave*.51) * 17.
	var hand = elbow + Vector2.DOWN.rotated(-pose.x - pose.y - wave) * 16.
	_line(shoulder,elbow,sleeve,13.)
	_disc(shoulder,7.,Color("fc6944",opacity))
	_disc(elbow,6.5,sleeve)
	_line(elbow,hand,sleeve,12.)
	_line(elbow.lerp(hand,.46),elbow.lerp(hand,.84),Color(WHITE,opacity),13.)
	_disc(hand,7.,boot)
	if id == 489:
		_disc(hand,6.,rim)
	ink.draw_set_transform(Vector2.ZERO)


func _blade_grip():
	var elbow = Vector2(0,-60) + Vector2.DOWN.rotated(-.9)*17.
	var glove = elbow + Vector2.DOWN.rotated(-1.3)*16.
	return Vector2(217,258) + glove*1.14


func _paint_trail():
	_deck(258)
	if id == 313:
		if enabled:
			for old in trail:
				var fade = .55 * (1. - (f - old[1]) / 56.)
				if absf(old[0]-x) > 37:
					_runner(Vector2(old[0],258),1.24,Vector4(.68*sin(old[2]),.32,-.63*sin(old[2]),2),fade,old[3])
		_runner(Vector2(x,258),1.24,_gait())
		return
	var center = _blade_grip()
	if enabled and trail.size() > 1:
		# Successive pairs of inner and outer vertices share their edges.
		# Build one tapered strip, all samples anchored at the sword tip.
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for sample in trail:
			var tip = sample[0]
			var strength = clampf(1.-(f-sample[1])/43.,0.,1.)
			outer.append(tip)
			inner.append(tip - (tip-center).normalized()*strength*36.)
		inner.reverse()
		outer.append_array(inner)
		ink.draw_colored_polygon(outer,Color(MINT,.65))
		ink.draw_polyline(outer.slice(0,trail.size()),Color("c6fff0"),3.,true)
	_runner(Vector2(217,258),1.14,Vector4(.9,.4,-.34,0))
	var axis = Vector2.from_angle(angle)
	var side = axis.orthogonal()
	_line(center-axis*13.,center+axis*29.,Color("814737"),11.)
	_line(center+axis*25.-side*19.,center+axis*25.+side*19.,GOLD,8.)
	_poly([center+axis*29.+side*8.,center+axis*157.,center+axis*125.-side*9.,center+axis*29.-side*8.],WHITE)
	_line(center+axis*29.+side*8.,center+axis*157.,MINT,4.)


func _paint_timing():
	_deck(257)
	for at in history:
		_ring(at,8.,STEEL,3.)
	if id == 343:
		for i in range(1,history.size()):
			_line(history[i-1],history[i],STEEL)
		_marker(p)
		_text("Step sizes    %s ticks" % ("10 + 10" if enabled else "17 + 3"),20,305,WHITE,18)
		_text("Elapsed    %d ticks" % (mini(f,120)/20*20),357,305,MINT,18)
	else:
		var displayed = q.lerp(p,(f%30)/30.) if enabled else p
		_dashes(q,p,MUTED)
		_ring(p,23.,MINT,3.)
		_marker(displayed)
		_ring(Vector2(33,297),9.,MINT,3.)
		_text("Latest physics sample",52,304,WHITE,18)
		_disc(Vector2(343,297),9.,GOLD)
		_text("Displayed ball",363,304,WHITE,18)


func _capsule(center, half, radius):
	var a = center - Vector2(0,half)
	var b = center + Vector2(0,half)
	_line(a,b,Color(MINT,.14),radius*2.)
	ink.draw_arc(a,radius,PI,TAU,32,MINT,3.,true)
	ink.draw_arc(b,radius,0,PI,32,MINT,3.,true)
	for sign_x in [-1,1]:
		var offset = Vector2(sign_x*radius,0)
		_line(a+offset,b+offset,MINT,3.)


func _paint_crossing():
	var ball = puck.position + ORIGIN
	if id == 350:
		for part in [Rect2(277,0,22,96), Rect2(277,234,22,90)]:
			ink.draw_rect(part,STEEL)
			ink.draw_rect(part,WHITE,false,3.)
		_dashes(Vector2(58,142),Vector2(530,142),MUTED)
		if enabled:
			_capsule(ball,29.,33.)
			if stamp >= 0:
				_disc(Vector2(277,96),8.,RED)
		_marker(ball,GOLD,9.)
		_text("DOOR FRAME",189,49,MUTED,18,true)
		_text("HIT" if stamp >= 0 else "CLEAR" if ball.x > 300 else "TESTING",406,267,MINT)
		return
	_rect(279,65,18,199,Color("734250"))
	_rect(287,65,2,199,WHITE)
	_dashes(Vector2(63,163),Vector2(525,163))
	if id == 345:
		for at in history:
			_ring(ORIGIN+at,10.,MINT,3.)
		_text("Each ring marks an overlap test",288,42,MUTED,20,true)
		_text("CONTACT" if stamp >= 0 else "MISSED" if f >= 75 else "IN MOTION",288,301,WHITE,20,true)
	else:
		for point in [208,368]:
			_ring(Vector2(point,163),20.,MINT)
		_text("Previous",186,112,MUTED,18,true)
		_text("Next",380,112,MUTED,18,true)
		if enabled and f >= 25:
			_line(Vector2(208,163),Vector2(368,163),MINT,5.)
			_text("First contact" if stamp >= 0 else "Sweep",288,295,WHITE,20,true)
	_marker(ball,GOLD,17.)
	if stamp >= 0:
		_ring(Vector2(287,163),10.,RED,4.)


func _paint_sensors():
	for lane in lanes:
		var small = id == 352
		var floor_y = (139 if lane.layer == STONE else 291) if small else 245
		var h = 94 if small else 145
		var tint = MINT if lane.signal > 0 else MUTED
		_rect(0,floor_y,576,13,STEEL)
		_rect(165,floor_y-h,103,h,Color(tint,.08))
		ink.draw_rect(Rect2(165,floor_y-h,103,h),Color(tint,.72),false,2.)
		_rect(359,floor_y-h,28,h*(1.-lane.open),RED)
		_rect(353,floor_y-h-9,40,11,tint)
		if lane.layer == STONE:
			_marker(Vector2(lane.x,floor_y-22),MUTED,22.)
		else:
			_runner(Vector2(lane.x,floor_y),.81 if small else 1.22,_gait())
		var status = "ENTER" if lane.signal == 1 else ("EXIT" if lane.signal == 2 else "SENSOR")
		_text(status,216,floor_y-h-12,tint,18,true)
		if small:
			_text("STONE" if lane.layer == STONE else "PLAYER",18,floor_y-h-12,WHITE,18)
		if lane.x >= (327. if id == 351 else 337.):
			_text("OPEN" if lane.open == 1 else "BLOCKED",469,floor_y-h-12,tint,18,true)


func _paint_materials():
	_deck(254)
	_line(Vector2(306,26),Vector2(306,239),STEEL)
	_text("SLIDE",152,48,MUTED,20,true)
	_text("DROP",435,48,MUTED,20,true)
	_line(Vector2(48,235),p,STEEL,3.)
	_marker(p,GOLD,19.)
	if marker >= 0:
		_dashes(Vector2(321,marker),Vector2(550,marker),MINT)
		_text("Peak",492,marker-9,MINT,17)
	_marker(q,GOLD,19.)
	_text("Friction",151,304,WHITE,18,true)
	_text("Restitution",437,304,WHITE,18,true)


func _paint_reverse():
	_deck(236)
	_text("STICK",25,47,WHITE,19)
	_line(Vector2(107,40),Vector2(168,40),STEEL,9.)
	_disc(Vector2(137+drive*31,40),11.,MINT)
	_text("SPEED",280,47,WHITE,19)
	_rect(368,34,177,12,STEEL)
	_rect(368,34,177*absf(vx)/5.,12,GOLD)
	_runner(Vector2(x,236),1.19,_gait())
	if crossing >= 0:
		_line(Vector2(crossing,252),Vector2(crossing,280),MINT,4.)
		_text("Input flips",crossing-15,305,MINT,17,true)
	if marker >= 0:
		_line(Vector2(marker,219),Vector2(marker,236),GOLD,6.)
		_text("Turn",marker,88,GOLD,18,true)
		_dashes(Vector2(marker,94),Vector2(marker,118),GOLD)


func _paint_animation():
	_deck(264)
	var pose = Vector4(sin(phase)*.46,.28,-sin(phase)*.55,2.*sin(phase*2.))
	var wave = 0.
	match id:
		483:
			pose = _clip(WALK,phase).lerp(_clip(RUN,phase),animation_blend)
			var percent = roundi(animation_blend * 100.)
			_text("WALK   %d%%" % (100-percent),23,42,WHITE)
			_rect(185,28,202,13,GOLD)
			_rect(185,28,202*(1.-animation_blend),13,MINT)
			_text("RUN   %d%%" % percent,425,42,WHITE)
		488:
			var amount = absf(drive)
			pose = Vector4(.64,0,-.83,0)*sin(phase)*amount if enabled else Vector4.ZERO
			_text("SPEED",24,43,WHITE)
			_rect(113,31,330,12,STEEL)
			_rect(113,31,330*amount,12,MINT)
			_text("%d%%" % roundi(amount*100),466,43,MINT)
		489:
			if f >= 53 and enabled:
				wave = smoothstep(53.,70.,f) * (1.82 + .38*sin((f-60.)*.25))
		499:
			pose.w = 14.*sin(phase*2.)/1.72
			var last = history[0] - Vector2(12*facing,0)
			for i in range(1,25):
				var source = history[mini(i,history.size()-1)] if enabled else history[0]
				var link = Vector2(x-(12+6*i)*facing, source.y+i*.80)
				_line(last, link, GOLD if i in [21, 22, 23] else MINT, 21. - i * .17)
				last = link
	_runner(Vector2(x,264),1.72,pose,1.,facing,wave)


func _paint_rigid():
	for pair in [[p,angle,GOLD,history], [q,rotation_b,MINT,trail]]:
		for at in pair[3]:
			_disc(at,3.,pair[2])
		var at = pair[0]
		_disc(at,37.,DARK)
		_ring(at,36.,pair[2],5.)
		_line(at,at+Vector2.from_angle(pair[1]-PI*.5)*31.,pair[2],9.)
		_disc(at,8.,WHITE)


func _paint_breakage():
	if id == 369:
		var a = Vector2(0,205 + .074*288)
		var b = Vector2(576,205 - .074*288)
		_line(a+Vector2(0,9),b+Vector2(0,9),Color("98563e"),18.)
		_line(a,b,Color("e4ad76"),5.)
	elif id == 514:
		_deck(225)
		_rect(22,225,246,38,Color("aa6241"))
		for i in 5:
			_rect(22+i*49,225,46,38,Color("d59256"))
		_rect(308,225,246,38,STEEL)
		_rect(308,225,246,4,MUTED)
		for i in 6:
			_disc(Vector2(329+41*i,245),5.,MUTED)
		for ix in [145,431]:
			_text("WOOD" if ix == 145 else "METAL",ix,302,WHITE,20,true)
			if f <= 33:
				_marker(Vector2(ix,35+5.3*f),GOLD,15.)
	else:
		_deck(252)
		if id == 508:
			_runner(Vector2(x,252),1.26,_gait())
		elif stamp < 0:
			_marker(Vector2(38+5.72*f,196),GOLD,16.)
		else:
			# Track the same projectile through the cleared space. Its flight
			# continues after the burst has faded and the chips have settled.
			var t = minf(78.,f-stamp)
			_marker(Vector2(226.76+3.62*t, minf(236.,196.-1.5*t+.041*t*t)),GOLD,16.)
		if stamp < 0 or (id == 508 and not enabled):
			var left = 258 if id == 508 else 238
			_rect(left,154,98,98,Color("864932"))
			for i in 4:
				_rect(left+6+22*i,161,19,84,Color("c67641"))
			_line(Vector2(left+9,242),Vector2(left+89,164),Color("ffcc85"),9.)
			for top in [156,240]:
				_rect(left+2,top,94,9,Color("e8ab5d"))
	if id == 369 and stamp >= 0:
		_ring(p,14.,MINT,3.)
		_text("First contact",clampf(p.x,80.,496.),287,MINT,19,true)
		_line(p+Vector2(0,16),Vector2(p.x,260),MINT)
	for piece in pieces:
		var age = f-piece.born
		if age >= piece.life:
			continue
		var alpha = clampf(2.-2.*age/piece.life,0.,1.)
		if piece.kind == "chip":
			ink.draw_set_transform(piece.p,piece.angle)
			var r = piece.r
			_rect(-r,-r*.47,r*2.,r*.94,piece.color)
			_rect(-r,-r*.47,r*2.,2.,Color("ffe5ac"))
			ink.draw_set_transform(Vector2.ZERO)
		elif piece.kind == "puff":
			_disc(piece.p,piece.r,Color(MUTED,alpha*.68))
		else:
			_line(piece.p-piece.v.normalized()*piece.r*2.8,piece.p,Color(piece.color,alpha),piece.r)
			_disc(piece.p,piece.r*.65,Color(WHITE,alpha))
