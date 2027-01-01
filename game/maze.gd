extends "res://base.gd"
## A grid-based stealth level. Each tile has a travel cost. Guards obey walls.
const DIRS = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
const START = Vector2i(1, 4)
const END = Vector2i(13, 4)
var walls = {}
var tiles = {}
var cost = {}
var route = []
var guards = []
var open_cells = []
var visited = {}
var human = Vector2(START)
var network = false
var banner
var delayed = []
var received = []
var packets = 0
var sent = 0
var ghost
var last = Vector2.ZERO
var predicted = Vector2.ZERO
var server = Vector2.ZERO
var last_snapshot = Vector2.ZERO
var seen = false
var history = []
var input_history = []
var landed = false
var hit_marker
var previous_state = PackedInt32Array()


func loc(xy, y = 0.):
	return Vector3(float(xy.x) - 7., y, float(xy.y) - 4.)


func valid(pos):
	return pos.x >= 0 and pos.x < 15 and pos.y >= 0 and pos.y < 9 and not walls.has(pos)


func solve(a, b, heuristic, weighted):
	var todo = [a]
	var parent = {a: a}
	var dist = {a: 0}
	var priority = {a: 0}
	visited.clear()
	while todo.size():
		var u = todo[0]
		for v in todo:
			if priority[v] < priority[u]:
				u = v
		todo.erase(u)
		visited[u] = true
		if u == b:
			break
		for d in DIRS:
			var v = u + d
			if not valid(v):
				continue
			var next = dist[u] + (cost.get(v, 1) if weighted else 1)
			if next < dist.get(v, 9999):
				parent[v] = u
				dist[v] = next
				var h = abs(b.x - v.x) + abs(b.y - v.y)
				priority[v] = next + (h if heuristic else 0)
				if v not in todo:
					todo.append(v)
	var result = []
	if not parent.has(b):
		return result
	var point = b
	while point != a:
		result.push_front(point)
		point = parent[point]
	result.push_front(a)
	return result


func wall(p):
	walls[p] = true
	box(loc(p, .32), Vector3(.99, .93, .99), "24324a")
	box(loc(p, .84), Vector3(.99, .13, .99), "456079")


func build(n, side, vp):
	super.build(n, side, vp)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 10.91
	sun.rotation_degrees = Vector3(-53, 36, 0)
	aim(Vector3(0, 18, 6.2), Vector3.ZERO)
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("123044")
	network = id in range(424, 437)
	for y in 9:
		for x in 15:
			var p = Vector2i(x, y)
			var edge = x in [0, 14] or y in [0, 8]
			var block = (x == 5 and y in [1, 2, 3, 4, 5]) or (x == 9 and y in [3, 4, 5, 6, 7])
			if network or id in [372, 375, 374, 384, 537, 565, 546]:
				block = false
			if id in [384, 537, 546] and enabled and x > 1 and x < 13 and y != 4:
				block = rng.randf() < .28
			if id == 565:
				block = x == 7 and y != 4 and not (enabled and y in [1, 7])
			if edge or block:
				wall(p)
			else:
				open_cells.append(p)
				var sand = id == 372 and x in range(3, 12) and y in [4, 5]
				cost[p] = 6 if sand else 1
				tiles[p] = box(
					loc(p, -.15),
					Vector3(.978, .29, .978),
					"cb8443" if sand else ("7fa187" if (x + y) % 2 else "78957e")
				)
	courier(loc(START))
	actor.scale = Vector3.ONE * .66
	ring(loc(END, .81))
	rings[0].rotation.x = .31
	banner = label("", Vector2(12, 282), 18, Color("fff5c7"))
	if network:
		if id == 431:
			hit_marker = pipe(Vector3.ZERO, .52, .52, .085, "f34c4c")
			hit_marker.visible = false
		ghost = actor.duplicate()
		add_child(ghost)
		var marker = material("00ffff", .62, .0, .62)
		for m in ghost.find_children("*", "MeshInstance3D", true, false):
			m.material_override = marker
		ghost.scale = Vector3.ONE * .55
		hud.text = "GOLD    player      /      BLUE    remote state"
		hud.visible = true
		return
	if id in [371, 372, 373, 374, 375, 376, 378, 381, 541]:
		route = solve(START, END, id != 372, id == 372 and enabled)
		if id == 371 and not enabled:
			route = [START, Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4)]
		if id == 376 and enabled:
			route = [START, Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(6, 4)]
			route.append_array(solve(Vector2i(6, 4), END, true, false).slice(1))
			box(loc(Vector2i(5, 4), 1.), Vector3(2., .06, .73), "e9b971")
		if id in [371, 372, 376]:
			for p in route:
				pipe(loc(p, .065), .12, .12, .06, "fcea75")
		if id in [373, 374, 375]:
			for k in 6:
				var start = Vector2i(1 + k % 2, 1 + k)
				var enemy = pipe(loc(start, .31), .22, .31, .62, "3350a4")
				ball(Vector3(.07, .36, 0), .21, "ffb84e", enemy)
				guards.append([enemy, Vector2(start), Vector2.ZERO])
			if active([373]):
				# Reverse breadth-first integration over unit-cost cells.
				var queue = [END]
				var distances = {END: 0}
				while queue.size():
					var here = queue.pop_front()
					for d in DIRS:
						var pos = here + d
						if valid(pos) and not distances.has(pos):
							distances[pos] = distances[here] + 1
							queue.append(pos)
							var arrow = box(loc(pos, .03), Vector3(.29, .054, .081), "e4eb9d")
							arrow.rotation.y = atan2(-d.y, d.x)
							arrow.position -= Vector3(d.x, 0, d.y) * .21
							tiles[pos].set_meta("next", here)
		if id in [378, 381, 541]:
			for i in 2:
				var p = Vector2i(7 + 4 * i, 4)
				var g = pipe(loc(p, .35), .22, .35, .7, "ce3649")
				guards.append([g, Vector2(p), Vector2.ZERO])
				ball(Vector3(-.09, .42, 0), .23, "ffb534", g)
				if id == 541 and enabled:
					for t in open_cells:
						if can_see(Vector2(p), Vector2(t)):
							tiles[t].material_override = mat("db7450")


