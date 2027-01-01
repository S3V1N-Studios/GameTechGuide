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

const LESSONS = [321, 397, 398, 408, 410, 411, 462, 470, 471, 516, 517, 518, 519,
		520, 521, 522, 523, 525, 527, 528, 529, 530, 531, 532, 533, 534, 535]
const DANGER = [-9.6, 3.12]
const FINISH = 99999
var assisted = false
var overlay
var step = 0
var stick = 0.
var output = 0.
var reticle = -1.1
var command = -1
var response = -1
var edge = -1
var tap_x = 0.
var restart = -4.
var flicker = false
var wobble = false
var offset = Vector2.ZERO
var trace = []
var entered = [-1, -1]
var lights = []
var foe
var visor
var weapon
var swing = -999
var dodge = FINISH
var parried = false
var strike = Rect2()
var hurt = Rect2()
var blows = []
var still = -1
var bending = []
var torso = {}
var slow = false
var playing = false
var last_option = 0

# Keep screen marks fixed when the scene moves. Geometry comes from the active
# camera, including the exact attack volumes used by the damage test.
class Markings extends Node2D:
	func _draw():
		get_parent()._marks(self)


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
	impact = id in [369, 501, 502, 508, 509, 513, 514, 540, 364]
	jump_test = gap or early or id in [353, 359, 477, 483, 485, 488, 489, 499, 526, 527, 528, 542]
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
	if id in [351, 352]:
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
	if id in [402, 403]:
		shield = Label3D.new()
		add_child(shield)
		shield.font_size = 64
		shield.pixel_size = .007
		shield.position = Vector3(1, 2.48, 0)
		shield.text = "◆    PICK UP" if id != 403 else "SPACE"
		shield.visible = enabled
	info = label("", Vector2(14, 279), 19, Color("fff5cd"))
	if id in LESSONS:
		_build_lesson()
		return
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
			dt = DT * interval if enabled else DT * (17 if f % 20 == 0 else 3)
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
	if id in LESSONS:
		_tick_lesson(f, keys, manual)
		return
	var drive = float(keys.x) if manual else (1. if f < 98 else 0.)
	if id == 358 and not manual:
		drive = 1. if f < 60 else (-1. if f < 95 else 1.)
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
	vx = move_toward(vx, SPEED * drive, .22) if active([358, 526]) else SPEED * drive
	_integrate(f, manual)
	if actor.position.y < -3. and manual:
		actor.position = Vector3(-4., 0, 0)
		vy = 0.
	if gap or early:
		info.text = "JUMP PRESSED" if f - pressed < 12 else ("JUMPED" if jumps > 0 else ("MISSED" if pressed >= 0 else "RUN"))
		if actor.position.y < -2.:
			info.text = "FELL"
	if vx != 0.:
		actor.rotation.y = PI if vx < 0 else 0.
	var amount = min(1., abs(vx) / SPEED)
	if active([483]):
		phase = lerp(phase, amount, .10)
		amount = phase
	if (id not in [359, 477, 485, 488] or enabled):
		stride(clock * 13, amount)
		if abs(vy) > 1.:
			arms[0].rotation.z = 2.25
			legs[1].rotation.z = -.74
	if active([499]):
		scarf.rotation.z = sin(clock * 14) * .32 + vy * .065
	if active([489]):
		arms[1].rotation.z += .83 + .5 * sin(clock * 7.)
	if impact and target.visible and actor.position.x >= -.39:
		hit = f
		age = 0
		if particles:
			particles.emitting = true
		target.visible = id in [508, 540] and not enabled
		if target.visible:
			actor.position.x = -.41
	if impact and hit >= 0:
		var t = max(0., age * DT)
		for data in fragments:
			var p = data[0]
			p.visible = age < 65 and (active([501, 508, 509, 513, 514, 540, 364]) or id == 369)
			if p.visible:
				p.position = data[2] + data[1] * t - Vector3.UP * 10 * t * t
				if active([369]):
					p.position.y = max(p.position.y, .11 + abs(sin(t * 11.)) * .51)
				p.rotation = Vector3(t * 4, t * 6, t * 8)
				p.scale = Vector3.ONE * max(.01, 1. - t * .81)
	if gate:
		var near = abs(actor.position.x - .1) < .85
		cue.visible = false
		if active([351]) and near:
			pickup = true
		if pickup:
			gate.position.y = move_toward(gate.position.y, 3.8, .24)
		if (
			near
			and not pickup
			and (id != 352 or not enabled)
			and f - last_hurt > 4
		):
			hp = max(0, hp - 1)
			last_hurt = f
		info.text = "HEALTH    %d / 4" % hp
		actor.visible = hp > 0 and (f - last_hurt >= 4 or f % 2 == 1)
	if shield:
		if id == 403:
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
	if manual:
		xcam = actor.position.x
	var center = Vector3(xcam, 1.54, 0)
	aim(center + Vector3(0, 1.1, 11.), center)


