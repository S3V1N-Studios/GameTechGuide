extends Node2D
## Small fixed-step worlds. The policy on the right receives the same events as the left.
const INK = Color("122539")
const DEEP = Color("0a182b")
const SKY = Color("284962")
const LINE = Color("51748d")
const DIM = Color("a4c1d3")
const WHITE = Color("f2f8fc")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const RED = Color("ff795e")
const PLANK = Color("bc7951")
var id: int
var enabled: bool
var f: int
var manual: bool
var stick := Vector2.ZERO
var press: bool
var move := Vector2.ZERO
var last_move := Vector2.ZERO
var held := false
var at: Vector2
var path: Array = []


func build(n, side, _vp):
	id = n
	enabled = side
	match id:
		370:
			_route()
		377:
			at = Vector2(320, 81)
		379:
			at = Vector2(84, 216)
		380:
			at = Vector2(53, 175)
			_plan()
		382:
			_query()
		383:
			waves.seed = 746
		409:
			_menu_init()
		538:
			_reset_bridge()


func tick(frame, keys, playing):
	f = frame
	manual = playing
	stick = Vector2(keys.get("x", 0), keys.get("z", 0))
	move = stick if stick != last_move else Vector2.ZERO
	last_move = stick
	press = keys.get("jump", false) and not held
	held = keys.get("jump", false)
	match id:
		370: _walk()
		377: _guard()
		379: _decide()
		380: _execute()
		382: _take_cover()
		383: _direct()
		399: _aim()
		409: _menu_input()
		436: _queue_players()
		538: _burn()
		539: _retry()
		540: _pursue()
		542: _run()
	queue_redraw()


func _draw():
	_box(0, 0, 576, 324, INK)
	match id:
		370: _map()
		377: _tree()
		379: _scores()
		380: _door()
		382: _places()
		383: _waves()
		399: _range()
		409: _menu()
		436: _roster()
		538: _bridge()
		539: _attempts()
		540: _chase()
		542: _vault()


func _box(x, y, w, h, color):
	draw_rect(Rect2(x, y, w, h), color)


func _line(a, b, color, width = 2):
	draw_line(a, b, color, width, true)


func _disc(p, r, c):
	draw_circle(p, r, c, true, -1, true)


func _rim(p, r, c, w = 2):
	draw_arc(p, r, 0, TAU, 36, c, w, true)


func _txt(x, y, message, color = WHITE, size = 18, width = 0):
	var font = ThemeDB.fallback_font
	var align = HORIZONTAL_ALIGNMENT_CENTER if width else HORIZONTAL_ALIGNMENT_LEFT
	while width and font.get_string_size(message, align, -1, size).x > width and size > 13:
		size -= 1
	draw_string(font, Vector2(x, y), message, align, width if width else -1, size, color)


func _footer(message, color = WHITE):
	_box(0, 278, 576, 46, DEEP)
	_txt(8, 308, message, color, 19, 560)


func _tile(x, y, w, h, msg, active, tint = MINT):
	_box(x, y, w, h, tint if active else SKY)
	_txt(x + 4, y + h * .5 + 6, msg, DEEP if active else WHITE, 18, w - 8)


func _dashes(a, b, c):
	draw_dashed_line(a, b, c, 2, 6)


func _crate(x, y, w, h):
	_box(x, y + 5, w, h, DEEP)
	_box(x, y, w, h, Color("744538"))
	for u in [x + 5, x + w - 5]:
		_line(Vector2(u, y + 4), Vector2(u, y + h - 4), PLANK, 6)
	for v in [y + 4, y + h - 4]:
		_line(Vector2(x, v), Vector2(x + w, v), Color("e4a469"), 7)
		for u in [x + 5, x + w - 5]:
			_disc(Vector2(u, v), 1.8, DEEP)
	_line(Vector2(x + 8, y + h - 7), Vector2(x + w - 8, y + 7), PLANK, 6)


func _helmet(p, color = GOLD, scale_factor = 1.0):
	var s = scale_factor
	_disc(p, 15*s, DEEP)
	_disc(p, 13*s, color)
	_disc(p + Vector2(2, 2)*s, 10*s, INK)
	_line(p + Vector2(-13,-4)*s, p + Vector2(15,-4)*s, color.lightened(.27), 4*s)
	for i in [-2, 6]:
		_line(p + Vector2(i, 0)*s, p + Vector2(i, 5)*s, WHITE, 3*s)


func _bot(p, enemy = false, walking = true):
	var stride = sin(f * .36) * 3 if walking else 0
	var color = RED if enemy else GOLD
	_disc(p + Vector2(0, 11), 13, Color("09152485"))
	for j in [-1, 1]:
		_disc(p + Vector2(6*j, 13 + j*stride), 5.5, DEEP)
		_disc(p + Vector2(12*j, 7 - j*stride), 5, color)
	_disc(p + Vector2(0, 6), 11, RED if enemy else MINT)
	_helmet(p + Vector2(0, -8), color)


# A convex navigation mesh. Adjacent polygons share a complete edge.
const VERTS = [
	Vector2(18,49), Vector2(166,25), Vector2(295,30), Vector2(415,26), Vector2(558,53), Vector2(558,252), Vector2(404,264),
	Vector2(323,224), Vector2(323,124), Vector2(220,124), Vector2(220,224), Vector2(157,267), Vector2(18,250),
	Vector2(112,136), Vector2(457,136)
]
const FACES = [
	[12,13,10,11], [12,0,13], [0,1,13], [13,1,9,10], [1,2,9], [2,8,9],
	[2,3,8], [3,14,7,8], [3,4,14], [4,5,14], [14,5,6,7]
]
var finish := Vector2(506, 201)
var segment := 1


func _polygon(indices):
	var poly = PackedVector2Array()
	for index in indices:
		poly.append(VERTS[index])
	return poly


func _route():
	at = Vector2(65, 201)
	segment = 1
	path = [at]
	if enabled:
		var queue = []
		var visited = {}
		for i in FACES.size():
			if Geometry2D.is_point_in_polygon(at, _polygon(FACES[i])):
				queue.append([i, [at]])
				visited[i] = true
		while queue.size():
			var step = queue.pop_front()
			if Geometry2D.is_point_in_polygon(finish, _polygon(FACES[step[0]])):
				path = step[1]
				break
			for other in FACES.size():
				if visited.has(other):
					continue
				var edge = []
				for v in FACES[step[0]]:
					if v in FACES[other]:
						edge.append(VERTS[v])
				if edge.size() == 2:
					visited[other] = true
					queue.append([other, step[1] + [(edge[0] + edge[1]) * .5]])
	path.append(finish)


func _walk():
	if press or move.y:
		finish.y = clampf(finish.y + 20 * move.y, 181, 221)
		_route()
	if f < 8 or segment >= path.size():
		return
	var target = at.move_toward(path[segment], 4.6)
	if Rect2(204,108,135,132).has_point(target):
		return
	at = target
	if at == path[segment]:
		segment += 1


