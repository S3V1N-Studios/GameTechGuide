extends "res://maze_network.gd"
## Unit grid, weighted terrain, directed jumps, perception and crowd motion.
const DIRS = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
const TAKEOFF = Vector2i(5, 3)
const LANDING = Vector2i(9, 3)
const SEEDS = [17, 53]
var dims = Vector2i(15, 7)
var pitch = 34
var start = Vector2i(0, 3)
var goal = Vector2i(14, 3)
var walls = {}
var doors = {}
var route = []
var settled = {}
var effort = 0
var field = {}
var guards = []
var velocity = []
var trails = []
var leader = Vector2(208, 174)
var wake = PackedVector2Array()
var nearest = 999.
const COURIER_DIAMETER = 39.
const LOOK_AHEAD = 32.
var avoided = 0
var destinations = [Vector2(494, 160), Vector2(82, 160)]
var person = Vector2.ZERO
var face = Vector2.RIGHT
var jump_height = 0.
var spotted = false
var board = {}
var exposure = 0.
var second = 0
var forest = []
var road = PackedVector2Array()
var rng = RandomNumberGenerator.new()


func build(n, side, _vp):
	id = n
	enabled = side
	add_child(actor)
	add_child(ghost)
	if id in range(424, 435):
		return
	if id in [537, 546]:
		new_run()
		return
	if id == 373:
		dims = Vector2i(11, 5)
		pitch = 46
		goal = Vector2i(10, 2)
	for x in dims.x:
		for y in dims.y:
			var blocked = false
			if id == 371:
				blocked = (x == 5 and y <= 4) or (x == 9 and y >= 2)
			elif id == 373:
				blocked = x == 5 and y < 4
			elif id == 376:
				blocked = x >= 6 and x <= 8 and y >= 1 and y <= 5
			elif id == 378:
				blocked = x == 9 and y < 6
			elif id in [381, 541]:
				blocked = x == 7 and y <= 2
			elif id == 565:
				blocked = x == 7 and y != 3 and not (enabled and y in [0, 6])
			if blocked:
				walls[Vector2i(x, y)] = true
	person = Vector2(start)
	if id == 371 and not enabled:
		route = [start]
		while valid(route.back() + Vector2i.RIGHT):
			route.append(route.back() + Vector2i.RIGHT)
	elif id in [371, 372, 376, 565]:
		solve()
	elif id == 373:
		build_field()
		for p in [Vector2(3, 3), Vector2(3, 2), Vector2(2, 2), Vector2(2, 1), Vector2(1, 1), Vector2(0, 1)]:
			guards.append(p)
	elif id == 374:
		guards = [Vector2(82, 160), Vector2(494, 160)]
		velocity = [Vector2(3.2, 0), Vector2(-3.2, 0)]
	elif id == 375:
		for p in [Vector2(155, 168), Vector2(140, 117), Vector2(127, 213), Vector2(92, 154), Vector2(78, 90), Vector2(65, 235)]:
			guards.append(p)
	elif id in [378, 381, 541]:
		guards = [Vector2(2, 3)]
		if id == 378:
			guards.append(Vector2(12, 4))
			person = Vector2(7, 0)
		elif id == 381:
			person = Vector2(8, 3)
		else:
			person = Vector2(10, 0)
	for p in guards:
		if id != 374:
			velocity.append(Vector2.RIGHT)
		trails.append(PackedVector2Array([p]))


func cell(p):
	return Vector2(288, 160) + (Vector2(p) - (Vector2(dims) - Vector2.ONE) * .5) * pitch


func valid(p):
	return p.x >= 0 and p.x < dims.x and p.y >= 0 and p.y < dims.y and not walls.has(p)


func sand(p):
	return id == 372 and p.x in range(3, 12) and p.y in range(2, 6)


func cost(p):
	if sand(p):
		return 6
	if id == 565 and p == Vector2i(7, 3):
		return 32
	return 1


