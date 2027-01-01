extends Node2D
## Small lighting experiments. The arrows scrub the action and Space restarts it.
## Fragment programs handle per-pixel experiments. Traversal examples keep the
## samples on the CPU so the overlay can show exactly which nodes were visited.
const W = 576
const H = 324
const INK = Color("122539")
const MID = Color("264662")
const LIGHT = Color("c8e3ef")
const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const RED = Color("ec613a")
const WHITE = Color("f3f9ff")
const DARK = Color("0b1929")
const LIGHT_CASES = [50, 51, 58, 59, 61, 62, 64, 284]
const REFLECTION_CASES = [73, 74, 78, 87, 90, 91, 292]

var id: int
var enabled: bool
var fx: ShaderMaterial
var frame := 0
var phase := 0.0
var offset := 0.0
var test_count := 0
var hit_at := Vector2.ZERO
var tested: Array = []
var triangles: Array = []
var groups: Array = []
var instances: Array = []
var model := []
var depths: Array = []
var visits: Array = []
var visibility: Array = []
var dots := []
var ramp: ImageTexture
var baked: ImageTexture
var baked_image: Image
var screen: Image
var screen_texture: ImageTexture
var sky: Image
var profile: Array = []
var horizons := PackedFloat32Array()
var rims := PackedVector2Array()
var observer := Vector2(275, 241)
var sky_energy := 0.0
var shadow_shapes: Array = []
var lift := 0.0
var tilt := 0.0
var foot := Vector2.ZERO
var limbs: Array = []
var neck := Vector2.ZERO
var elbow := Vector2.ZERO
var hand := Vector2.ZERO
var ray_delta := 0.0
var reflection_colors := PackedColorArray()
var reflected_cell := -1
var blas: Dictionary = {}
var tlas: Dictionary = {}
var old_blas := 0
var refits := 0
var aa_offsets := PackedVector2Array()
var height_image: Image
var previous_samples := PackedFloat32Array()
var previous_t := -1.0
var rejected := 0
var history_updates := 0
var raw_noise := PackedFloat32Array()
var repeat_rank := PackedInt32Array()
const HIST_W = 216
const HIST_H = 122
const LAMP_SAMPLES = 13
const GROVE = [Vector3(175, 0, 394), Vector3(344, 0, 438)]
var light_vector := Vector3.ZERO
var crate_center := Vector3.ZERO
var wave_terms := PackedVector4Array()
var rail_passed := false
var offscreen_lamp := false
var filter_radius := 0
var contact_transition := false
var left_rail_cast := false


func build(n: int, side: bool, _vp: SubViewport):
	id = n
	enabled = side
	if id in LIGHT_CASES or id in REFLECTION_CASES:
		fx = ShaderMaterial.new()
		if id in LIGHT_CASES:
			fx.shader = preload("res://shaders/occlusion_light.gdshader")
		else:
			fx.shader = preload("res://shaders/occlusion_reflect.gdshader")
		fx.set_shader_parameter("mode", id)
		fx.set_shader_parameter("effect", enabled)
		if id in [62, 64]:
			bake_flutes()
		if id in [58, 59]:
			rasterize_slots()
		if id in [91, 292]:
			filter_radius = 3 if id == 91 else 6
			fx.set_shader_parameter("filter_radius", filter_radius)
		if id == 51:
			fx.set_shader_parameter("trees", PackedVector3Array(GROVE))
		if id in [73, 74]:
			init_sky()
		if id == 78:
			for j in 5:
				for i in 5:
					aa_offsets.append((Vector2(i, j) - Vector2(2, 2)) * 0.2)
			fx.set_shader_parameter("aa_offsets", aa_offsets)
		var canvas := ColorRect.new()
		canvas.size = Vector2(W, H)
		canvas.material = fx
		canvas.show_behind_parent = true
		add_child(canvas)
	if id == 93:
		make_distribution()
	if id in [79, 80, 81, 82]:
		grow_forest()


func tick(f, keys, manual):
	if manual:
		frame = clampi(frame + (keys.x - keys.z) * 2, 0, 120)
		if keys.jump:
			frame = 0
	else:
		frame = mini(f, 120)
	phase = frame / 120.0
	offset = smoothstep(0.05, 0.92, phase)
	if fx:
		fx.set_shader_parameter("progress", phase)
		fx.set_shader_parameter("shift", offset)
	if id in [49, 52]:
		cast_actor_shadows()
	elif id in [50, 284]:
		update_depth_buffer()
	elif id == 51:
		light_vector = Vector3(-1.0 + 2.0 * offset, 1.0, -0.55).normalized()
		fx.set_shader_parameter("sun_direction", light_vector)
	elif id == 61:
		crate_center = Vector3(299, 54, 259.0 - 120.0 * offset)
		fx.set_shader_parameter("crate_center", crate_center)
	elif id == 87:
		wave_terms = PackedVector4Array([
			Vector4(1.0, 0.35, 0.21, phase * 3.0),
			Vector4(-0.37, 1.0, 0.21, -phase * 3.4),
			Vector4(0.63, 1.35, 0.043, -phase * 0.4)])
		fx.set_shader_parameter("waves", wave_terms)
	elif id in [73, 74]:
		update_shore()
	elif id == 90 and (manual or frame % 5 == 0) and previous_t != phase:
		update_history()
	elif id == 65:
		measure_valley()
	elif id in [79, 80, 81]:
		fire()
	elif id == 82:
		move_tree()
	elif id == 67:
		search_depth()
	queue_redraw()


func _draw():
	match id:
		49: boot()
		51, 61: tag(Vector2(403, 10), "Field slice")
		52: crouch()
		58: tag(Vector2(17, 14), "Horizon model")
		59: tag(Vector2(17, 14), "Shallow   →   deep")
		64: tag(Vector2(18, 182), "Three grooves")
		65: valley()
		67: reflection_probe()
		73:
			tag(Vector2(6, 270), "Ray pixels")
			var first := int(ceil((340.0 / 441.0) * 120.0))
			if frame >= first and frame <= first + 16 and enabled:
				tag(Vector2(15, 12), "Ray handoff", MINT)
		74:
			tag(Vector2(12, 13), "One sample")
			tag(Vector2(305, 13), "32 samples")
		78: tag(Vector2(16, 12), "Native pixel crop")
		79, 80, 81, 82: forest()
		87: tag(Vector2(12, 11), "Underwater")
		90:
			if frame >= 100:
				tag(Vector2(16, 16), "Motion paused")
		91: tag(Vector2(16, 14), "Cross-bilateral" if enabled else "One sample")
		93: distribution()
		292: tag(Vector2(16, 14), "Guided model" if enabled else "Box filter")


