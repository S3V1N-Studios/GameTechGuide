extends Node2D
## A small ray laboratory. Both views share each camera path, sample sequence and input.
const NAVY = Color("122539")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const ICE = Color("b3d3e5")
const INK = Color("091925")
const ORBS = [Vector3(131, 85, 39), Vector3(221, 229, 46), Vector3(455, 164, 73)]
const FIELD = Vector2(288, 157)
const BOX_HALF = Vector2(132, 91)
const CORNER = 48.0
const WINDOW = Vector2(351, 416)
const CEILING = 44.0
const FLOOR_Y = 251.0
var id: int
var enabled: bool
var lens: ShaderMaterial
var phase := 0.0
var progress := 0
var shift := Vector2.ZERO
var sample_count := 1
var gloss := 12
var altitude := 0.0
var variates := PackedFloat32Array()


func build(n, side, vp):
	id = n
	enabled = side
	vp.disable_3d = true
	if id in [92, 276, 277]:
		var sequence = RandomNumberGenerator.new()
		sequence.seed = 840186
		for j in 24:
			variates.append(sequence.randf())
		return
	lens = ShaderMaterial.new()
	lens.shader = preload("res://shaders/trace.gdshader")
	lens.set_shader_parameter("mode", id if enabled else -id)
	var screen = ColorRect.new()
	screen.size = Vector2(576, 324)
	screen.material = lens
	screen.z_index = -1
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(screen)


func tick(f, keys, manual):
	if manual:
		shift += Vector2(keys.x, keys.z) * .021
		shift = shift.clamp(Vector2(-1, -1), Vector2.ONE)
	progress = f
	phase = .5 - .5 * cos(PI * clampf(f / 125., 0., 1.))
	if manual and id in [53, 76, 84, 273, 276, 437]:
		phase = clampf(.5 + .5 * (shift.x + shift.y), 0., 1.)
	queue_redraw()
	if not lens:
		return
	var eye = Vector3(0, 2.2, 4.4)
	var target = Vector3(0, .85, 0)
	var pan = phase * 2. - 1.
	match id:
		53:
			eye = Vector3(0, 3.7, 5.)
			target = Vector3(0, .6, .38)
		60:
			eye = Vector3(0, 2.65, 3.75)
			target = Vector3(0, .35, .32)
		71:
			eye = Vector3(0, 1.35, 4.2)
			target = Vector3(0, .07, -.55)
		72:
			eye = Vector3(0, 1.65, 3.3)
			target = Vector3(0, 1.65, 0)
		76:
			altitude = lerpf(82., 8., phase)
			eye = Vector3(0, sin(deg_to_rad(altitude)), cos(deg_to_rad(altitude))) * 4.
			target = Vector3.ZERO
		83:
			eye = Vector3(1.2, 1.8, 3.8)
			target = Vector3(-.35, 1., 0)
		84:
			eye = Vector3(0, 1.52, 3.65)
			target = Vector3(0, 1.35, 0)
		85:
			eye = Vector3(0, 3.6, 4.1)
			target = Vector3(0, .1, 0)
		86, 113:
			eye = Vector3(1.65 * pan, 1.65, 3.67)
			target = Vector3(0, 1.1, 0)
		88:
			sample_count = (1 << mini(f / 20, 6)) if enabled else 1
			eye = Vector3(-.25, 1.95, 4.25)
		89:
			eye = Vector3(0, 2.1, 3.25)
			target = Vector3(0, .17, .75)
		273:
			gloss = roundi(lerpf(12., 112., phase))
			eye = Vector3(0, 1.62, 3.7)
			target = Vector3(0, 1.11, 0)
	if manual and id not in [53, 76, 84, 273, 437]:
		eye += Vector3(shift.x, 0., shift.y * .8)
	lens.set_shader_parameter("eye", eye)
	lens.set_shader_parameter("forward", (target - eye).normalized())
	lens.set_shader_parameter("phase", phase)
	lens.set_shader_parameter("paths", sample_count)
	lens.set_shader_parameter("gloss", float(gloss))


