extends "res://base.gd"
## Orthographic workbench. The courier faces +X and all contact solves use XY.
const Drawing = preload("res://rig_drawing.gd")
const Ribbon = preload("res://rig_ribbon.gd")
const Hair = preload("res://rig_hair.gd")
const IRIS_Z = .59
const REFRACTION = 1. / 1.37
const UPPER = .395
const FORE = .37
const SHOULDER = Vector3(0, 1.03, .33)
const FIRST = Vector2(-1.34, .75)
const LAST = Vector2(.18, 1.17)
const STEP = .23
const HIP = .84
const BOOT = .125
var rig: Skeleton3D
var target: Node3D
var animation: Animation
var overlay
var stick = Vector2.ZERO
var angles = FIRST
var drag = Vector2.ZERO
var lower_step
var ribbon
var eyes = []
var iris
var hair
var subject
var soles = []


func build(n, side, vp):
	super.build(n, side, vp)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("122539")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("daecff")
	env.ambient_light_energy = .64
	sun.rotation_degrees = Vector3(-36, 38, 0)
	sun.shadow_enabled = false
	if id in [359, 477, 478, 493]:
		overlay = Drawing.new()
		add_child(overlay)
	if id in [493, 494]:
		build_hair()
		return
	if id == 497:
		build_eye()
		return
	# Dark slatted wall behind the reach keeps the silhouette and ring legible.
	for i in range(-6, 7):
		box(Vector3(i * .54, 1., -1.), Vector3(.527, 4., .1), "142d43" if i % 2 else "173248")
	for h in [.24, 1.82]:
		box(Vector3(0, h, -.91), Vector3(6, .051, .04), "0e233a")
		for i in range(-5, 6):
			ball(Vector3(i * .54, h, -.88), .013, "496275")
	courier(Vector3.ZERO)
	match id:
		481:
			build_steps()
		492:
			frame_camera(-.69, 1.03, 1.63)
			scarf.visible = false
			sun.light_energy = .95
			env.ambient_light_energy = .42
			lantern(Vector3(-1.62, 1.86, .42), "cefff6", .52, 2.2)
			ribbon = Ribbon.new()
			actor.add_child(ribbon)
			ribbon.setup()
		495:
			frame_camera(0., 1.395, .67)
			for part in actor.get_children():
				if part is MeshInstance3D and part.mesh is SphereMesh and is_equal_approx(part.mesh.radius, .057):
					var lid = ShaderMaterial.new()
					lid.shader = preload("res://shaders/rig_blink.gdshader")
					part.material_override = lid
					part.scale = Vector3(1., 1.16, 1.16)
					eyes.append(lid)
		_:
			build_arm()


func frame_camera(x, y, height):
	cam.size = height
	aim(Vector3(x, y, 3.), Vector3(x, y, 0.))


func build_arm():
	frame_camera(.13, 1.03 if id != 359 else .88, 1.78 if id != 359 else 2.0)
	arms[1].visible = false
	rig = Skeleton3D.new()
	actor.add_child(rig)
	for bone in 2:
		rig.add_bone("shoulder" if bone == 0 else "elbow")
		var rest = SHOULDER if bone == 0 else Vector3(UPPER, 0, 0)
		if bone:
			rig.set_bone_parent(1, 0)
		rig.set_bone_rest(bone, Transform3D(Basis.IDENTITY, rest))
		rig.set_bone_pose_position(bone, rest)
		var part = BoneAttachment3D.new()
		rig.add_child(part)
		part.bone_idx = bone
		var length = UPPER if bone == 0 else FORE
		beam(Vector3.ZERO, Vector3(length, 0, 0), .109 if bone == 0 else .09,
			"dc4223" if bone == 0 else "e7a840", part)
		ball(Vector3.ZERO, .119, "ba3525", part)
		if bone:
			beam(Vector3(.21, 0, 0), Vector3(.255, 0, 0), .102, "fff3b4", part)
			ball(Vector3(length, 0, 0), .139, "652e28", part)
			ball(Vector3(length - .035, .086, .06), .065, "804537", part)
	if id == 359:
		animation = Animation.new()
		animation.length = 100. / 60.
		var track = animation.add_track(Animation.TYPE_VALUE)
		for i in 3:
			animation.track_insert_key(track, i * 50. / 60., [FIRST, Vector2(-.82, 1.56), LAST][i])
		animation.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
	if id == 478:
		hud.visible = true
		hud.text = "Arrows move the hand" if enabled else "Left/right turn shoulder     Up/down bend elbow"
		drag = palm(FIRST)
	if id == 479:
		hud.visible = true
		target = ring(Vector3.ZERO)
		target.scale = Vector3.ONE * .65
		var outline = TorusMesh.new()
		outline.inner_radius = .186
		outline.outer_radius = .359
		# Offset in the ring's local Y points toward the orthographic camera.
		mesh(outline, Vector3(0, -.064, 0), "091727", target)
		target.material_override = material("ffb83e", .4, .1, 1.1)