func label(p: Vector2, s: String, size := 18, c := WHITE):
	draw_string(ThemeDB.fallback_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)


func tag(p: Vector2, s: String, c := WHITE):
	var w := ThemeDB.fallback_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	draw_rect(Rect2(p, Vector2(w + 22, 32)), Color("102336ee"))
	label(p + Vector2(11, 22), s, 17, c)


func line(a, b, color, thick := 2.0):
	draw_line(a, b, color, thick, true)


func capsule(a, b, r, color):
	line(a, b, color, 2.0 * r)
	draw_circle(a, r, color, true, -1, true)
	draw_circle(b, r, color, true, -1, true)


func ellipse(p, r, c):
	draw_set_transform(p, 0, r)
	draw_circle(Vector2.ZERO, 1, c, true, -1, true)
	draw_set_transform(Vector2.ZERO)


func poly(points, color):
	draw_colored_polygon(PackedVector2Array(points), color)


func yard():
	draw_rect(Rect2(0, 0, W, H), Color("417a97"))
	for i in 9:
		var x := i * 74 - 35
		var h := 24 + i * 17 % 45
		draw_rect(Rect2(x, 102 - h, 67, h), Color("30526a"))
		for j in 3:
			draw_rect(Rect2(x + 10 + j * 16, 112 - h, 8, 9), Color("78a8b9"))
	draw_rect(Rect2(0, 92, W, 22), MID)
	draw_rect(Rect2(0, 96, W, 4), GOLD)
	draw_rect(Rect2(0, 114, W, 212), Color("b2cbcd"))
	for i in 10:
		line(Vector2(46 + i * 56, 114), Vector2(-440 + i * 167, H), Color("86a7b0"))
	for y in [139, 182, 252]:
		line(Vector2(0, y), Vector2(W, y), Color("86a7b0"))


# A light sample projects an actual silhouette onto the receiving plane.
# Trim the contact pass to a shallow height interval above the floor.
func cast_actor_shadows():
	shadow_shapes.clear()
	if id == 49:
		lift = 106.0 * (1.0 - smoothstep(0, 0.52, phase))
		tilt = -0.23 * (1.0 - smoothstep(0.50, 0.78, phase))
		foot = Vector2(108 + 61 * offset, 244 - lift)
	else:
		update_limbs()
	if not enabled:
		return
	for i in LAMP_SAMPLES:
		var disk := Vector2.from_angle(float(i) * 2.399963) * sqrt((i + 0.5) / LAMP_SAMPLES)
		if id == 49:
			cast_treads(Vector2(0.48, -0.42) + disk * 0.54)
		else:
			cast_limbs(Vector2(0.0, 0.35) + disk * 0.40)
	if id == 49 and shadow_shapes.size() > 0 and shadow_shapes.size() < 11 * LAMP_SAMPLES:
		contact_transition = true


func cast_treads(direction: Vector2):
	const REACH = 24.0
	for j in 11:
		var a := float(j * 25 - 1)
		var b := a + 21.0
		var ha := lift - sin(tilt) * a
		var hb := lift - sin(tilt) * b
		if ha >= REACH:
			continue
		if hb > REACH:
			b = lerpf(a, b, (REACH - ha) / (hb - ha))
			hb = REACH
		var p := Vector2(foot.x + a * cos(tilt), 246) + direction * ha
		var q := Vector2(foot.x + b * cos(tilt), 246) + direction * hb
		var extent := Vector2(0, 9)
		shadow_shapes.append(PackedVector2Array([p - extent, q - extent, q + extent, p + extent]))


# A capsule is the convex hull of two equal spheres. For oblique parallel
# rays, the projected sphere has shape matrix I + direction * direction^T.
func cast_limbs(direction: Vector2):
	var base := shadow_shapes.size()
	var stretch := 1.0 / (1.0 + sqrt(1.0 + direction.length_squared()))
	var ring := PackedVector2Array()
	for i in 16:
		var u := Vector2.from_angle(TAU * i / 16.0)
		ring.append(u + direction * u.dot(direction) * stretch)
	for limb in limbs:
		var polygon := PackedVector2Array()
		for p in [limb[0], limb[1]]:
			var center := Vector2(p.x, 0.0) + direction * maxf(float(limb[2]), 259.0 - p.y)
			for u in ring:
				var point: Vector2 = center + u * limb[2]
				polygon.append(Vector2(point.x, 255.0 + point.y * 0.54))
		var shape := Geometry2D.convex_hull(polygon)
		shape.remove_at(shape.size() - 1)
		# Use the union so two connected limbs never occlude one ray twice.
		for j in range(shadow_shapes.size() - 1, base - 1, -1):
			var merged := Geometry2D.merge_polygons(shadow_shapes[j], shape)
			if merged.size() == 1:
				shape = merged[0]
				shadow_shapes.remove_at(j)
		shadow_shapes.append(shape)


func draw_actor_shadows():
	# Accumulate attenuation over the sampled disk.
	for shape in shadow_shapes:
		poly(shape, Color(0.02, 0.08, 0.14, 0.104))


func boot():
	yard()
	# Both views keep a broad, offset cast shadow.
	for i in 9:
		ellipse(Vector2(355 + 42 * offset, 213), Vector2(159 + i * 4, 21 + i * 2), Color(0.08, 0.17, 0.26, 0.067))
	draw_actor_shadows()
	draw_set_transform(foot, tilt)
	draw_rect(Rect2(5, -300, 114, 232), MID)
	draw_rect(Rect2(14, -296, 26, 212), Color("356184"))
	draw_rect(Rect2(-7, -164, 138, 38), RED)
	draw_rect(Rect2(-7, -160, 138, 7), GOLD)
	poly([Vector2(-6, -119), Vector2(119, -119), Vector2(151, -76), Vector2(237, -59), Vector2(265, -28), Vector2(265, -10), Vector2(-6, -10)], Color("a45631"))
	draw_rect(Rect2(-6, -123, 131, 18), Color("623b31"))
	draw_rect(Rect2(6, -94, 64, 60), Color("ce7641"))
	draw_rect(Rect2(13, -86, 50, 44), Color("814632"))
	for j in 3:
		line(Vector2(85 + j * 14, -93 + j * 15), Vector2(126 + j * 14, -102 + j * 15), GOLD, 8)
	poly([Vector2(173, -68), Vector2(242, -58), Vector2(265, -34), Vector2(265, -18), Vector2(183, -18)], MID)
	draw_rect(Rect2(-8, -26, 277, 19), INK)
	draw_rect(Rect2(-8, -26, 277, 5), GOLD)
	for i in 11:
		draw_rect(Rect2(i * 25 - 1, -11, 21, 11), INK)
	draw_set_transform(Vector2.ZERO)


