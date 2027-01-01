extends Node2D
## A small ray laboratory. Both views share each camera path, sample sequence and input.
const NAVY = Color("122539")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const ICE = Color("b3d3e5")
const INK = Color("091925")
const SPHERES: Array[Vector3] = [Vector3(131, 85, 0), Vector3(221, 229, 0), Vector3(455, 164, 0)]
const RADII: Array[float] = [39., 46., 73.]
const GATE_X = 294.
const GATE_TOP = 110.
const GATE_BOTTOM = 217.
const GATE_RADIUS = 6.
const HIT_EPSILON = .5
const FIXED_STEP = 59.
const VIEW_SIZE = Vector2i(169, 77)
const FIELD_SIZE = Vector2i(576, 324)
const FIELD = Vector2(288, 157)
const BOX_HALF = Vector2(132, 91)
const CORNER = 48.0
const WINDOW = Vector2(351, 416)
const CEILING = 37.0
const FLOOR_Y = 244.0
const FLOOR_BINS = 133
const PROBE_BIN = 45
const RAY_BUDGET = 24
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
var floor_light := PackedFloat32Array()
var window_origin: Vector2
var window_endpoints := PackedVector2Array()
var window_hits := 0
var floor_error := 0.
var field := PackedFloat32Array()
var probe: Vector2
var probe_value := 0.
var closest_edge: Vector2
var ray_origin: Vector3
var checks := PackedVector2Array()
var hit_depth := -1.
var raster: Image
var picture: ImageTexture


func build(n, side, vp):
	id = n
	enabled = side
	vp.disable_3d = true
	match id:
		92:
			var sequence = RandomNumberGenerator.new()
			sequence.seed = 840186
			for j in FLOOR_BINS * RAY_BUDGET:
				variates.append(sequence.randf())
			floor_light.resize(FLOOR_BINS)
			return
		276:
			build_field()
			return
		277:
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
	match id:
		92:
			var count = mini(1 + f / 5, RAY_BUDGET)
			var bin_index = PROBE_BIN + roundi(34. * shift.x)
			if count != window_endpoints.size() or window_origin.x != floor_x(bin_index):
				sample_floor(count, bin_index)
			return
		276:
			probe = Vector2(lerpf(68, 236, phase), lerpf(70, FIELD.y, phase))
			probe_value = sample_field(probe)
			if enabled:
				# A signed distance increases by one unit along the outward normal.
				var gradient = Vector2(
					sample_field(probe + Vector2.RIGHT) - sample_field(probe + Vector2.LEFT),
					sample_field(probe + Vector2.DOWN) - sample_field(probe + Vector2.UP)
				)
				closest_edge = probe - gradient.normalized() * probe_value
			return
		277:
			var start = Vector3(42 + 22. * shift.x, 164 + 75. * shift.y, 0)
			var moving = start != ray_origin
			if moving:
				ray_origin = start
				checks.clear()
				hit_depth = march(start, Vector3.RIGHT, true)
			if moving or raster.get_size() != VIEW_SIZE:
				build_ray_view(manual and moving)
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


func floor_x(bin_index: int) -> float:
	return 23. + 4. * bin_index


func sample_floor(count: int, bin_index: int):
	# One diffuse integral for each floor location. Select angles uniformly
	# across the upper half-circle, or mix that proposal with the window cone.
	var broad = ceili(count * .25) if enabled else count
	var broad_fraction = float(broad) / count
	var total_error = 0.
	var reference_sum = 0.
	window_origin = Vector2(floor_x(bin_index), FLOOR_Y)
	window_endpoints.clear()
	window_hits = 0
	for column in FLOOR_BINS:
		var x = floor_x(column)
		var lo = atan2(WINDOW.x - x, FLOOR_Y - CEILING)
		var hi = atan2(WINDOW.y - x, FLOOR_Y - CEILING)
		# Balance both proposals with their actual proportions in this prefix.
		# Only hits emit light, so only the density inside the cone is needed.
		var density = broad_fraction / PI + (1. - broad_fraction) / (hi - lo)
		var offset = posmod(column - PROBE_BIN, FLOOR_BINS) * RAY_BUDGET
		var integral = 0.
		for j in count:
			var u = variates[offset + j]
			var theta = lerpf(lo, hi, u) if enabled and j % 4 != 0 else (u - .5) * PI
			var hit = theta >= lo and theta <= hi
			if hit:
				# Integral of cos(theta) over the full upper half-circle is 2.
				integral += .5 * cos(theta) / density
			if column == bin_index:
				var ray = Vector2(sin(theta), -cos(theta))
				var side = 554. - x if ray.x > 0. else x - 22.
				var to_wall = side / maxf(.0001, absf(ray.x))
				var to_roof = (FLOOR_Y - CEILING) / maxf(.0001, -ray.y)
				window_endpoints.append(window_origin + ray * minf(to_wall, to_roof))
				window_hits += int(hit)
		floor_light[column] = integral / count
		# The exact integral is used only for measuring error.
		var reference = .5 * (sin(hi) - sin(lo))
		total_error += absf(floor_light[column] - reference)
		reference_sum += reference
	floor_error = total_error / reference_sum