func _integrate(f, manual):
	floor_y = floor_at(actor.position.x)
	on_floor = actor.position.y <= floor_y + .0001 and vy <= 0.
	if on_floor:
		last_ground = f
	var grace = 7 if active([520, 539]) or assisted else 0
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


func _build_lesson():
	# Restrict haze to the distant ridges. The moving character and in-world
	# gauges stay clear even with the orthographic camera eleven metres away.
	sky_mat.sky_horizon_color = Color("7ca9bf")
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 12.
	env.fog_depth_end = 27.
	env.fog_density = .62
	env.fog_light_color = Color("6d9cb9")
	env.ambient_light_energy = .5
	sun.light_energy = 1.24
	overlay = Markings.new()
	add_child(overlay)
	info.visible = false
	if id in [410,520]:
		# Exit at tick 33 and press on tick 37. Tick zero also advances the runner.
		actor.position.x -= SPEED*DT
	cam.size = 4.35
	if id in [321, 525, 397]:
		if id == 397:
			actor.position.x = -2.
		box(Vector3(actor.position.x, .015, 0), Vector3(.11, .04, 2.65), "fff6cd")
		box(Vector3(actor.position.x, -.13, 1.44), Vector3(.11, .28, .055), "fff6cd")
	if id == 398:
		actor.position.x = -2.4
		for i in 3:
			var face = pipe(Vector3(2.3, 1.35, i*.035), .46-i*.15, .46-i*.15, .04, ["cf363a","ffffff","cf363a"][i])
			face.rotation.x = PI/2
		box(Vector3(2.3, .67, -.07), Vector3(.11, 1.4, .12), "663827")
	if id == 411:
		for x in [-4., -1.92]:
			pipe(Vector3(x, 1.1, -.5), .04, .04, 2.2, "eee0c7")
			box(Vector3(x+.3, 1.94, -.5), Vector3(.6, .43, .06), "ffb83e" if x == -4. else "39dfc6")
	if id in [408, 462, 471, 516, 517]:
		target = crate(Vector3(.58, 0, 0), 1.16)
		actor.position.x = -2.55
		if id in [408, 462, 517]:
			box(Vector3(2.5, 1.1, -2.45), Vector3(.16, 2.2, .19), "48393a")
			for y in [1.7, 2.1]:
				box(Vector3(2.5, y, -2.45), Vector3(.22, .15, .24), "ffb83e")
		if id == 408:
			flash = lantern(Vector3(-.25, 1.3, 1.), "ffac47", 0., 2.2)
	if id == 470:
		box(Vector3(.05, -.39, .122), Vector3(.29, .062, .035), "ffa421", legs[1])
	if id == 519:
		for x in DANGER:
			_spikes(x, 1.)
	if id == 522:
		actor.position.x = -1.45
		weapon = _blade(arms[1], -.35)
		swing = 10
	if id == 523:
		actor.position.x = -2.8
		ring(Vector3(.15, 1.02, 0))
	if id in [527, 528]:
		actor.position.x = 0.
		# Two links bend at the knee while both boots remain on the pier.
		if id == 528:
			for child in actor.get_children():
				if child not in legs:
					torso[child] = child.position.y
			for leg in legs:
				leg.get_child(0).visible = false
				for k in 2:
					bending.append(pipe(Vector3.ZERO, .103, .103, .2, "223854", leg))
	if id == 529:
		scarf.position = Vector3(-.2, 1.12, .445)
		scarf.scale = Vector3(1.72, 1.3, 1.)
		box(Vector3(-.51, 0, 0), Vector3(.06, .14, .13), "ffdc76", scarf)
	if id == 530:
		actor.position.x = -2.25
		_spikes(.05, .43)
		shield = joint(Vector3(-.435,.93,0), actor)
		shield.visible = enabled
		box(Vector3.ZERO, Vector3(.13,.45,.63), "122539", shield)
		for i in 4:
			lights.append(box(Vector3(-.08,0,(i-1.5)*.145), Vector3(.06,.28,.11), material("39dfc6", .4, 0., .65), shield))
		scarf.position.y += .17
	if id == 531:
		ring(Vector3(.15, 1.93, 0))
	if id in [532, 534]:
		gate = joint(Vector3(.1, 0, 0))
		box(Vector3(0, 1.3, -.5), Vector3(1.65, 2.6, .4), "b83242", gate)
		for j in 5:
			var x = -.64 + .32*j
			pipe(Vector3(x, .19, -.12), .157, 0, .38, "ffcb71", gate)
			box(Vector3(x, 1.54, -.24), Vector3(.094, 2.23, .18), "692c3c", gate)
		if id == 534:
			box(Vector3(0,.03,.08), Vector3(1.65,.08,1.58), "ff7942", gate)
	if id in [533,535]:
		actor.position.x = -1.4 if id == 533 else -.79
		foe = joint(Vector3(.77,0,0))
		pipe(Vector3(0,.8,0), .31,.4,.95, "25466e", foe)
		box(Vector3(0,1.44,0), Vector3(.72,.64,.65), "344158", foe)
		visor = box(Vector3(-.025,1.52,0), Vector3(.82,.111,.71), "ff7853", foe)
		for i in [-1,1]:
			box(Vector3(i*.19,.19,0), Vector3(.31,.38,.38), "213245", foe)
		if id == 533:
			weapon = _blade(arms[1], -.35)
		else:
			weapon = joint(Vector3(-.2,1.14,.38), foe)
			ball(Vector3.ZERO, .15, "7d9baf", weapon)
			_blade(weapon, 0.)
			shield = box(Vector3(.0,-.39,.19), Vector3(.19,.92,.25), "169d95", arms[1])
			for rim in [-1.,1.]:
				box(Vector3(0,rim*.41,0),Vector3(.23,.078,.29),"ffd55c",shield)


