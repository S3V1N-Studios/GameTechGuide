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
		if id == 62:
			bake_flutes()
			fx.set_shader_parameter("flutes", baked)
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
	if id in [79, 80, 81]:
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


func boot():
	yard()
	var lift := 106.0 * (1.0 - smoothstep(0, 0.52, phase))
	var tilt := -0.23 * (1.0 - smoothstep(0.50, 0.78, phase))
	var foot := Vector2(108 + 61 * offset, 244 - lift)
	# Both views keep a broad, offset cast shadow.
	for i in 9:
		ellipse(Vector2(355 + 42 * offset, 213), Vector2(159 + i * 4, 21 + i * 2), Color(0.08, 0.17, 0.26, 0.067))
	if enabled:
		for j in 12:
			var x := j * 22
			var height := lift - sin(tilt) * x
			for k in 5:
				var strength := 0.23 * exp(-height / 13.0)
				ellipse(Vector2(foot.x + x + 10, 246), Vector2(15 + k, 4 + k * 2), Color(0.02, 0.08, 0.14, strength))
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


func crouch():
	yard()
	var bend := smoothstep(0.03, 0.76, phase)
	var hip := Vector2(264 - 31 * bend, 157 + 37 * bend)
	var neck := Vector2(269 + 63 * bend, 92 + 50 * bend)
	var elbow := Vector2(346 + 29 * bend, 134 + 92 * bend)
	var hand := Vector2(412 + 33 * bend, 126 + 72 * bend)
	var knee := Vector2(311 + 10 * bend, 200 + 9 * bend)
	var limbs := [
		[hip, Vector2(196, 201 + 27 * bend), 16, MID],
		[Vector2(196, 201 + 27 * bend), Vector2(156, 248), 14, INK],
		[neck, hip, 33, RED],
		[hip, knee, 19, MID],
		[knee, Vector2(263, 248), 15, INK],
		[neck, elbow, 16, Color("d44a33")],
		[elbow, hand, 13, GOLD]
	]
	for p in [Vector2(157, 259), Vector2(267, 259)]:
		ellipse(p, Vector2(38, 7), Color("577886"))
	# Project each capsule onto the floor. Height controls the blur width.
	if enabled:
		for limb in limbs:
			var a: Vector2 = limb[0]
			var b: Vector2 = limb[1]
			var altitude := maxf(0.0, 250.0 - (a.y + b.y) * 0.5)
			for j in 6:
				var spread: float = limb[2] * 0.45 + j * (1.3 + 0.012 * altitude)
				capsule(Vector2(a.x, 254 + (250 - a.y) * 0.16), Vector2(b.x, 254 + (250 - b.y) * 0.16), spread, Color(0.03, 0.13, 0.23, 0.145 / (1 + altitude * 0.015)))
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


# Bake the static grooves only once. The moving crate never enters this texture.
func bake_flutes():
	var img := Image.create(384, 1, false, Image.FORMAT_RF)
	for i in 384:
		var x := float(i % 64)
		var h := minf(x, 63.0 - x)
		var exposure := 1.0 - 0.73 * exp(-absf(h - 13) / 6.0) * smoothstep(8, 13, h)
		img.set_pixel(i, 0, Color(exposure, 0, 0))
	baked = ImageTexture.create_from_image(img)


func valley():
	draw_rect(Rect2(0, 0, W, H), Color("7bc6db"))
	draw_circle(Vector2(259, 53), 26, Color("fff2cc"))
	for i in 11:
		var x := i * 64 - 40
		poly([Vector2(x - 88, 250), Vector2(x, 87 + 31 * sin(i)), Vector2(x + 113, 250)], Color("5595af"))
	var observer := Vector2(275, 241)
	var profile := [Vector2(0, 124), Vector2(68, 78), Vector2(134, 152), Vector2(185, 166), Vector2(222, 241), Vector2(320, 241), Vector2(355, 217), Vector2(397, 193 - 166 * offset), Vector2(545, 167), Vector2(W, 142)]
	var terrain := profile.duplicate()
	terrain.append_array([Vector2(W, H), Vector2(0, H)])
	poly(terrain, MID)
	draw_polyline(PackedVector2Array(profile), MINT, 5, true)
	var horizons := [0.0, 0.0]
	var rims := [Vector2.ZERO, Vector2.ZERO]
	for point in profile:
		var i := int(point.x > observer.x)
		var angle := atan2(observer.y - point.y, absf(observer.x - point.x))
		if angle > horizons[i]:
			horizons[i] = angle
			rims[i] = point
	for i in 2:
		line(observer, rims[i], GOLD, 4)
		draw_circle(rims[i], 6, WHITE)
	var opening: float = PI - horizons[0] - horizons[1]
	draw_arc(observer, 76, PI + horizons[0], TAU - horizons[1], 36, WHITE, 4, true)
	var energy := opening / PI if enabled else 1.0
	draw_rect(Rect2(222, 238, 98, 32), INK.lerp(Color("ffe7aa"), energy))
	draw_circle(observer, 10, INK)
	draw_circle(observer, 6, WHITE)
	tag(Vector2(15, 275), "Sky opening   %d°" % roundi(rad_to_deg(opening)))
	tag(Vector2(385, 275), "Probe shaded" if enabled else "Probe fixed")


# One row of a miniature depth buffer, in increasing distance from the eye.
# A cell is empty when the ray's furthest sample still precedes its minimum depth.
func search_depth():
	var row := PackedFloat32Array()
	for i in 64:
		var z := 146.0 + 10 * cos(i * 0.37)
		if i >= 9 and i <= 16:
			z = 84
		elif i >= 45 and i <= 50:
			z = 88 - (i - 45) * 5
		row.append(z)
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
				hit_at = Vector2(36 + 8 * cell, 64 + front)
				return
			level -= 1


func ray_depth(cell: int) -> float:
	return 9 + cell * (1.47 + 0.42 * phase)


func reflection_probe():
	draw_rect(Rect2(0, 0, W, H), INK)
	tag(Vector2(16, 9), "%d depth reads" % test_count, MINT if enabled else GOLD)
	tag(Vector2(356, 9), "One reflected ray")
	for i in 64:
		var y: float = 64 + depths[0][i]
		var c := GOLD if i >= 45 and i <= 50 else Color("466e8a")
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
		draw_rect(Rect2(32 + 8 * i, 288, 8, h), GOLD)
	label(Vector2(38, 311), "Returned color", 16)
	draw_circle(Vector2(189, 304), 8, GOLD)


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
		triangles.append(world_mesh(instances[i]))


func world_mesh(at: Vector2):
	var result := []
	for tri in model:
		var world := PackedVector2Array()
		for p in tri:
			world.append(p + at)
		result.append(world)
	return result


func move_tree():
	instances[2] = Vector2(356 + 20 * offset, 28 + 85 * offset)
	groups[2] = Rect2(instances[2] + Vector2(-42, 0), Vector2(84, 117))
	if not enabled:
		triangles[2] = world_mesh(instances[2])


func ray_end() -> Vector2:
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
	ramp = ImageTexture.create_from_image(img)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func distribution():
	draw_rect(Rect2(0, 0, W, H), INK)
	for p in dots:
		draw_circle(Vector2(24, 18) + p * 8.25, 3.5, MINT, true, -1, true)
	draw_texture_rect(ramp, Rect2(305, 21, 248, 248), false)
	label(Vector2(26, 307), "124 samples", 18)
	label(Vector2(316, 307), "Shaded ramp", 18)