func palm(pose):
	return Vector2.from_angle(pose.x) * UPPER + Vector2.from_angle(pose.x + pose.y) * FORE


# A signed bend selects a knee facing forward or an elbow pointing down.
func solve(goal: Vector2, length_a: float, length_b: float, bend: float) -> Vector2:
	var c = (goal.length_squared() - length_a * length_a - length_b * length_b) / (2. * length_a * length_b)
	var b = bend * acos(clamp(c, -1., 1.))
	var a = goal.angle() - atan2(length_b * sin(b), length_a + length_b * cos(b))
	return Vector2(a, b)


func tick_arm(f, input, manual):
	var progress = pingpong(f / 100., 1.)
	match id:
		359:
			if manual:
				progress = clamp(.5 + stick.x, 0., 1.)
			if enabled:
				angles = animation.value_track_interpolate(0, progress * animation.length)
			overlay.progress = progress
		477:
			if enabled:
				var swing = .5 - .5 * cos(clock * PI)
				angles.x = lerp(FIRST.x, .18, clamp(.5 + stick.y, 0., 1.) if manual else swing)
		478:
			if manual:
				if enabled:
					drag += input * .011
					drag.x = max(.09, drag.x)
					drag = drag.limit_length(UPPER + FORE)
					angles = solve(drag, UPPER, FORE, 1.)
				else:
					angles = (angles + input * .026).clamp(Vector2(-1.4, 0), Vector2(.4, 1.8))
				overlay.elbow = input.y != 0.
			else:
				# Both rigs hit the same poses. A turns one joint at a time.
				overlay.elbow = progress > .5
				if enabled:
					drag = palm(FIRST).lerp(palm(LAST), smoothstep(0., 1., progress))
					angles = solve(drag, UPPER, FORE, 1.)
				else:
					angles.x = lerp(FIRST.x, LAST.x, smoothstep(.0, .5, progress))
					angles.y = lerp(FIRST.y, LAST.y, smoothstep(.5, 1., progress))
		479:
			var goal = Vector2(.56 + .055 * cos(clock * 3.), .08 + .35 * sin(clock * 4.1))
			if manual:
				goal = (Vector2(.55, .06) + stick).limit_length(UPPER + FORE)
			target.position = SHOULDER + Vector3(goal.x, goal.y, .23)
			if enabled:
				angles = solve(goal, UPPER, FORE, 1.)
			hud.text = "RING REACHED" if palm(angles).distance_to(goal) < .119 else "REACH THE RING"
	rig.set_bone_pose_rotation(0, Quaternion(Vector3.BACK, angles.x))
	rig.set_bone_pose_rotation(1, Quaternion(Vector3.BACK, angles.y))
	if overlay:
		var upper = rig.get_bone_global_pose(0)
		var fore = rig.get_bone_global_pose(1)
		overlay.pose = [cam.unproject_position(upper.origin), cam.unproject_position(fore.origin),
			cam.unproject_position(fore * Vector3(FORE, 0, 0))]
		overlay.queue_redraw()


func build_steps():
	frame_camera(0., .436, 1.18)
	actor.position.y = HIP - .56
	for i in 2:
		legs[i].visible = false
		arms[i].visible = false
		var hip = joint(Vector3(.14 if i == 0 else -.14, HIP, -.06 if i == 0 else .06))
		legs[i] = hip
		var knee = joint(Vector3(.40, 0, 0), hip)
		var foot = joint(Vector3(.39, 0, 0), knee)
		soles.append(foot)
		beam(Vector3.ZERO, knee.position, .104, "315375", hip)
		beam(Vector3.ZERO, foot.position, .091, "234367", knee)
		ball(Vector3.ZERO, .108, "23354b", knee)
		ball(Vector3(0, 0, .067), .071, "dc8c2c", knee)
		ball(Vector3(0, 0, .108), .035, "ffe391", knee)
		box(Vector3(.048, -.024, 0), Vector3(.34, .148, .221), "894328", foot)
		box(Vector3(0, .043, 0), Vector3(.22, .144, .219), "5c3228", foot)
		box(Vector3(0, .09, 0), Vector3(.25, .044, .24), "e69f54", foot)
		box(Vector3(.048, -.105, 0), Vector3(.352, .04, .236), "ffda83", foot)
		var stage = joint(Vector3(.62 if i == 0 else -.62, STEP, 0))
		if i == 1:
			lower_step = stage
		box(Vector3(0, -.26, 0), Vector3(1.235, .52, .56), "355879", stage)
		box(Vector3(0, -.02, 0), Vector3(1.235, .04, .59), "35c6b4", stage)
		for k in range(-4, 5):
			var stripe = box(Vector3(k * .13, -.112, .29), Vector3(.064, .094, .01), "213a52", stage)
			stripe.rotation.z = -.36