func _map():
	_box(0, 207, 576, 71, Color("104261"))
	for x in range(12, 576, 37):
		_line(Vector2(x,254), Vector2(x+17,254), LINE)
	for i in FACES.size():
		var poly = _polygon(FACES[i])
		draw_colored_polygon(poly, Color("295465") if i % 2 else Color("25465b"))
		poly.append(poly[0])
		draw_polyline(poly, LINE, 2, true)
	_box(220,124,103,100, Color("754c3b"))
	for y in range(124, 217, 25):
		for x in [220,272]:
			_box(x, y, 50, 23, PLANK)
	_txt(220,182,"Wall",DEEP,19,103)
	_txt(193,256,"Gap",WHITE,18,157)
	for i in range(1,path.size()):
		_line(path[i-1], path[i], MINT if enabled else GOLD, 4)
		_disc(path[i], 4, WHITE)
	_rim(finish,17,WHITE)
	_bot(at, false, segment < path.size() and (enabled or at.x < 203))
	_footer("Cross each shared edge to reach the ring" if enabled else "The straight route hits the wall", MINT if enabled else GOLD)


# A reactive selector evaluates a condition before the fallback patrol.
var danger := false
var hiding := false
var patrol_right := true


func _guard():
	danger = held if manual else f >= 40 and f < 120
	hiding = enabled and danger
	var mark = Vector2(359,134) if hiding else Vector2(515 if patrol_right else 321,81)
	at = at.move_toward(mark, 4.5 if hiding else 2.5)
	if not hiding and at == mark:
		patrol_right = not patrol_right


func _tree():
	_box(269,0,307,278,SKY)
	_tile(54, 24, 160, 43, "Enemy nearby?" if enabled else "Fixed order", true, GOLD)
	for i in 2:
		var x = 71 + 126 * i
		var chosen = bool(i) == hiding
		var color = MINT if chosen else LINE
		_line(Vector2(134,67), Vector2(x,123), color, 4)
		_tile(x-55,123,110,42,"Cover" if i else "Patrol",chosen)
		if enabled:
			_txt(x-29,103,"Yes" if i else "No",WHITE,16,58)
	_txt(8,224, "Enemy spotted" if danger else "All clear", RED if danger else MINT, 20, 252)
	_dashes(Vector2(321,81),Vector2(515,81), DIM)
	for x in [321,515]:
		_rim(Vector2(x,81),12,DIM)
	if danger:
		var source = Vector2(412,244)
		var blocked = Geometry2D.segment_intersects_segment(source, at, Vector2(345,202),Vector2(393,202))
		_line(source, blocked if blocked != null else at, RED, 3)
		_bot(source,true,false)
	_crate(345,158,48,44)
	_bot(at,false,not hiding or at != Vector2(359,134))
	_footer("Hold Space to bring the enemy back" if manual else "The guard takes cover" if hiding else "The guard patrols")


# Hunger is the only score input that changes.
var hunger := 10
var feeding := false
var samples := []
const FOOD = Vector2(475,213)


func _decide():
	hunger = clampi(hunger + int(stick.x), 0, 100) if manual else mini(95,10 + f)
	feeding = enabled and hunger > 60
	samples.append(hunger)
	if samples.size() > 141:
		samples.pop_front()
	var target = FOOD if feeding else Vector2(305 if patrol_right else 84,216)
	at = at.move_toward(target, 4)
	if not feeding and at == target:
		patrol_right = not patrol_right


func _scores():
	_box(21,17,326,122,DEEP)
	_line(Vector2(34,65),Vector2(334,65),GOLD,3)
	for i in range(1, samples.size()):
		_line(Vector2(34+(i-1)*2,125-samples[i-1]),Vector2(34+i*2,125-samples[i]),MINT,3)
	_disc(Vector2(32+samples.size()*2,125-hunger),5,MINT)
	_txt(366,46,"Patrol   60",GOLD,21)
	_txt(366,81,"Food   %d" % hunger,MINT,21)
	_txt(366,121,"Hunger   %d" % hunger,WHITE,19)
	_box(0,160,576,118,SKY)
	_dashes(Vector2(84,216),Vector2(305,216),GOLD)
	for x in [84,305]:
		_rim(Vector2(x,216),11,GOLD)
	_rim(FOOD,30,MINT)
	_disc(FOOD,13,RED)
	_line(FOOD+Vector2(0,-9),FOOD+Vector2(8,-20), MINT,5)
	if feeding:
		_dashes(at, FOOD, MINT)
	_bot(at, false, at != FOOD)
	var status = "Patrol stays first"
	if feeding:
		status = "Food wins   /   Apple reached" if at == FOOD else "Food wins   /   Heading to the apple"
	elif enabled:
		status = "Patrol has the higher score" if hunger < 60 else "Tie   /   Keep patrolling"
	_footer(status, MINT if feeding else GOLD)


# Search over facts (key held, door open). A vanished pickup invalidates its action.
const KEYS = [Vector2(188,119), Vector2(312,229)]
const LOCK = Vector2(483,174)
var first_key := true
var inventory := -1
var unlocked := false
var plan: Array = []
var replanned := false


func _plan():
	if not enabled:
		plan = [2]
		return
	var queue = [[int(inventory >= 0), []]]
	var seen = {}
	while queue.size():
		var state = queue.pop_front()
		var facts = state[0]
		if facts & 2:
			plan = state[1]
			return
		if seen.has(facts):
			continue
		seen[facts] = true
		for a in 3:
			if a == 0 and not first_key:
				continue
			var required = 1 if a == 2 else 0
			var effect = 2 if a == 2 else 1
			if (facts & required) == required and not (facts & effect):
				queue.append([facts | effect, state[1] + [a]])


func _execute():
	if (press if manual else f == 28) and inventory != 0:
		first_key = false
	if plan.is_empty():
		return
	if plan[0] == 0 and not first_key:
		replanned = true
		_plan()
	var a = plan[0]
	var dest = LOCK if a == 2 else KEYS[a]
	at = at.move_toward(dest, 3.4)
	if at == dest:
		if a < 2:
			inventory = a
		elif inventory >= 0:
			unlocked = true
		else:
			return
		plan.pop_front()


func _key(p, c):
	_rim(p+Vector2(-10,0),8,c,5)
	_line(p+Vector2(-1,0), p+Vector2(15,0), c,5)
	_line(p+Vector2(11,0), p+Vector2(11,9), c,5)


func _door():
	_box(0,0,576,65,DEEP)
	var labels = ["Get key 1","Get key 2","Open door"]
	var steps = []
	for action in plan:
		steps.append(labels[action])
	_txt(12,41,"Door open" if unlocked else ("New plan     " if replanned else "") + "    →    ".join(steps),MINT if enabled else GOLD,22,552)
	_box(500,65,32,213,LINE)
	_box(500,130,32,86, DEEP if unlocked else PLANK)
	if not unlocked:
		_rim(Vector2(516,166),8,GOLD,3)
		_box(505,166,22,18,GOLD)
	else:
		_line(Vector2(500,129),Vector2(554,91),PLANK,10)
	var prev = at
	for a in plan:
		var dest = LOCK if a == 2 else KEYS[a]
		_dashes(prev,dest,MINT if enabled else GOLD)
		prev = dest
	for i in 2:
		if i == inventory:
			continue
		var available = i == 1 or first_key
		_key(KEYS[i], GOLD if available else LINE)
		_txt(KEYS[i].x-52, KEYS[i].y+(-19 if i==0 else 34),"Key %d" % (i+1) if available else "Gone",WHITE if available else RED,17,104)
	_bot(at, false, at != LOCK)
	if inventory >= 0:
		_key(at+Vector2(-30,-30),GOLD)
	var status = "Goal   /   Open the door"
	if unlocked:
		status = "Unlocked with key %d" % (inventory+1)
	elif at == LOCK:
		status = "Locked   /   A key is required"
	elif inventory == 1:
		status = "Key 2 collected   /   Return to door"
	elif replanned:
		status = "Key 1 vanished   /   Find another key"
	_footer(status)