func update_limbs():
	var bend := smoothstep(0.03, 0.76, phase)
	var hip := Vector2(264 - 31 * bend, 157 + 37 * bend)
	neck = Vector2(269 + 63 * bend, 92 + 50 * bend)
	elbow = Vector2(346 + 29 * bend, 134 + 92 * bend)
	hand = Vector2(412 + 33 * bend, 126 + 72 * bend)
	var knee := Vector2(311 + 10 * bend, 200 + 9 * bend)
	limbs = [
		[hip, Vector2(196, 201 + 27 * bend), 16, MID],
		[Vector2(196, 201 + 27 * bend), Vector2(156, 248), 14, INK],
		[neck, hip, 33, RED],
		[hip, knee, 19, MID],
		[knee, Vector2(263, 248), 15, INK],
		[neck, elbow, 16, Color("d44a33")],
		[elbow, hand, 13, GOLD]
	]


func crouch():
	yard()
	for p in [Vector2(157, 259), Vector2(267, 259)]:
		ellipse(p, Vector2(38, 7), Color("577886"))
	draw_actor_shadows()
	for limb in limbs:
		capsule(limb[0], limb[1], limb[2] + 2, INK)
		capsule(limb[0], limb[1], limb[2], limb[3])
	for x in [156, 263]:
		capsule(Vector2(x, 247), Vector2(x + 23, 247), 12, DARK)
	capsule(elbow, elbow + Vector2(1, 0), 17, INK)
	draw_circle(hand, 16, DARK)
	var head := neck + Vector2(18, -42)
	draw_circle(head, 36, GOLD)
	capsule(head + Vector2(-2, -4), head + Vector2(31, -4), 16, INK)
	draw_circle(head + Vector2(23, -4), 6, MINT)
	line(neck + Vector2(-21, -16), neck + Vector2(19, 3), MINT, 12)
	if enabled and frame >= 44 and frame <= 81:
		for limb in limbs:
			capsule(limb[0], limb[1], limb[2], Color("39dfc694"))
			line(limb[0], limb[1], WHITE, 3)
			draw_circle(limb[0], 5, WHITE)
		tag(Vector2(14, 12), "Limb capsules", MINT)


# Bake visibility on the actual height profile. The flutes are extruded
# along Y, so each crest casts a horizon extending along that entire axis.
func bake_flutes():
	var width := 384 if id == 62 else 24
	height_image = Image.create(width, 1, false, Image.FORMAT_RF)
	for i in width:
		var x := float(i % 64) + 0.5
		var h := 23.0 * smoothstep(7.0, 12.0, minf(x, 64.0 - x))
		if id == 64:
			h = 9.0 * smoothstep(2.0, 9.0, absf(fposmod(x + 12.0, 24.0) - 12.0))
		height_image.set_pixel(i, 0, Color(h, 0, 0))
	fx.set_shader_parameter("height_map", ImageTexture.create_from_image(height_image))
	if id == 64:
		return
	baked_image = Image.create(width, 1, false, Image.FORMAT_RF)
	for x in width:
		var z := height_image.get_pixel(x, 0).r
		var visible := 1.0
		for side in [-1, 1]:
			var slope := 0.0
			for step in range(1, 65):
				var i: int = x + side * step
				if i < 0 or i >= width:
					break
				slope = maxf(slope, (height_image.get_pixel(i, 0).r - z) / step)
			# Integrate projected solid angle for a uniform diffuse sky.
			visible -= 0.5 * sin(atan(slope))
		baked_image.set_pixel(x, 0, Color(visible, 0, 0))
	baked = ImageTexture.create_from_image(baked_image)
	fx.set_shader_parameter("flutes", baked)


func measure_valley():
	profile = [Vector2(0, 124), Vector2(68, 78), Vector2(134, 152), Vector2(185, 166), Vector2(222, 241), Vector2(320, 241), Vector2(355, 217), Vector2(397, 193 - 166 * offset), Vector2(545, 167), Vector2(W, 142)]
	horizons = PackedFloat32Array([0.0, 0.0])
	rims = PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
	for point in profile:
		var i := int(point.x > observer.x)
		var angle := atan2(observer.y - point.y, absf(observer.x - point.x))
		if angle > horizons[i]:
			horizons[i] = angle
			rims[i] = point
	# Extrude this section along the valley. Integrate blocked solid angle
	# across a full azimuthal sweep rather than one pair of horizon angles.
	sky_energy = 0.0
	for azimuth in 64:
		var dx := cos(TAU * (azimuth + 0.5) / 64.0)
		var elevation := atan(tan(horizons[int(dx > 0)]) * absf(dx))
		sky_energy += (1.0 - sin(elevation)) / 64.0


func valley():
	draw_rect(Rect2(0, 0, W, H), Color("7bc6db"))
	draw_circle(Vector2(259, 53), 26, Color("fff2cc"))
	for i in 11:
		var x := i * 64 - 40
		poly([Vector2(x - 88, 250), Vector2(x, 87 + 31 * sin(i)), Vector2(x + 113, 250)], Color("5595af"))
	var terrain := profile.duplicate()
	terrain.append_array([Vector2(W, H), Vector2(0, H)])
	poly(terrain, MID)
	draw_polyline(PackedVector2Array(profile), MINT, 5, true)
	for i in 2:
		line(observer, rims[i], GOLD, 4)
		draw_circle(rims[i], 6, WHITE)
	var opening: float = PI - horizons[0] - horizons[1]
	draw_arc(observer, 76, PI + horizons[0], TAU - horizons[1], 36, WHITE, 4, true)
	var energy := sky_energy if enabled else 1.0
	draw_rect(Rect2(222, 238, 98, 32), INK.lerp(Color("ffe7aa"), energy))
	draw_circle(observer, 10, INK)
	draw_circle(observer, 6, WHITE)
	tag(Vector2(15, 275), "Sky opening   %d°" % roundi(rad_to_deg(opening)))
	tag(Vector2(385, 275), "Probe shaded" if enabled else "Probe fixed")