func _spikes(x, height):
	for i in [-1,0,1]:
		pipe(Vector3(x + i*.35, height*.5, .04), 0, .19, height, "e6313b")
	box(Vector3(x, .057, 0), Vector3(1.08,.115,.53), "582a34")


func _blade(parent, y):
	var grip = joint(Vector3(0,y,0), parent)
	box(Vector3(0,-.1,0), Vector3(.4,.105,.16), "ffa52a", grip)
	box(Vector3(0,-.57,0), Vector3(.16,.88,.11), "b2ecff", grip)
	pipe(Vector3(0,-1.08,0), .11, 0, .18, "c6fafb", grip, 4)
	return grip


func _tick_lesson(f, keys, manual):
	playing = manual
	step = f
	overlay.queue_redraw()
	if id in [408, 462, 471, 516, 517]:
		_impact_trial(f, keys, manual)
		return
	if id in [522, 533, 535]:
		_combat_trial(f, keys, manual)
		return
	if id in [321, 525]:
		stick = 0. if f < 15 or f >= 105 else (1. if f < 60 else -1.)
	elif id == 397:
		stick = .18 if f < 60 else .68
	elif id == 398:
		stick = .46 if f < 70 else 1.
	elif id in [518, 519]:
		stick = 1. if f < 55 else (-1. if f < (100 if id == 518 else 130) else 0.)
	elif id in [527, 528]:
		stick = 0.
	else:
		var end = {410:83, 411:65, 520:83, 521:61, 523:65, 529:40, 530:90, 532:49, 534:79}
		stick = 1. if f < end.get(id, FINISH) else 0.
	if manual:
		stick = float(keys.x)
		if id in [397,398]:
			stick *= .18 if keys.z < 0 else (.46 if keys.z > 0 else 1.)
	output = stick
	if active([397]) and abs(stick) < .23:
		output = 0.
	if id == 398:
		if enabled:
			output = stick * abs(stick)
		reticle = clamp(reticle + output * .055, -2., 3.3)
		arms[1].rotation.z = 1.89
		_frame(0., 1.19, 4.37)
		return
	if id in [321,525]:
		if command < 0 and ((stick != 0. and id == 321) or (stick < 0. and id == 525)):
			command = f
		if not enabled:
			delay.append(stick)
			output = delay.pop_front() if delay.size() > 12 else 0.
	if id == 410 and enabled:
		if manual and keys.z != 0:
			assisted = keys.z < 0
		elif not manual:
			assisted = f >= 15
	var tap = keys.jump if manual else (jump_test and id != 411 and f == (37 if gap else (44 if early else 40)))
	if tap and not held:
		tap_x = actor.position.x
		pressed = f
		request = f
	held = tap
	# Keep the failed jump visible in the gap while the successful one lands.
	if id in [410,520] and not manual and actor.position.y < -1.1:
		return
	if freeze > 0:
		freeze -= 1
		return
	vx = SPEED * output
	if id == 530:
		vx *= .57
	if id == 534 and hp == 0:
		vx = 0.
	if id == 411 and stopping and not manual:
		vx = 0.
	var before = actor.position.x
	_integrate(f, manual)
	if id in [321,525] and command >= 0 and response < 0:
		if (id == 321 and actor.position.x != before) or (id == 525 and actor.position.x < before):
			response = f
	if gap and last_ground == f and floor_at(actor.position.x) < 0.:
		edge = f
	if id == 411 and enabled and before < -1.92 and actor.position.x >= -1.92:
		restart = -1.92
	if actor.position.y < -2.66 and (manual or id == 411):
		stopping = true
		actor.position = Vector3(restart, 0, 0)
		vy = 0.
		vx = 0.
	if vx != 0.:
		actor.rotation.y = PI if vx < 0 else 0.
	if id != 470 or not enabled or f % 10 == 0:
		stride(clock * (7.6 if id == 470 else 13.), min(1., abs(vx)/SPEED))
		if abs(vy) > 1. and id != 528:
			arms[0].rotation.z = 2.25
			legs[1].rotation.z = -.74
	if id == 470:
		var pose = int(f/10)*2 if enabled else int(f/5)
		info.text = "POSE   %02d" % pose
	if id in [527,528,529]:
		_body_trial(f)
	if id in [523,531]:
		collect()
		hud.visible = false
		if id == 523 and score > 0:
			if hit < 0:
				hit = f
				if enabled:
					freeze = 7
			if enabled:
				var lift = clamp((f-hit-7.)/25., 0., 1.)
				actor.position.y = .41*sin(PI*lift)
				if lift == 1.:
					actor.position.y = 0.
	if id in [530,532,534]:
		_hazard_trial(f)
	_track(manual)