# Environment query. Candidates are level markers. The same solid rectangles
# that appear on screen reject unreachable paths and occlude enemy sight lines.
const POSTS = [Vector2(204,53), Vector2(172,143), Vector2(214,228)]
const START = Vector2(45,143)
const COVER = [Rect2(253, 57, 22, 60)]
const AGENT_RADIUS = 16.
var foe := Vector2(322,143)
var cover_scores := []
var best := -1


func _first_hit(origin: Vector2, target: Vector2, solids: Array, radius = 0.):
	var nearest = null
	var distance = INF
	for solid in solids:
		var r: Rect2 = solid.grow(radius)
		if r.has_point(origin):
			return origin
		var corners = [r.position, Vector2(r.end.x, r.position.y), r.end,
			Vector2(r.position.x, r.end.y)]
		for i in 4:
			var hit = Geometry2D.segment_intersects_segment(origin, target, corners[i-1], corners[i])
			if hit != null and origin.distance_squared_to(hit) < distance:
				nearest = hit
				distance = origin.distance_squared_to(hit)
	return nearest


func _score_cover(origin, threat, points, solids, penalty):
	var scores = []
	var winner = -1
	var low = INF
	for p in points:
		var reachable = _first_hit(origin, p, solids, AGENT_RADIUS) == null
		var hit = _first_hit(threat, p, solids)
		var travel = roundi(origin.distance_to(p) / 10.)
		var risk = penalty if hit == null else 0
		var cost = travel + risk if reachable else INF
		if cost < low:
			low = cost
			winner = scores.size()
		scores.append({"point": p, "hit": hit, "travel": travel, "risk": risk, "cost": cost})
	return {"scores": scores, "winner": winner}


func _query():
	at = START
	var report = _score_cover(at, foe, POSTS, COVER, 10 if enabled else 0)
	cover_scores = report.scores
	best = report.winner


func _take_cover():
	if press or move.y:
		foe.y = clampf(foe.y + move.y*55, 62, 228)
		_query()
	if f >= 26 and best >= 0:
		at = at.move_toward(cover_scores[best].point, 2.6)


func _places():
	for i in cover_scores.size():
		var spot = cover_scores[i]
		_dashes(foe, spot.point if spot.hit == null else spot.hit, RED)
		if spot.hit != null:
			_dashes(spot.hit,spot.point,MINT)
		_rim(spot.point,24,MINT if best == i else LINE,3)
		_txt(spot.point.x + 22,spot.point.y + (25 if i==2 else -19),str(i+1),WHITE,19)
	if best >= 0:
		_dashes(START, cover_scores[best].point, MINT)
	for r in COVER:
		_crate(r.position.x,r.position.y,r.size.x,r.size.y)
	for spot in cover_scores:
		if spot.hit != null:
			_disc(spot.hit,6,DEEP)
			_rim(spot.hit,5,GOLD,3)
	_bot(foe,true,false)
	_bot(at,false,best >= 0 and at != cover_scores[best].point)
	_box(353,0,223,278,DEEP)
	_txt(363,31,"Lower cost wins",WHITE,19,202)
	for column in 4:
		_txt([360,409,468,523][column],63,["Spot","Travel","Risk","Sum"][column],DIM,16)
	for i in cover_scores.size():
		var y = 94 + i*45
		var row = cover_scores[i]
		if best == i:
			_box(361,y-23,207,35,SKY)
		_txt(367,y,str(i+1),WHITE)
		_txt(415,y,str(row.travel),WHITE)
		_txt(473,y,"+%d" % row.risk,RED if row.risk else MINT)
		_txt(532,y,str(int(row.cost)) if is_finite(row.cost) else "×",GOLD)
	_txt(359,243,"Exposed   +%d" % (10 if enabled else 0),RED,17,211)
	if best < 0:
		_footer("No reachable spot",RED)
	else:
		var safe = cover_scores[best].hit != null
		_footer("Spot %d   /   %s" % [best+1, "Behind the crate" if safe else "In sight"], MINT if safe else GOLD)


# Waves share their seed and health events. Only the release condition differs.
var waves := RandomNumberGenerator.new()
var hp := 100
var spawned := -1
var foes := []
var resting := false


func _spawn_wave(number):
	for i in 3:
		foes.append([Vector2(415 + i*52, 112 + waves.randi_range(-9,9) + i*57), number])


func _direct():
	if f == 0:
		_spawn_wave(1)
	if f in [25,45,65]:
		hp -= 25
	if f == 151 or (press and hp <= 30):
		hp = mini(100,hp+50)
	resting = enabled and hp <= 30
	if f >= 80 and spawned < 0 and not resting:
		spawned = f
		_spawn_wave(2)
	for enemy in foes:
		enemy[0].x -= 2.6
	if f == 70:
		foes = foes.filter(func(enemy): return enemy[1] != 1)


func _waves():
	_box(0,0,576,65, DEEP)
	_txt(17,38,"HP   %d" % hp,RED if hp <= 30 else MINT,21)
	_box(124,19,240,22,SKY)
	_box(124,19,2.4*hp,22, RED if hp <= 30 else MINT)
	_line(Vector2(196,12),Vector2(196,48),GOLD,4)
	_txt(383,38,"Rest at 30 or less" if enabled else "Fixed schedule",GOLD,18)
	for y in [143,202]:
		_dashes(Vector2(0,y),Vector2(576,y),SKY)
	_bot(Vector2(61,166),false,false)
	for enemy in foes:
		if enemy[0].x < 15:
			continue
		_bot(enemy[0],true)
		_txt(enemy[0].x-15,enemy[0].y-29,str(enemy[1]),WHITE,16,30)
	if f < 70:
		for stamp in [25,45,65]:
			if f >= stamp-16 and f <= stamp+4:
				_disc(Vector2(61 + max(0,stamp-f)*15,166),7,RED)
	elif resting:
		_txt(139,157,"Low health",RED,22,327)
		_txt(139,193,"Wave 2 on hold",MINT,24,327)
	var status = "Wave 1" if f < 70 else "Wave 2 due" if spawned < 0 else "Wave 2 released"
	if f >= 151:
		status = "Recovered   /   Wave 2 released"
	elif resting and f >= 80:
		status = "Rest until health rises above 30"
	_footer(status, MINT if resting else WHITE)


# One-axis gyro aiming. Replay the original, irregular rotation at its
# recorded speed. Only interactive mobile play can opt in to live hardware.
const GyroTrace = preload("res://gyro_data.gd")
const GYRO_START := 48
const GYRO_TICKS := 60 / GyroTrace.HZ
const GYRO_SPAN := 11 * GYRO_TICKS
const STEP = 1. / 60.
const PIXELS_PER_DEGREE = 6.
var tilt := 0.
var stick_aim := 154.
var cursor := 154.
var gyro_armed := false
var gyro_live := false
var angular_rate := 0.
var gyro_peak := 0.
var gyro_history := PackedVector2Array()


func _recorded_rate(tick: int) -> float:
	# Midpoint integration of a linearly interpolated rate is exact over
	# each tick since every original sample falls on a tick boundary.
	if tick <= 0 or tick > GYRO_SPAN:
		return 0.0
	var i := (tick - 1) / GYRO_TICKS
	var fraction := ((tick - 1) % GYRO_TICKS + 0.5) / GYRO_TICKS
	# Positive gyro Z turns counterclockwise. Screen X grows to the right.
	return -lerpf(GyroTrace.Z[i], GyroTrace.Z[i + 1], fraction)