func solve():
	# Record the actual expansion order for A* and the settled cost layers for Dijkstra.
	var todo = [start]
	var parent = {start: start}
	var dist = {start: 0}
	var priority = {start: 0}
	settled.clear()
	route.clear()
	while todo:
		var u = todo.front()
		for v in todo:
			if priority[v] < priority[u]:
				u = v
		todo.erase(u)
		settled[u] = dist[u] if id == 372 else settled.size()
		if u == goal:
			break
		var edges = []
		for d in DIRS:
			if valid(u + d):
				edges.append(u + d)
		if id == 376 and enabled and u == TAKEOFF:
			edges.append(LANDING)
		for v in edges:
			var travel = cost(v) if id != 372 or enabled else 1
			if id == 376 and u == TAKEOFF and v == LANDING:
				travel = 4
			var next = dist[u] + travel
			if next < dist.get(v, 9999):
				parent[v] = u
				dist[v] = next
				var h = abs(goal.x - v.x) + abs(goal.y - v.y)
				priority[v] = next + (h if id != 372 else 0)
				if v not in todo:
					todo.append(v)
	effort = dist[goal]
	var point = goal
	while point != start:
		route.push_front(point)
		point = parent[point]
	route.push_front(start)


func build_field():
	var queue = [goal]
	field[goal] = goal
	while queue:
		var u = queue.pop_front()
		for d in DIRS:
			var v = u + d
			if valid(v) and not field.has(v):
				field[v] = u
				queue.append(v)


func tick(f, keys, manual):
	frame = f
	if id in range(424, 435):
		simulate_net(keys, manual)
	elif id in [373, 374, 375]:
		crowd_step(keys, manual)
	else:
		if id in [537, 546] and f == 90 and not manual:
			second = 1
			new_run()
		if id == 546:
			forest_step(keys, manual)
		else:
			var old = person
			if manual:
				var next = person + Vector2(keys.x, keys.z).normalized() * .099
				if valid(Vector2i(next.round())):
					person = next
				if id == 376 and enabled and keys.jump and Vector2i(person.round()) == TAKEOFF:
					person = Vector2(LANDING)
					jump_height = 0.
			elif route:
				follow_route()
			elif id == 378:
				person.y = minf(6., f * .055)
			elif id == 381:
				person.y = maxf(0., 3. - f * .045)
			elif id == 541 and not spotted:
				person.y = minf(5., f * .043)
			face = person - old
			actor.position = cell(person)
			if id in [378, 381, 541]:
				perceive()
			elif person.distance_to(Vector2(goal)) < .1:
				score = 1
	queue_redraw()


func follow_route():
	var dt = frame
	var speed = .164
	if id in [371, 372] and not (id == 371 and not enabled):
		dt = maxi(0, frame - 60)
		speed = .21
	if id == 537:
		dt = frame - 90 * second
		speed = (route.size() - 1) / 75.
	if id == 565 and Vector2i(7, 3) in route:
		dt = mini(dt, 36)
	var left = dt * speed
	for i in range(1, route.size()):
		var a = Vector2(route[i - 1])
		var b = Vector2(route[i])
		var d = a.distance_to(b)
		if left < d:
			person = a.lerp(b, left / d)
			jump_height = 54. * sin(PI * left / d) if d > 1.5 else 0.
			return
		left -= d
	person = Vector2(route.back())
	jump_height = 0.


func perceive():
	var scout = guards[0]
	spotted = visible_from(scout, person.round() if id == 541 else person)
	exposure = maxf(0., 1. - scout.distance_to(person) / 13.) if spotted else 0.
	if spotted:
		board = {"at": person, "tick": frame, "by": "Pip"}
	if id == 378:
		var read = enabled and not board.is_empty()
		var target = Vector2(12, 1)
		if read:
			target = Vector2(10, 6) if guards[1].y < 5.99 else Vector2(board.at.x, 6)
		guards[1] = guards[1].move_toward(target, .057)
	elif id == 381:
		if not board.is_empty() and (frame - board.tick >= 100 or (not enabled and not spotted)):
			board.clear()
		if not board.is_empty():
			var target = board.at
			if scout.x < 7.55:
				target = Vector2(7.6, 3)
			guards[0] = scout.move_toward(target, .075)