# One row of a miniature depth buffer, in increasing distance from the eye.
# A cell is empty when the ray's furthest sample still precedes its minimum depth.
func search_depth():
	var row := PackedFloat32Array()
	reflection_colors.clear()
	reflected_cell = -1
	# Compute the ray from the tilted mirror normal in the depth slice.
	var mirror_angle := PI / 4.0 + 0.5 * atan((1.47 + 0.42 * phase) / 8.0)
	var direction := Vector2.DOWN.bounce(Vector2(sin(mirror_angle), -cos(mirror_angle)))
	ray_delta = 8.0 * direction.y / direction.x
	for i in 64:
		var z := 146.0 + 10 * cos(i * 0.37)
		if i >= 9 and i <= 16:
			z = 84
		elif i >= 45 and i <= 50:
			z = 88 - (i - 45) * 5
		row.append(z)
		reflection_colors.append(GOLD.lerp(RED, (i - 45) * 0.16) if i >= 45 and i <= 50 else Color("466e8a"))
	depths = [row]
	for level in 4:
		var coarse := PackedFloat32Array()
		for i in range(0, row.size(), 2):
			coarse.append(minf(row[i], row[i + 1]))
		depths.append(coarse)
		row = coarse
	visits.clear()
	test_count = 0
	var cell := 0
	while cell < 64:
		var level := 4 if enabled else 0
		while cell % (1 << level) != 0:
			level -= 1
		while true:
			var span := 1 << level
			var front: float = depths[level][cell >> level]
			var crossing := ray_depth(cell + span - 1) >= front
			test_count += 1
			visits.append([cell, span, level, crossing])
			if not crossing:
				cell += span
				break
			if level == 0:
				reflected_cell = cell
				hit_at = Vector2(36 + 8 * cell, 64 + front)
				return
			level -= 1


func ray_depth(cell: int) -> float:
	return 9 + cell * ray_delta


func reflection_probe():
	draw_rect(Rect2(0, 0, W, H), INK)
	tag(Vector2(16, 9), "%d depth reads" % test_count, MINT if enabled else GOLD)
	tag(Vector2(356, 9), "One reflected ray")
	for i in 64:
		var y: float = 64 + depths[0][i]
		var c := reflection_colors[i]
		draw_rect(Rect2(32 + 8 * i, y, 8, 225 - y), c)
	line(Vector2(36, 73), hit_at, WHITE, 2)
	for read in visits:
		var x: int = 32 + 8 * read[0]
		var y: float = 64 + ray_depth(read[0])
		var size: int = 8 * read[1]
		var color := GOLD if read[3] else MINT
		if read[2] == 0:
			draw_circle(Vector2(x + 4, y), 3.5, color)
		else:
			var end := Vector2(x + size - 1, 64 + ray_depth(read[0] + read[1] - 1))
			line(Vector2(x + 1, y), end, color, 5)
			line(Vector2(x, y - 5), Vector2(x, y + 5), color)
		draw_rect(Rect2(x, 272 - 10 * read[2], size - 2, 7), color)
	draw_circle(Vector2(36, 73), 8, MINT)
	draw_circle(hit_at, 10, WHITE, false, 3, true)
	# One-column return sample mirrored in a narrow wet surface.
	draw_rect(Rect2(32, 288, 512, 32), Color("214f67"))
	for i in range(45, 51):
		var h: float = (100 - depths[0][i]) * 0.77
		draw_rect(Rect2(32 + 8 * i, 288, 8, h), reflection_colors[i])
	label(Vector2(38, 311), "Returned color", 16)
	draw_rect(Rect2(187, 295, 116, 19), reflection_colors[reflected_cell])


# Shared triangle mesh for the TLAS/BLAS experiment. Keep both local and
# world-space traversal explicit. Sizes below are counted from actual calls.
func grow_forest():
	for tier in 3:
		var half := 26.0 + tier * 8
		var y := tier * 23.0
		for side in [-1, 1]:
			model.append(PackedVector2Array([Vector2(0, y), Vector2(half * side, y + 47), Vector2(0, y + 47)]))
	model.append(PackedVector2Array([Vector2(-7, 93), Vector2(7, 93), Vector2(7, 117)]))
	model.append(PackedVector2Array([Vector2(-7, 93), Vector2(7, 117), Vector2(-7, 117)]))
	instances = [Vector2(112, 109), Vector2(219, 99), Vector2(356, 78), Vector2(478, 42)]
	for i in instances.size():
		groups.append(Rect2(instances[i] + Vector2(-42, 0), Vector2(84, 117)))
		triangles.append(model if id == 82 and enabled else world_mesh(instances[i]))
	if id == 82 and enabled:
		var local_bounds := []
		for tri in model:
			var bounds := Rect2(tri[0], Vector2.ZERO)
			for point in tri:
				bounds = bounds.expand(point)
			local_bounds.append(bounds)
		blas = make_bvh(local_bounds, 0, model.size())
		old_blas = hash(blas)
		for i in groups.size():
			groups[i] = Rect2(blas.bounds.position + instances[i], blas.bounds.size)
		tlas = make_bvh(groups, 0, instances.size())


func world_mesh(at: Vector2):
	var result := []
	for tri in model:
		var world := PackedVector2Array()
		for p in tri:
			world.append(p + at)
		result.append(world)
	return result


# Contiguous leaves follow the original spatial order, left to right in
# the top-level tree and crown to trunk in the reusable model tree.
func make_bvh(boxes: Array, first: int, end: int) -> Dictionary:
	if end == first + 1:
		return {"bounds": boxes[first], "index": first}
	var middle := (first + end) >> 1
	var left := make_bvh(boxes, first, middle)
	var right := make_bvh(boxes, middle, end)
	return {"bounds": left.bounds.merge(right.bounds), "left": left, "right": right, "pivot": middle}


func refit(node: Dictionary, index: int):
	if node.has("index"):
		node.bounds = groups[index]
		refits += 1
	else:
		refit(node.left if index < node.pivot else node.right, index)
		node.bounds = node.left.bounds.merge(node.right.bounds)


func trace_bvh(node: Dictionary, upper: bool, shift: Vector2):
	var start := Vector2(22, 43) - shift
	var end := ray_end() - shift
	if not box_hit(node.bounds, start, end):
		return
	if node.has("index"):
		if upper:
			tested.append(node.index)
			trace_bvh(blas, false, instances[node.index])
		else:
			test_count += 1
			var crossing := leaf_hit(start, end, model[node.index]) + shift
			if crossing.x < hit_at.x:
				hit_at = crossing
	else:
		trace_bvh(node.left, upper, shift)
		trace_bvh(node.right, upper, shift)


func move_tree():
	var current := Vector2(356 + 20 * offset, 28 + 85 * offset)
	var moved: bool = current != instances[2]
	instances[2] = current
	tested.clear()
	test_count = 0
	hit_at = ray_end()
	if enabled:
		if moved:
			groups[2] = Rect2(current + blas.bounds.position, blas.bounds.size)
			refit(tlas, 2)
		trace_bvh(tlas, true, Vector2.ZERO)
	else:
		if moved:
			triangles[2] = world_mesh(current)
			groups[2] = Rect2(current + Vector2(-42, 0), Vector2(84, 117))
		for mesh in triangles:
			for tri in mesh:
				test_count += 1
				var point := leaf_hit(Vector2(22, 43), ray_end(), tri)
				if point.x < hit_at.x:
					hit_at = point