func _can_use_sensor() -> bool:
	return manual and DisplayServer.get_name() != "headless" and OS.has_feature("mobile") \
		and OS.get_cmdline_user_args().size() < 2


func _aim():
	if manual:
		stick_aim = clampf(stick_aim+stick.x*3,35,526)
		if press:
			tilt = 0.
			gyro_armed = _can_use_sensor()
		angular_rate = -stick.y * deg_to_rad(12.)
		if gyro_armed and _can_use_sensor():
			var rate = Input.get_gyroscope()
			if rate.is_finite() and not rate.is_zero_approx():
				gyro_live = true
			if gyro_live:
				angular_rate = -rate.z if rate.is_finite() else 0.
	else:
		stick_aim = 154 + 152*smoothstep(5,45,f)
		angular_rate = _recorded_rate(f - GYRO_START)
	tilt = clampf(tilt + rad_to_deg(angular_rate) * STEP, -12., 12.)
	if not manual and f >= GYRO_START and f <= GYRO_START + GYRO_SPAN:
		gyro_peak = maxf(gyro_peak, tilt)
		gyro_history.append(Vector2(29 + 177.0 * (f-GYRO_START) / GYRO_SPAN, 172 - 8*tilt))
	cursor = clampf(stick_aim + (tilt*PIXELS_PER_DEGREE if enabled else 0.), 28., 548.)


func _range():
	_box(0,0,576,205,SKY)
	for x in range(12,576,46):
		_line(Vector2(x,0),Vector2(x,205),INK,1)
	for y in range(10,205,46):
		_line(Vector2(0,y),Vector2(576,y),INK,1)
	_box(347,148,14,57,PLANK)
	for i in 5:
		_disc(Vector2(354,104),62-i*12,WHITE if i%2 else RED)
	_disc(Vector2(354,104),6,GOLD)
	var c = Vector2(cursor,104)
	for axis in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
		_line(c+axis*7,c+axis*28,DEEP,7)
		_line(c+axis*7,c+axis*28,MINT,3)
	_rim(c,18,DEEP,3)
	_disc(c,3,DEEP)
	if not manual:
		var stage := "Stick movement" if f < GYRO_START else "Recorded phone turn"
		_box(14,12,207,36,DEEP)
		_txt(20,37,stage,WHITE,18,195)
		if not gyro_history.is_empty():
			_box(14,54,207,137,DEEP)
			_txt(17,77,"Turn angle",GOLD,16,201)
			_line(Vector2(29,172),Vector2(206,172),LINE)
			_dashes(Vector2(29,108),Vector2(206,108),LINE)
			_txt(28,102,"8°",DIM,15)
			if gyro_history.size() > 1:
				draw_polyline(gyro_history,GOLD,3,true)
			_disc(gyro_history[-1],4,WHITE)
	_box(0,205,576,119,DEEP)
	# Landscape phone with a virtual stick. Use the actual angle, including
	# the small reversal in the recording after the first clockwise turn.
	draw_set_transform(Vector2(85,252),deg_to_rad(tilt))
	_box(-58,-29,116,58,DIM)
	_box(-53,-24,106,48,INK)
	_rim(Vector2(-27,0),16,LINE,3)
	_disc(Vector2(-27+8*(stick.x if manual else int(f>5 and f<45)),0),8,GOLD)
	for d in [Vector2(0,-10),Vector2(-10,0),Vector2(10,0),Vector2(0,10)]:
		_disc(Vector2(29,0)+d,4,MINT)
	draw_set_transform(Vector2.ZERO)
	var source := "Phone gyro replay"
	if manual:
		source = "Live gyro" if gyro_live else "Keyboard rotation"
	_txt(165,233,"%s     %.2f°" % [source,tilt],GOLD,19)
	_txt(165,259,"Aim assist off     •     %.1f°/s" % rad_to_deg(angular_rate),DIM,17)
	_txt(165,285,"Distance to center   %.1f px" % abs(cursor-354),MINT,18)
	if not manual:
		_txt(6,313,"Adapted from A. AlSahly   •   UCI 755   •   CC BY 4.0",DIM,15,564)


func _verify_gyro() -> bool:
	# Cross-check 60 Hz integration against the trapezoidal area of each
	# original interval, including the reversal, on both sides of the pair.
	if GyroTrace.Z.size() != 12 or gyro_live or gyro_armed or gyro_history.size() != GYRO_SPAN + 1:
		return false
	var angle := 0.0
	for i in GyroTrace.Z.size() - 1:
		angle -= rad_to_deg((GyroTrace.Z[i] + GyroTrace.Z[i+1]) * 0.5 / GyroTrace.HZ)
		var sampled := gyro_history[(i + 1) * GYRO_TICKS]
		if absf((172.0 - sampled.y) / 8.0 - angle) > 0.0001:
			return false
	return absf(tilt - 7.9741888) < 0.0001 and gyro_peak > 8.86 and gyro_peak < 9.0 \
		and is_equal_approx(stick_aim,306.0) and absf(cursor - (353.84513 if enabled else 306.0)) < 0.001


# Offline eSpeak NG clips. A manual Space press opts in to audio in the live game.
const OPTIONS = ["Captions", "Hints", "Rumble"]
const HELP = ["Show dialogue.", "Show controls.", "Vibrate on hits."]
const SPEECH_RATE = 22050
const FOCUS_TICKS = 150
var values := [true,false,true]
var focus := 0
var clips := {}
var player: AudioStreamPlayer
var opted_in := false


func _menu_init():
	if not enabled:
		return
	for option in OPTIONS:
		for state in ["On","Off"]:
			var name_key = (option+"_"+state).to_lower()
			var data = FileAccess.get_file_as_bytes("res://strategy_voice/"+name_key+".wav")
			clips[name_key] = AudioStreamWAV.load_from_buffer(data)
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() < 2:
		player = AudioStreamPlayer.new()
		add_child(player)


func _value(i):
	return "On" if values[i] else "Off"


func _clip(i):
	return clips[(OPTIONS[i]+"_"+_value(i)).to_lower()]


func _menu_input():
	if not manual:
		focus = mini(2,int(f / FOCUS_TICKS))
		return
	if move.y:
		focus = posmod(focus+int(move.y),3)
	if move.x:
		values[focus] = move.x > 0
	if press:
		opted_in = true
	if player and opted_in and (press or move != Vector2.ZERO):
		player.stream = _clip(focus)
		player.play()


func save_audio(path_name):
	if id != 409:
		return ERR_INVALID_PARAMETER
	var pcm = PackedByteArray()
	var bytes = int(SPEECH_RATE*FOCUS_TICKS/60)*2
	pcm.resize(bytes*3)
	if enabled:
		for i in 3:
			var samples = _clip(i).data
			for j in mini(samples.size(),bytes):
				pcm[bytes*i+j] = samples[j]
	var audio = AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = SPEECH_RATE
	audio.data = pcm
	return audio.save_to_wav(path_name)