func _frame(x, y, height):
	cam.size = height
	var center = Vector3(x,y,0)
	aim(center + Vector3(0, .66, 11.), center)


func _track(manual):
	var x = actor.position.x
	match id:
		321,525: _frame(-2., 1.08, 4.55)
		397: _frame(-.15, 1.14, 4.32)
		410,411,520: _frame(-.38, 1.34, 5.52)
		521: _frame(-1.42, 1.72, 5.49)
		470,529: _frame(x, .91, 2.81)
		523: _frame(.04, 1.15, 4.28)
		527,528: _frame(x, 1.55, 4.01)
		530: _frame(x, .92, 2.67)
		531: _frame(x, 1.25, 4.53)
		532,534: _frame(-.54, 1.35, 4.79)
		518:
			follow = x if step == 0 else lerp(follow, x, .076)
			_frame(follow if enabled else x, 1., 3.84)
		519:
			if vx != 0.:
				follow = 1.5 * sign(vx)
			_frame(x + (follow if enabled else 0.), 1.04, 4.31)
			for i in 2:
				var projected = _project(DANGER[i],0.).x
				var extent = .54*324./cam.size
				if entered[i] < 0 and projected > -extent and projected < 576+extent:
					entered[i] = step
	if manual and abs(x-cam.position.x) > cam.size*.67:
		_frame(x,cam.position.y-.66,cam.size)


func _body_trial(f):
	if id == 527 and enabled:
		var compression = clamp((f-landed)/7.,0.,1.) * clamp((landed+32.-f)/12.,0.,1.)
		var stretch = 1. + .026*abs(vy) - .39*compression
		actor.scale = Vector3(1./sqrt(stretch), stretch, 1.)
	elif id == 528:
		var bend = 0.
		if enabled and not playing:
			bend = .29*clamp((f-9.)/10.,0.,1.)*clamp((40.-f)/6.,0.,1.)
		for part in torso:
			part.position.y = torso[part]-bend
		for j in 2:
			var hip = Vector3(0,-bend,0)
			var ankle = Vector3(0,-.4,0)
			var knee = (hip + ankle)*.5 + Vector3.RIGHT*sqrt(max(0.,.04-pow(.2-bend*.5,2)))
			for k in 2:
				var a = hip if k == 0 else knee
				var b = knee if k == 0 else ankle
				var bone = bending[j*2+k]
				bone.position = (a+b)*.5
				bone.quaternion = Quaternion(Vector3.UP, (a-b).normalized())
		arms[1].rotation.z = -3.*bend + (1.73 if actor.position.y > 0 else 0.)
	elif id == 529:
		if vx != 0.:
			still = -1
		elif still < 0:
			still = f
		scarf.rotation.z = -.16
		if enabled and still >= 0 and f - still < 58:
			var t = float(f-still)
			scarf.rotation.z += 4.*sin(t*.154)*exp(-.043*t)*clamp((58.-t)/11.,0.,1.)


func _hazard_trial(f):
	if id == 530:
		actor.rotation.y = 1.5 + .54*sin((f-48.)*.053)
		if abs(actor.position.x-.05) < .51 and actor.position.y < .42 and hit < 0:
			hp -= 1
			hit = f
			lights[hp].material_override = mat("172239")
		return
	var near = abs(actor.position.x-.1) <= .825 and actor.position.y < 2.6
	if id == 532:
		gate.position.y = 4.5*clamp(max((60.-f)/5., (f-82.)/9.), 0., 1.)
		if near and f >= 60 and f <= 82 and hit < 0:
			hit = f
			hp -= 1
		if hit >= 0:
			actor.rotation.z = .42 * clamp((85.-f)/18., 0., 1.)
	elif near and hp > 0 and (blows.is_empty() or f-blows.back()[0] >= 5):
		var protected = enabled and f-last_hurt < 30
		blows.append([f, protected])
		if not protected:
			hp -= 1
			last_hurt = f
	if hp == 0:
		actor.rotation.z = PI*.5
		actor.position.y = .41