func visible_from(a, b):
	var v = b - a
	if v.x <= 0 or abs(v.y) > v.x * .46 or v.length() > 11.:
		return false
	for i in range(1, 61):
		if not valid(Vector2i(a.lerp(b, i / 60.).round())):
			return false
	return true


# For equal responsibilities the reciprocal velocity obstacle consists of
# candidate velocities c for which 2*c - own_velocity lies inside the ordinary
# velocity obstacle of the other moving disc. Test its closest approach over
# a finite horizon. The two extra pixels keep grazing paths visually distinct.
func conflicts(offset, own_velocity, neighbor_velocity, candidate):
	var relative = 2. * candidate - own_velocity - neighbor_velocity
	var time = clampf(offset.dot(relative) / maxf(relative.length_squared(), .00001), 0., LOOK_AHEAD)
	return (offset - relative * time).length() < COURIER_DIAMETER + 2.


func avoid(i, desired):
	var offset = guards[1 - i] - guards[i]
	var own = velocity[i]
	var other = velocity[1 - i]
	if not conflicts(offset, own, other, desired):
		return desired
	# Both couriers evaluate the same previous state and choose the closest
	# safe velocity in a sampled speed disk. Break exact ties on the same hand.
	avoided += 1
	var best = Vector2.ZERO
	var error = INF
	for turn in 49:
		for sign_dir in [-1., 1.]:
			var direction = desired.normalized().rotated(turn * sign_dir * PI / 48.)
			for speed in [3.2, 2.8, 2.4, 1.6, .8, 0.]:
				var option = speed * direction
				var penalty = option.distance_squared_to(desired)
				if penalty < error - .00001 and not conflicts(offset, own, other, option):
					error = penalty
					best = option
	return best


func crowd_step(keys, manual):
	var next = []
	if id == 374 and manual:
		destinations[0] = (destinations[0] + Vector2(keys.x, keys.z) * 3.).clamp(Vector2(46, 80), Vector2(530, 238))
	if id == 375:
		if manual:
			leader += Vector2(keys.x, keys.z) * 2.6
			leader = leader.clamp(Vector2(30, 60), Vector2(538, 254))
		else:
			leader = Vector2(208 + frame * 1.87, 160 + 79 * sin(frame * .046 - .5))
		wake.append(leader)
		if wake.size() > 90:
			wake.remove_at(0)
	for i in guards.size():
		var p = guards[i]
		var v = Vector2.ZERO
		if id == 373:
			var tile = Vector2i(p.round())
			var next_tile = Vector2(field[tile]) if enabled else Vector2(goal)
			if enabled and tile != goal:
				# Reach each cell center before turning, avoiding clipped corners.
				var prev = Vector2(tile) - p
				if prev.length() > .01 and prev.dot(velocity[i]) > 0:
					next_tile = Vector2(tile)
			v = p.direction_to(next_tile) * minf(.069, p.distance_to(next_tile))
			if not valid(Vector2i((p + v).round())):
				v = Vector2.ZERO
		elif id == 374:
			var desired = (destinations[i] - p).limit_length(3.2)
			v = avoid(i, desired) if enabled else desired
		elif id == 375:
			var dir = p.direction_to(leader)
			if enabled:
				var align = Vector2.ZERO
				var center = Vector2.ZERO
				var space = Vector2.ZERO
				var count = 0
				for j in guards.size():
					var d = guards[j] - p
					if j != i and d.length() < 105:
						count += 1
						center += d
						align += velocity[j]
						space -= d.normalized() * maxf(0., 1. - d.length() / 49.)
				if count:
					dir += align.normalized() * .7 + center / (count * 160.) + space * 3.2
				dir -= p.direction_to(leader) * maxf(0., 1. - p.distance_to(leader) / 47.) * 2.
			v = velocity[i].lerp(dir.limit_length() * 3., .21)
		next.append(v)
	velocity = next
	for i in guards.size():
		guards[i] += velocity[i]
		if id == 374 and frame % 2 == 0:
			trails[i].append(guards[i])
			if trails[i].size() > 90:
				trails[i].remove_at(0)
	if id == 374:
		nearest = minf(nearest, guards[0].distance_to(guards[1]))