func _menu():
	_txt(24,33,"Accessibility",WHITE,22)
	_txt(252,31,"Up / down to select    •    Left / right to set",DIM,15,302)
	for i in 3:
		var y = 48+51*i
		var selected = i == focus
		_box(22,y,532,44,MINT if selected else SKY)
		_txt(44,y+29,(">   " if selected else "     ")+OPTIONS[i], DEEP if selected else WHITE,21)
		_txt(449,y+29,_value(i),DEEP if selected else WHITE,20,80)
	_box(0,209,576,115,DEEP)
	_txt(21,237,"Transcript" if enabled else "Narration off",MINT if enabled else DIM,17)
	if enabled:
		_txt(236,237,"Space to listen" if not opted_in else "Space to repeat",DIM,16,302)
	if enabled:
		_txt(21,276,"%s. %s. %s" % [OPTIONS[focus],_value(focus),HELP[focus]],WHITE,23,533)
	else:
		_txt(21,276,HELP[focus],WHITE,23,533)


# Matchmaking over timestamped local tickets. The data is fictional. The matcher
# receives the arrived tickets and the most recent ping for each waiting player.
const TICKETS = [
	{"user": "Ada", "skill": 90, "party": "", "joined": 0, "ping": 46},
	{"user": "Bo", "skill": 74, "party": "Duo", "joined": 1, "ping": 62},
	{"user": "Ren", "skill": 54, "party": "", "joined": 2, "ping": 48},
	{"user": "Kit", "skill": 60, "party": "Duo", "joined": 3, "ping": 54},
	{"user": "Uma", "skill": 46, "party": "", "joined": 4, "ping": 58},
	{"user": "Zeph", "skill": 36, "party": "", "joined": 5, "ping": 94}
]
const TEAM_SIZE = 3
const PING_LIMIT = 70
var waiting := []
var wait_time := -1
var split := 0
var gap := 0
var totals := Vector2i.ZERO
var elapsed := 0
var delayed_for_ping := false


func _team_scores(players, bits):
	var sums = Vector2i.ZERO
	for i in players.size():
		sums[0 if bits & (1<<i) else 1] += players[i].skill
	return sums


func _find_match(players: Array, team_size: int, ping_limit: int) -> int:
	if players.size() != 2 * team_size:
		return 0
	# Enumerate whole parties. Independent players each form a group of one.
	var groups = {}
	for i in players.size():
		var ticket = players[i]
		if ticket.ping > ping_limit:
			return 0
		var group = i if ticket.party.is_empty() else ticket.party
		groups[group] = groups.get(group, 0) | (1 << i)
	var choices = groups.values()
	var best_split = 0
	var min_gap = INF
	# Fix the first group on Gold to discard mirrored assignments.
	for choice in range(1, 1 << choices.size(), 2):
		var bits = 0
		for i in choices.size():
			if choice & (1<<i):
				bits |= choices[i]
		var count = 0
		for i in players.size():
			count += int(bool(bits & (1<<i)))
		if count != team_size:
			continue
		var sums = _team_scores(players, bits)
		var diff = absi(sums.x - sums.y)
		if diff < min_gap:
			best_split = bits
			min_gap = diff
	return best_split


func _queue_players():
	if wait_time >= 0:
		return
	elapsed = int(f/15)
	while waiting.size() < TICKETS.size() and TICKETS[waiting.size()].joined <= elapsed:
		waiting.append(TICKETS[waiting.size()].duplicate())
	if waiting.size() != TEAM_SIZE * 2:
		return
	if elapsed >= 8 or press:
		waiting.back().ping = 56
	split = _find_match(waiting, TEAM_SIZE, PING_LIMIT) if enabled else (1 << TEAM_SIZE) - 1
	if split == 0:
		delayed_for_ping = waiting.any(func(ticket): return ticket.ping > PING_LIMIT)
		return
	wait_time = elapsed - waiting.front().joined
	totals = _team_scores(waiting, split)
	gap = absi(totals.x - totals.y)


func _roster():
	_txt(17,28,"Queue   %d s" % (elapsed if wait_time < 0 else wait_time),WHITE,21)
	_txt(174,27,"Party together   /   70 ms limit" if enabled else "First three vs. next three",MINT if enabled else GOLD,17,380)
	for i in 5:
		_txt([23,135,222,352,457][i],57,["Player","Skill","Ping","Party","Team"][i],DIM,16)
	for i in waiting.size():
		var y = 82+i*33
		var ticket = waiting[i]
		_box(14,y-19,548,30,DEEP if i%2 else SKY)
		_txt(23,y+3,ticket.user,WHITE,17)
		_txt(136,y+3,str(ticket.skill),WHITE,17)
		_txt(222,y+3,"%d ms" % ticket.ping, RED if ticket.ping>PING_LIMIT else WHITE,17)
		if not ticket.party.is_empty():
			_txt(352,y+3,ticket.party,GOLD,17)
			_line(Vector2(340,y-7),Vector2(340,y+6),GOLD,4)
		if split:
			var first = bool(split & (1<<i))
			_txt(457,y+3,"Gold" if first else "Mint",GOLD if first else MINT,17)
	if split:
		_box(0,278,576,46,DEEP)
		_txt(6,308,"Gold   %d" % totals.x,GOLD,19,128)
		_txt(141,308,"Mint   %d" % totals.y,MINT,19,128)
		_txt(280,308,"Gap   %d" % gap,WHITE,19,104)
		_txt(390,308,"First wait   %d s" % wait_time,WHITE,19,176)
	elif delayed_for_ping:
		_footer("Waiting for a ping of 70 ms or less")
	else:
		_footer("Waiting for six players")


# A one-dimensional heat field follows the wind. Timber samples the field at
# the post, then a pinned plank swings under gravity after it loses support.
const CELL = 6.
const HINGE = Vector2(454,166)
const POST_X = 254.
const PLANK_LENGTH = 217.
const IGNITION = .36
const WIND = 266.4
var air := PackedFloat64Array()
var air_next := PackedFloat64Array()
var cart := 56.
var wheel_speed := 0.
var heat := 0.
var strength := 1.
var burning := false
var deck_angle := 0.
var deck_velocity := 0.
var second := false
var first_run := {}
var ignition_tick := -1
var failure_tick := -1


func _reset_bridge():
	cart = 56.
	wheel_speed = 0.
	air.resize(int(576 / CELL))
	air_next.resize(air.size())
	air.fill(0.)
	air_next.fill(0.)
	heat = 0.
	strength = 1.
	burning = false
	deck_angle = 0.
	deck_velocity = 0.
	ignition_tick = -1
	failure_tick = -1


func _transport(field: PackedFloat64Array, output: PackedFloat64Array, source_x, wind):
	# First-order upwind advection, diffusion and cooling. Coefficients are
	# nonnegative and sum to .93 including the 7% loss to ambient each tick.
	var courant = clampf(wind * STEP / CELL, -.87, .87)
	for i in range(1, field.size()-1):
		var advected = (field[i-1] if courant >= 0 else field[i+1]) - field[i]
		var diffusion = .06 * (field[i+1] + field[i-1] - 2. * field[i])
		output[i] = .93 * (field[i] + absf(courant) * advected + diffusion)
	output[clampi(roundi(source_x / CELL), 1, output.size()-2)] = 1.