func draw_window_rays():
	backdrop()
	draw_rect(Rect2(22, CEILING, 532, FLOOR_Y - CEILING), Color("102030"))
	draw_rect(Rect2(22, CEILING, 532, FLOOR_Y - CEILING), Color("658299"), false, 5.)
	for end in window_endpoints:
		var hit = absf(end.y - CEILING) < .01 and end.x >= WINDOW.x and end.x <= WINDOW.y
		var tint = GOLD if hit else Color("76adca")
		draw_line(window_origin, end, tint, 2., true)
		draw_circle(end, 3., tint, true, -1., true)
	draw_line(Vector2(WINDOW.x, CEILING), Vector2(WINDOW.y, CEILING), GOLD, 13.)
	draw_line(Vector2(WINDOW.x, CEILING), Vector2(WINDOW.y, CEILING), Color.WHITE, 6.)
	# Use the same exposure for all samples, and clip only for display.
	for column in FLOOR_BINS:
		var tint = INK.lerp(Color("ffe3a4"), clampf(floor_light[column] * 6., 0., 1.))
		draw_rect(Rect2(22 + column * 4, FLOOR_Y + 3, 4, 30), tint)
	draw_circle(window_origin, 9., MINT)
	caption(Vector2(WINDOW.x + 32, 17), "Window", GOLD, 17)
	caption(Vector2(142, 300), "Window hits   %d / %d" % [window_hits, window_endpoints.size()])
	caption(Vector2(421, 300), "Floor error   %.1f%%" % (floor_error * 100.), MINT)


func build_field():
	# Store a binary occupancy grid in A and one signed float per texel in B.
	field.resize(FIELD_SIZE.x * FIELD_SIZE.y)
	for y in FIELD_SIZE.y:
		for x in FIELD_SIZE.x:
			var q = (Vector2(x, y) - FIELD).abs() - BOX_HALF + Vector2.ONE * CORNER
			var sd = q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.) - CORNER
			field[y * FIELD_SIZE.x + x] = sd if enabled else float(sd <= 0.)
	# Decode the stored values themselves, including contours near curved corners.
	raster = Image.create(FIELD_SIZE.x, FIELD_SIZE.y, false, Image.FORMAT_RGB8)
	for y in FIELD_SIZE.y:
		for x in FIELD_SIZE.x:
			var index = y * FIELD_SIZE.x + x
			var value = field[index]
			var inside = value <= 0. if enabled else value > 0.
			var color = Color("19645e") if inside else NAVY
			if enabled:
				var gap = absf(value - 20. * roundf(value / 20.))
				var band = Color("51c9b1") if inside else Color("bc8841")
				color = color.lerp(band, 1. - smoothstep(.45, 1.55, gap))
				color = color.lerp(Color.WHITE, 1. - smoothstep(1., 2., absf(value)))
			elif inside and (field[index - 2] == 0. or field[index + 2] == 0.
					or field[index - 2 * FIELD_SIZE.x] == 0. or field[index + 2 * FIELD_SIZE.x] == 0.):
				color = Color.WHITE
			raster.set_pixel(x, y, color)
	picture = ImageTexture.create_from_image(raster)


func sample_field(point: Vector2) -> float:
	if not enabled:
		return field[roundi(point.y) * FIELD_SIZE.x + roundi(point.x)]
	var index = floori(point.y) * FIELD_SIZE.x + floori(point.x)
	var blend = point - point.floor()
	var a = lerpf(field[index], field[index + 1], blend.x)
	index += FIELD_SIZE.x
	var b = lerpf(field[index], field[index + 1], blend.x)
	return lerpf(a, b, blend.y)


