extends "res://base.gd"
## Defend the channel. These counters come from the live object lists and queries.
var ships = []
var shots = []
var pool = []
var buckets = {}
var visible_ships = []
var checks = 0
var spawned = 0
var updates = 0
var transmitted = 0
var frame_checks = 0
var stats
var gun
var cursor
var start = Vector3(-2, 0, 5)


func build(n, side, vp):
	super.build(n, side, vp)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 15.3
	aim(Vector3(0, 16, 7.), Vector3.ZERO)
	box(Vector3(0, -.53, 0), Vector3(58, 1, 48), "276c87")
	for i in range(-14, 15):
		box(Vector3(i * 1.1, .012, 6.35), Vector3(1.06, .19, 2.44), "ae7046")
		if i % 2 == 0:
			pipe(Vector3(i * 1.1, .25, 7.4), .12, .17, .78, "714537")
		if i % 3 == 0:
			crate(Vector3(i * 1.09, .12, 6.54), .86)
		for k in 3:
			box(
				Vector3(rng.randf_range(-13., 13.), 0, rng.randf_range(-8., 4.)),
				Vector3(.51, .026, .07),
				"81cacf"
			)
	for k in 96:
		var x = (k % 16 - 7.5) * 1.97
		var z = -(k / 16) * 2.4 + 1.9
		var hull = joint(Vector3(x, 0, z))
		var tint = "cf6230" if k % 3 else "edb235"
		var low = active([139]) and z < -2.5
		if low:
			pipe(Vector3(0, .4, 0), .28, .61, .81, tint, hull, 5)
		else:
			pipe(Vector3(0, .27, 0), .61, .38, .44, tint, hull, 9)
			pipe(Vector3(0, .56, 0), .29, .4, .18, "f4dcc2", hull, 9)
			box(Vector3(0, .79, 0), Vector3(.53, .37, .42), "293349", hull)
			ball(Vector3(0, .85, .22), .125, "ffc34e", hull, 7)
		ships.append([hull, hull.position, 0])
	courier(start)
	gun = pipe(Vector3.ZERO, .09, .16, 1.1, "37475a", actor)
	gun.rotation_degrees.z = -90
	gun.position = Vector3(.66, .83, .23)
	var t = TorusMesh.new()
	t.inner_radius = .55
	t.outer_radius = .63
	cursor = mesh(t, Vector3.ZERO, material("fff362", .41, 0., 1.2))
	cursor.visible = false
	stats = label("", Vector2(15, 273), 18)
	hud.visible = true


func fire():
	var shot
	if active([335]) and pool.size():
		shot = pool.pop_back()
		shot.visible = true
	else:
		shot = ball(Vector3.ZERO, .165, material("ffdf69", .32, 0., 1.), null, 8)
		spawned += 1
	shot.position = actor.position + Vector3(0, .77, -.55)
	shots.append(shot)


func remove_shot(shot):
	shots.erase(shot)
	if active([335]):
		shot.visible = false
		pool.append(shot)
	else:
		shot.free()


func tick(f, keys, manual):
	clock = f / 60.
	actor.position = (
		Vector3(5.3 * sin(clock * 1.34), .13, 5.65)
		if not manual
		else actor.position + Vector3(keys.x, 0, 0) * .082
	)
	actor.position.x = clamp(actor.position.x, -9., 9.)
	actor.rotation.y = PI * .5
	stride(clock * 9.)
	if f % 6 == 0 and (not manual or keys.jump):
		fire()
	buckets.clear()
	visible_ships.clear()
	updates = 0
	transmitted = 0
	var best = INF
	var selected
	for u in ships:
		var obj = u[0]
		var dist = u[1].distance_to(actor.position)
		var asleep = active([342, 365]) and dist > 8. and f % 8 != 0
		if not asleep:
			obj.position = (
				u[1]
				+ Vector3(
					sin(clock * 2.6 + u[1].z) * .92, sin(clock * 4. + u[1].x) * .1, cos(clock * 2.) * .31
				)
			)
			obj.rotation.z = sin(clock * 3. + u[1].z) * .125
			updates += 1
		obj.visible = u[2] <= f
		if active([159]):
			obj.visible = obj.visible and dist < 10.
		if active([156]):
			# Orthographic bounds padded by the hull radius.
			obj.visible = obj.visible and abs(obj.position.x) < 14.35 and obj.position.z > -9.3
		if not obj.visible:
			continue
		visible_ships.append(obj)
		var cell = floori(obj.position.x / 2.)
		if not buckets.has(cell):
			buckets[cell] = []
		buckets[cell].append(u)
		if not active([435]) or dist < 9.:
			var packet = (
				PackedFloat32Array([obj.position.x, obj.position.y, obj.position.z, obj.rotation.z])
				. to_byte_array()
			)
			transmitted += packet.size()
		var dx = abs(obj.position.x - actor.position.x)
		if dx < .55:
			# Ray-circle intersection in the horizontal gameplay plane.
			var ray_hit = actor.position.z - obj.position.z - sqrt(.55 * .55 - dx * dx)
			if ray_hit >= 0. and ray_hit < best:
				best = ray_hit
				selected = obj
	if active([349]) and selected:
		cursor.visible = true
		cursor.position = selected.position + Vector3.UP * .06
		gun.scale.y = best
		gun.position.x = best * .5
	elif id == 349:
		cursor.visible = false
		gun.scale.y = 1.
		gun.position.x = .66
	frame_checks = 0
	for shot in shots.duplicate():
		shot.position.z -= .25
		var candidates = ships
		if active([339, 347]):
			candidates = []
			var key = floori(shot.position.x / 2.)
			for index in range(key - 1, key + 2):
				candidates.append_array(buckets.get(index, []))
		for u in candidates:
			if not u[0].visible:
				continue
			frame_checks += 1
			var pos = u[0].position
			if Vector2(shot.position.x - pos.x, shot.position.z - pos.z).length() < .69:
				u[0].visible = false
				u[2] = f + 46
				score += 1
				remove_shot(shot)
				break
		if is_instance_valid(shot) and shot.visible and shot.position.z < -12.:
			remove_shot(shot)
	checks += frame_checks
	hud.text = "HITS    %02d" % score
	match id:
		335:
			stats.text = "PROJECTILE NODES CREATED    %d" % spawned
		339, 347:
			stats.text = "DISTANCE TESTS    %d" % checks
		342, 365:
			stats.text = "POSE UPDATES THIS TICK    %d" % updates
		435:
			stats.text = "SNAPSHOT PAYLOAD    %d bytes" % transmitted
		139:
			stats.text = (
				"VISIBLE PRIMITIVES    %d"
				% viewport.get_render_info(
					Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME
				)
			)
		156, 159:
			stats.text = "HULLS SUBMITTED    %d" % visible_ships.size()
		349:
			stats.text = "TARGET LOCK" if cursor.visible else "FIRING"