func _burn():
	if (f == 115 and not manual) or press:
		first_run = {"heat": heat, "ignition": ignition_tick, "failure": failure_tick,
			"angle": deck_angle, "cart": cart}
		second = not second
		_reset_bridge()

	var stop_x = 213. if manual or not second else 132.
	var drive = (stick.x if manual else 1.) * 240.
	wheel_speed = move_toward(wheel_speed,drive,1260.*STEP)
	cart = clampf(cart + wheel_speed*STEP,47.,stop_x)
	if cart==stop_x or cart==47.:
		wheel_speed = 0.
	_transport(air, air_next, cart, WIND)
	var previous = air
	air = air_next
	air_next = previous
	var incoming = air[roundi(POST_X / CELL)] if enabled else 0.
	heat += .09 * (incoming - heat)
	if not burning and heat >= IGNITION:
		burning = true
		ignition_tick = f
	if burning and strength > 0:
		strength = maxf(0., strength - 2.4*STEP)
		if strength == 0.:
			failure_tick = f
	if strength == 0.:
		# Gravity torque on a rod of length L about one end, I = m L² / 3.
		deck_velocity += 1.5 * 1550. * cos(deck_angle) / PLANK_LENGTH * STEP
		deck_angle = minf(PI*.5, deck_angle + deck_velocity*STEP)


func _flame(p, scale_factor = 1.):
	for i in 5:
		var offset = (i - 2) * 8.
		var height = 38 - absf(offset) + sin(f*.45+i*5)*9
		var base = p+Vector2(offset,0)*scale_factor
		var tip = base+Vector2(13,-height)*scale_factor
		_line(base,tip,RED,11*scale_factor)
		_disc(base,7*scale_factor,RED)
		_line(base,base.lerp(tip,.58),GOLD,6*scale_factor)


func _bridge():
	_box(0,223,576,55,Color("185271"))
	for i in 15:
		var x = fmod(i*56+f,576)
		_line(Vector2(x,236+13*(i%3)),Vector2(x+22,236+13*(i%3)),LINE,3)
	_box(0,170,240,108,SKY)
	_box(454,170,122,108,SKY)
	_box(0,166,240,9,PLANK)
	_box(454,166,122,9,PLANK)
	for i in 5:
		var x = fmod(29+i*98+f*WIND*STEP,576)
		_line(Vector2(x,76),Vector2(x+37,76),DIM,2)
		_line(Vector2(x+29,69),Vector2(x+37,76),DIM,2)
		_line(Vector2(x+29,83),Vector2(x+37,76),DIM,2)

	# Tint the wood and draw airborne sparks using the simulated cell values.
	_box(244,171,20,64,DEEP)
	_box(244,171,20,64*strength,PLANK.lerp(RED,minf(heat/IGNITION,1.)))
	draw_set_transform(HINGE,-deck_angle)
	_box(-PLANK_LENGTH,0,PLANK_LENGTH,15,Color("754538"))
	for i in 11:
		_box(-216+i*20,-1,18,9,Color("eeae6d"))
	draw_set_transform(Vector2.ZERO)
	_disc(HINGE,8,DEEP)
	_disc(HINGE,4,DIM)
	if enabled:
		for i in range(1,air.size()-1):
			var value = air[i]
			if value < .06:
				continue
			var p = Vector2(i*CELL, 118. + 13.*sin(i*2.6-f*.29))
			_disc(p,1.+value*4., Color(GOLD, minf(1.,value*2.)))
	for j in [-1,1]:
		var wheel = Vector2(cart+16*j,155)
		_disc(wheel,11,DEEP)
		_rim(wheel,9,DIM)
		var spoke = Vector2.from_angle(cart*.1)*8
		_line(wheel-spoke,wheel+spoke,DIM)
	_box(cart-29,120,58,27,PLANK)
	_box(cart-31,117,62,8,GOLD)
	_flame(Vector2(cart,118))
	if burning and strength>0:
		_flame(Vector2(POST_X,172),1.15)
	_box(0,0,576,55,DEEP)
	_txt(16,34,"Heat",WHITE,17)
	_txt(281,34,"Support",WHITE,17)
	_box(69,21,185,12,SKY)
	_box(69,21,185*heat,12,RED)
	var ignition_x = 69 + 185*IGNITION
	_line(Vector2(ignition_x,14),Vector2(ignition_x,40),GOLD,3)
	_box(367,21,185,12,SKY)
	_box(367,21,185*strength,12,MINT)
	var event = "Bridge intact"
	if strength == 0:
		event = "Support failed"
	elif burning:
		event = "Support burning"
	elif heat > .02:
		event = "Below ignition"
	var label = "Cart moving" if cart < (132 if second else 213) else "Cart farther away" if second else "Cart beside bridge"
	if manual:
		label = "Arrow keys move the cart"
	_footer(label + "   /   " + event, RED if burning else WHITE)


# Three identical runs. Only the supply spawned on the third attempt can differ.
var attempt := 0
var lives := 3
var shield := false
var supply := false
var allow_help := true
var results := []
var stage := 0


func _retry():
	if press and f < 130:
		allow_help = not allow_help
	attempt = mini(2,int(f/65))
	stage = mini(64,f-attempt*65)
	if stage == 0:
		lives = 3
		shield = false
		supply = enabled and allow_help and results.count(false) >= 2
	if stage == 14 and supply:
		shield = true
	if stage in [24,38,52] and f < 195:
		if shield:
			shield = false
		else:
			lives -= 1
	if stage == 53:
		results.append(lives>0)


func _attempts():
	for i in 3:
		var title = "Try %d" % (i+1)
		if results.size()>i:
			title += "   Win" if results[i] else "   Lost"
		var tint = MINT if results.size()>i and results[i] else RED if results.size()>i else GOLD
		_tile(14+i*185,13,177,43,title,i<=attempt,tint)
	_box(0,130,576,97,SKY)
	_line(Vector2(25,179),Vector2(551,179),LINE,3)
	for i in 3:
		_disc(Vector2(39+i*26,92),9, RED if i<lives else LINE)
	if supply:
		_txt(122,99,"Extra shield ahead" if stage<14 else "Shield ready" if shield else "Shield absorbed a hit",MINT,18)
		if stage < 14:
			_rim(Vector2(148,179),21,MINT,4)
			_txt(128,186,"+",MINT,24,40)
	for stamp in [24,38,52]:
		var hazard_x = 43 + stamp*7.5
		for j in [-1,0,1]:
			_line(Vector2(hazard_x-10,205+j*12),Vector2(hazard_x,185+j*12),RED,4)
			_line(Vector2(hazard_x,185+j*12),Vector2(hazard_x+10,205+j*12),RED,4)
		if stage >= stamp and stage < stamp+6:
			_rim(Vector2(hazard_x,179),22+(stage-stamp)*4,MINT if supply and stamp==24 else RED,3)
	var pos = Vector2(43+min(60 if lives else 52,stage)*7.5,179)
	if lives:
		_bot(pos,false,stage<60)
		if shield:
			_rim(pos,28,MINT,4)
	else:
		_helmet(pos,LINE)
	_line(Vector2(481,133),Vector2(481,224),WHITE,3)
	_txt(14,257,("Assist allowed" if allow_help else "Assist declined") if enabled else "Fixed supplies",DIM,16)
	if attempt<2 and enabled:
		_txt(282,257,"Space toggles assistance",DIM,16)
	_footer("Two losses   /   One extra shield" if supply else "Same course   /   Three hits   /   No shield",MINT if supply else GOLD)


# Chase in plan view. A falling load occupies the lane only after it lands.
var runner := 158.
var pursuer := Vector2(33,172)
var release := false
var drop := 0.
var velocity := 0.
var detour := false
var turn := 0
const WAYPOINTS = [Vector2(232,244), Vector2(345,244), Vector2(379,172)]


