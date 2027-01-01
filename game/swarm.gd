extends "res://base.gd"
## Channel defense. The fleet, simulation, collision queries and payloads are local.
## All counters are taken from the work performed by this scene.

const NAVY := Color("122539")
const GOLD := Color("ffb83e")
const MINT := Color("39dfc6")
const CELL := 2.5
const RADIUS := .69
const SHELL := .17
const RANGE := 8.0
const DOCK := 5.65
const BATTLE := [335, 339, 347]

class Boat:
	var body: MeshInstance3D
	var home: Vector3
	var respawn := 0
	var last := -1
	var poses := 0
	var oars := []
	var in_packet := false
	var trail: Array[Vector3] = []


var ships: Array[Boat] = []
var shots: Array[MeshInstance3D] = []
var pool: Array[MeshInstance3D] = []
var buckets := {}
var visible_ships := []
var checks := 0
var pairs := 0
var spawned := 0
var fired := 0
var updates := 0
var transmitted := 0
var triangles := 0
var meshes := 0
var group: Node3D
var detailed: Node3D
var proxy: MeshInstance3D
var detail_triangles := 0
var proxy_triangles := 0
var selected: Boat
var contact := Vector3.ZERO
var gun
var overlay: Node2D
var tick_index := 0
var target_range := 0.0
var impacts := []
var shapes := {}
var painted
var pose_budget := 0
var queue_start := 1


func build(n, side, vp):
	super.build(n, side, vp)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 16.2
	aim(Vector3(0, 18, 8.5), Vector3(0, 0, 1.5))
	if id == 156:
		cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		cam.fov = 54
	box(Vector3(0, -.52, 0), Vector3(75, 1, 68), "226783")
	for i in range(-15, 16):
		box(Vector3(i * 1.1, .012, 6.34), Vector3(1.066, .19, 2.52), "b7794e")
		if i % 3 == 0:
			pipe(Vector3(i * 1.1, .18, 5.26), .15, .18, .52, "613e36")
			pipe(Vector3(i * 1.1, .44, 5.26), .15, .15, .05, "d9a678")
		if i % 4 == 0 and absi(i) > 8:
			crate(Vector3(i * 1.1, .11, 5.94), .96)
		for j in 4:
			box(Vector3(rng.randf_range(-16., 16.), 0, rng.randf_range(-9., 5.)),
				Vector3(rng.randf_range(.22, .74), .026, .065), "59a4ba")
	painted = material("ffffff")
	painted.vertex_color_use_as_albedo = true
	match id:
		139:
			_make_group()
			_formation(5, 1, 4.8, 0, 1.65, 1.66)
		156:
			_formation(13, 5, 3.4, 3.7, -10.7, 1.25)
		159:
			_boat(Vector3.ZERO, 1.7, "ffbd33")
			for x in [-10, -7, -4, 4, 7, 10]:
				for z in [-4, -1, 2]:
					_boat(Vector3(x, 0, z), 1.32, "df5c32")
		342:
			for z in [1.6, -3.85]:
				for x in [0, -10, 10]:
					_boat(Vector3(x, 0, z), 1.8, "ffbd33" if x == 0 else "ce5334")
		349:
			for z in [-.1, -4.7]:
				for x in [0, -8, 8]:
					_boat(Vector3(x, 0, z), 2.12, "f68436" if x == 0 else "c65036")
		365:
			_make_rowers()
		435:
			_formation(8, 4, 3.23, 2.55, -5., 1.22)
		_:
			_formation(10, 5, CELL, 1.99, -5.3, 1.)
	courier(Vector3(0, .13, DOCK))
	actor.rotation.y = PI * .5
	gun = pipe(Vector3(.84, .8, 0), .12, .2, 1.14, "223545", actor)
	gun.rotation_degrees.z = -90
	pipe(Vector3(1.34, .8, 0), .17, .17, .16, "ffc945", actor).rotation_degrees.z = -90
	overlay = Node2D.new()
	add_child(overlay)
	overlay.draw.connect(_draw_overlay)