func ray_end() -> Vector2:
	if id == 82:
		return Vector2(555, 120)
	return Vector2(555, 56 + 73 * offset)


func leaf_hit(start: Vector2, end: Vector2, tri: PackedVector2Array) -> Vector2:
	var nearest := end
	for k in 3:
		var cross_point = Geometry2D.segment_intersects_segment(start, end, tri[k], tri[(k + 1) % 3])
		if cross_point != null and cross_point.x < nearest.x:
			nearest = cross_point
	return nearest


func box_hit(rect: Rect2, start: Vector2, end: Vector2) -> bool:
	var direction := end - start
	var enter := (rect.position - start) / direction
	var leave := (rect.end - start) / direction
	return maxf(maxf(enter.x, enter.y), 0.0) <= minf(minf(leave.x, leave.y), 1.0)


func fire():
	var start := Vector2(22, 43)
	var end := ray_end()
	tested.clear()
	test_count = 0
	hit_at = end
	if id == 80 and not enabled:
		# Build a visibility pass for a fan of 56 directions before reading
		# the entry for this pixel. The other side traces only that entry.
		visibility.clear()
		tested = [0, 1, 2, 3]
		for k in 56:
			var target := end + Vector2(0, (k - 28) * 6)
			var closest := target
			for group in triangles:
				for tri in group:
					var point := leaf_hit(start, target, tri)
					test_count += 1
					if point.x < closest.x:
						closest = point
			visibility.append(closest)
		hit_at = visibility[28]
		return
	for pair in [0, 2]:
		var parent: Rect2 = groups[pair].merge(groups[pair + 1])
		if enabled and id == 81 and not box_hit(parent, start, end):
			continue
		for i in range(pair, pair + 2):
			if id == 81 and enabled and not box_hit(groups[i], start, end):
				continue
			tested.append(i)
			for tri in triangles[i]:
				test_count += 1
				var collision := leaf_hit(start, end, tri)
				if collision.x < hit_at.x:
					hit_at = collision


func forest():
	draw_rect(Rect2(0, 0, W, H), INK)
	var start := Vector2(22, 43)
	if id == 81:
		for i in [0, 2]:
			var bounds: Rect2 = groups[i].merge(groups[i + 1]).grow(6)
			var color := MINT if i in tested or (i + 1) in tested else Color("66798b")
			draw_rect(bounds, color, false, 2)
	for i in instances.size():
		var selected := i == 2 if id == 82 else i in tested
		var outline := MINT if selected else Color("526d83")
		if id in [81, 82]:
			draw_rect(groups[i], outline, false, 2)
		var mesh: Array = triangles[i]
		if enabled and id == 82:
			mesh = model
			draw_set_transform(instances[i])
		for j in mesh.size():
			var color: Color = [Color("27b399"), Color("187e76"), Color("159579"), Color("12645d"), Color("16846f"), Color("165458"), Color("b67738"), Color("815232")][j]
			if id == 81 and not selected:
				color = MID.lerp(LIGHT, (j % 2 + 1) * 0.12)
			if id == 82 and selected and not enabled:
				color = color.lerp(GOLD, 0.55)
			poly(mesh[j], color)
			if id != 82 or not enabled:
				for k in 3:
					line(mesh[j][k], mesh[j][(k + 1) % 3], INK, 1)
		draw_set_transform(Vector2.ZERO)
		if id == 82 and selected:
			draw_rect(groups[i].grow(3), GOLD, false, 3)
	if id == 82:
		draw_dashed_line(start, ray_end(), Color("819aaf"), 2, 6)
		line(start, hit_at, GOLD, 3)
		draw_circle(start, 6, GOLD)
		draw_circle(hit_at, 9, WHITE, false, 3, true)
		if enabled:
			draw_rect(tlas.left.bounds.grow(5), MID.lightened(0.19), false, 2)
			draw_rect(tlas.right.bounds.grow(5), MINT, false, 2)
		tag(Vector2(12, 246), "Where each tree stands" if enabled else "World triangles", GOLD)
		label(Vector2(24, 304), "One placement moves" if enabled else "Eight triangles move", 18)
		if enabled:
			draw_set_transform(Vector2(393, 236), 0, Vector2(0.63, 0.63))
			for tri in model:
				poly(tri, MINT)
				for k in 3:
					line(tri[k], tri[(k + 1) % 3], INK)
			draw_set_transform(Vector2.ZERO)
			label(Vector2(432, 280), "One tree", 18, MINT)
		return
	draw_dashed_line(start, ray_end(), Color("819aaf"), 2, 6)
	line(start, hit_at, GOLD, 4)
	draw_circle(start, 8, GOLD)
	draw_circle(hit_at, 10, WHITE, false, 3, true)
	draw_circle(hit_at, 4, RED)
	if id == 81:
		tag(Vector2(14, 251), "%d triangle tests" % test_count, MINT if enabled else GOLD)
		label(Vector2(25, 308), "Gray branches skipped" if enabled else "Every triangle checked", 17)
	elif id == 80:
		tag(Vector2(13, 250), "Pixel asks directly" if enabled else "Read shadow pass", MINT)
		label(Vector2(25, 303), "Lamp blocked" if hit_at != ray_end() else "Lamp visible", 17)
		if enabled:
			line(hit_at, Vector2(391, 256), MINT)
			tag(Vector2(284, 254), "Hit at x = %d" % roundi(hit_at.x), MINT)
		else:
			for k in 56:
				var hit: bool = visibility[k].x < ray_end().x
				draw_rect(Rect2(269 + k * 5, 254, 5, 36), MID if hit else GOLD)
			draw_rect(Rect2(409, 251, 6, 42), WHITE, false, 2)
			label(Vector2(280, 311), "Visibility buffer", 16)
	else:
		# Hardware case only illustrates routing. Both panels use the CPU
		# ray above and make no timing or hardware measurement.
		tag(Vector2(14, 237), "Teaching model", WHITE)
		var blocks := ["Issue ray", "Ray unit" if enabled else "Shader", "Hit" if hit_at != ray_end() else "Miss"]
		for i in blocks.size():
			var x := 20 + i * 186
			draw_rect(Rect2(x, 273, 145, 36), MINT if enabled and i == 1 else MID)
			label(Vector2(x + 24, 298), blocks[i], 19, INK if enabled and i == 1 else WHITE)
			if i < 2:
				label(Vector2(x + 153, 298), "→", 22, GOLD)
		draw_circle(Vector2(20 + 515 * fmod(phase * 2, 1.0), 270), 7, GOLD)


