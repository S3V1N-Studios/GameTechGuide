extends "res://base.gd"
## A small fixed-step delivery platformer. World coordinates are metres.
const DT = 1.0 / 60
const JUMP = 8.5
const SPEED = 5.2
const GRAVITY = 23.
var vx = 0.
var vy = 0.
var on_floor = false
var last_ground = -999
var request = -999
var pressed = -999
var held = false
var jumps = 0
var follow = 0.
var freeze = 0
var hit = -999
var landed = -999
var target
var fragments = []
var ghosts = []
var trail = []
var cue
var flash
var info
var shield
var hp = 4
var last_hurt = -999
var blocker
var gate
var plank
var puck
var velocity = Vector3.ZERO
var previous = Vector3.ZERO
var phase = 0.
var stopping = false
var delay = []
var gap = false
var early = false
var impact = false
var jump_test = false
var floor_y = 0.
var body_test = false
var pickup = false
var particles


func platform(a, b, y):
	var p = (a + b) * .5
	box(Vector3(p, y - 2.16, 0), Vector3(b - a, 4, 2.7), "604349")
	box(Vector3(p, y - .15, 0), Vector3(b - a, .3, 2.8), "e49c56")
	for k in range(ceil(a), floor(b)):
		box(Vector3(k + .5, y - .22, 1.41), Vector3(.04, .24, .055), "89513c")
		if k % 2 == 0:
			box(Vector3(k + .5, y - 1.44, 1.39), Vector3(.21, 2.45, .21), "8a5741")
			box(Vector3(k + .5, y - .57, 1.51), Vector3(.08, .08, .06), "e7ae66")