# Assemble painted triangles into a single surface, including the simplified
# flotilla. Its 12 silhouettes share one transform, one mesh and one material.
func _part(st: SurfaceTool, shape: PrimitiveMesh, center: Vector3, tint: String):
	var color := Color(tint)
	for v in shape.get_faces():
		st.set_color(color)
		st.add_vertex(center + v)


func _hull(st: SurfaceTool, p: Vector3, tint: String, simple: bool):
	var hull := CylinderMesh.new()
	hull.radial_segments = 6 if simple else 16
	hull.height = .45
	hull.top_radius = RADIUS
	hull.bottom_radius = .42
	_part(st, hull, p + Vector3.UP * .26, tint)
	var cabin := BoxMesh.new()
	cabin.size = Vector3(.66, .29, .53)
	if not simple:
		var deck := CylinderMesh.new()
		deck.height = .14
		deck.top_radius = .52
		deck.bottom_radius = .54
		deck.radial_segments = 12
		_part(st, deck, p + Vector3.UP * .53, "fff0c4")
		var light := SphereMesh.new()
		light.radius = .115
		light.height = .23
		light.radial_segments = 8
		light.rings = 4
		_part(st, light, p + Vector3(0, .97, -.08), "ffe057")
	_part(st, cabin, p + Vector3(0, .74 if not simple else .61, -.08), "182b42")


func _boat_shape(tint: String):
	if not shapes.has(tint):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		_hull(st, Vector3.ZERO, tint, false)
		st.generate_normals()
		shapes[tint] = st.commit()
	return shapes[tint]


func _boat(p: Vector3, size: float, tint: String):
	var boat := Boat.new()
	boat.home = p
	boat.body = mesh(_boat_shape(tint), p, painted)
	boat.body.scale = Vector3.ONE * size
	ships.append(boat)
	return boat


func _formation(cols, rows, dx, dz, z0, size):
	for row in rows:
		for col in cols:
			var p = Vector3((col - (cols - 1) * .5) * dx, 0, z0 + row * dz)
			_boat(p, size, "ef6732" if (col + row) % 3 else "ffbd33")


func _make_group():
	group = joint(Vector3.ZERO)
	detailed = joint(Vector3.ZERO, group)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for row in 2:
		for col in 6:
			var p := Vector3((col - 2.5) * 2.6, 0, (row - .5) * 2.12)
			var tint := "ef6732" if (col + row) % 3 else "ffbd33"
			var ship = mesh(_boat_shape(tint), p, painted, detailed)
			detail_triangles += ship.mesh.get_faces().size() / 3
			_hull(st, p, tint, true)
	st.generate_normals()
	proxy = mesh(st.commit(), Vector3.ZERO, painted, group)
	proxy_triangles = proxy.mesh.get_faces().size() / 3
	group.scale = Vector3.ONE * 1.29


func _move_group():
	var phase := clock * TAU / 2.25
	group.position = Vector3(2.15 * sin(phase), 0, -3.05 - 1.1 * cos(phase))
	# Select one level for the whole formation using its center at sea level.
	var distant = group.position.distance_to(actor.position) > 8.9
	proxy.visible = enabled and distant
	detailed.visible = not proxy.visible
	meshes = 1 if proxy.visible else detailed.get_child_count()
	triangles = proxy_triangles if proxy.visible else detail_triangles


func _make_rowers():
	for row in 3:
		for col in 4:
			var p := Vector3((col - 1.5) * 6.45, 0, row * 3.5 - 4.72)
			var boat = _boat(p, 1.3, "ffbd33" if ships.is_empty() else "c5533b")
			for s in [-1, 1]:
				for z in [-.34, .0, .34]:
					var pivot = joint(Vector3(.35 * s, .46, z), boat.body)
					box(Vector3(.68 * s, 0, 0), Vector3(1.36, .065, .08), "d0a979", pivot)
					box(Vector3(1.38 * s, 0, 0), Vector3(.56, .09, .2), "fff0c4", pivot)
					boat.oars.append(pivot)
	# Measure three actual rigs in batches so a coarse timer still distinguishes
	# small pose costs. Use the median as this machine's per-tick allocation.
	var trials := []
	for sample in 7:
		var start := Time.get_ticks_usec()
		for k in 12:
			for i in 3:
				_pose(ships[i], k * .25)
		trials.append(Time.get_ticks_usec() - start)
	trials.sort()
	pose_budget = maxi(1, roundi(trials[3] / 12.))
	for boat in ships:
		_pose(boat, boat.home.x)