func new_run():
	rng.seed = SEEDS[second]
	score = 0
	if id == 537:
		make_rooms()
		person = Vector2(start)
	else:
		make_forest()
		actor.position = road[0]


func make_rooms():
	dims = Vector2i(21, 9)
	pitch = 26
	doors.clear()
	walls.clear()
	for x in dims.x:
		for y in dims.y:
			walls[Vector2i(x, y)] = true
	# Six non-overlapping room slots. Join each row, then bridge the two rows once.
	var centers = []
	var rooms = {}
	for i in 6:
		var w = rng.randi_range(3, 5) if enabled else 5
		var h = rng.randi_range(3, 4) if enabled else 3
		var x = (i % 3) * 7 + (rng.randi_range(0, 7 - w) if enabled else 1)
		var y = (i / 3) * 5 + (rng.randi_range(0, 4 - h) if enabled else 0)
		centers.append(Vector2i(x + w / 2, y + h / 2))
		for dx in w:
			for dy in h:
				var p = Vector2i(x + dx, y + dy)
				walls.erase(p)
				rooms[p] = i
	var bridge = rng.randi_range(0, 2) if enabled else 1
	for edge in [[0, 1], [1, 2], [3, 4], [4, 5], [bridge, bridge + 3]]:
		var a = centers[edge[0]]
		var b = centers[edge[1]]
		while a != b:
			var d = b - a
			var p = a + (Vector2i(signi(d.x), 0) if d.x else Vector2i(0, signi(d.y)))
			walls.erase(p)
			if rooms.has(a) != rooms.has(p):
				doors[a if rooms.has(a) else p] = true
			a = p
	start = centers[0]
	goal = centers[5]
	solve()


func make_forest():
	forest.clear()
	road.clear()
	for x in range(16, 565, 4):
		road.append(Vector2(x, 158 + sin(x * .016) * 34))
	if not enabled:
		for x in [54, 142, 230, 318, 406, 494]:
			for y in [82, 241]:
				forest.append([Vector2(x, y), 0])
	else:
		for i in 240:
			var p = Vector2(rng.randf_range(32, 544), rng.randf_range(66, 253))
			var ok = true
			for q in road:
				if p.distance_to(q) < 53.:
					ok = false
					break
			for obj in forest:
				if p.distance_to(obj[0]) < 47.:
					ok = false
					break
			if ok:
				forest.append([p, rng.randi_range(0, 3)])
			if forest.size() >= 22:
				break


func forest_step(keys, manual):
	if manual:
		var next = actor.position + Vector2(keys.x, keys.z).normalized() * 2.5
		for obj in forest:
			if next.distance_to(obj[0]) < 26.:
				return
		actor.position = next.clamp(Vector2(16, 50), Vector2(560, 264))
	else:
		var i = mini(road.size() - 1, int((frame - second * 90) * 1.77))
		actor.position = road[i]


func _draw():
	ink_rect(0, 0, 576, 324, BASE)
	if id in range(424, 435):
		draw_net()
	elif id == 546:
		draw_forest()
	elif id in [374, 375]:
		draw_crowd()
	else:
		draw_level()
		if id == 373:
			draw_field()
		elif id in [378, 381, 541]:
			draw_stealth()
		else:
			draw_path()