func build(n, side, vp):
	super.build(n, side, vp)
	gap = id in [520, 410, 411, 539]
	early = id == 521
	impact = id in [369, 471, 501, 502, 508, 509, 513, 514, 516, 517, 523, 462, 408, 533, 535, 540, 364]
	jump_test = gap or early or id in [353, 359, 477, 483, 485, 488, 489, 499, 526, 527, 528, 529, 542]
	body_test = id in [343, 344, 345, 346, 348, 350, 354, 355, 356, 510]
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 6.25
	sun.rotation_degrees = Vector3(-50, -42, 0)
	sky_mat.sky_horizon_color = Color("ffcc99")
	env.fog_enabled = true
	env.fog_light_color = Color("ffc697")
	env.fog_density = .012
	for i in range(-8, 13):
		var x = i * 3.12
		var h = rng.randf_range(4, 10)
		pipe(Vector3(x, -2.4, -14.), .06, 4.7, h * 1.5, "537797", null, 7)
		pipe(Vector3(x, -.6, -7), .0, 2.15, h * .91, "21535a", null, 8)
		pipe(Vector3(x + .6, -.36, -6), .0, 1.64, h * .70, "327469", null, 8)
		box(Vector3(x, -.3, -2.45), Vector3(.19, 2.5, .19), "65424a")
		for dy in [.06, .62]:
			box(Vector3(x + 1.56, dy, -2.45), Vector3(3.12, .12, .13), "a56b45")
	if gap:
		platform(-14, -1.2, 0)
		platform(1.46, 19, 0)
		for x in [-1.38, 1.64]:
			box(Vector3(x, .012, 0), Vector3(.21, .035, 2.79), "ffdd6f")
	else:
		platform(-14, 20, 0)
	if early:
		platform(-12, -2.09, 2.18)
	if id == 542:
		blocker = crate(Vector3(.3, 0, 0), 1.25)
	if impact:
		target = crate(Vector3(.0, 0, 0), 1.36)
		for i in 26:
			var shard = box(
				Vector3.ZERO, Vector3.ONE * rng.randf_range(.06, .27), "ffce61" if i % 2 else "b76634"
			)
			shard.visible = false
			fragments.append(
				[
					shard,
					Vector3(rng.randf_range(-3.5, 6.), rng.randf_range(1., 7.8), rng.randf_range(-1., 1.)),
					Vector3(.08 * (i % 5), .16 * (i % 8), 0)
				]
			)
		flash = ColorRect.new()
		flash.size = Vector2(576, 324)
		flash.color = Color(1., .88, .61, .73)
		flash.visible = false
		add_child(flash)
		if id == 502 and enabled:
			particles = GPUParticles3D.new()
			particles.one_shot = true
			particles.amount = 95
			particles.explosiveness = .97
			particles.lifetime = .8
			particles.use_fixed_seed = true
			particles.seed = 522
			particles.emitting = false
			var proc = ParticleProcessMaterial.new()
			proc.direction = Vector3(.8, 1, 0)
			proc.spread = 68.
			proc.initial_velocity_min = 2.
			proc.initial_velocity_max = 7.
			proc.gravity = Vector3(0, -14, 0)
			particles.process_material = proc
			var spark = BoxMesh.new()
			spark.size = Vector3(.083, .091, .066)
			spark.material = material("ffcc49", .36, 0., 1.45)
			particles.draw_pass_1 = spark
			add_child(particles)
			particles.position = Vector3(.19, .7, .32)
		if id == 533:
			var ghost = material("ff4646")
			ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ghost.albedo_color.a = .36
			box(Vector3(.68, .71, .1), Vector3(1.5, 1.52, 1.6), ghost).visible = enabled
	if id in [351, 352, 532, 534]:
		gate = box(Vector3(.1, 1., 0), Vector3(.68, 2., 1.6), "c33744")
		for j in 5:
			pipe(Vector3(.1, .15 + .39 * j, .92), 0, .19, .39, "ffdb89").rotation.z = PI * .5
		cue = label("!", Vector2(264, 90), 32, Color("ffed61"))
	if body_test:
		puck = ball(Vector3(-3.3, 3.6, .5), .32, material("f35745", .35, .16))
		velocity = Vector3(3.65, 0, 0)
		if id in [345, 348, 350]:
			plank = box(Vector3(.075, 1.38, .4), Vector3(.046, 2.76, .72), "ffdc88")
			puck.position = Vector3(-3.3, .97, .5)
			velocity = Vector3(45, 0, 0)
		if id == 355:
			plank = beam(Vector3(.0, 4.4, .5), puck.position, .032, "643943")
			plank.visible = enabled
		previous = puck.position
	courier(Vector3(-4., 2.18 if early else 0., 0))
	if body_test:
		actor.position.x = -4.48
	if id in [313, 314]:
		for i in 8:
			var m = material("25efd3", .6, .0, 1.)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color.a = (8 - i) * .071
			var g = actor.duplicate() if id == 313 else box(Vector3.ZERO, Vector3(.4, .17, .14), m)
			if id == 313:
				add_child(g)
				for part in g.find_children("*", "MeshInstance3D", true, false):
					part.material_override = m
			g.visible = false
			ghosts.append(g)
	if id in [530, 531, 402, 403]:
		shield = Label3D.new()
		add_child(shield)
		shield.font_size = 64
		shield.pixel_size = .007
		shield.position = Vector3(1, 2.48, 0)
		shield.text = "◆    PICK UP" if id != 403 else "SPACE"
		shield.visible = enabled
	info = label("", Vector2(14, 279), 19, Color("fff5cd"))
	ring(Vector3(2.14, 1.25, 0))
	ring(Vector3(3.42, .9, 0))
	if jump_test:
		ring(Vector3(.77, 2.02, 0))


func floor_at(x):
	if gap and x > -1.2 and x < 1.46:
		return -99.
	if early and x < -2.09:
		return 2.18
	if id == 542 and x >= .29 and x < 1.55:
		return 1.25
	return 0.