func _pose(boat: Boat, phase: float):
	for oar in boat.oars:
		var cycle = phase + oar.position.z * .3
		var s = signf(oar.position.x)
		oar.rotation = Vector3(0, s * sin(cycle) * .65, s * cos(cycle) * .2)


func _animate():
	# Give the gold boat first claim each tick. Resume the other boats in
	# round-robin order so a busy frame cannot always penalize the last boat.
	var start := Time.get_ticks_usec()
	for k in ships.size():
		var boat = ships[0 if k == 0 else queue_start]
		_pose(boat, clock * 9. + boat.home.x)
		boat.last = tick_index
		boat.poses += 1
		updates += 1
		if k > 0:
			queue_start = 1 + queue_start % (ships.size() - 1)
		if enabled and Time.get_ticks_usec() - start >= pose_budget:
			break


func _fire():
	var shot: MeshInstance3D
	if active([335]) and not pool.is_empty():
		shot = pool.pop_back()
		shot.visible = true
	else:
		shot = ball(Vector3.ZERO, SHELL, material("ffdf69", .32, 0., 1.), null, 8)
		spawned += 1
	shot.position = actor.position + Vector3(0, .8, -1.42)
	shots.append(shot)
	fired += 1


func _remove_shot(shot):
	shots.erase(shot)
	if active([335]):
		shot.visible = false
		pool.append(shot)
	else:
		shot.free()


func _cell(p: Vector3):
	return Vector2i(floori(p.x / CELL), floori(p.z / CELL))


func _battle(keys, manual):
	if tick_index % 6 == 0 and (not manual or keys.jump):
		_fire()
	for shot in shots.duplicate():
		shot.position.z -= .25
		var candidates = ships
		if active([339]):
			candidates = []
			var key = _cell(shot.position)
			for x in range(key.x - 1, key.x + 2):
				for z in range(key.y - 1, key.y + 2):
					candidates.append_array(buckets.get(Vector2i(x, z), []))
		var hit := false
		for boat in candidates:
			if not boat.body.visible:
				continue
			pairs += 1
			var delta = shot.position - boat.body.position
			# Broad phase: overlap of two axis-aligned boxes. The narrow
			# phase tests the actual gameplay circles, including the corners.
			if active([347]) and (absf(delta.x) > RADIUS + SHELL or absf(delta.z) > RADIUS + SHELL):
				continue
			checks += 1
			if Vector2(delta.x, delta.z).length_squared() <= (RADIUS + SHELL) ** 2:
				boat.body.visible = false
				boat.respawn = tick_index + 46
				score += 1
				impacts.append([shot.position, tick_index])
				hit = true
				break
		if hit or shot.position.z < -8.:
			_remove_shot(shot)
	while impacts and impacts.front()[1] < tick_index - 12:
		impacts.pop_front()


func _raycast():
	var source := actor.position + Vector3(0, .8, -1.42)
	var best := 20.
	selected = null
	for boat in ships:
		var radius := RADIUS * boat.body.scale.x
		var dx := boat.body.position.x - source.x
		if absf(dx) > radius:
			continue
		var t := source.z - boat.body.position.z - sqrt(radius * radius - dx * dx)
		if t >= 0 and t < best:
			best = t
			selected = boat
	contact = source + Vector3.FORWARD * best


func _in_view(planes: Array, p: Vector3):
	# A conservative sphere bounds the hull and cabin. Godot can still
	# cull meshes or shadows independently of this application-side check.
	for plane in planes:
		if plane.distance_to(p + Vector3.UP * .65) > 1.1:
			return false
	return true