func caption(pos: Vector2, words: String, tint = Color.WHITE, size = 19):
	var font = ThemeDB.fallback_font
	var w = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var start = (pos - Vector2(w * .5, -size * .34)).round()
	draw_string_outline(font, start, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, INK)
	draw_string(font, start, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _draw():
	match id:
		72:
			if progress < 65:
				caption(Vector2(490, 96), "Behind you", GOLD, 17)
		76:
			var amount = .025
			if enabled:
				amount += .975 * pow(1. - sin(deg_to_rad(altitude)), 5.)
			caption(Vector2(288, 296), "Center reflection   %.1f%%" % (amount * 100.))
		88:
			var words = "1 path per pixel" if sample_count == 1 else "%d paths per pixel" % sample_count
			caption(Vector2(288, 294), words, MINT if enabled else GOLD)
		92:
			draw_window_rays()
		273:
			caption(Vector2(288, 295), "Shininess   %d" % gloss if enabled else "Diffuse only")
		276:
			draw_distances()
		277:
			draw_steps()
		437:
			var power = 1. + 7. * phase
			caption(Vector2(288, 28), "Values before tone mapping", ICE)
			caption(Vector2(152, 278), "Gray card   0.18")
			caption(Vector2(415, 278), "Lamp   %.2f" % (power if enabled else 1.), GOLD)


func backdrop():
	draw_rect(Rect2(0, 0, 576, 324), NAVY)
	for x in range(0, 577, 24):
		draw_line(Vector2(x, 0), Vector2(x, 324), Color("1b354a"))
	for y in range(0, 325, 24):
		draw_line(Vector2(0, y), Vector2(576, y), Color("1b354a"))


func draw_window_rays():
	# Same random numbers. Three out of every four proposals on B target the opening.
	backdrop()
	var origin = Vector2(203 + shift.x * 135, FLOOR_Y)
	var lo = atan2(WINDOW.x - origin.x, FLOOR_Y - CEILING)
	var hi = atan2(WINDOW.y - origin.x, FLOOR_Y - CEILING)
	var count = mini(1 + progress / 5, variates.size())
	var hits = 0
	draw_rect(Rect2(22, CEILING, 532, FLOOR_Y - CEILING), Color("102030"))
	draw_rect(Rect2(22, CEILING, 532, FLOOR_Y - CEILING), Color("658299"), false, 5.)
	for j in count:
		var theta = lerpf(-PI / 2., PI / 2., variates[j])
		if enabled and j % 4 != 0:
			theta = lerpf(lo, hi, variates[j])
		var ray = Vector2(sin(theta), -cos(theta))
		var to_wall = (554. - origin.x if ray.x > 0. else origin.x - 22.) / maxf(.0001, absf(ray.x))
		var to_roof = (FLOOR_Y - CEILING) / maxf(.0001, -ray.y)
		var end = origin + ray * minf(to_wall, to_roof)
		var hit = to_roof <= to_wall and end.x >= WINDOW.x and end.x <= WINDOW.y
		hits += int(hit)
		var color = GOLD if hit else Color("76adca")
		draw_line(origin, end, color, 2., true)
		draw_circle(end, 3., color, true, -1., true)
	draw_line(Vector2(WINDOW.x, CEILING), Vector2(WINDOW.y, CEILING), GOLD, 13.)
	draw_line(Vector2(WINDOW.x, CEILING), Vector2(WINDOW.y, CEILING), Color.WHITE, 6.)
	draw_circle(origin, 9., MINT)
	caption(Vector2(WINDOW.x + 32, 19), "Window", GOLD, 17)
	caption(Vector2(288, 289), "%d of %d rays reach the window" % [hits, count])


func contour(offset: float):
	# The zero set is a box with round corners. Offsets inside the corner
	# radius become sharp rectangles once their arc radius reaches zero.
	var points := PackedVector2Array()
	var r = maxf(0., CORNER + offset)
	var extent = BOX_HALF + Vector2.ONE * (offset - r)
	for q in 4:
		var c = FIELD + extent * Vector2(1 if q in [0, 3] else -1, 1 if q < 2 else -1)
		for j in 13:
			points.append(c + Vector2.from_angle((q + j / 12.) * PI / 2.) * r)
	points.append(points[0])
	return points


func draw_distances():
	backdrop()
	draw_colored_polygon(contour(0), Color("19645e"))
	if enabled:
		for k in range(-4, 10):
			if k != 0:
				draw_polyline(contour(20. * k), Color("3da596") if k < 0 else Color("9c7440"), 1.8, true)
	draw_polyline(contour(0), Color.WHITE, 3., true)
	var probe = Vector2(lerpf(56, 236, phase), FIELD.y)
	var delta = (probe - FIELD).abs() - BOX_HALF + Vector2.ONE * CORNER
	var sd = delta.max(Vector2.ZERO).length() + minf(maxf(delta.x, delta.y), 0.) - CORNER
	var edge = Vector2(FIELD.x - BOX_HALF.x, FIELD.y)
	var color = MINT if sd < 0 else GOLD
	if enabled:
		draw_line(probe, edge, color, 5.)
		draw_circle(edge, 5., Color.WHITE)
		caption(Vector2(edge.x, 110), "0", Color.WHITE, 21)
	draw_circle(probe, 11., INK)
	draw_circle(probe, 8., color)
	var reading = "Inside" if sd < 0 else "Outside"
	if enabled:
		reading = "%+d px" % roundi(sd)
	caption(probe + Vector2(0, 34), reading, color)
	caption(Vector2(288, 293), "Contours every 20 px" if enabled else "Two regions")


func obstacle_distance(p: Vector2):
	# A six-pixel radius capsule on the first gate and three circular obstacles.
	var sd = p.distance_to(Vector2(294, clampf(p.y, 110, 217))) - 6.
	for orb in ORBS:
		sd = minf(sd, p.distance_to(Vector2(orb.x, orb.y)) - orb.z)
	return sd


func draw_steps():
	backdrop()
	var start = Vector2(42, 164 + 75. * shift.y)
	var color = MINT if enabled else GOLD
	var p = start
	var hit = false
	var count = 0
	draw_dashed_line(start, Vector2(548, start.y), ICE, 1.5, 8.)
	for orb in ORBS:
		var center = Vector2(orb.x, orb.y)
		draw_circle(center, orb.z, Color("315678"), true, -1., true)
		draw_arc(center, orb.z, 0, TAU, 96, ICE, 2., true)
	draw_line(Vector2(294, 110), Vector2(294, 217), GOLD, 12.)
	draw_circle(Vector2(294, 110), 6., GOLD)
	draw_circle(Vector2(294, 217), 6., GOLD)
	for j in mini(1 + progress / 15, 32):
		count += 1
		var sd = obstacle_distance(p)
		if sd <= .5:
			hit = true
			break
		var stride = sd if enabled else 59.
		draw_arc(p, stride, 0, TAU, 96, Color(color, .74), 1.8, true)
		draw_circle(p, 5., color)
		if j >= progress / 15 or p.x + stride > 555:
			break
		var next = p + Vector2.RIGHT * stride
		draw_line(p, next, color, 3., true)
		p = next
	if hit:
		draw_circle(p, 14., INK)
		draw_circle(p, 10., Color.WHITE)
		draw_circle(p, 6., color)
		caption(p + Vector2(0, -34), "First hit", color)
	caption(Vector2(288, 25), "Nearest surface" if enabled else "Fixed stride   59 px", color)
	caption(Vector2(288, 298), "1 check" if count == 1 else "%d checks" % count)