func step_body(f):
	if id in [345, 348, 350]:
		if f < 26:
			return
		if f == 26 and not enabled:
			velocity.x = 45.
		var steps = 15 if active([345]) else 1
		for i in steps:
			var x = puck.position.x
			var next = x + velocity.x * DT / steps
			var swept = active([348, 350]) and x < .075 - .32 and next >= .075 - .32
			if velocity.x > 0 and (abs(next - .075) < .32 or swept):
				velocity.x = -3.
				next = -.246
			puck.position.x = next
			if puck.position.x > 4.28:
				velocity.x = 0.
		return
	if active([356]) and stopping:
		return
	var interval = 10 if id in [343, 344] else 1
	if f % interval == 0:
		previous = puck.position if f == 0 else previous
		var dt = DT * interval
		if id == 343:
			dt = DT * interval if enabled else DT * (23 if f % 20 == 0 else 3)
		velocity.y -= GRAVITY * dt
		if id == 510 and not enabled:
			velocity.y = 0.
		var pt = previous + velocity * dt
		if active([355]):
			var pivot = Vector3(0, 4.4, .5)
			var normal = (pt - pivot).normalized()
			pt = pivot + normal * 3.4
			velocity -= normal * velocity.dot(normal)
			plank.position = (pivot + pt) * .5
			plank.quaternion = Quaternion(Vector3.UP, -normal)
		if pt.y < .32 and not (id == 346 and not enabled):
			velocity.y = abs(velocity.y) * (.32 if active([354]) or id == 356 else .79)
			velocity.x *= .55 if active([354]) or id == 356 else .91
			pt.y = .32
			if id == 356 and velocity.length() < .36:
				stopping = true
		puck.set_meta("from", previous)
		previous = pt
	puck.position = (
		puck.get_meta("from", previous).lerp(previous, (f % interval + 1.) / interval)
		if active([344])
		else previous
	)
	if id == 356:
		info.text = "ASLEEP" if stopping and enabled else "SIMULATING"