# Rank 32 x 32 cells by random choice or by largest nearest-neighbor distance
# among a random set of candidates. Distances wrap so the ramp tiles cleanly.
func make_distribution():
	var rng := RandomNumberGenerator.new()
	rng.seed = 5441
	var remaining := []
	var dist := PackedFloat32Array()
	for i in 1024:
		remaining.append(i)
		dist.append(2048.0)
	var img := Image.create(124, 124, false, Image.FORMAT_RGBA8)
	var rank := PackedInt32Array()
	rank.resize(1024)
	for k in 1024:
		var best := rng.randi_range(0, remaining.size() - 1)
		if enabled:
			for j in 18:
				var candidate := rng.randi_range(0, remaining.size() - 1)
				if dist[remaining[candidate]] > dist[remaining[best]]:
					best = candidate
		var chosen: int = remaining.pop_at(best)
		rank[chosen] = k
		var p := Vector2i(chosen % 32, chosen >> 5)
		if k < 124:
			dots.append(Vector2(p))
		if enabled:
			for i in remaining:
				var dx := absi((i % 32) - p.x)
				var dy := absi((i >> 5) - p.y)
				dx = mini(dx, 32 - dx)
				dy = mini(dy, 32 - dy)
				dist[i] = minf(dist[i], dx * dx + dy * dy)
	for y in 124:
		for x in 124:
			var threshold := rank[(y % 32) * 32 + x % 32] / 1024.0
			img.set_pixel(x, y, MINT if threshold < (x + 0.5) / 124.0 else INK)
	repeat_rank = rank
	ramp = ImageTexture.create_from_image(img)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func distribution():
	draw_rect(Rect2(0, 0, W, H), INK)
	for p in dots:
		draw_circle(Vector2(24, 18) + p * 8.25, 3.5, MINT, true, -1, true)
	draw_texture_rect(ramp, Rect2(305, 21, 248, 248), false)
	label(Vector2(26, 307), "124 samples", 18)
	label(Vector2(316, 307), "Shaded ramp", 18)


func upload_screen():
	if screen_texture == null:
		screen_texture = ImageTexture.create_from_image(screen)
		fx.set_shader_parameter("screen_data", screen_texture)
	else:
		screen_texture.update(screen)


# RGB stores the first visible surface and A its orthographic height.
# Clip at rasterization, so no screen ray can access an off-screen blocker.
func update_depth_buffer():
	if screen == null:
		screen = Image.create(W, H, false, Image.FORMAT_RGBA8)
	screen.fill(Color(0, 0, 0, 0))
	if id == 50:
		var x := roundi(274 - 299 * offset)
		for y in [60, 156, 252]:
			screen.fill_rect(Rect2i(x - 14, y - 11, 28, 22), Color(GOLD, 126.0 / 255.0))
		screen.fill_rect(Rect2i(x - 6, 32, 12, 260), Color(MINT, 108.0 / 255.0))
		if x >= 0 and screen.get_pixel(x, 140).a > 0.4:
			rail_passed = true
			left_rail_cast = left_rail_cast or rail_blocked(Vector2(86, 155))
	else:
		var x := roundi(144 + 294 * offset)
		screen.fill_rect(Rect2i(x - 54, 156, 108, 108), Color("dc311c60"))
		screen.fill_rect(Rect2i(x - 50, 160, 100, 100), Color("ff734060"))
		screen.fill_rect(Rect2i(x - 42, 168, 84, 84), Color("e8311c60"))
		for y in range(-41, 42):
			var left := maxi(-42, -y - 8)
			var right := mini(42, -y + 9)
			screen.fill_rect(Rect2i(x + left, 210 + y, right - left, 1), Color("ff734060"))
	upload_screen()


# A software color/depth pass for the quay, kept separate from the mirror.
# The shoreline plane is at depth 1 and the lighthouse facade at 0.8.
func init_sky():
	var width := W if id == 73 else W / 2
	sky = Image.create(width, 162, false, Image.FORMAT_RGBA8)
	for y in 162:
		var color := Color("215c91").lerp(Color("c9e6e0"), y / 162.0)
		sky.fill_rect(Rect2i(0, y, width, 1), color)
	for i in range(0, width, 56):
		var y := 82 + (i * 3 + 13) % 53
		sky.fill_rect(Rect2i(i, y, 56, 162 - y), Color("2e5475"))
		for x in range(i + 4, i + 52, 16):
			for row in range(y + 3, 146, 18):
				sky.fill_rect(Rect2i(x, row, 7, 8), Color("639ca8"))
	sky.fill_rect(Rect2i(0, 151, width, 11), INK)
	screen = Image.create(width, 162, false, Image.FORMAT_RGBA8)


func disk(center: Vector2i, radius: int, color: Color):
	for y in range(-radius, radius + 1):
		var extent := roundi(sqrt(radius * radius - y * y))
		screen.fill_rect(Rect2i(center.x - extent, center.y + y, 2 * extent + 1, 1), color)


func update_shore():
	screen.blit_rect(sky, Rect2i(Vector2i.ZERO, sky.get_size()), Vector2i.ZERO)
	if id == 73:
		var x := roundi(180 + 441 * phase)
		var center := Vector2i(x, 94)
		offscreen_lamp = x >= W and x - 128 < W
		disk(center + Vector2i(0, -37), 18, Color("db421a80"))
		screen.fill_rect(Rect2i(x - 56, 57, 112, 74), Color("db421a80"))
		for i in range(-48, 48):
			var c := GOLD.lerp(WHITE, 0.22 + 0.15 * cos(i * 0.12))
			screen.fill_rect(Rect2i(x + i, 64, 1, 60), Color(c, 128.0 / 255.0))
		disk(center, 19, Color(INK, 128.0 / 255.0))
		disk(center, 11, Color(MINT, 128.0 / 255.0))
	else:
		var x := roundi(147 + 25 * sin(phase * 5))
		for y in range(-51, 52):
			var w := roundi(32 + 0.13 * y)
			var c := WHITE if posmod(y + 17, 60) < 28 else Color("e8411e")
			screen.fill_rect(Rect2i(x - w, y + 101, 2 * w, 1), Color(c, 0.8))
		for y in range(31, 55):
			var w := mini(35, roundi((y - 31) / 0.56))
			screen.fill_rect(Rect2i(x - w, y, 2 * w + 1, 1), Color("d64724cc"))
		screen.fill_rect(Rect2i(x - 37, 57, 74, 16), Color(GOLD, 0.8))
		screen.fill_rect(Rect2i(x - 42, 48, 84, 12), Color(INK, 0.8))
	upload_screen()