func _move(boat: Boat):
	var p := boat.home
	match id:
		159:
			if boat == ships[0]:
				p.z = -1.65 - 3.45 * cos(clock * TAU / 2.25)
				p.x = actor.position.x
				boat.body.position = p
				return
		342:
			var far := p.distance_to(actor.position) > RANGE
			if enabled and far and tick_index % 8 != 0:
				return
			p.x += (5.85 if p.x == 0 else 1.) * sin(clock * 2.65)
			boat.last = tick_index
			boat.poses += 1
			updates += 1
			boat.trail.append(p)
			if boat.trail.size() > 22:
				boat.trail.pop_front()
			boat.body.position = p
			return
		349:
			p.x += (3.35 if p.x == 0 else 1.2) * sin(clock * 2.6)
			boat.body.position = p
			return
		365:
			boat.body.position = p + Vector3(.28 * cos(clock * 2.), 0, .32 * sin(clock * 2.))
			return
	boat.body.position = p + Vector3(sin(clock * 2.6 + p.z) * .91, sin(clock * 4. + p.x) * .06, cos(clock * 2.) * .25)
	boat.body.rotation.z = sin(clock * 3. + p.z) * .11


func tick(f, keys, manual):
	tick_index = f
	clock = f / 60.
	var x = 5.3 * sin(clock * 1.34)
	if id == 349:
		x = 3.35 * sin(clock * 2.6) + .58 * sin(clock * 4.2)
	elif id in [139, 159, 342, 365]:
		x = 0.
	if manual:
		x = clampf(actor.position.x + keys.x * .095, -9., 9.)
	actor.position.x = x
	stride(clock * 9., minf(1., absf(x)))
	if id == 139:
		_move_group()
	if id == 156:
		aim(Vector3(x, 11, 10), Vector3(x, 0, 1.7))
	var planes = cam.get_frustum() if id == 156 else []
	buckets.clear()
	visible_ships.clear()
	updates = 0
	transmitted = 0
	for boat in ships:
		_move(boat)
		var obj := boat.body
		var p := obj.position
		var dist := Vector2(p.x - actor.position.x, p.z - DOCK).length()
		obj.visible = boat.respawn <= f
		if active([159]):
			obj.visible = dist <= RANGE
		if active([156]):
			obj.visible = _in_view(planes, p)
		if not obj.visible:
			continue
		visible_ships.append(obj)
		if active([339]):
			var cell = _cell(p)
			if not buckets.has(cell):
				buckets[cell] = []
			buckets[cell].append(boat)
		if id == 435:
			boat.in_packet = not enabled or dist <= RANGE
			if boat.in_packet:
				var packet = PackedFloat32Array([p.x, p.y, p.z, obj.rotation.z]).to_byte_array()
				transmitted += packet.size()
	if id == 159:
		target_range = DOCK - ships[0].body.position.z
	if id in BATTLE:
		_battle(keys, manual)
	if active([349]):
		_raycast()
	if id == 365:
		_animate()
	overlay.queue_redraw()


func _screen(p: Vector3) -> Vector2:
	return cam.unproject_position(p)


func _footer(fields: Array):
	overlay.draw_rect(Rect2(0, 266, 576, 58), NAVY)
	var width := 576. / fields.size()
	var ink = MINT if enabled else GOLD
	var font := ThemeDB.fallback_font
	for i in fields.size():
		var value = str(fields[i][0])
		var caption = fields[i][1]
		var size := 31
		var vwidth := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var cwidth := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		while size > 21 and vwidth + cwidth + 23 > width:
			size -= 1
			vwidth = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var x = (i + .5) * width - (vwidth + 9 + cwidth) * .5
		if i > 0:
			overlay.draw_line(Vector2(i * width, 278), Vector2(i * width, 312), Color("46627b"), 2)
		overlay.draw_string(font, Vector2(x, 305), value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)
		overlay.draw_string(font, Vector2(x + vwidth + 9, 302), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)