func tick(f, keys, manual):
	clock = f * DT
	var drive = float(keys.x) if manual else (1. if f < 98 else 0.)
	if id in [358, 525, 518, 519, 397, 398, 522]:
		if not manual:
			drive = (
				.18 if id == 397 else (.46 if id == 398 else (1. if f < 60 else (-1. if f < 95 else 1.)))
			)
	if body_test:
		step_body(f)
		if not manual:
			drive = 0.
	var button = keys.jump if manual else (f == (37 if gap else (44 if early else 34)))
	if button and not held:
		pressed = f
		request = f
	held = button
	var age = f - hit
	if flash:
		flash.visible = (active([471, 523]) or (id == 408 and not enabled)) and age >= 0 and age < 4
	if freeze > 0:
		freeze -= 1
		return
	if active([397]) and abs(drive) < .23:
		drive = 0.
	if active([398]):
		drive = drive * abs(drive)
	if (id == 525 or id == 321) and not enabled:
		delay.append(drive)
		drive = delay.pop_front() if delay.size() > 12 else 0.
	if id == 522 and f in range(22, 62) and (not enabled or f < 34):
		drive = 0.
		arms[0].rotation.z = 1.5
	vx = move_toward(vx, SPEED * drive, .22) if active([358, 526]) else SPEED * drive
	if (id == 525 or id == 321 or id == 397 or id == 398) and not manual:
		info.text = (
			"STICK    %+.2f"
			% (.18 if id == 397 else (.46 if id == 398 else (1. if f < 60 or f >= 95 else -1.)))
		)
	floor_y = floor_at(actor.position.x)
	on_floor = actor.position.y <= floor_y + .0001 and vy <= 0.
	if on_floor:
		last_ground = f
	var grace = 7 if active([520, 410, 539]) else 0
	var buffer = 9 if active([521]) else 0
	if (
		(manual or jump_test)
		and (id != 353 or enabled)
		and f - request <= buffer
		and f - last_ground <= grace
	):
		vy = JUMP
		jumps += 1
		last_ground = -999
		request = -999
		on_floor = false
	if id == 542 and not manual and f >= 30 and f < 46:
		if enabled:
			vy = 6.
		else:
			vx = 0.
	var nx = actor.position.x + vx * DT
	if floor_at(nx) > actor.position.y + .125 and not active([542]):
		nx = actor.position.x
	actor.position.x = clamp(nx, -7., 13.)
	var ground = floor_at(actor.position.x)
	vy -= GRAVITY * DT
	actor.position.y += vy * DT
	if actor.position.y <= ground and (id != 353 or enabled):
		if vy < -2.:
			landed = f
		actor.position.y = ground
		vy = 0.
	if actor.position.y < -3. and (manual or active([411])):
		actor.position = Vector3(-1.7 if active([411]) else -4., 0, 0)
		vy = 0.
		if active([411]):
			info.text = "CHECKPOINT"
			stopping = true
	if active([411]) and stopping:
		actor.position = Vector3(-1.7, 0, 0)
	if gap or early:
		if not stopping:
			info.text = (
				"JUMP PRESSED"
				if f - pressed < 12
				else ("JUMPED" if jumps > 0 else ("MISSED" if pressed >= 0 else "RUN"))
			)
		if actor.position.y < -2. and not stopping:
			info.text = "FELL"
	if vx != 0.:
		actor.rotation.y = PI if vx < 0 else 0.
	var amount = min(1., abs(vx) / SPEED)
	if active([483]):
		phase = lerp(phase, amount, .10)
		amount = phase
	if (id not in [359, 477, 485, 488] or enabled) and (id != 470 or not enabled or f % 5 == 0):
		stride(clock * 13, amount)
		if abs(vy) > 1.:
			arms[0].rotation.z = 2.25
			legs[1].rotation.z = -.74
	if active([499, 529]):
		scarf.rotation.z = sin(clock * 14) * .32 + vy * .065
	if active([489]):
		arms[1].rotation.z += .83 + .5 * sin(clock * 7.)
	if active([527, 528, 523]):
		var s = 1.
		if id == 528 and f >= 22 and f <= 34:
			s -= sin(PI * (f - 22) / 12.) * .36
		if id != 528:
			s += abs(vy) * .024
			if f - landed < 12:
				s -= .42 * sin(PI * (f - landed) / 12.)
			if age >= 0 and age < 11:
				s -= .3 * sin(PI * age / 11.)
		actor.scale = Vector3(1. / sqrt(s), s, 1.)
	if impact and target.visible and actor.position.x >= -.39:
		hit = f
		age = 0
		if particles:
			particles.emitting = true
		if active([516, 523]):
			freeze = 12
		target.visible = id in [508, 540] and not enabled
		if target.visible:
			actor.position.x = -.41
		if id == 535 and (not enabled or abs(f - pressed) > 10):
			hp = 0
		if id == 535 and enabled and abs(f - pressed) <= 10:
			vx = -3.
			actor.position.x -= .48
	if impact and hit >= 0:
		if id == 535:
			info.text = "PARRY" if hp > 0 else "HIT"
		var t = max(0., age * DT)
		for data in fragments:
			var p = data[0]
			p.visible = age < 65 and (active([471, 501, 508, 509, 513, 514, 523, 540, 364]) or id == 369)
			if p.visible:
				p.position = data[2] + data[1] * t - Vector3.UP * 10 * t * t
				if active([369]):
					p.position.y = max(p.position.y, .11 + abs(sin(t * 11.)) * .51)
				p.rotation = Vector3(t * 4, t * 6, t * 8)
				p.scale = Vector3.ONE * max(.01, 1. - t * .81)
	if gate:
		var near = abs(actor.position.x - .1) < .85
		cue.visible = active([532]) and f > 18 and f < 43
		if active([351]) and near:
			pickup = true
		if pickup:
			gate.position.y = move_toward(gate.position.y, 3.8, .24)
		if (
			near
			and not pickup
			and (id != 352 or not enabled)
			and f - last_hurt > (29 if active([534]) else 4)
		):
			hp = max(0, hp - 1)
			last_hurt = f
		info.text = "HEALTH    %d / 4" % hp
		actor.visible = hp > 0 and (f - last_hurt >= 4 or f % 2 == 1)
	if shield:
		if id == 530:
			shield.position = actor.position + Vector3.UP * 2.18
			shield.text = "HP  4/4"
		elif id == 403:
			shield.text = "SPACE" if f < 55 else "A  •  PAD"
		else:
			shield.visible = enabled and abs(actor.position.x - 1.) < 2.3
	if ghosts.size():
		trail.push_front(actor.transform)
		if trail.size() > 30:
			trail.pop_back()
	for i in ghosts.size():
		var g = ghosts[i]
		if enabled and trail.size() > 3 * i + 2:
			g.visible = true
			g.transform = trail[3 * i + 2]
			if id == 314:
				g.position.y += .89
	collect()
	var xcam = 0.
	if id in [518, 519] or manual:
		xcam = actor.position.x + (1.9 * sign(vx) if active([519]) else 0.)
		if f == 0:
			follow = xcam
		follow = lerp(follow, xcam, .067)
		if active([518]):
			xcam = follow
	var center = Vector3(xcam, 1.54, 0)
	if (active([462, 517, 523]) or (id == 408 and not enabled)) and age >= 0 and age < 22:
		center += Vector3(sin(age * 1.73), cos(age * 1.31), 0) * .34 * (1. - age / 22.)
	aim(center + Vector3(0, 1.1, 11.), center)