func draw_level():
	var depth = 0
	if id in [371, 372] and not settled.is_empty():
		depth = int(minf(1., frame / 60.) * settled[goal])
	for x in dims.x:
		for y in dims.y:
			var tile = Vector2i(x, y)
			var p = cell(tile)
			var corner = p - Vector2.ONE * pitch / 2.
			if walls.has(tile):
				block(p, pitch, Color("253d55") if id == 537 else Color("647e99"))
				continue
			var base = Color("29516a") if (x + y) % 2 else Color("254860")
			if id == 537:
				base = Color("497179")
			if sand(tile):
				base = Color("a16c3d")
			draw_rect(Rect2(corner + Vector2.ONE, Vector2.ONE * (pitch - 2)), base)
			if sand(tile):
				for dy in [-5, 5]:
					draw_line(p + Vector2(-8, dy), p + Vector2(6, dy - 2), Color("e7b666"), 3)
			if id in [371, 372] and settled.get(tile, 99999) <= depth:
				var ahead = settled[tile] >= depth - (0 if id == 372 else 4) and frame <= 60
				draw_rect(Rect2(corner + Vector2.ONE, Vector2.ONE * (pitch - 2)), Color(MINT, .38 if ahead else .18))
				if ahead:
					draw_rect(Rect2(corner + Vector2(2, 2), Vector2.ONE * (pitch - 4)), MINT, false, 3)
				else:
					draw_circle(p, 4, MINT)
			if doors.has(tile):
				ink_rect(p.x - 10, p.y - 11, 20, 21, INK)
				ink_rect(p.x - 7, p.y - 8, 14, 18, Color("bc7e44"))
				ink_rect(p.x - 7, p.y - 6, 14, 4, GOLD)
				ink_rect(p.x + 2, p.y, 4, 4, PAPER)
			if id in [378, 381, 541] and (id != 541 or enabled):
				if visible_from(guards[0], Vector2(tile)):
					draw_rect(Rect2(corner + Vector2.ONE, Vector2.ONE * (pitch - 2)), Color("db6c52"))
					draw_line(p - Vector2(8, 6), p + Vector2(7, 6), Color("ee9471"), 3)
			if id == 565 and tile.x == 7 and tile.y in [0, 6]:
				draw_rect(Rect2(corner + Vector2.ONE, Vector2.ONE * (pitch - 2)), MINT, false, 3)
				arrow(p - Vector2(10, 0), p + Vector2(10, 0), MINT)


func draw_path():
	var show = id not in [371, 372] or frame >= 60 or (id == 371 and not enabled)
	if show:
		for i in range(1, route.size()):
			var a = cell(route[i - 1])
			var b = cell(route[i])
			if a.distance_to(b) > pitch * 1.5:
				var prev = a
				for j in range(1, 25):
					var t = j / 24.
					var at = a.lerp(b, t) + Vector2.UP * 54 * sin(t * PI)
					if j % 2:
						draw_line(prev, at, GOLD, 4, true)
					prev = at
				hoop(a, 12, BLUE, 5)
				hoop(b, 12, MINT, 5)
			else:
				draw_line(a, b, INK, 7)
				draw_line(a, b, GOLD, 4)
	if id == 565:
		var mid = cell(Vector2i(7, 3))
		hoop(mid, 35, RED)
		bot(mid, RED, Vector2.LEFT, 1.23)
	if id == 376 and enabled:
		words("Jump", 288, 79, GOLD)
	prize(cell(goal), score)
	if jump_height > 0:
		draw_circle(actor.position, 10, INK)
	bot(actor.position + Vector2.UP * jump_height, GOLD, face, .85 if id == 537 else 1.1)
	if id == 371:
		strip("Gold ring    ·    goal", "Mint    ·    explored" if enabled else "Walk straight")
		if enabled:
			note("Searching" if not show else ("Ring reached" if score else "Following the route"), MINT)
		else:
			note("Blocked at the first wall" if frame >= 25 else "Moving right", RED if frame >= 25 else GOLD)
	elif id == 372:
		strip("Dijkstra’s algorithm", "Sand counts as 6" if enabled else "Each tile counts as 1", GOLD)
		var actual_cost = 0
		for p in route.slice(1):
			actual_cost += cost(p)
		if not show:
			note("Exploring by cost    ·    %d" % int(frame / 60. * effort), MINT)
		else:
			note("%d steps    ·    actual cost %d" % [route.size() - 1, actual_cost], GOLD)
	elif id == 376:
		strip("Route cost    %d" % effort, "In the air" if jump_height > 0 else ("Jump link" if enabled else "Walk only"))
		note("Ring reached" if score else ("Blue takeoff    ·    mint landing" if enabled else "Going around the wall"))
	elif id == 537:
		seed_strip()
		note("Doors in gold    ·    %d steps to exit" % (route.size() - 1))
	elif id == 565:
		strip("Red    ·    defender", "Two side openings" if enabled else "Center opening only")
		if enabled:
			note("Reached the ring" if score else "Taking the long way around", MINT)
		else:
			note("Stopped by the defender" if frame >= 36 else "Approaching the center", RED)