func draw_distances():
	draw_texture(picture, Vector2.ZERO)
	var inside = probe_value < 0. if enabled else probe_value > 0.
	var color = MINT if inside else GOLD
	if enabled:
		draw_line(probe, closest_edge, color, 5., true)
		draw_circle(closest_edge, 5., Color.WHITE)
		caption(closest_edge - Vector2(0, 29), "0", Color.WHITE, 21)
	draw_circle(probe, 11., INK)
	draw_circle(probe, 8., color)
	var reading = "Inside" if inside else "Outside"
	if enabled:
		reading = "%+d px" % roundi(probe_value)
	caption(probe + Vector2(0, 34), reading, color)
	caption(Vector2(288, 293), "Contours every 20 px" if enabled else "Two regions")


func gate_distance(p: Vector3) -> float:
	return p.distance_to(Vector3(GATE_X, clampf(p.y, GATE_TOP, GATE_BOTTOM), 0)) - GATE_RADIUS


func obstacle_distance(p: Vector3) -> float:
	# Signed distance to the union of a capsule and three spheres.
	var sd = gate_distance(p)
	for k in SPHERES.size():
		sd = minf(sd, p.distance_to(SPHERES[k]) - RADII[k])
	return sd


func march(origin: Vector3, ray: Vector3, record = false) -> float:
	var t = 0.
	for j in 64:
		var sd = obstacle_distance(origin + ray * t)
		if record:
			checks.append(Vector2(t, sd))
		if sd <= HIT_EPSILON:
			return t
		t += sd if enabled else FIXED_STEP
		if t > 540.:
			break
	return -1.


func build_ray_view(moving: bool):
	# The perspective inset uses the same solver as the step-by-step slice.
	# Reduce resolution only while steering, keeping the center ray exact.
	var size = Vector2i(57, 27) if moving else VIEW_SIZE
	var pixel = Vector2(VIEW_SIZE) / Vector2(size)
	raster = Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	var light = Vector3(-1, -.55, -.45).normalized()
	var center = size / 2
	for y in size.y:
		for x in size.x:
			var ray = Vector3(175., (y - center.y) * pixel.y, (x - center.x) * pixel.x).normalized()
			var depth = march(ray_origin, ray)
			var color = INK
			if depth >= 0.:
				var p = ray_origin + depth * ray
				var gate = gate_distance(p) <= HIT_EPSILON
				var normal = Vector3(
					obstacle_distance(p + Vector3.RIGHT) - obstacle_distance(p + Vector3.LEFT),
					obstacle_distance(p + Vector3.UP) - obstacle_distance(p + Vector3.DOWN),
					obstacle_distance(p + Vector3.BACK) - obstacle_distance(p + Vector3.FORWARD)
				).normalized()
				var albedo = GOLD if gate else Color("69bbef")
				color = albedo * (.24 + .76 * maxf(0., normal.dot(light)))
			raster.set_pixel(x, y, color)
	if picture and picture.get_size() == Vector2(size):
		picture.update(raster)
	else:
		picture = ImageTexture.create_from_image(raster)


func draw_steps():
	backdrop()
	var start = Vector2(ray_origin.x, ray_origin.y)
	var color = MINT if enabled else GOLD
	draw_dashed_line(start, Vector2(548, start.y), ICE, 1.5, 8.)
	for k in SPHERES.size():
		var center = Vector2(SPHERES[k].x, SPHERES[k].y)
		draw_circle(center, RADII[k], Color("315678"), true, -1., true)
		draw_arc(center, RADII[k], 0, TAU, 96, ICE, 2., true)
	var top = Vector2(GATE_X, GATE_TOP)
	var bottom = Vector2(GATE_X, GATE_BOTTOM)
	draw_line(top, bottom, GOLD, GATE_RADIUS * 2.)
	draw_circle(top, GATE_RADIUS, GOLD)
	draw_circle(bottom, GATE_RADIUS, GOLD)
	var count = mini(1 + progress / 15, checks.size())
	for j in count:
		var p = start + Vector2.RIGHT * checks[j].x
		if checks[j].y <= HIT_EPSILON:
			draw_circle(p, 14., INK)
			draw_circle(p, 10., Color.WHITE)
			draw_circle(p, 6., color)
			caption(p + Vector2(0, -34), "First detection", color)
			break
		var stride = checks[j].y if enabled else FIXED_STEP
		draw_arc(p, stride, 0, TAU, 96, Color(color, .74), 1.8, true)
		draw_circle(p, 5., color)
		if j + 1 < count:
			draw_line(p, start + Vector2.RIGHT * checks[j + 1].x, color, 3., true)
	draw_rect(Rect2(393, 7, 173, 81), ICE)
	draw_texture_rect(picture, Rect2(Vector2(395, 9), Vector2(VIEW_SIZE)), false)
	caption(Vector2(185, 25), "Nearest surface" if enabled else "Fixed stride   59 px", color)
	caption(Vector2(288, 298), "1 check" if count == 1 else "%d checks" % count)