func can_see(a, b):
	var v = b - a
	if v.length() > 5. or v.x > -.25 or abs(v.y) > -v.x * .71:
		return false
	for i in range(1, 21):
		if not valid(Vector2i(a.lerp(b, i * .05).round())):
			return false
	return true


func drive(f, keys, manual):
	if manual:
		var next = human + Vector2(keys.x, keys.z).normalized() * .082
		if valid(Vector2i(next.round())):
			human = next
		return human
	if not route.size():
		return Vector2(1. + min(12., f * .079), 4.)
	var t = min(float(route.size() - 1), f * .123)
	var k = int(t)
	var a = Vector2(route[k])
	var b = Vector2(route[min(k + 1, route.size() - 1)])
	if a.distance_to(b) > 1.5:
		actor.position.y = 1.55 * sin(PI * (t - k))
	return a.lerp(b, t - k)


func net_step(f, keys, manual):
	var input = Vector2(keys.x, keys.z) if manual else Vector2(1., sin(f * .079))
	var rate = 3 if active([425]) else 15
	if id in [427, 428]:
		rate = 4
	var delay = 14
	var motion = input * .066
	var want = server + motion
	if id == 424 and f == 44:
		want.x += 4.2
	if id == 424 and enabled and (want - server).length() > .14:
		want = server
	if id == 428 and want.x > 4.8 and f < 100:
		want.x = 4.8
	server = want.clamp(Vector2.ZERO, Vector2(12, 3))
	if id == 424 or f % rate == 0:
		delayed.append([f + delay, server])
		sent += 1
	if delayed.size() and delayed[0][0] <= f:
		var packet = delayed.pop_front()
		last_snapshot = last
		last = packet[1]
		received.append([f, last])
		packets += 1
		if active([428]):
			predicted = last + motion * delay
	predicted += motion
	var out = last
	if active([427]) or id == 428:
		out = predicted
	if id == 426 and not enabled:
		out = Vector2.ZERO
	if received.size() > 1:
		var t = (f - received.back()[0]) / float(rate)
		if active([429]):
			out = last_snapshot.lerp(last, t)
		if active([430]):
			out = last + (last - last_snapshot) * t
	actor.position = loc(START) + Vector3(out.x, 0, out.y)
	ghost.position = loc(START) + Vector3(last.x, 0, last.y - .7)
	banner.text = "LOCAL SIMULATION     %d snapshots received" % packets
	stride(f * .2)


