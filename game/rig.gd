extends "res://base.gd"
## Reach the moving brass ring. The shoulder and elbow share a two-link solver.
var rig
var fist
var target
var lids = []
var cloth = []
var previous = []
var strips = []
var arm_a = .395
var arm_b = .37
var animation
var eye_glint = []
var stick = Vector2.ZERO
var base_offset = Vector3(0, 1.03, .33)
const CLOTH = [492, 493, 494]
const FACE = [495, 497]


func build(n, side, vp):
	super.build(n, side, vp)
	box(Vector3(0, -.16, 0), Vector3(11, .32, 7), "a16239")
	for i in range(-10, 11):
		box(Vector3(i * .47, -.002, 0), Vector3(.011, .01, 7), "633c30")
		if i % 3 == 0:
			pipe(Vector3(i * .47, .78, -1.74), .075, .1, 1.56, "603946")
			ball(Vector3(i * .47, 1.57, -1.74), .096, "cc8b37")
		pipe(Vector3(i * .75, -.3, -7), .0, 2.2, 4.9 + sin(i * 2.) * 2.5, "498780")
	for h in [.62, 1.22]:
		beam(Vector3(-5, h, -1.74), Vector3(5, h, -1.74), .056, "613d32")
	crate(Vector3(-2.14, 0, -.5), .92)
	crate(Vector3(2.03, 0, -.8), 1.31)
	lantern(Vector3(.7, 1.5, .54), "ffd67d", 1.4, 3.6)
	courier(Vector3.ZERO)
	if id in FACE:
		actor.rotation.y = -PI / 2
		for s in [-1, 1]:
			var p = Vector3(.436, 1.421, s * .123)
			lids.append(ball(p, .071, "182e3c", actor))
			lids.back().scale = Vector3(.41, .1, 1.)
			var glint = ball(p + Vector3(.021, .022, -.015), .022, material("fffeeb", .19, 0., 2.), actor)
			glint.visible = active([497])
			eye_glint.append(glint)
	if id in CLOTH:
		scarf.visible = id != 492
		var hair = id != 492
		for row in 7 if hair else 3:
			var chain = []
			for k in 10:
				var root = (
					Vector3(-.255, 1.52 + (row % 3) * .026, (row - 3) * .07)
					if hair
					else Vector3(-.28, 1.23 - .059 * row, .05)
				)
				chain.append(root + Vector3(-.098 * k, 0, 0))
			cloth.append(chain)
			previous.append(chain.duplicate())
			var line = []
			for k in 9:
				line.append(
					beam(
						chain[k],
						chain[k + 1],
						.019 if hair else .041,
						("713921" if row % 2 else "ac5d35") if hair else "20bfb5",
						actor
					)
				)
			strips.append(line)
		return
	if id in [481]:
		box(Vector3(.52, .09, 0), Vector3(1.03, .18, 2.), "ffc35c")
		legs[0].position.x = .25
		legs[1].position.x = -.19
		actor.position.y = .18
		return
	if id in FACE:
		return
	arms[1].visible = false
	rig = Skeleton3D.new()
	actor.add_child(rig)
	for bone in 2:
		rig.add_bone("shoulder" if bone == 0 else "elbow")
		var rest = base_offset if bone == 0 else Vector3(arm_a, 0, 0)
		if bone:
			rig.set_bone_parent(1, 0)
		rig.set_bone_rest(bone, Transform3D(Basis.IDENTITY, rest))
		rig.set_bone_pose_position(bone, rest)
		var part = BoneAttachment3D.new()
		rig.add_child(part)
		part.bone_idx = bone
		var length = arm_a if bone == 0 else arm_b
		beam(
			Vector3.ZERO,
			Vector3(length, 0, 0),
			.109 if bone == 0 else .09,
			"dc4223" if bone == 0 else "e7a840",
			part
		)
		ball(Vector3.ZERO, .119, "ba3525", part)
		if bone:
			fist = ball(Vector3(length, 0, 0), .139, "652e28", part)
	target = ring(Vector3(.62, 1., .36))
	target.scale = Vector3.ONE * .61
	animation = Animation.new()
	animation.length = 2.
	var track = animation.add_track(Animation.TYPE_VALUE)
	for time in [0., .45, .74, .99, 1.44, 2.]:
		animation.track_insert_key(track, time, sin(time * 4.7) * .78 - .05)
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
	hud.visible = true


func tick_cloth():
	for j in cloth.size():
		var pts = cloth[j]
		var old = previous[j]
		for i in range(1, pts.size()):
			var current = pts[i]
			var wind = -.008 - .012 * (sin(clock * 6. + i * .22) + 1.)
			var acceleration = Vector3(
				wind, -.012 + .024 * cos(clock * 4.7 + i * .24), .003 * sin(j * 2. + clock)
			)
			pts[i] += (pts[i] - old[i]) * .945 + acceleration
			old[i] = current
		for k in 6:
			for i in range(1, pts.size()):
				var d = pts[i] - pts[i - 1]
				var adjust = (d.length() - .098) * d.normalized()
				pts[i] -= adjust if i == 1 else adjust * .5
				if i > 1:
					pts[i - 1] += adjust * .5
		for k in 9:
			var node = strips[j][k]
			node.position = (pts[k] + pts[k + 1]) * .5
			node.quaternion = Quaternion(Vector3.UP, (pts[k + 1] - pts[k]).normalized())


func tick(f, keys, manual):
	clock = f / 60.
	if manual:
		stick = (stick + Vector2(keys.x, -keys.z) * .026).limit_length(.44)
	aim(Vector3(.22, 1.27, 2.81), Vector3(.0, 1.02, 0))
	if id in [495, 497]:
		aim(Vector3(.14, 1.45, 1.42), Vector3(0, 1.42, 0))
		actor.rotation.y = -PI / 2 + sin(clock * 3.) * .25 + stick.x
		for lid in lids:
			lid.visible = active([495])
			lid.scale.y = clamp(1. - abs(f % 52 - 26) * .19, .001, 1.25)
		return
	if id == 481:
		if enabled:
			legs[1].scale.y = 1. + .18 / .56
		return
	if id in CLOTH:
		if enabled:
			tick_cloth()
		actor.rotation.y = .38 * sin(clock * 2.) + stick.x
		return
	var goal = Vector2(.56 + .094 * cos(clock * 3.), .13 + .335 * sin(clock * 4.1))
	if manual:
		goal = Vector2(.55, 0) + stick
	target.position = base_offset + Vector3(goal.x, goal.y, 0)
	var a = -1.14
	var b = .55
	if active([359, 477]):
		a = animation.value_track_interpolate(0, fmod(clock, 2.))
		b = .42 + sin(clock * 12.) * .35
	if active([478, 479, 480]):
		if id == 480:
			actor.position.y = min(0., goal.y * .6)
			actor.position.x = goal.x * .16
			goal -= Vector2(actor.position.x, actor.position.y)
		b = acos(
			clamp((goal.length_squared() - arm_a * arm_a - arm_b * arm_b) / (2. * arm_a * arm_b), -1., 1.)
		)
		a = goal.angle() - atan2(arm_b * sin(b), arm_a + arm_b * cos(b))
	rig.set_bone_pose_rotation(0, Quaternion(Vector3.BACK, a))
	rig.set_bone_pose_rotation(1, Quaternion(Vector3.BACK, b))
	var palm = Vector2(arm_a * cos(a) + arm_b * cos(a + b), arm_a * sin(a) + arm_b * sin(a + b))
	hud.text = "RING REACHED" if palm.distance_to(goal) < .119 else "REACH THE RING"