func _box(p: Vector3, radius: float, color: Color, fill := false):
	var a := _screen(p - Vector3(radius, 0, radius))
	var b := _screen(p + Vector3(radius, 0, radius))
	overlay.draw_rect(Rect2(a, b - a), color, fill, -1. if fill else 2.)


func _wedge():
	# Intersect the camera's four real corner rays with the water. Dots show
	# the actual admission decision for each boat, including those off-screen.
	var center := Vector2(112, 88)
	var corners := PackedVector2Array()
	overlay.draw_rect(Rect2(8, 8, 208, 130), Color("122539f7"))
	overlay.draw_string(ThemeDB.fallback_font, Vector2(8, 32), "From above", HORIZONTAL_ALIGNMENT_CENTER, 208, 18)
	for uv in [Vector2.ZERO, Vector2(576, 0), Vector2(576, 324), Vector2(0, 324)]:
		var ray = cam.project_ray_normal(uv)
		var p = cam.position - ray * cam.position.y / ray.y
		corners.append(center + Vector2(p.x, p.z) * 3.38)
	overlay.draw_colored_polygon(corners, Color("2c5a72"))
	corners.append(corners[0])
	overlay.draw_polyline(corners, Color.WHITE, 1.5, true)
	for boat in ships:
		var p = boat.body.position
		var xy = center + Vector2(p.x, p.z) * 3.38
		if boat.body.visible:
			overlay.draw_circle(xy, 3.6, MINT if enabled else GOLD, true, -1, true)
		else:
			overlay.draw_circle(xy, 2.7, Color("8f9fa9"), false, 1.3, true)
	var tip := center + Vector2(cam.position.x, cam.position.z) * 3.38
	overlay.draw_colored_polygon(PackedVector2Array([tip + Vector2(-5, 4), tip + Vector2(5, 4), tip + Vector2(0, -5)]), Color.WHITE)


func _range_arc():
	var points := PackedVector2Array()
	for i in 65:
		var angle = PI * i / 64.
		points.append(_screen(Vector3(actor.position.x + RANGE * cos(angle), 0, DOCK - RANGE * sin(angle))))
	overlay.draw_polyline(points, NAVY, 6., true)
	overlay.draw_polyline(points, Color.WHITE, 2.5, true)


func _grid():
	if shots.is_empty():
		return
	var focus = shots[0]
	for shot in shots:
		if _screen(shot.position).y > 17:
			focus = shot
			break
	var pos := _screen(focus.position)
	if enabled:
		_grid_cells(_cell(focus.position), focus.position.y)
	# Draw above the translucent grid and distinguish the live shot from gold impact rings.
	var marker := PackedVector2Array()
	for tip in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		marker.append(pos + tip * 11.)
	overlay.draw_polyline(marker, NAVY, 6., true)
	overlay.draw_polyline(marker, Color.WHITE, 3., true)


func _grid_cells(cell: Vector2i, height: float):
	for x in range(cell.x - 1, cell.x + 2):
		for z in range(cell.y - 1, cell.y + 2):
			var p = Vector3((x + .5) * CELL, height, (z + .5) * CELL)
			var central = Vector2i(x, z) == cell
			var c = GOLD if central else MINT
			_box(p, CELL * .5, Color(c, .31 if central else .11), true)
			_box(p, CELL * .5, c)


func _show_boxes():
	for boat in ships:
		if not boat.body.visible:
			continue
		var p = boat.body.position
		p.y = .51
		_box(p, RADIUS, Color("a5ebf7a0"))
	for shot in shots:
		_box(shot.position, SHELL, GOLD)


func _pulse():
	for index in [0, 3]:
		var boat = ships[index]
		for i in boat.trail.size():
			var pos := _screen(boat.trail[i])
			overlay.draw_circle(pos, 3., Color(Color.WHITE, .75 * (i + 1) / boat.trail.size()))
		var age = tick_index - boat.last
		var p := _screen(boat.body.position + Vector3.UP * .86)
		overlay.draw_circle(p, 32 + 1.5 * age, Color(MINT, 1. - age / 8.), false, 4., true)
		overlay.draw_circle(p + Vector2(0, -36), 7., NAVY, true, -1., true)
		if age == 0:
			overlay.draw_circle(p + Vector2(0, -36), 5., MINT, true, -1., true)