# Real luminance history, generated at the same 12 Hz as the recorded signal.
# Mean, second moment, sample count, object ID form one history record. The
# shader uses the variance to filter incident lighting, preserving albedo.
func update_history():
	var values := PackedFloat32Array()
	values.resize(HIST_W * HIST_H * 4)
	var prev := smoothstep(0.04, 0.83, previous_t)
	var pos := smoothstep(0.04, 0.83, phase)
	var sphere_x := 82.0 + 405.0 * pos
	var rng := RandomNumberGenerator.new()
	rng.seed = 81591 + frame * 37
	var cell := 0
	var dt := (prev - pos) * HIST_W / W
	var valid := previous_t >= 0 and phase > previous_t and phase - previous_t <= 0.05
	var sphere_shift := roundi(405.0 * dt)
	var wall_shift := roundi(-37.0 * dt)
	var y_step := float(H) / HIST_H
	var x_step := float(W) / HIST_W
	raw_noise.resize(HIST_W * HIST_H)
	for y in HIST_H:
		var dy := (y + 0.5) * y_step - 172.0
		var limit := 65.0 * 65.0 - dy * dy
		for x in HIST_W:
			var dx := (x + 0.5) * x_step - sphere_x
			var is_sphere := dx * dx < limit
			var object_id := 1.0 if is_sphere else 0.0
			var old_x := x + (sphere_shift if is_sphere else wall_shift)
			# One light sample from a partially occluded area emitter.
			var receiver_x := (x + 0.5) * x_step + 37.0 * pos
			var emitter_x := 288.0 + rng.randf_range(-600.0, 600.0)
			var crossing := lerpf(receiver_x, emitter_x, 0.68 if is_sphere else 0.78)
			var raw := 0.25 if absf(crossing - 288.0) < 173.0 else 1.46
			raw_noise[cell >> 2] = raw
			var mean := raw
			var second := raw * raw
			var count := 1.0
			if enabled and valid and old_x >= 0 and old_x < HIST_W:
				var index := (y * HIST_W + old_x) * 4
				if previous_samples[index + 3] == object_id:
					count = minf(12.0, previous_samples[index + 2] + 1.0)
					mean = lerpf(previous_samples[index], mean, 1.0 / count)
					second = lerpf(previous_samples[index + 1], second, 1.0 / count)
				else:
					rejected += 1
			values[cell] = mean
			values[cell + 1] = second
			values[cell + 2] = count
			values[cell + 3] = object_id
			cell += 4
	previous_t = phase
	previous_samples = values
	history_updates += 1
	screen = Image.create_from_data(HIST_W, HIST_H, false, Image.FORMAT_RGBAF, values.to_byte_array())
	upload_screen()


# Orthographic depth samples of the recessed plate, including beveled lips.
func rasterize_slots():
	screen = Image.create(W, H, false, Image.FORMAT_RF)
	screen.fill(Color.BLACK)
	if id == 58:
		for y in H:
			for x in W:
				var r := Vector2((x + 0.5 - 288) * 0.7, y + 0.5 - 167).length()
				var d := absf(fposmod(r + 22, 44.0) - 22.0)
				var z := 22.0 * (1.0 - smoothstep(7, 11, d))
				screen.set_pixel(x, y, Color(z, 0, 0))
		upload_screen()
		return
	for slot in 5:
		for y in range(-99, 99):
			for x in range(-32, 32):
				var d := Vector2(absf(x + 0.5) - 29, absf(y + 0.5) - 96)
				var sdf := d.max(Vector2.ZERO).length() + minf(maxf(d.x, d.y), 0.0)
				var z := -(8.0 + 21.0 * slot) * (1.0 - smoothstep(-3.0, 3.0, sdf))
				screen.set_pixel(80 + slot * 104 + x, 171 + y, Color(z, 0, 0))
	upload_screen()


# These CPU checks cover data uploaded to shaders as well as the software
# algorithms. They require no viewport readback or prior call to _draw.
func rail_blocked(p: Vector2) -> bool:
	for step in range(1, 65):
		var q := p - Vector2(2, 0.42) * step
		if q.x < 0.0 or q.y < 0.0:
			break
		if screen.get_pixelv(Vector2i(q)).a * 255.0 > 2 * step:
			return true
	return false


func tree_hit(p: Vector3) -> bool:
	var distance := 1.0
	for j in 36:
		var nearest := INF
		for base in GROVE:
			var q: Vector3 = p + distance * light_vector - base
			var stem := Vector2(Vector2(q.x, q.z).length() - 8.0, absf(q.y - 49.0) - 49.0)
			var trunk := stem.max(Vector2.ZERO).length() + minf(maxf(stem.x, stem.y), 0.0)
			var crown := ((q - Vector3.UP * 111.0) * Vector3(1.0, 0.78, 1.0)).length() - 37.0
			nearest = minf(nearest, minf(trunk, crown))
		if nearest < 0.35:
			return true
		distance += nearest
		if distance > 310.0:
			break
	return false


func groove_slope(center: Vector2i) -> float:
	var steepest := 0.0
	var z := screen.get_pixelv(center).r
	for x in range(1, mini(81, W - center.x)):
		steepest = maxf(steepest, (screen.get_pixel(center.x + x, center.y).r - z) / x)
	return steepest


func gap_at(p: Vector3) -> float:
	var extent := (p - crate_center).abs() - Vector3.ONE * 54.0
	return extent.max(Vector3.ZERO).length() + minf(extent[extent.max_axis_index()], 0.0)


func verify_bvh() -> bool:
	var origin := Vector2(22, 43)
	var expected := ray_end()
	for shift in instances:
		for tri in model:
			var p: Vector2 = leaf_hit(origin - shift, ray_end() - shift, tri) + shift
			if p.x < expected.x:
				expected = p
	if not hit_at.is_equal_approx(expected) or expected == ray_end():
		return false
	if id == 80 and not enabled:
		return visibility.size() == 56 and hit_at == visibility[28] and test_count == 56 * 32
	if not enabled or id in [79, 80]:
		return test_count == instances.size() * model.size()
	if test_count >= 32 or test_count <= 0:
		return false
	if id == 82:
		if hash(blas) != old_blas or refits < 2 or tlas.right.left.bounds != groups[2]:
			return false
		for box in groups:
			if tlas.bounds.merge(box) != tlas.bounds:
				return false
		return true
	return 0 not in tested and 1 not in tested