func verify_sampling() -> bool:
	if window_endpoints.size() != RAY_BUDGET or floor_light.size() != FLOOR_BINS:
		return false
	# Reconstruct the estimate from the displayed ray endpoints, independently
	# of the angle sampler. Check the density correction as well as the hit count.
	var hits = 0
	var cosine_sum = 0.
	for endpoint in window_endpoints:
		if absf(endpoint.y - CEILING) < .01 and endpoint.x >= WINDOW.x and endpoint.x <= WINDOW.y:
			hits += 1
			cosine_sum += (window_origin - endpoint).normalized().y
	var left = Vector2(WINDOW.x, CEILING) - window_origin
	var right = Vector2(WINDOW.y, CEILING) - window_origin
	var density = .25 / PI + .75 / left.angle_to(right) if enabled else 1. / PI
	var estimate = .5 * cosine_sum / (RAY_BUDGET * density)
	if hits != window_hits or hits != (19 if enabled else 1):
		return false
	if absf(estimate - floor_light[PROBE_BIN]) > .00001:
		return false
	# Integrate by projecting the window's unit edge directions on the floor.
	var total = 0.
	var error = 0.
	for column in FLOOR_BINS:
		var point = Vector2(floor_x(column), FLOOR_Y)
		var a = (Vector2(WINDOW.x, CEILING) - point).normalized()
		var b = (Vector2(WINDOW.y, CEILING) - point).normalized()
		var exact = .5 * (b.x - a.x)
		total += exact
		error += absf(floor_light[column] - exact)
	var valid_error = floor_error < .05 if enabled else floor_error > .3
	return valid_error and absf(error / total - floor_error) < .00001


func verify_field() -> bool:
	var corner = FIELD - BOX_HALF + Vector2.ONE * CORNER
	var diagonal = corner - Vector2.ONE.normalized() * CORNER
	var edge = FIELD - Vector2.RIGHT * BOX_HALF.x
	if field.size() != FIELD_SIZE.x * FIELD_SIZE.y or raster.get_pixelv(edge).r < .95:
		return false
	var outside = sample_field(diagonal - Vector2.ONE * 8.)
	var inside = sample_field(diagonal + Vector2.ONE * 8.)
	if not enabled:
		return outside == 0. and inside == 1. and probe_value == 1. and sample_field(FIELD) == 1.
	return (
		absf(sample_field(diagonal)) < .01
		and absf(outside - sqrt(128.)) < .01
		and absf(inside + sqrt(128.)) < .01
		and sample_field(FIELD) == -BOX_HALF.y
		and absf(probe_value + 80.) < .01
		and closest_edge.distance_to(edge) < .01
		and absf(sample_field(closest_edge)) < .01
		and raster.get_pixelv(edge + Vector2.RIGHT * 20.).g > .7
	)


func verify_marching() -> bool:
	if checks.size() < 2 or checks[-1].y > HIT_EPSILON or absf(checks[-1].x - hit_depth) > .001:
		return false
	for j in range(1, checks.size()):
		var stride = checks[j].x - checks[j - 1].x
		var expected = checks[j - 1].y if enabled else FIXED_STEP
		if stride <= 0. or absf(stride - expected) > .001:
			return false
	var center = raster.get_pixelv(VIEW_SIZE / 2)
	if (center.r > center.b) != enabled:
		return false
	var hit_x = ray_origin.x + hit_depth
	if not enabled:
		# The final sample is inside the blue sphere and the preceding one is outside.
		return hit_x == 396. and hit_x - FIXED_STEP < SPHERES[2].x - RADII[2]
	# The center ray must meet the capsule. An offset ray clears it and
	# must agree with the analytic intersection with the far sphere.
	var offset = 16.
	var second = march(ray_origin + Vector3.BACK * offset, Vector3.RIGHT)
	var expected_x = SPHERES[2].x - sqrt(RADII[2] * RADII[2] - offset * offset)
	return (
		absf(hit_x - (GATE_X - GATE_RADIUS)) <= HIT_EPSILON
		and absf(ray_origin.x + second - expected_x) < .55
	)


func verify_implementation() -> bool:
	match id:
		92:
			return verify_sampling()
		276:
			return verify_field()
		277:
			return verify_marching()
	return (
		lens.get_shader_parameter("mode") == (id if enabled else -id)
		and lens.get_shader_parameter("forward").is_normalized()
	)
