extends Node2D
## Controls and bone overlays use the projected joints of the live skeleton.
const INK = Color("091827")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const CREAM = Color("ffefd2")
const CENTER = Vector2(288, 162)
var pose = []
var progress = 0.
var elbow = false
var bend = 0.
var lock_surface: ArrayMesh


func _draw():
	var demo = get_parent()
	match demo.id:
		359:
			timeline()
		477:
			for k in 2:
				bone(pose[k], pose[k + 1], GOLD if k == 0 else MINT)
			for p in pose:
				draw_circle(p, 8., INK, true, -1., true)
				draw_circle(p, 5., CREAM, true, -1., true)
		478:
			if demo.enabled:
				hand_handle(pose[2])
			else:
				for k in 2:
					turn_handle(pose[k], pose[k + 1], k == int(elbow))
		493:
			groom(demo.enabled)
		494:
			lock(demo.enabled)


func timeline():
	draw_rect(Rect2(56, 262, 464, 45), INK)
	var x = 96 + progress * 384.
	draw_line(Vector2(96, 285), Vector2(480, 285), Color("546373"), 5.)
	draw_line(Vector2(96, 285), Vector2(x, 285), MINT, 5.)
	for i in 3:
		var center = Vector2(96 + 192 * i, 285)
		var diamond = PackedVector2Array()
		for j in 4:
			diamond.append(center + 11. * Vector2.from_angle(j * PI / 2.))
		draw_colored_polygon(diamond, GOLD if get_parent().enabled else Color("8c99a5"))
	draw_line(Vector2(x, 268), Vector2(x, 302), INK, 7.)
	draw_line(Vector2(x, 268), Vector2(x, 302), Color.WHITE, 3.)
	draw_colored_polygon([Vector2(x - 7, 267), Vector2(x + 7, 267), Vector2(x, 274)], Color.WHITE)


func bone(a, b, c):
	var side = (b - a).normalized().orthogonal()
	var root = a.lerp(b, .25)
	for width in [11, 7]:
		draw_colored_polygon([a, root + side * width, b, root - side * width], INK if width == 11 else c)


func hand_handle(p):
	for w in [8., 4.]:
		var color = INK if w == 8. else MINT
		draw_rect(Rect2(p - Vector2.ONE * 24, Vector2.ONE * 48), color, false, w)
		for k in 4:
			var axis = Vector2.from_angle(PI * k / 2.)
			var tip = p + axis * 45.
			draw_line(p + axis * 24., tip, color, w, true)
			for s in [-1., 1.]:
				draw_line(tip, tip - axis * 8. + axis.orthogonal() * s * 7., color, w, true)


func turn_handle(p, next, highlighted):
	var angle = (next - p).angle()
	var c = GOLD if highlighted else Color("e1e9eb")
	draw_arc(p, 31, angle + .37, angle + TAU - .37, 60, INK, 9., true)
	draw_arc(p, 31, angle + .37, angle + TAU - .37, 60, c, 4., true)
	for s in [-1., 1.]:
		var axis = Vector2.from_angle(angle + s * .44)
		var root = p + axis * 31.
		draw_colored_polygon([root - 8. * axis, root + 8. * axis, root + axis.orthogonal() * s * 13.], c)
	draw_circle(p, 5., c, true, -1., true)


# Four guides on each half share identical roots in both grooms. With styling,
# offsets from a guide diminish along the shaft and converge at the tips.
func guide(side, group, offset, t, styled):
	var distance = 30. + 46. * group
	var root = Vector2(288. + side * (distance + offset), 54. + .0028 * pow(distance + offset, 2))
	var sweep = (35. + 8. * group) * sin(t * PI * .86) + 20. * t if styled else 0.
	var gather = offset * t * t * .95 if styled else 0.
	var fall = 235. - 11. * group if styled else 234.
	return Vector2(root.x + side * (sweep - gather) + bend * t * t * 70.,
		lerp(root.y, fall + 43., t))