func tick_steps(manual):
	lower_step.position.y = .098 + (.18 * stick.y if manual else .09 * cos(clock * PI))
	for i in 2:
		var hip = legs[i]
		var knee = hip.get_child(0)
		var ground = lower_step.position.y if i == 1 and enabled else STEP
		var ankle = Vector2(.315 if i == 0 else -.405, ground + BOOT)
		var pose = solve(ankle - Vector2(hip.position.x, HIP), .40, .39, -1.)
		hip.rotation.z = pose.x
		knee.rotation.z = pose.y
		soles[i].rotation.z = -pose.x - pose.y


func tick(f, keys, manual):
	clock = f / 60.
	var input = Vector2.ZERO
	if manual:
		input = Vector2(keys.x, -keys.z)
		stick = (stick + input * .016).limit_length(.5)
	match id:
		481:
			tick_steps(manual)
		492:
			if enabled and f > 0:
				ribbon.step(f, input)
		493, 494:
			if manual:
				actor.rotation.y = .79 * stick.x
				sun.rotation_degrees.x = -39. + 58. * stick.y
				if overlay:
					overlay.queue_redraw()
		495:
			actor.rotation.y = -PI / 2 + (.53 * stick.x if manual else sin(clock * 2.85) * .24)
			var blink = max(1. - smoothstep(3., 17., abs(f - 45.)), 1. - smoothstep(1., 11., abs(f - 105.)))
			for eye in eyes:
				eye.set_shader_parameter("closed", blink if enabled else 0.)
		497:
			tick_eye(stick.x * 2. if manual else -cos(clock * PI * .9))
		_:
			tick_arm(f, input, manual)


func build_hair():
	hair = Hair.new()
	actor = joint(Vector3.ZERO)
	viewport.msaa_3d = Viewport.MSAA_4X
	sun.rotation_degrees = Vector3(-39, 28, 0)
	sun.light_energy = 1.25
	env.ambient_light_energy = .37
	frame_camera(0., 0., 2.31)
	if id == 493:
		ball(Hair.ORIGIN, 1., "753926", actor, 64).scale = Hair.SCALP
	var fiber = ShaderMaterial.new()
	fiber.shader = preload("res://shaders/rig_hair.gdshader")
	subject = mesh(hair.generate(id == 493, enabled), Vector3.ZERO, fiber, actor)


func build_eye():
	cam.size = 2.52
	iris = ShaderMaterial.new()
	iris.shader = preload("res://shaders/rig_eye.gdshader")
	iris.set_shader_parameter("eta", REFRACTION)
	iris.set_shader_parameter("iris_plane", IRIS_Z)
	iris.set_shader_parameter("cornea", enabled)
	subject = ball(Vector3.ZERO, 1., iris, null, 96)
	var rim = TorusMesh.new()
	rim.inner_radius = .973
	rim.outer_radius = 1.077
	rim.rings = 96
	mesh(rim, Vector3.ZERO, material("e99831", .38, .34)).rotation.x = PI / 2


func tick_eye(sweep):
	# Matched orbit and light in both views. Orthographic rays are parallel,
	# so one bisector locates the specular point on the entire corneal dome.
	aim(Vector3(-.22 * sweep, 0., 1.).normalized() * 3., Vector3.ZERO)
	sun.look_at(-Vector3(1.65 * sweep, .85, 1.13), Vector3.UP)
	var source = sun.global_basis.z
	var observer = cam.global_basis.z
	iris.set_shader_parameter("observer", observer)
	iris.set_shader_parameter("lamp_direction", source)
	iris.set_shader_parameter("glint_normal", (observer + source).normalized())


func verify_implementation() -> bool:
	if id in [493, 494]:
		return subject.mesh == hair.shape and hair.verify(id == 493, enabled)
	if id == 497:
		var n = iris.get_shader_parameter("glint_normal")
		var source = iris.get_shader_parameter("lamp_direction")
		var view = iris.get_shader_parameter("observer")
		if not source.is_equal_approx(sun.global_basis.z) or not view.is_equal_approx(cam.global_basis.z):
			return false
		if not (-source).bounce(n).is_equal_approx(view) or n.z <= IRIS_Z:
			return false
		return (subject.material_override == iris and subject.mesh is SphereMesh
			and iris.get_shader_parameter("cornea") == enabled
			and is_equal_approx(iris.get_shader_parameter("eta"), REFRACTION)
			and is_equal_approx(iris.get_shader_parameter("iris_plane"), IRIS_Z))
	# Existing body controls and blink replays use the common courier.
	return actor != null and cam.transform.is_finite()
