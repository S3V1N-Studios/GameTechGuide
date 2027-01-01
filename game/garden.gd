extends "res://base.gd"
## Hillside delivery route. Modular houses, paths and a procedurally built gate.
var curve = Curve3D.new()
var stats
var rng_two = RandomNumberGenerator.new()
var progress = 0.
var scenery = []
var tree_count = 0


func module(p, tint, details):
	var building = joint(p)
	box(Vector3(0, .83, 0), Vector3(2.5, 1.66, 2.12), tint, building)
	if details:
		for d in [-1, 1]:
			box(Vector3(d * .64, 1.91, 0), Vector3(1.65, .19, 2.47), "ae4939", building).rotation.z = (
				-.53 * d
			)
			box(Vector3(d * .76, .92, 1.08), Vector3(.5, .64, .1), "ffe0a0", building)
		box(Vector3(0, .62, 1.09), Vector3(.63, 1.24, .13), "285860", building)
		box(Vector3(.78, 2.25, -.42), Vector3(.26, .83, .33), "603746", building)
	return building


func gate_house():
	if id == 474:
		if not enabled:
			pipe(Vector3(0, .92, -4.), 1.18, 1.42, 1.84, "f3d493")
			pipe(Vector3(0, 2.61, -4.), .12, 1.58, 1.72, "cc4c2a")
		else:
			for x in range(-6, 7):
				for y in range(-6, 7):
					var r = sqrt(x * x + y * y)
					if r <= 5.3:
						box(Vector3(x * .25, .92, y * .25 - 4.), Vector3(.25, 1.84, .25), "f3d493")
					if r <= 6.4:
						var h = 1.84 + (.25 * floor(7. - r))
						box(Vector3(x * .25, h, y * .25 - 4.), Vector3(.25, .25, .25), "cc4c2a")
		box(Vector3(0, .71, -2.62), Vector3(.76, 1.42, .15), "28434e")
		return
	if id in [154, 155, 548]:
		var kit = module(Vector3(0, 0, -5.4), "ffc36e", id == 548 or enabled)
		if id == 548 and not enabled:
			return
		for d in [-1, 1]:
			var same = kit.duplicate()
			add_child(same)
			same.position.x = 3.1 * d
			same.rotation.y = d * -.3
	else:
		module(Vector3(0, 0, -5.4), "f2bf76", true)


func tree(p, s, seed_value):
	var t = joint(p)
	pipe(Vector3(0, .7, 0), .125, .21, 1.4, "69412d", t)
	for j in 2:
		pipe(
			Vector3(0, 1.46 + .55 * j, 0),
			.0,
			.83 - .16 * j,
			1.9,
			"156561" if seed_value < .5 else "4a8952",
			t,
			7
		)
	t.scale = Vector3.ONE * s
	scenery.append(t)
	tree_count += 1


func build(n, side, vp):
	super.build(n, side, vp)
	gate_house()
	sun.rotation_degrees = Vector3(-52, -22, 0)
	env.fog_enabled = true
	env.fog_density = .014
	box(Vector3(0, -.32, 0), Vector3(32, .64, 27), "8cb85b")
	var landscaped = id != 547 or enabled
	for i in range(-7, 8):
		pipe(
			Vector3(3.3 * i, 0, -13 + rng.randf_range(-1, 1)),
			.0,
			4.66,
			rng.randf_range(6, 13),
			"416977",
			null,
			7
		)
	if landscaped:
		for j in [-1, 1]:
			for i in 20:
				var p = Vector3(rng.randf_range(4.82, 8.02) * j, 0, rng.randf_range(-8.3, 5.47))
				tree(p, rng.randf_range(.78, 1.51), rng.randf())
	if id == 384:
		for k in 2:
			rng_two.seed = 43 if enabled else 43 + k
			for j in 6:
				var choice = rng_two.randi_range(0, 2)
				var p = Vector3((-1. if k == 0 else 1.) * 2.7, .0, j * 1.32 - 3.58)
				if choice == 0:
					crate(p, .78)
				elif choice == 1:
					tree(p, .71, .41)
				else:
					ball(p + Vector3.UP * .31, .48, "82949a", null, 7)
	if id == 563:
		for i in 5:
			var h = .36 * (i + 1) if enabled else .03
			box(Vector3(.0, h * .5, 1.2 - i), Vector3(3., h, 1.), "d89d62")
	if id == 550 and enabled:
		curve.add_point(Vector3(0, 0, 5.), Vector3.ZERO, Vector3(-5., 0, -3.))
		curve.add_point(Vector3(0, 0, -4.), Vector3(5., 0, 3.), Vector3.ZERO)
	else:
		for p in [Vector3(0, 0, 5.), Vector3(-1.51, 0, 2.), Vector3(1.49, 0, -1.), Vector3(0, 0, -4.)]:
			curve.add_point(p)
	var count = 80
	for i in count:
		var a = curve.sample_baked(i * curve.get_baked_length() / count)
		var b = curve.sample_baked((i + 1) * curve.get_baked_length() / count)
		if id != 551 or enabled:
			var road = box((a + b) * .5, Vector3(1.7, .027, a.distance_to(b) + .07), "d6ae76")
			road.rotation.y = atan2(b.x - a.x, b.z - a.z)
			if i % 3 == 0:
				box(Vector3(.84, .055, 0), Vector3(.14, .12, .42), "ecd8aa", road)
				box(Vector3(-.84, .055, 0), Vector3(.14, .12, .42), "ecd8aa", road)
	courier(Vector3(0, .031, 4.51))
	for i in [15, 43, 68]:
		ring(curve.sample_baked(i / 80. * curve.get_baked_length()) + Vector3.UP * .93)
	stats = label("", Vector2(15, 282), 17)


func tick(f, keys, manual):
	clock = f / 60.
	if manual:
		progress = clamp(progress - keys.z * .007, 0., 1.)
	else:
		progress = clamp(f / 158., 0., 1.)
	var length = curve.get_baked_length()
	var point = curve.sample_baked(progress * length)
	var tangent = curve.sample_baked(min(length, progress * length + .09)) - point
	actor.position = point + Vector3.UP * .035
	if active([563]):
		actor.position.y += .36 * clamp(floor((1.7 - point.z) + 1.), 0., 5.)
	actor.rotation.y = atan2(-tangent.z, tangent.x)
	stride(clock * 13.)
	collect()
	aim(Vector3(4.12, 7.48, 10.9), Vector3(0, .51, -.69))
	if id == 384:
		stats.text = "ROW SEEDS     43 + 43" if enabled else "ROW SEEDS     43 + 44"
	if id == 547:
		stats.text = "TREES     %d" % tree_count