func _aim_line():
	var p := _screen(actor.position + Vector3(0, .8, -1.42))
	var end := _screen(contact)
	overlay.draw_line(p, end, NAVY, 10., true)
	overlay.draw_line(p, end, MINT, 5., true)
	if selected:
		var edge := PackedVector2Array()
		for i in 65:
			var angle = TAU * i / 64.
			var v = selected.body.position + Vector3(cos(angle), 0, sin(angle)) * RADIUS * selected.body.scale.x
			v.y = contact.y
			edge.append(_screen(v))
		overlay.draw_polyline(edge, MINT, 3.5, true)
		overlay.draw_circle(end, 7., NAVY, true, -1., true)
		overlay.draw_circle(end, 4.5, Color.WHITE, true, -1., true)


func _draw_overlay():
	for impact in impacts:
		var age = (tick_index - impact[1]) / 13.
		overlay.draw_circle(_screen(impact[0]), 7. + 19. * age, Color(GOLD, 1. - age), false, 4., true)
	match id:
		139:
			var center := _screen(group.position + Vector3.UP * .68)
			for x in [-1, 1]:
				for y in [-1, 1]:
					var p = center + Vector2(199 * x, 47 * y)
					overlay.draw_line(p, p - Vector2(22 * x, 0), Color.WHITE, 3.)
					overlay.draw_line(p, p - Vector2(0, 16 * y), Color.WHITE, 3.)
			_footer([[meshes, "group meshes" if meshes > 1 else "group mesh"], [triangles, "triangles"]])
		156:
			_wedge()
			_footer([["%d / %d" % [visible_ships.size(), ships.size()], "boats submitted by the game"]])
		159:
			_range_arc()
			var p := _screen(ships[0].body.position) - Vector2(0, 26)
			overlay.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-9, -11), p + Vector2(9, -11)]), GOLD)
			_footer([["%.1f m" % target_range, "range"], ["8 m", "cutoff" if enabled else "mark"], [visible_ships.size(), "boats"]])
		335:
			_footer([[fired, "shots fired"], [spawned, "nodes created"]])
			if fired:
				overlay.draw_rect(Rect2(307, 314, 250, 4), Color("38536c"))
				overlay.draw_rect(Rect2(307, 314, 250. * spawned / fired, 4), MINT if enabled else GOLD)
		339:
			_grid()
			_footer([[checks, "distance tests"], [score, "hits"]])
		342:
			_pulse()
			_footer([[ships[0].poses, "near updates"], [ships[3].poses, "far updates"]])
		347:
			if enabled:
				_show_boxes()
			_footer([[pairs, "pairs"], [checks, "exact tests"], [score, "hits"]])
		349:
			if enabled:
				_aim_line()
			if selected:
				var distance = actor.position.z - 1.42 - contact.z
				_footer([["%.2f m" % distance, "to the first hull"]])
			else:
				_footer([["No", "target marked"]])
		365:
			for boat in ships:
				var p := _screen(boat.body.position + Vector3.UP * .52)
				var priority := boat == ships[0]
				var ink = GOLD if priority else MINT
				if boat.last == tick_index:
					overlay.draw_circle(p, 22., ink, false, 3., true)
				if priority:
					overlay.draw_circle(p, 26., GOLD, false, 2., true)
			_footer([[updates, "poses this tick"], [str(pose_budget) + " µs" if enabled else "No", "budget"]])
		435:
			_range_arc()
			for boat in ships:
				var p := _screen(boat.body.position + Vector3.UP * .62)
				if boat.in_packet:
					overlay.draw_circle(p, 20., MINT, false, 2.5, true)
				else:
					overlay.draw_circle(p, 19., Color("122539bc"), true, -1, true)
					overlay.draw_line(p - Vector2(9, -9), p + Vector2(9, -9), GOLD, 3., true)
			_footer([[transmitted, "bytes per snapshot"], [transmitted / 16, "boats sent"]])