func groom(styled):
	draw_rect(Rect2(0, 0, 576, 324), Color("122539"))
	draw_circle(Vector2(288, 234), 194., Color("713a29"), true, -1., true)
	draw_circle(Vector2(288, 254), 184., Color("d4824d"), true, -1., true)
	# The central part exposes a strip of scalp between the two sets of roots.
	for side in [-1., 1.]:
		for group in range(3, -1, -1):
			for i in 35:
				var offset = (i - 17) * 1.27
				var c = Color("612a20").lerp(Color("cd6335"), .36 + .25 * sin(i * 4.3) + .32 * cos(offset * .14))
				var line = PackedVector2Array()
				var colors = PackedColorArray()
				for j in 21:
					var t = j / 20.
					line.append(guide(side, group, offset, t, styled))
					colors.append(c.lerp(Color("ffcb77"), .58 * exp(-65. * pow(t - .35, 2))))
				draw_polyline_colors(line, colors, 2.15, true)
	for side in [-1., 1.]:
		for group in 4:
			var path = PackedVector2Array()
			for k in 21:
				path.append(guide(side, group, 0, k / 20., styled))
			draw_polyline(path, INK, 4., true)
			draw_polyline(path, MINT, 2., true)
			draw_circle(path[0], 6., INK, true, -1., true)
			draw_circle(path[0], 4., GOLD, true, -1., true)


# Shape and lighting envelope are shared by a closed surface and individual
# fibers. The fixed seed keeps the wisps still when adjusting the curve.
func lock_point(t, offset):
	var p = Vector2(-45, 138).bezier_interpolate(
		Vector2(177, -40 + bend * 100), Vector2(266, 346), Vector2(514, 152), t)
	p.y += offset * (1. - pow(t, 2.5)) * 85.
	return p


func copper(t, offset):
	var band = exp(-180. * pow(t - .29 - offset * .048, 2))
	var glimmer = exp(-280. * pow(t - .76 + offset * .035, 2))
	var c = Color("5c221b").lerp(Color("d56330"), .55 - .43 * offset)
	return c.lerp(Color("ffe6a2"), .58 * band + .45 * glimmer)


# Sample the same lighting function inside the lock as along its edges.
# Triangulating only the outline interpolates across unrelated highlights.
func solid_lock():
	var data = []
	data.resize(Mesh.ARRAY_MAX)
	var points = PackedVector2Array()
	var colors = PackedColorArray()
	var triangles = PackedInt32Array()
	const STEPS = 96
	const ROWS = 17
	for i in STEPS + 1:
		for j in ROWS:
			var t = float(i) / STEPS
			var offset = 2. * j / (ROWS - 1) - 1.
			points.append(lock_point(t, offset))
			colors.append(copper(t, offset))
			if i > 0 and j > 0:
				var k = i * ROWS + j
				triangles.append_array([k - ROWS - 1, k - ROWS, k - 1, k - 1, k - ROWS, k])
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_COLOR] = colors
	data[Mesh.ARRAY_INDEX] = triangles
	var shape = ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	return shape


func lock(strands):
	draw_rect(Rect2(0, 0, 576, 324), Color("0e2034"))
	if not strands:
		lock_surface = solid_lock()
		draw_mesh(lock_surface, null)
		return
	var random = RandomNumberGenerator.new()
	random.seed = 8843
	for i in 258:
		var offset = random.randf_range(-1., 1.)
		var wisp = i >= 222
		var flare = random.randf_range(14., 42.) if wisp else random.randf_range(-6., 6.)
		var angle = random.randf_range(-.7, .7)
		var color_shift = random.randf_range(-.09, .12)
		if wisp:
			offset = (1. if i % 2 else -1.) * random.randf_range(.76, 1.)
		var line = PackedVector2Array()
		var colors = PackedColorArray()
		for k in 65:
			var t = k / 64.
			var p = lock_point(t, offset)
			p.y += sign(offset) * flare * sin(t * PI * 1.65 + angle)
			p.x += (flare if wisp else 5.) * sin(angle * 4.) * t
			line.append(p)
			var c = copper(t, offset).lightened(color_shift)
			colors.append(c.lerp(Color("ffcc74"), .57 if wisp else .0))
		draw_polyline_colors(line, colors, 1.05 if wisp else 1.65, true)