func draw_field():
	if enabled:
		for tile in field:
			if tile == goal:
				continue
			var p = cell(tile)
			var d = Vector2(field[tile] - tile)
			arrow(p - d * 12, p + d * 12, MINT, 4, 11)
	prize(cell(goal))
	var around = 0
	for i in guards.size():
		bot(cell(guards[i]), BLUE, velocity[i], 1.07)
		if guards[i].x >= 6.:
			around += 1
	strip("Six couriers", "One shared field" if enabled else "Straight to the ring")
	note("%d of 6 past the wall" % around)


func draw_crowd():
	if id == 374:
		for y in [84, 236]:
			draw_dashed_line(Vector2(0, y), Vector2(576, y), LINE, 4, 16)
		for i in 2:
			hoop(destinations[i], 23, BLUE if i == 0 else GOLD, 4)
		for i in 2:
			var tint = BLUE if i == 0 else GOLD
			if trails[i].size() > 1:
				draw_polyline(trails[i], Color(tint, .75), 5, true)
			if guards[0].distance_to(guards[1]) < 220.:
				hoop(guards[i], COURIER_DIAMETER * .5, tint, 2)
				var heading = velocity[i].normalized()
				if heading.length() > .1:
					arrow(guards[i] + 22 * heading, guards[i] + 48 * heading, tint)
			bot(guards[i], tint, velocity[i], 1.5)
		if guards[0].distance_to(guards[1]) < COURIER_DIAMETER:
			hoop(guards[0].lerp(guards[1], .5), 37, RED, 5)
		strip("Couriers    ·    39 px wide", "Reciprocal avoidance" if enabled else "Straight lines")
		var collide = nearest < COURIER_DIAMETER
		var status = "Overlap" if collide else "Clear"
		note("%s    ·    closest centers    %.1f px" % [status, nearest], RED if collide else MINT)
	else:
		for x in range(16, 576, 75):
			for y in range(60, 285, 61):
				draw_line(Vector2(x, y), Vector2(x + 19, y), SLATE, 3)
		if wake.size() > 1:
			draw_polyline(wake, Color(GOLD, .62), 4, true)
		for i in guards.size():
			var d = velocity[i].normalized()
			var pos = guards[i]
			var n = d.orthogonal()
			draw_colored_polygon(PackedVector2Array([pos + 15 * d, pos - 12 * d + 10 * n, pos - 12 * d - 10 * n]), BLUE)
			draw_circle(pos, 5, INK)
			if i < 3:
				arrow(pos + d * 18, pos + d * 42, MINT, 3, 9)
		diamond(leader, 19, INK)
		diamond(leader, 15, GOLD)
		diamond(leader, 6, PAPER)
		strip("Gold    ·    leader", "Mint    ·    three headings")
		note("Match direction and keep space" if enabled else "Chase the leader directly")