func _impact_trial(f, keys, manual):
	# Slow second pass runs the same simulation clock at one third speed.
	slow = id == 516 and f >= 90 and not manual
	step = (20 + int((f-90)/3)) if slow else f
	if manual:
		var choice = keys.z if id == 408 else int(keys.jump)
		if choice != 0 and choice != last_option:
			command = f
		last_option = choice
		if command >= 0:
			step = f-command
	if id == 408:
		# Still capture previews both controls. In play they are opt-in, one per key.
		if not manual:
			flicker = enabled and OS.get_cmdline_user_args().size() > 1
			wobble = flicker
		elif enabled and keys.z != 0:
			wobble = keys.z < 0
			flicker = keys.z > 0
	if id == 471 and not manual:
		# Show the very same contact sample long enough to study the drawing.
		step -= clamp(f-40, 0, 25)
	var t = step
	if id == 516 and enabled:
		t -= clamp(step-40,0,12)
	var age = t-40
	var punch = clamp((t-30.)/10.,0.,1.) * clamp((62.-t)/17.,0.,1.)
	var close = id in [471,516]
	actor.position.x = -.48 + min(age,0)*(.028 if close else .046) + clamp(age,0,30)*.026
	stride(t*.19, clamp((40.-t)/7.,0.,1.))
	arms[1].rotation.z = 1.57*punch - .8*clamp((t-18.)/8.,0.,1.)*(1.-punch)
	arms[1].scale.y = 1.1 + .17*punch
	if age == 0 and active([471]):
		legs[0].rotation.z = -.94
		legs[1].rotation.z = .74
		arms[0].rotation.z = -1.48
		scarf.rotation.z = -.6
		actor.scale = Vector3(1.15,.95,1.)
	else:
		actor.scale = Vector3.ONE
	var dt = max(0.,age)*DT
	target.position = Vector3(.58 + dt*6., max(0.,4.4*dt-9.*dt*dt),0.)
	target.rotation.z = -dt*4.1
	if age >= 0:
		hit = 40
	var strength = clamp(1.-age/27.,0.,1.) if age >= 0 else 0.
	offset = Vector2.ZERO
	if active([462,517]) or wobble:
		offset = Vector2(.33,.22).rotated(age*.41)*strength
	if id == 408:
		flash.light_energy = 4.8*strength if flicker and age >= 0 and age < 7 else 0.
	if id == 462:
		trace.append(offset.length())
	_frame((-.03 if close else -.38)+offset.x, (.98 if close else 1.1)+offset.y, 2.6 if close else 4.38)


func _combat_trial(f, keys, manual):
	_frame(0., 1.05, 3.55)
	var tap = keys.jump if manual else f == (55 if enabled else 30)
	var input_edge = tap and not held
	held = tap
	if id == 522:
		if manual and input_edge and f > swing+70:
			swing = f
			dodge = FINISH
			command = -1
		var age = f - swing
		if (keys.x != 0 if manual else f == 60) and age >= 30 and command < 0:
			command = f
			dodge = f if enabled else max(swing+70, f)
		if f < dodge:
			# The wrist carries the blade above the pier through the windup.
			var sweep = smoothstep(14.,30.,float(age))
			var recovery = smoothstep(30.,70.,float(age))
			arms[1].rotation.z = lerp(-.46,1.82,sweep)*(1.-recovery)
			weapon.rotation.z = lerp(3.44,-.36,sweep) + recovery * 1.66
		else:
			var phase_dodge = clamp((f-dodge)/21.,0.,1.)
			actor.position.x = -1.45 + 2.87*phase_dodge
			actor.rotation.z = -.63*sin(phase_dodge*PI)
			stride(phase_dodge*PI*3.,sin(phase_dodge*PI))
			weapon.rotation.z = -1.2
		return
	if id == 533:
		if manual and input_edge:
			swing = f
		var pulse = f-swing if manual else (f-10 if f < 60 else f-61)
		var reach = smoothstep(0.,19.,float(pulse))*(1.-smoothstep(39.,51.,float(pulse)) if manual or f < 60 else 1.)
		if manual:
			actor.position.x = clamp(actor.position.x+keys.x*.05,-2.,-.53)
		else:
			actor.position.x = -1.41 + .64*smoothstep(56.,73.,float(f))
		arms[1].rotation.z = lerp(-.2, PI*.5,reach)
		weapon.rotation.z = 1.32 * (1. - reach)
		var hilt = weapon.global_position
		var tip = weapon.to_global(Vector3(0,-1.17,0))
		strike = Rect2(Vector2(hilt.x,hilt.y),Vector2(tip.x-hilt.x,tip.y-hilt.y)).abs().grow(.08)
		hurt = Rect2(foe.position.x-.4,0.,.8,1.76)
		if strike.intersects(hurt) and hit < 0:
			hit = f
			visor.material_override = material("ffc951", .4, .0, 1.)
		return
	if input_edge:
		pressed = f
	shield.visible = f-pressed <= 8
	arms[1].rotation.z = PI*.5 if shield.visible else 0.
	shield.rotation.z = -PI*.5
	# Keep the tip clear of the helmet until the timed strike.
	var swing_phase = smoothstep(50.,60.,float(f))
	weapon.rotation.z = lerp(-3.6, -1.53, swing_phase)
	if f == 60:
		parried = shield.visible
		hit = f
		if not parried:
			hp -= 1
	if hit >= 0 and parried:
		var stun = smoothstep(60.,66.,float(f))*(1.-smoothstep(88.,96.,float(f)))
		foe.rotation.z = -.48*stun
		weapon.rotation.z -= 1.6*stun
	elif hit >= 0:
		actor.rotation.z = .41*(1.-smoothstep(65.,81.,float(f)))