func tick(f, keys, manual):
	clock = f / 60.
	if id in [431, 432, 433, 434] and not manual:
		packet_lab(f)
		return
	if network:
		net_step(f, keys, manual)
		return
	var point = drive(f, keys, manual)
	var dest = loc(point, actor.position.y)
	var d = dest - actor.position
	if d.length() > .001:
		actor.rotation.y = atan2(-d.z, d.x)
	actor.position = dest
	stride(f * .21, min(d.length() * 9., 1.))
	collect()
	if id in [371, 372, 376]:
		var effort = 0
		for c in route:
			effort += cost[c]
		banner.text = "ROUTE COST    %d" % effort if route.back() == END else "BLOCKED"
	if id in [373, 374, 375]:
		for unit in guards:
			var xy = unit[1]
			var tile = Vector2i(xy.round())
			var goal = Vector2(END)
			if active([373]) and tiles.has(tile):
				goal = Vector2(tiles[tile].get_meta("next", END))
			var move = (goal - xy).normalized()
			if active([374, 375]):
				for other in guards:
					var offset = xy - other[1]
					if offset.length() > .01 and offset.length() < 1.42:
						move += offset.normalized() * (1.42 - offset.length()) * 2.
					if id == 375:
						move += other[2] * .16 + (other[1] - xy) * .11
			var next = xy + move.limit_length() * .086
			if valid(Vector2i(next.round())):
				unit[1] = next
			unit[2] = move.limit_length()
			unit[0].position = loc(unit[1], .31)
	elif guards.size() > 0:
		var shared = false
		for unit in guards:
			var spotted = can_see(unit[1], point)
			shared = spotted or shared
			if spotted:
				seen = true
				last = point
			var pursue = spotted or (active([378]) and shared) or (active([381]) and seen)
			var target = last if pursue else Vector2(unit[1].x, 4. + sin(clock * 4.) * 2.)
			var next = unit[1].move_toward(target, .061)
			if valid(Vector2i(next.round())):
				unit[1] = next
			unit[0].position = loc(unit[1], .35)
		banner.text = "SPOTTED" if shared else ("SEARCHING" if seen and active([381]) else "HIDDEN")


func packet_lab(f):
	# Independent local processes share a fixed transport delay of 14 ticks.
	# Blue is the remote timeline. Gold is the client's currently applied state.
	var remote = Vector2(0., sin(f * .092) * 1.88)
	var pace = .071
	if id == 431:
		var target = Vector2(f * pace, 0.)
		history.append(target)
		var fire_at = 4.26
		var fire_tick = 60
		var arrives = fire_tick + 14
		actor.position = loc(START) + Vector3(fire_at, 0, 1.35)
		ghost.position = loc(START) + Vector3(target.x, 0., 0.)
		var event = history[fire_tick] if enabled and f >= arrives else target
		if f == arrives:
			landed = abs(fire_at - event.x) < .32
		if f >= arrives:
			banner.text = "HIT" if landed else "MISSED"
			hit_marker.visible = true
			hit_marker.position = loc(START) + Vector3(history[fire_tick if enabled else arrives].x, .05, 0)
		elif f >= fire_tick:
			banner.text = "SHOT IN FLIGHT"
		else:
			banner.text = "TRACKING"
		return
	var change = Vector2(pace, .063 if int(f / 27) % 2 == 0 else -.063)
	input_history.append(change)
	var at = max(0, f - 14)
	if id == 433:
		var current = at if enabled else f
		var other = at
		actor.position = loc(START) + Vector3(pace * current, 0, 0)
		ghost.position = loc(START) + Vector3(pace * other, 0, -.76)
		banner.text = "LOCAL TICK  %d      PEER TICK  %d" % [current, other]
	elif id == 432:
		server += change
		history.append(server)
		if enabled:
			predicted = history[at]
			for k in range(at + 1, f + 1):
				predicted += Vector2(input_history[k].x, input_history[at].y)
		else:
			predicted += Vector2(pace, input_history[at].y)
		actor.position = loc(START) + Vector3(predicted.x, 0, predicted.y)
		ghost.position = loc(START) + Vector3(server.x, 0, server.y - .86)
		banner.text = "REPLAYED TICKS    %d" % ((f - at) if enabled else 0)
	elif id == 434:
		var packet = PackedByteArray()
		var state = PackedInt32Array([f, int(remote.y * 1000.), 4, 0, 12, 1, 100, 0])
		for k in state.size():
			if not enabled or f == 0 or previous_state[k] != state[k]:
				if enabled:
					packet.append(k)
				packet.append_array(PackedInt32Array([state[k]]).to_byte_array())
		previous_state = state
		sent += packet.size()
		actor.position = loc(START) + Vector3(f * pace, 0, remote.y)
		ghost.position = actor.position + Vector3(0, 0, -.91)
		banner.text = "PAYLOAD    %d bytes" % sent