func draw_stealth():
	bot(cell(person), GOLD, face, 1.11)
	bot(cell(guards[0]), RED, Vector2.RIGHT, 1.1)
	if id == 378:
		bot(cell(guards[1]), BLUE, Vector2.LEFT, 1.1)
		words("Pip", cell(guards[0]).x, cell(guards[0]).y - 26)
		words("Kit", cell(guards[1]).x, cell(guards[1]).y - 26)
		strip("Pip    ·    writer", "Kit    ·    reader" if enabled else "Kit    ·    on patrol")
		if board.is_empty():
			note("No sighting yet")
		elif enabled:
			note("Pip records the spot    ·    Kit turns", MINT)
		else:
			note("Pip keeps the sighting    ·    Kit patrols", GOLD)
	elif id == 381:
		strip("Guard memory", "In sight" if spotted else "Out of sight", RED if spotted else MINT)
		if spotted:
			note("Tracking the courier", GOLD)
		elif not board.is_empty():
			note("Last sighting    ·    %d ticks left" % (100 - frame + board.tick), MINT)
		else:
			note("Memory expired" if enabled else "Tracking stopped")
	elif id == 541:
		strip("Guard on watch", "Detected" if spotted else "Hidden", RED if spotted else MINT)
		if enabled:
			words("Exposure", 132, 303, PAPER, 19)
			ink_rect(200, 294, 211, 20, LINE)
			ink_rect(200, 294, 211 * exposure, 20, GOLD)
			diamond(Vector2(444, 303), 15, GOLD if spotted else LINE)
			diamond(Vector2(444, 303), 7, PAPER if spotted else SLATE)
		else:
			note("Spotted by the guard" if spotted else "Passing behind cover")
	if id != 541 and not board.is_empty():
		hoop(cell(board.at), 18, MINT)
		diamond(cell(board.at) + Vector2(0, -23), 7, MINT)


func seed_strip():
	strip("Run %d of 2" % (second + 1), "Seed %d" % SEEDS[second] if enabled else "Fixed layout")


func draw_forest():
	ink_rect(0, 36, 576, 248, Color("205547"))
	for x in range(10, 566, 30):
		for y in range(54, 283, 29):
			var p = Vector2(x, y + int(sin(x + y) * 5))
			draw_line(p, p + Vector2(3, -5), Color("347b59"), 2)
	draw_polyline(road, Color("153e39"), 66, true)
	draw_polyline(road, Color("a26b3c"), 50, true)
	draw_polyline(road, Color("dcab64"), 40, true)
	for obj in forest:
		var p = obj[0]
		var kind = obj[1]
		draw_circle(p + Vector2(3, 7), 19, Color("143f36"))
		if kind == 3:
			for offset in [Vector2(8, -5), Vector2(-7, 1), Vector2(11, 7)]:
				draw_circle(p + offset, 10, LINE)
				draw_circle(p + offset - Vector2(1, 3), 8, MUTED)
		else:
			ink_rect(p.x - 5, p.y + 8, 10, 15, Color("855133"))
			var c = [Color("76c55e"), MINT, GOLD][kind]
			for offset in [Vector2(-8, 3), Vector2(8, 3), Vector2(0, -9)]:
				draw_circle(p + offset, 13, c.darkened(.4))
				draw_circle(p + offset - Vector2(2, 2), 11, c)
			draw_circle(p + Vector2(-5, -15), 4, c.lightened(.43))
	prize(road[road.size() - 5])
	bot(actor.position, GOLD, Vector2.RIGHT, 1.18)
	seed_strip()
	note("47 px apart or more    ·    road kept clear" if enabled else "The same two rows of trees")


func verify_implementation() -> bool:
	if id >= 424 and id <= 434:
		return verify_network()
	match id:
		374:
			# The same candidate velocity must be rejected on an approaching
			# course and accepted when the other courier is already behind.
			var v = Vector2(3.2, 0)
			var offset = Vector2(100, 0)
			return (
				conflicts(offset, v, -v, v) and not conflicts(-offset, v, -v, v)
				and (avoided > 0) == enabled and (nearest >= COURIER_DIAMETER) == enabled
				and guards[0].is_equal_approx(destinations[0])
				and guards[1].is_equal_approx(destinations[1])
			)
		371, 565:
			return (score == 1) == enabled
		372, 376, 537:
			return score == 1 and route.front() == start and route.back() == goal
		373:
			return (guards[0].x > 6.) == enabled
		375:
			return (guards[1].distance_to(guards[2]) > 25.) == enabled
		378:
			return not board.is_empty() and (guards[1].y > 4.) == enabled
		381:
			return board.is_empty() and (guards[0].x > 7.) == enabled
		541:
			return spotted and exposure > 0.
		546:
			return second == 1 and forest.size() >= 12 and road.size() > 0
	return false