func _pursue():
	if f < 4:
		return
	runner = minf(536,runner + 2.75)
	if (press if manual else runner >= 341):
		release = true
	if enabled and release:
		velocity += .68
		drop = minf(120,drop+velocity)
	if drop >= 120 and pursuer.x >= 230 and pursuer.x < 335:
		detour = true
	var target = Vector2(runner-28,172)
	if detour and turn<WAYPOINTS.size():
		target = WAYPOINTS[turn]
	pursuer = pursuer.move_toward(target,2.4)
	if detour and turn<WAYPOINTS.size() and pursuer==target:
		turn += 1


func _chase():
	_box(0,117,576,111,SKY)
	_box(207,225,170,47,SKY)
	_line(Vector2(0,119),Vector2(576,119),LINE,3)
	_line(Vector2(207,270),Vector2(377,270),LINE,3)
	_dashes(Vector2(7,172),Vector2(569,172),DIM)
	_box(253,138,70,68,Color("0a182b7b"))
	_line(Vector2(341,151),Vector2(321,124) if release else Vector2(359,124),WHITE,5)
	_disc(Vector2(321,124) if release else Vector2(359,124),8,MINT if release else RED)
	_txt(368,108,"Pulled" if release else "Lever", MINT if release else WHITE,17)
	if detour:
		draw_polyline(PackedVector2Array([Vector2(232,172)] + WAYPOINTS),MINT,3,true)
	_bot(Vector2(runner,172),false,runner<536)
	_bot(pursuer,true)
	if drop==0:
		for x in [267,309]:
			_line(Vector2(x,0),Vector2(x,22),DIM,4)
	_crate(253,18+drop,70,68)
	var status = "The runner approaches the lever"
	if detour:
		status = "Taking the lower path"
	elif drop==120:
		status = "Crate blocks the lane"
	elif release:
		status = "The chase continues"
	_footer(status,MINT if detour else WHITE)


# Kinematic runner. Probe the level geometry, reject obstructed trajectories,
# then integrate vertical velocity while carrying the approach speed across.
const GROUND = 239.
const COURSE = [Rect2(269,174,46,65)]
const HALF_WIDTH = 18.
const TUCK = 24.
const GRAVITY = 840.
const RUN_SPEED = 216.
const ARM_BONE = 30.5
var run_x := 48.
var speed := 0.
var height := 0.
var lift_velocity := 0.
var vaulting := false
var direction := 1.
var launch_speed := 0.
var landing_speed := 0.
var obstacle := Rect2()
var hip := Vector2.ZERO
var shoulder := Vector2.ZERO
var hand := Vector2.ZERO
var elbow := Vector2.ZERO
var plant := false
var hand_anchor := Vector2.ZERO
var contact_ticks := 0
var hand_error := 0.
var lowest_clearance := INF
var collided := false


func _runner_bounds(x: float, rise: float) -> Rect2:
	var tuck = TUCK * smoothstep(0.,38.,rise)
	return Rect2(x-HALF_WIDTH, GROUND-rise-100., HALF_WIDTH*2., 100.-tuck)


func _vault_proposal(x: float, horizontal: float, wall: Rect2, solids: Array) -> float:
	if absf(horizontal) < 160. or wall.end.y < GROUND or wall.size.y > 76.:
		return 0.
	var distance = (wall.get_center().x - x) * signf(horizontal)
	if distance <= 0.:
		return 0.
	# Center the apex over the obstacle. At the near and far edges the
	# tucked feet must clear the top, including a spare tick of movement.
	var edge_time = (wall.size.x*.5 + HALF_WIDTH) / absf(horizontal) + STEP
	var min_rise = wall.size.y + 9. - TUCK + .5 * GRAVITY * edge_time * edge_time
	var half_time = distance / absf(horizontal)
	var rise = .5 * GRAVITY * half_time * half_time
	if rise < min_rise or rise > 78. or rise < 38.:
		return 0.
	var initial = half_time * GRAVITY
	var landing_x = x + 2. * half_time * horizontal
	if landing_x < 32. or landing_x > 536.:
		return 0.
	for i in range(1,ceili(half_time*2./STEP)+1):
		var t = i * STEP
		var y = maxf(0., initial*t - .5*GRAVITY*t*t)
		var bounds = _runner_bounds(x + horizontal*t,y)
		for solid in solids:
			if bounds.intersects(solid):
				return 0.
	return initial


func _try_vault(solids):
	var distance = INF
	var ahead = Rect2()
	for solid in solids:
		var forward = (solid.get_center().x-run_x)*direction
		if forward > 0 and forward < distance and solid.end.y >= GROUND:
			distance = forward
			ahead = solid
	if ahead.size.x <= 0.:
		return
	# Wait until the next tick would leave too little room for the approach.
	var initial = _vault_proposal(run_x, speed, ahead, solids)
	if initial <= 0. or _vault_proposal(run_x+speed*STEP,speed,ahead,solids)>0.:
		return
	obstacle = ahead
	launch_speed = speed
	lift_velocity = initial
	hand_anchor = Vector2(ahead.get_center().x + direction*(ahead.size.x*.5 - 9.), ahead.position.y)
	vaulting = true


func _run():
	if not vaulting:
		var input = stick.x if manual else 1.
		speed = move_toward(speed, input*RUN_SPEED,864.*STEP)
		if speed != 0.:
			direction = signf(speed)
		if enabled:
			_try_vault(COURSE)
	var next_x = run_x + speed*STEP
	if vaulting:
		height = maxf(0., height + lift_velocity*STEP - .5*GRAVITY*STEP*STEP)
		lift_velocity -= GRAVITY*STEP
		if height <= 0.:
			landing_speed = speed
			lift_velocity = 0.
			vaulting = false
	var bounds = _runner_bounds(next_x, height)
	for solid in COURSE:
		if bounds.position.x < solid.end.x and bounds.end.x > solid.position.x and vaulting:
			lowest_clearance = minf(lowest_clearance,solid.position.y - bounds.end.y)
		if bounds.intersects(solid):
			next_x = solid.position.x-HALF_WIDTH if speed>0 else solid.end.x+HALF_WIDTH
			speed = 0.
			collided = true
	run_x = clampf(next_x,32.,536.)
	if run_x != next_x:
		speed = 0.
	_solve_pose()


# Two equal-length bones meet at the intersection of the endpoint circles.
func _bend(root: Vector2, tip: Vector2, length: float, side: float) -> Vector2:
	var axis = tip-root
	var inset = sqrt(maxf(0.,length*length - axis.length_squared()*.25))
	return root.lerp(tip,.5) + axis.normalized().orthogonal()*side*inset


func _solve_pose():
	var tuck = smoothstep(0.,38.,height)
	hip = Vector2(run_x,GROUND-43.-height)
	var lean = lerpf(7.,30.,tuck)
	shoulder = hip + Vector2(direction*lean,-sqrt(32.*32.-lean*lean))
	var stride = sin(run_x*.105)*minf(absf(speed)/RUN_SPEED,1.)*(1.-tuck)
	var free_hand = shoulder + Vector2(direction*(-stride*24.+10.),32.)
	hand = free_hand
	plant = false
	if vaulting:
		var reach = shoulder.distance_to(hand_anchor)
		var near_wall = shoulder.x >= obstacle.position.x-8. and shoulder.x <= obstacle.end.x+8.
		if near_wall and reach <= 2.*ARM_BONE:
			hand = hand_anchor
			plant = true
		else:
			var t = smoothstep(0.,1.,1. - maxf(0.,reach-2.*ARM_BONE)/22.)
			var toward = shoulder + (hand_anchor-shoulder).limit_length(2.*ARM_BONE)
			hand = free_hand.lerp(toward,t*tuck)
	elbow = _bend(shoulder,hand,ARM_BONE,-direction)
	if plant:
		contact_ticks += 1
		var error = maxf(absf(shoulder.distance_to(elbow)-ARM_BONE),absf(elbow.distance_to(hand)-ARM_BONE))
		hand_error = maxf(hand_error,maxf(error,absf(hand.y-obstacle.position.y)))