func verify_hiz() -> bool:
	for level in range(1, depths.size()):
		for i in depths[level].size():
			var minimum := minf(depths[level - 1][2 * i], depths[level - 1][2 * i + 1])
			if minimum != depths[level][i]:
				return false
	for i in 64:
		if ray_depth(i) >= depths[0][i]:
			if i != reflected_cell or test_count != visits.size():
				return false
			return test_count < i if enabled else test_count == i + 1
	return false


func verify_history() -> bool:
	if history_updates != 25:
		return false
	var noise_power := 0.0
	var history_power := 0.0
	for i in raw_noise.size():
		var count := previous_samples[4 * i + 2]
		if count < 1 or count > 12:
			return false
		if previous_samples[4 * i + 1] < previous_samples[4 * i] ** 2 - 0.0001:
			return false
		noise_power += (raw_noise[i] - 1.0) ** 2
		history_power += (previous_samples[i * 4] - 1.0) ** 2
	if enabled:
		return rejected > 0 and history_power < noise_power * 0.35
	return history_power == noise_power and rejected == 0


func verify_distribution() -> bool:
	if repeat_rank.size() != 1024 or dots.size() != 124:
		return false
	var ordered := repeat_rank.duplicate()
	ordered.sort()
	for i in ordered.size():
		if ordered[i] != i:
			return false
	# Measure the power in the first few nonzero Fourier modes.
	var power := 0.0
	for u in range(-2, 3):
		for v in range(-2, 3):
			if u == 0 and v == 0:
				continue
			var sum := Vector2.ZERO
			for point in dots:
				sum += Vector2.from_angle(TAU * Vector2(u, v).dot(point) / 32.0)
			power += sum.length_squared()
	power /= 24.0 * dots.size()
	return power < 0.4 if enabled else power > 0.4


func glint_probe(p: Vector2) -> float:
	var a := sin(p.x * 2.77 + p.y * 1.06)
	var b := sin(p.y * 2.99 - p.x * 0.84)
	var n := Vector3(a, b, 1).normalized()
	return pow(maxf(0.0, n.dot(Vector3(0.19, -0.38, 1).normalized())), 55.0)


func verify_glints() -> bool:
	if aa_offsets.size() != 25:
		return false
	var raw := 0.0
	var smoothed := 0.0
	for i in 512:
		var p := Vector2(i % 32 + 0.5, (i >> 5) + 0.5)
		raw += glint_probe(p) ** 2
		var total := 0.0
		for delta in aa_offsets:
			total += glint_probe(p + delta)
		smoothed += (total / 25.0) ** 2
	return smoothed > 0.0 and smoothed < raw


func landing(uv: Vector2) -> Vector2:
	var slope := Vector2.ZERO
	var height := 13.2
	for wave in wave_terms:
		var k := Vector2(wave.x, wave.y)
		var angle := uv.dot(k) + wave.w
		slope += k * (wave.z * cos(angle))
		height += wave.z * sin(angle)
	var normal := Vector3(-slope.x, -slope.y, 1).normalized()
	var cosine := normal.z
	var v := 0.75 * Vector3.FORWARD + normal * (0.75 * cosine - sqrt(1.0 - 0.75 ** 2 * (1.0 - cosine * cosine)))
	return uv + Vector2(v.x, v.y) * (height / -v.z)


func verify_caustics() -> bool:
	var min_area := INF
	var max_area := 0.0
	for i in 64:
		var uv := Vector2(i % 8, i >> 3)
		var c := landing(uv)
		var u := (landing(uv + Vector2(0.02, 0)) - c) / 0.02
		var v := (landing(uv + Vector2(0, 0.02)) - c) / 0.02
		var area := absf(u.cross(v))
		min_area = minf(area, min_area)
		max_area = maxf(area, max_area)
	return min_area < 0.45 and max_area > 1.2


func verify_implementation() -> bool:
	match id:
		49:
			if not enabled:
				return shadow_shapes.is_empty() and lift == 0.0
			return contact_transition and shadow_shapes.size() == 11 * LAMP_SAMPLES
		50:
			return rail_passed and left_rail_cast and not rail_blocked(Vector2(86, 155))
		51:
			var ray: Vector3 = GROVE[0] + Vector3.UP * 111.0 - light_vector * (111.0 / light_vector.y)
			return tree_hit(ray) and not tree_hit(Vector3(40, 0, 90))
		52:
			if not enabled:
				return limbs.size() == 7 and shadow_shapes.is_empty()
			var covered := 0
			for shape in shadow_shapes:
				if Geometry2D.is_point_in_polygon(Vector2(elbow.x, 262), shape):
					covered += 1
			return covered >= LAMP_SAMPLES / 2
		58:
			return groove_slope(Vector2i(319, 167)) > 0.5 and groove_slope(Vector2i(288, 167)) == 0.0
		59:
			var prior := 0.0
			for i in 5:
				var slope := groove_slope(Vector2i(80 + 104 * i, 171))
				if slope <= prior:
					return false
				prior = slope
			return true
		61:
			return gap_at(Vector3(299, 54, 84)) < 2.0 and gap_at(Vector3(111, 54, 84)) > 100
		62:
			return baked_image.get_pixel(64, 0).r < 0.25 and baked_image.get_pixel(96, 0).r > 0.99
		64:
			var bottom := height_image.get_pixel(0, 0).r
			var rim := height_image.get_pixel(10, 0).r
			return rim > bottom + 10.0 * 0.31 and height_image.get_pixel(23, 0).r == bottom
		65:
			return sky_energy > 0.0 and sky_energy < 0.5 and rims[1].is_equal_approx(profile[7])
		67:
			return verify_hiz()
		73:
			return offscreen_lamp and screen.get_pixel(575, 94).a < 0.6 and screen.get_pixel(500, 94).a > 0.99
		74:
			var x := roundi(147 + 25 * sin(phase * 5))
			return screen.get_pixel(x, 95).a < 0.85 and screen.get_pixel(x + 90, 95).a > 0.99
		78:
			return verify_glints()
		79, 80, 81, 82:
			return verify_bvh()
		87:
			return verify_caustics()
		90:
			return verify_history()
		91, 292:
			# Check the fallback filter footprint, never a vendor SDK claim.
			return (2 * filter_radius + 1) ** 2 == (49 if id == 91 else 169)
		93:
			return verify_distribution()
		284:
			var pixel := screen.get_pixel(438, 210)
			return pixel.r > pixel.g and pixel.a > 0.3 and screen.get_pixel(144, 210).a == 0.0
	return false