const INK = Color("122539")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const RED = Color("ff725e")
const WHITE = Color("fcf9ed")


func _project(x, y):
	return cam.unproject_position(Vector3(x,y,0))


func _badge(c, x, y, message, color = WHITE, px = 19):
	var font = ThemeDB.fallback_font
	var width = font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x + 24.
	var p = Vector2(clamp(x-width*.5,7.,569.-width),y)
	c.draw_rect(Rect2(p,Vector2(width,px+14.)),INK)
	c.draw_string(font,p+Vector2(12,px+4.),message,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)


func _cross(c, p, r = 14.):
	for angle in [0, PI*.5, PI, 1.5*PI]:
		var a = Vector2.RIGHT.rotated(angle)
		c.draw_line(p+a*4,p+a*r,INK,7,true)
		c.draw_line(p+a*4,p+a*r,WHITE,3,true)


func _hearts(c):
	c.draw_rect(Rect2(11,11,188,54),INK)
	for i in 4:
		var a = Vector2(36+i*45,39)
		var color = RED if i < hp else Color("526278")
		c.draw_circle(a+Vector2(-7,-6),9,color,true,-1,true)
		c.draw_circle(a+Vector2(7,-6),9,color,true,-1,true)
		c.draw_colored_polygon([a+Vector2(-15,-2), a+Vector2(0,15), a+Vector2(15,-2), a+Vector2(0,-9)],color)


func _bar(c, f, duration, start, end, tint):
	c.draw_rect(Rect2(0,282,576,42),INK)
	c.draw_rect(Rect2(25,301,526,5),Color("4c6983"))
	var unit = 526./duration
	if start >= 0:
		var x = 25+start*unit
		var span = max(3.,(end-start)*unit)
		c.draw_rect(Rect2(x,297,span,13),tint)
		c.draw_rect(Rect2(x-2,293,4,21),GOLD)
		c.draw_rect(Rect2(x+span-2,293,4,21),MINT)
	c.draw_circle(Vector2(25+clamp(f*unit,0.,526.),303),7,WHITE)