func _limb(origin, joint, end, color, thickness):
	_line(origin,joint,color,thickness)
	_line(joint,end,color,thickness)
	_disc(joint,thickness*.5,color)
	_disc(end,thickness*.5,DEEP)


func _vault():
	_box(0,0,576,GROUND,SKY)
	for i in 10:
		var h = 52+(i*23)%61
		_box(59*i,GROUND-h,54,h,Color("203a51"))
	for x in range(5,576,39):
		_line(Vector2(x,GROUND+13),Vector2(x+17,GROUND+13),LINE,4)
	_line(Vector2(0,GROUND),Vector2(576,GROUND),DIM,4)
	for wall in COURSE:
		draw_rect(wall,PLANK)
		_box(wall.position.x-4,wall.position.y,wall.size.x+8,9,GOLD)
		_line(wall.position+Vector2(7,18),wall.end-Vector2(7,8),Color("764433"),6)
	var tuck = smoothstep(0.,38.,height)
	var stride = sin(run_x*.105)*minf(absf(speed)/RUN_SPEED,1.)*(1.-tuck)
	for side in [-1,1]:
		var foot = hip + Vector2(direction*(side*stride*24.-4.+side*11.*tuck),
			38.-maxf(0.,-side*stride)*22.-TUCK*tuck)
		var knee = _bend(hip,foot,24.,direction)
		_limb(hip,knee,foot,DEEP if side<0 else Color("446884"),10)
		_line(foot,foot+Vector2(direction*8,0),DEEP,10)
	_line(hip,shoulder,RED,23)
	_line(shoulder,shoulder+Vector2(-24*direction,tuck*-7),MINT,7)
	_limb(shoulder,elbow,hand,GOLD,8)
	if plant:
		_rim(hand,11,MINT,3)
		_txt(obstacle.end.x+9,obstacle.position.y-18,"Hand planted",MINT,17)
	_helmet(shoulder+Vector2(6*direction,-15),GOLD,1.14)
	_box(0,0,576,49,DEEP)
	_txt(17,32,"Speed   %d px/s" % roundi(absf(speed)),WHITE,20)
	_box(230,18,316,13,SKY)
	_box(230,18,316*absf(speed)/RUN_SPEED,13,MINT if enabled else GOLD)
	var state = "Approach"
	if vaulting:
		state = "Hand on wall" if plant else "Lift" if lift_velocity>0. else "Landing"
	elif landing_speed != 0. and speed == landing_speed:
		state = "Exit at running speed"
	elif speed==0 and collided:
		state = "Stopped at wall"
	_footer(state)


# These checks run on the replay state before the first manual input. Exercise
# counterexamples as well as the particular layout and roster shown on screen.
func _verify_cover() -> bool:
	if best != (0 if enabled else 1) or at != POSTS[best]:
		return false
	if cover_scores[0].hit == null or not is_equal_approx(cover_scores[0].hit.x,COVER[0].end.x):
		return false
	if cover_scores[1].hit != null or cover_scores[1].cost != (23 if enabled else 13):
		return false
	var open = _score_cover(START,foe,POSTS,[],10)
	var sealed = _score_cover(START,foe,POSTS,[Rect2(64,37,15,212)],10)
	var shifted = _score_cover(START,Vector2(322,228),POSTS,COVER,10)
	return open.winner == 1 and sealed.winner == -1 and shifted.winner == 1


func _verify_match() -> bool:
	if waiting.size() != 6 or wait_time != (8 if enabled else 5):
		return false
	if delayed_for_ping != enabled or waiting.back().ping != (56 if enabled else 94):
		return false
	if totals != (Vector2i(180,180) if enabled else Vector2i(218,142)):
		return false
	if gap != absi(totals.x-totals.y) or (bool(split & 2) == bool(split & 8)) != enabled:
		return false
	# The unconstrained optimum splits the highest two skills. Joining their
	# tickets forces a larger gap, and a third member makes that party too big.
	var tickets = []
	for skill in [85,75,40,30]:
		tickets.append({"skill":skill,"ping":50,"party":""})
	if _find_match(tickets,2,70) != 9:
		return false
	tickets[0].party = "A"
	tickets[1].party = "A"
	if _find_match(tickets,2,70) != 3:
		return false
	tickets[2].ping = 71
	if _find_match(tickets,2,70) != 0:
		return false
	tickets[2].ping = 50
	tickets[2].party = "A"
	return _find_match(tickets,2,70) == 0


func _verify_fire() -> bool:
	if not second or first_run.is_empty() or first_run.cart <= cart:
		return false
	if strength != 1. or heat >= IGNITION or burning or deck_angle > 0.:
		return false
	if not enabled:
		return first_run.heat == 0. and first_run.failure < 0 and first_run.angle == 0.
	if first_run.ignition <= 0 or first_run.ignition >= first_run.failure or first_run.angle <= .5:
		return false
	if heat <= 0. or first_run.heat <= IGNITION:
		return false
	# A flame at the same position in reversed wind cannot heat the post enough.
	var test_air = PackedFloat64Array()
	test_air.resize(air.size())
	var next = test_air.duplicate()
	for i in 80:
		_transport(test_air, next, first_run.cart, -WIND)
		var previous = test_air
		test_air = next
		next = previous
	return test_air[roundi(POST_X/CELL)] < .01 and test_air[roundi((first_run.cart-42.)/CELL)] > IGNITION


func _verify_vault() -> bool:
	var wall = COURSE[0]
	if not enabled:
		return collided and speed == 0. and contact_ticks == 0 and run_x + HALF_WIDTH == wall.position.x
	if collided or vaulting or height != 0. or run_x <= wall.end.x or lowest_clearance <= 0. or not is_finite(lowest_clearance):
		return false
	if launch_speed != RUN_SPEED or landing_speed != launch_speed or contact_ticks < 5 or hand_error > .001:
		return false
	var approach = wall.get_center().x - RUN_SPEED*sqrt(2.*70./GRAVITY)
	var clear = _vault_proposal(approach, RUN_SPEED, wall, COURSE)
	var blocked = _vault_proposal(approach, RUN_SPEED, wall, COURSE+[Rect2(354,186,64,53)])
	var slow = _vault_proposal(approach, 100., wall, COURSE)
	return clear > 0. and blocked == 0. and slow == 0.


func verify_implementation() -> bool:
	match id:
		370: return (at == finish) == enabled and (path.size() > 2) == enabled
		377: return not danger and not hiding and at.y < 134. and (at.y > 81.) == enabled
		379: return (at == FOOD) == enabled and hunger > 60
		380: return at == LOCK and unlocked == enabled and (inventory == 1) == enabled
		382: return _verify_cover()
		383: return hp == 75 and spawned == (151 if enabled else 80)
		399: return _verify_gyro()
		409: return focus == 2 and clips.size() == (6 if enabled else 0)
		436: return _verify_match()
		538: return _verify_fire()
		539: return results == [false,false,enabled]
		540: return detour == enabled and (turn >= 1) == enabled
		542: return _verify_vault()
	return false