func _marks(c):
	var p = _project(actor.position.x,actor.position.y+1.)
	var f = step
	match id:
		321,525:
			var arrow = Vector2(145,33)
			c.draw_rect(Rect2(8,13,188,40),INK)
			_badge(c,54,14,"STICK",WHITE,22)
			c.draw_circle(arrow,7,GOLD)
			if stick != 0.:
				var d = sign(stick)
				c.draw_line(arrow-Vector2(d*24,0),arrow+Vector2(d*23,0),GOLD,7)
				c.draw_colored_polygon([arrow+Vector2(d*34,0),arrow+Vector2(d*14,-15),arrow+Vector2(d*14,15)],GOLD)
			var word = "LEFT" if id == 525 else "PRESS"
			_badge(c,288,244,"%s  %s     MOVE  %s" % [word,str(command) if command >= 0 else "–",str(response) if response >= 0 else "–"])
			if response >= 0:
				_badge(c,507,13,"%d ms" % round((response-command)*1000./60.),MINT)
			_bar(c,f,120,command,response if response >= 0 else f,Color("cf7839"))
		397:
			_badge(c,288,10,"STICK  %.2f      DEAD ZONE  %.2f" % [abs(stick),.23 if enabled else 0.])
			_badge(c,_project(-2,0).x,268,"START",GOLD)
			_badge(c,470,268,"MOVE  %.2f" % abs(output),MINT)
		398:
			var aim_at = _project(reticle,1.35)
			_cross(c,aim_at,22)
			c.draw_arc(aim_at,14,0,TAU,30,INK,3,true)
			_badge(c,201,9,"STICK  %.2f      AIM RATE  %.2f" % [abs(stick),abs(output)])
			c.draw_rect(Rect2(409,183,151,132),INK)
			var origin = Vector2(431,302)
			for j in [Vector2.RIGHT,Vector2.UP]:
				c.draw_line(origin,origin+j*106,WHITE,2)
			for k in 32:
				var a = k/32.
				var b = (k+1)/32.
				c.draw_line(origin+Vector2(a,-a*a if enabled else -a)*103, origin+Vector2(b,-b*b if enabled else -b)*103,MINT,4,true)
			c.draw_circle(origin+Vector2(abs(stick),-abs(output))*103,7,GOLD)
		408,462,517:
			# Fixed image coordinates show how far the actual post moved.
			var home = Vector2(288+(2.5+.38)*324./cam.size,162-(2.1-1.1+.147)*324./cam.size)
			_cross(c,home,24)
			c.draw_line(Vector2(home.x,0), Vector2(home.x,home.y-22),INK,5)
			if id == 408:
				_badge(c,288,276,"MOTION   %s       LIGHT   %s" % ["ON" if wobble else "OFF","ON" if flicker else "OFF"],GOLD if enabled else MINT)
			if id == 462:
				c.draw_rect(Rect2(0,266,576,58),INK)
				_badge(c,80,278,"TICK  %02d" % f)
				c.draw_line(Vector2(160,307),Vector2(555,307),Color("67798d"),2)
				for i in range(1,min(91,trace.size())):
					c.draw_line(Vector2(160+(i-1)*4.36,307-trace[i-1]*82),Vector2(160+i*4.36,307-trace[i]*82),MINT,3,true)
				c.draw_line(Vector2(334,269),Vector2(334,314),GOLD,2)
			elif id == 517:
				_badge(c,108,269,"FIXED MARK",WHITE)
		410,520:
			if id == 410:
				_badge(c,290,8,"TIMING ASSIST   %s" % ("ON   +7 ticks" if assisted else "OFF"), MINT if assisted else WHITE)
			else:
				_badge(c,284,8,"GRACE   %d ticks" % (7 if enabled else 0),MINT if enabled else WHITE)
			if pressed >= 0:
				var at_edge = _project(-1.2,0)
				if edge >= 0:
					_badge(c,at_edge.x-80,269,"%d ticks late" % (pressed-edge),GOLD)
					c.draw_line(at_edge+Vector2(0,2),at_edge+Vector2(0,27),GOLD,4)
				var result = "JUMP" if f-pressed < 13 else ("LANDED" if landed > pressed else ("JUMPED" if jumps else "MISSED"))
				_badge(c,458,269,result,MINT if jumps else RED)
				if f-pressed < 13:
					c.draw_circle(_project(tap_x,.01),10,INK)
					c.draw_circle(_project(tap_x,.01),6,GOLD)
		411:
			_badge(c,_project(-4.,0).x,63,"START",GOLD)
			_badge(c,_project(-1.92,0).x,63,"FLAG",MINT)
			if stopping:
				_badge(c,288,272,"BACK AT FLAG" if restart > -4. else "BACK AT START",MINT)
			elif restart > -4.:
				_badge(c,288,272,"FLAG SAVED",MINT)
		470:
			_badge(c,89,12,"FRAME  %02d" % int(f/5))
			_badge(c,485,12,info.text,MINT,22)
			if f%10 >= 5:
				_badge(c,485,55,"HOLD" if enabled else "NEW",GOLD)
			# Index every captured sample. Paired cells share the same pose.
			var sample = int(f/5)
			for i in 26:
				var color = Color("3c576e")
				if i <= sample:
					color = MINT if ((int(i/2) if enabled else i)%2) else GOLD
				c.draw_rect(Rect2(29+20*i,294,19 if enabled and i%2==0 else 16,12),color)
		471:
			if f == 40:
				_badge(c,288,270,"CONTACT   ·   tick 40")
				if enabled:
					var center = _project(.03,1.04)
					var points = PackedVector2Array()
					for i in 24:
						points.append(center+Vector2.RIGHT.rotated(i*TAU/24.)*([54.,17.,36.,12.][i%4]))
					c.draw_colored_polygon(points,GOLD)
					points.append(points[0])
					c.draw_polyline(points,INK,4,true)
					c.draw_circle(center,11,WHITE)
					for j in [-1,1]:
						for k in 3:
							var d = Vector2(1,j*(.44+.34*k)).normalized()
							c.draw_line(center+d*65,center+d*(98+23*k),INK,5,true)
		516:
			_bar(c,f,85,40,52,Color("f49937") if enabled else Color("57718a"))
			_badge(c,98,11,"SPEED  1/3" if slow else "SPEED  ×1")
			_badge(c,453,11,"TICK  %02d" % f)
			if f >= 40 and f <= 52:
				_badge(c,288,243,"12 TICKS   ·   %s" % ("HOLD" if enabled else "MOVE"),MINT)
		518:
			_cross(c,Vector2(288,55),19)
			c.draw_line(Vector2(288,265),Vector2(288,307),INK,6)
			c.draw_line(Vector2(288,265),Vector2(288,307),WHITE,2)
			_badge(c,67,12,"STOP" if vx == 0 else ("LEFT" if vx < 0 else "RIGHT"),GOLD)
		519:
			for i in 2:
				var msg = ("LEFT" if i==0 else "RIGHT") + ("   tick %d" % entered[i] if entered[i] >= 0 else "   –")
				_badge(c,100+375*i,12,msg,MINT if entered[i] >= 0 else WHITE)
		521:
			var result = "FALLING"
			if pressed >= 0:
				result = ("REMEMBERED" if enabled else "TAP LOST") if landed < 0 else ("JUMPED" if jumps else "LANDED")
				if f-pressed < 13:
					_badge(c,81,268,"JUMP TAP",GOLD)
					c.draw_circle(p+Vector2(0,46),9,GOLD)
			_badge(c,360,268,result,MINT if enabled and pressed >= 0 else WHITE)
			if enabled and jumps:
				_badge(c,354,14,"REMEMBERED   %d ticks" % (landed+1-pressed),MINT)
		522:
			var action = "SWING" if f < swing+30 else "RECOVERY"
			if f < swing:
				action = "READY"
			elif f >= dodge:
				action = "DODGE" if f < dodge+21 else "DONE"
			_badge(c,108,11,action,MINT if action == "DODGE" else WHITE)
			if command >= 0:
				_badge(c,444,11,"DODGE TAP   %d" % command,GOLD)
			_bar(c,f,110,swing+30,min(swing+70,dodge),Color("c88633"))
		523:
			_badge(c,76,13,"RINGS  %d" % score,GOLD,24)
			if enabled and hit >= 0 and f-hit < 25:
				var radius = (f-hit)*3.+23.
				for i in 9:
					var dir = Vector2.RIGHT.rotated(i*TAU/9.)
					var from = _project(.15,1.02)+radius*dir
					c.draw_line(from,from+16.*dir,GOLD if i%2 else WHITE,6,true)
					c.draw_circle(from+21.*dir,3,MINT)
		527,528:
			var status = "IN FLIGHT" if actor.position.y > 0 else ("LANDED" if landed >= 0 else "READY")
			_badge(c,66,10,status)
			c.draw_line(Vector2(172,_project(0,0).y+3),Vector2(404,_project(0,0).y+3),MINT,3,true)
			if id == 528 and f >= 40 and not playing:
				_badge(c,458,10,"LIFT   tick 40",GOLD)
		529:
			_badge(c,74,14,"RUN" if still < 0 else "STOP",GOLD)
		530:
			if not enabled:
				_hearts(c)
			if hit >= 0 and f-hit < 20:
				_badge(c,463,12,"−1 HEART",RED)
		531:
			if enabled and rings[0].visible:
				var tip = cam.unproject_position(rings[0].position)-Vector2(0,29)
				if tip.x > 8 and tip.x < 568:
					c.draw_colored_polygon([tip,tip+Vector2(-22,-25),tip+Vector2(22,-25)],INK)
					c.draw_colored_polygon([tip-Vector2(0,6),tip+Vector2(-11,-20),tip+Vector2(11,-20)],GOLD)
					_badge(c,tip.x,tip.y-58,"JUMP",GOLD)
		532:
			if enabled and f >= 15 and f < 60:
				var width = clamp((f-14.)/24.,0.,1.)*1.65*324./cam.size
				var foot = _project(.1,0)
				var danger = Rect2(foot-Vector2(width*.5,116),Vector2(width,117))
				c.draw_rect(danger,Color("ff55274c"))
				c.draw_rect(danger,GOLD,false,4)
				_badge(c,foot.x,56,"MOVE   ·   %d" % (60-f),GOLD)
			if hit >= 0:
				_badge(c,288,275,"STRUCK   ·   tick %d" % hit,RED)
		533:
			if enabled:
				_outline(c,strike,GOLD)
				_outline(c,hurt,MINT)
				if strike.intersects(hurt):
					_outline(c,strike.intersection(hurt),RED)
				_badge(c,136,12,"HITBOX",GOLD)
				_badge(c,422,12,"HURTBOX",MINT)
			if f >= 29:
				_badge(c,288,271,"HIT" if hit >= 0 else "MISS",MINT if hit >= 0 else GOLD,22)
		534:
			_hearts(c)
			if enabled and f-last_hurt < 30:
				c.draw_arc(p,70,-PI/2,-PI/2+TAU*(1.-(f-last_hurt)/30.),50,MINT,7,true)
			for i in blows.size():
				_badge(c,105+119*i,270,"BLOCK" if blows[i][1] else "HIT",MINT if blows[i][1] else RED)
		535:
			_hearts(c)
			if pressed >= 0:
				_badge(c,453,12,"BLOCK   tick %d" % pressed,GOLD)
			if hit >= 0:
				var status = "STAGGER   %d" % (96-f) if f < 96 else "RECOVERED"
				_badge(c,288,243,status if parried else "HIT",MINT if parried else RED)
			_bar(c,f,110,52,60,GOLD)
			if parried:
				c.draw_rect(Rect2(313,298,clamp(f-60,0,36)*526./110.,11),MINT)


func _outline(c, rect, tint):
	var box2 = Rect2(_project(rect.position.x,rect.end.y),rect.size*324./cam.size)
	var fill = tint
	fill.a = .2
	c.draw_rect(box2,fill)
	c.draw_rect(box2,INK,false,6)
	c.draw_rect(box2,tint,false,3)
