extends "res://base.gd"
## Close inspection of the workshop's materials. Each pair shares its camera,
## light rig, texture coordinates and seed unless that is the variable on trial.

const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const NAVY = Color("122539")
const SLAB = Vector2(5.36, 2.54)
const STEPS = 7
var finish: ShaderMaterial
var swatch: MeshInstance3D
var markers := []
var meter: ColorRect
var reading: Label
var eye := Vector3(0, 0, 5)
var framing := 3.6
var focus := Vector3.ZERO
var inspection := Vector2.ZERO
var progress := 0.0
var last_stroke := -1.0


func build(n, side, vp):
	super.build(n, side, vp)
	env.background_mode = Environment.BG_COLOR
	env.background_color = NAVY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c2d8f5")
	env.ambient_light_energy = .55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	sun.rotation_degrees = Vector3(-32, -41, 0)
	sun.light_energy = 2.0
	sun.directional_shadow_max_distance = 14.
	framing = {105: 3.91, 135: 3.96, 255: 2.5}.get(id, 3.6)
	cam.set_orthogonal(framing, .06, 60.)
	viewport.msaa_3d = Viewport.MSAA_4X
	finish = coating()
	match id:
		98:
			bump_sample()
		100, 101:
			brick_depth()
		102, 103, 104:
			sculpt()
		105:
			cliff()
		106:
			enamel()
		107, 124, 125, 126, 137:
			tile_floor()
		108:
			swatches()
		109, 132:
			fill_joints()
		121:
			cam.set_perspective(40., .06, 60.)
			quad(Vector3.ZERO, Vector2(5.8, 3.5), finish)
			finish.set_shader_parameter("field", noise_map(32, .13))
		130:
			chest()
		131:
			weather()
		134:
			courtyard()
		135:
			lodge()
		136:
			shelter()
		254:
			flask()
		255:
			brick_panels()


func coating(part = 0):
	var m = ShaderMaterial.new()
	m.shader = preload("res://shaders/stone.gdshader")
	m.set_shader_parameter("mode", id)
	m.set_shader_parameter("feature", enabled)
	m.set_shader_parameter("part", part)
	return m


func quad(at, size, surface, divisions = 0):
	var q = QuadMesh.new()
	q.size = size
	q.subdivide_width = divisions
	q.subdivide_depth = divisions
	return mesh(q, at, surface)


func rect(pos, size, color):
	var r = ColorRect.new()
	r.position = pos
	r.size = size
	r.color = color
	add_child(r)
	return r


func inset(tex, pos, dims, heading):
	rect(pos - Vector2(3, 3), dims + Vector2(6, 6), Color("6897a3"))
	if tex:
		var panel = Sprite2D.new()
		panel.texture = tex
		panel.centered = false
		panel.position = pos
		panel.scale = dims / tex.get_size()
		add_child(panel)
	label(heading, pos - Vector2(2, 33), 18, MINT)


func slider():
	rect(Vector2(23, 293), Vector2(275, 8), Color("456177"))
	meter = rect(Vector2(23, 293), Vector2.ZERO, MINT)
	reading = label("", Vector2(320, 281), 19)


func noise_map(size, frequency):
	var noise = FastNoiseLite.new()
	noise.seed = 7609
	noise.frequency = frequency
	return ImageTexture.create_from_image(noise.get_seamless_image(size, size))


func bump_sample():
	# Bake two periodic normal textures. The fine texture changes no color.
	for layer in 2:
		var img = Image.create_empty(128, 128, false, Image.FORMAT_RGB8)
		for y in 128:
			for x in 128:
				var u = TAU * x / 128.
				var v = TAU * y / 128.
				var dx = sin(u) * cos(v) + .18 * sin(2. * u + v)
				var dy = cos(u) * sin(v) + .09 * sin(2. * u + v)
				if layer:
					dx = sin(5. * u + 2. * sin(v)) + .62 * sin(7. * u - 4. * v)
					dy = cos(7. * v + sin(3. * u)) - .52 * sin(7. * u - 4. * v)
				var norm = Vector3(dx, dy, 1.85 if layer == 0 else 4.1).normalized()
				img.set_pixel(x, y, Color(.5 + .5 * norm.x, .5 + .5 * norm.y, .5 + .5 * norm.z))
		img.generate_mipmaps()
		var tex = ImageTexture.create_from_image(img)
		finish.set_shader_parameter("grain" if layer else "field", tex)
	quad(Vector3.ZERO, Vector2(6.1, 3.28), finish)
	lantern(Vector3(.95, .48, 1.6), "ffe7c6", 3., 4.)


# A repeat holds two staggered rows of two bricks. All three brick examples
# derive their inputs from this same rounded mortar profile.
func brick_map(width, height_only = false, flat = false):
	var img = Image.create_empty(width, width, false, Image.FORMAT_RGB8)
	for y in width:
		for x in width:
			var u = (x + .5) * 2. / width
			var v = (y + .5) * 2. / width
			u += .5 * (int(v) % 2)
			var rim = minf(.5 - absf(fmod(u, 1.) - .5), .56 * (.5 - absf(fmod(v, 1.) - .5)))
			var h = .06 + .94 * smoothstep(.022, .08, rim)
			var c = Color(.5, .5, .5) if flat else Color(h, h, h)
			if not height_only:
				var patina = .07 * sin(11. * u + cos(17. * v)) + .05 * cos(21. * v - u)
				c = Color("dfc7a0").lerp(Color("b95634").lightened(patina), h)
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func brick_depth():
	var heights = brick_map(192, true, id == 100 and not enabled)
	finish.set_shader_parameter("field", heights)
	if id == 100:
		inset(heights, Vector2(19, 102), Vector2(184, 140), "Height map")
		quad(Vector3(1.18, 0, 0), Vector2(3.84, 2.85), finish, 152).rotation.y = -.40
		sun.rotation_degrees = Vector3(-35, 52, 0)
		label("Vertex displacement", Vector2(239, 286), 18)
	else:
		cam.set_perspective(37., .05, 45.)
		quad(Vector3.ZERO, Vector2(12., 6.), finish)


func elevation(x, z):
	if not enabled and id != 103:
		return 0.
	if id == 104:
		# Jitter the centres and radii so the light catches individual grains.
		var grain = Vector2(x, z) * 5.5
		var cell = grain.round()
		var phase = cell.dot(Vector2(32.47, 68.17))
		var jitter = Vector2(sin(phase * 2.3), cos(phase * .71)) * .14
		var radius = (grain - cell - jitter).length()
		return (.118 + .043 * sin(phase)) * (1. - smoothstep(.06, .37 + .047 * cos(phase), radius))
	return .30 * sin(x * 3.28 + .65 * sin(z * 2.)) + .09 * cos(z * 4.1 - x)


func sculpt():
	var cols = 128
	var rows = 64
	if id == 103:
		cols = 24 if enabled else 6
		rows = 12 if enabled else 3
		label("%d triangles" % (2 * cols * rows), Vector2(18, 284), 21, MINT)
	elif id == 104:
		cols = 244
		rows = 116
		rect(Vector2(26, 288), Vector2(90, 4), MINT)
		for x in [26, 114]:
			rect(Vector2(x, 282), Vector2(2, 16), MINT)
		label("1 mm", Vector2(127, 274), 19)
		sun.rotation_degrees = Vector3(-18, -73, 0)
		sun.light_energy = 3.
	var grid = []
	for j in rows + 1:
		var strip = []
		for i in cols + 1:
			var x = (float(i) / cols - .5) * SLAB.x
			var z = (float(j) / rows - .5) * SLAB.y
			strip.append(Vector3(x, elevation(x, z), z))
		grid.append(strip)
	var top = SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides = SurfaceTool.new()
	sides.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in rows:
		for i in cols:
			var a = grid[j][i]
			var b = grid[j][i+1]
			var c = grid[j+1][i]
			var d = grid[j+1][i+1]
			triangle(top, a, b, c)
			triangle(top, c, b, d)
	# The vertical skirts terminate at the actual displaced front and side rows.
	for i in cols:
		skirt(sides, grid[rows][i], grid[rows][i+1])
		skirt(sides, grid[0][i+1], grid[0][i])
	for j in rows:
		skirt(sides, grid[j+1][cols], grid[j][cols])
		skirt(sides, grid[j][0], grid[j+1][0])
	var offset = Vector3(0, .36 if id == 102 else .10, 0)
	mesh(top.commit(), offset, finish)
	mesh(sides.commit(), offset, "79503b")
	eye = Vector3(.98, 2.8, 5.)
	if id == 102:
		eye.y = 1.93
		# Orthographic section of the exact foreground edge, including its base.
		label("Side view", Vector2(18, 263), 18, MINT)
		var outline = PackedVector2Array([Vector2(132, 303)])
		for v in grid[rows]:
			outline.append(Vector2(333 + v.x * 75., 266.25 - v.y * 75.))
		outline.append(Vector2(534, 303))
		var section = Polygon2D.new()
		section.polygon = outline
		section.color = GOLD
		add_child(section)
	if id == 104:
		eye = Vector3(0, 3.65, 5.)


func triangle(tool, a, b, c):
	var normal = (c - a).cross(b - a).normalized()
	tool.set_normal(normal)
	tool.set_color(Color.RED)
	tool.add_vertex(a)
	tool.set_color(Color.GREEN)
	tool.add_vertex(b)
	tool.set_color(Color.BLUE)
	tool.add_vertex(c)


func skirt(tool, a, b):
	var depth = -.49 if id != 104 else -.31
	var c = Vector3(a.x, depth, a.z)
	var d = Vector3(b.x, depth, b.z)
	triangle(tool, a, b, c)
	triangle(tool, c, b, d)


func cliff():
	eye = Vector3(3.1, 3.45, 6.6)
	# A low terrace, a sheer cliff and a bevel joining the upper two faces.
	box(Vector3(-.26, .02, -.32), Vector3(4., 1.75, 2.20), finish)
	box(Vector3(-.26, -.69, .11), Vector3(4.33, .53, 2.73), finish)
	box(Vector3(1.9, -.40, .02), Vector3(.85, 1.08, 2.68), finish)
	box(Vector3(-.26, .87, .75), Vector3(4., .20, .20), finish).rotation.x = PI / 4.


func bolt(pos, size, color):
	pipe(pos, size * 1.34, size * 1.34, .06, "394957", null, 32).rotation.x = PI / 2.
	pipe(pos + Vector3(0, 0, .068), size, size, .11, color, null, 6).rotation.x = PI / 2.


func enamel():
	eye = Vector3(.97, .61, 5.)
	box(Vector3(0, 0, -.14), Vector3(5.39, 2.93, .24), "334554")
	quad(Vector3(0, 0, -.008), Vector2(5.25, 2.8), coating(1))
	quad(Vector3.ZERO, Vector2(5.25, 2.8), finish)
	var steel = material("dde6e8", .34, .72)
	for x in [-2.3, 2.3]:
		for y in [-1.1, 1.1]:
			bolt(Vector3(x, y, .02), .105, steel)
	lantern(Vector3(-.72, .48, 1.54), "fff2d9", 2., 3.)


func tile_floor():
	var height = 2.81 if id == 137 else 3.33
	quad(Vector3(0, -.02 if id != 137 else .20, 0), Vector2(6., height), finish)
	if id == 137:
		slider()
	if id == 124 or id == 126:
		var img = Image.create_empty(160, 160, false, Image.FORMAT_RGB8)
		for y in 160:
			for x in 160:
				var p = Vector2((x + .5) / 160., (y + .5) / 160.)
				var t = p * TAU
				var bands = .5 + .30 * sin(2. * t.y + 1.7 * cos(t.x)) + .13 * sin(t.x * 4. + t.y * 5.)
				var c = Color("9d6552").lerp(Color("f0c790"), bands)
				if id == 124:
					var edge = p.x + p.y - 1.
					var loop = .46 * sin(t.x) + .46 * sin(t.y)
					c = c.lightened((loop if enabled else edge) * .69)
				else:
					var r = p.distance_to(Vector2(.33, .38)) + .025 * sin(5. * t.y + cos(6. * t.x))
					c = c.lerp(Color("423748"), 1. - smoothstep(.115, .165, r))
				img.set_pixel(x, y, c)
		img.generate_mipmaps()
		finish.set_shader_parameter("grain", ImageTexture.create_from_image(img))


func swatches():
	inset(null, Vector2(22, 89), Vector2(155, 155), "Vertex paint")
	for y in STEPS + 1:
		for x in STEPS + 1:
			var p = Vector2(26, 93) + Vector2(x, y) * 21.
			rect(p - Vector2(5, 5), Vector2(10, 10), NAVY)
			markers.append(rect(p - Vector2(4, 4), Vector2(8, 8), Color.BLACK))
	swatch = mesh(null, Vector3(1.05, 0, 0), finish)


func paint_stroke(amount):
	if is_equal_approx(last_stroke, amount):
		return
	last_stroke = amount
	var patch = QuadMesh.new()
	patch.size = Vector2(3.62, 3.14)
	patch.subdivide_width = STEPS - 1
	patch.subdivide_depth = STEPS - 1
	var data = patch.get_mesh_arrays()
	var colors = PackedColorArray()
	for uv in data[Mesh.ARRAY_TEX_UV]:
		var t = clampf((uv.x - .06) / .88, 0., amount)
		var tip = Vector2(.06 + .88 * t, .72 - .46 * t + .088 * sin(t * TAU))
		var weight = .32
		if enabled:
			weight += .68 * (1. - smoothstep(.04, .26, uv.distance_to(tip))) * smoothstep(.0, .09, amount)
		colors.append(Color(weight, 0, 0))
		var k = roundi(uv.y * STEPS) * (STEPS + 1) + roundi(uv.x * STEPS)
		markers[k].color = Color(weight, .025, .045)
	data[Mesh.ARRAY_COLOR] = colors
	var shape = ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	swatch.mesh = shape


func fill_joints():
	var size = Vector2i(256, 160) if id == 109 else Vector2i(192, 192)
	var img = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBAF)
	var heights := PackedFloat32Array()
	var dirt := PackedFloat32Array()
	var noise = FastNoiseLite.new()
	noise.seed = 812
	noise.frequency = .095
	var sum := 0.
	for y in size.y:
		for x in size.x:
			var uv = Vector2(x + .5, y + .5) / Vector2(size)
			var p = uv * (Vector2(6., 4.) if id == 109 else Vector2(4., 4.))
			if id == 109:
				p.x += .5 * (int(p.y) % 2)
			var edge = .5 - maxf(absf(fmod(p.x, 1.) - .5), absf(fmod(p.y, 1.) - .5))
			var n = noise.get_noise_2d(x, y)
			var h = smoothstep(.015, .17, edge + .047 * n)
			var coat = 1. - smoothstep(.32, .89, h + .17 * n)
			heights.append(h)
			dirt.append(coat)
			sum += coat
	var average = sum / heights.size()
	var mask = Image.create_empty(size.x, size.y, false, Image.FORMAT_L8)
	for i in heights.size():
		var value = dirt[i] if enabled else average
		img.set_pixel(i % size.x, i / size.x, Color(heights[i], value, 0))
		mask.set_pixel(i % size.x, i / size.x, Color(value, value, value))
	img.generate_mipmaps()
	finish.set_shader_parameter("field", ImageTexture.create_from_image(img))
	if id == 109:
		quad(Vector3.ZERO, Vector2(6.05, 3.25), finish)
	else:
		inset(ImageTexture.create_from_image(mask), Vector2(20, 75), Vector2(179, 179), "Dirt mask")
		quad(Vector3(1.13, .16, 0), Vector2(3.40, 2.78), finish)
		slider()


func chest():
	eye = Vector3(2.55, 1.75, 6.75)
	sun.rotation_degrees = Vector3(-20, -56, 0)
	var buckle = material("dca65b", .4, .53)
	box(Vector3(0, -.3, 0), Vector3(4.22, 1.48, 2.04), "174e60")
	box(Vector3(0, .46, 0), Vector3(4.26, .12, 2.10), "102737")
	box(Vector3(0, .78, 0), Vector3(4.34, .55, 2.16), "247082")
	for x in [-1.82, 1.82]:
		box(Vector3(x, .79, 0), Vector3(.23, .61, 2.19), "17364b")
		box(Vector3(x, -.29, 1.035), Vector3(.23, 1.48, .08), "17364b")
		# Only the raised metal guards and handle have a wear mask.
		box(Vector3(x * 1.078, .79, 1.12), Vector3(.48, .50, .14), coating(1))
		box(Vector3(x * 1.036, -.83, 1.08), Vector3(.51, .42, .13), "165772")
		bolt(Vector3(x, .78, 1.21), .061, buckle)
	for x in [-.8, .8]:
		box(Vector3(x, -.02, 1.12), Vector3(.43, .77, .15), "143441")
		bolt(Vector3(x, .18, 1.24), .087, buckle)
		beam(Vector3(x, -.09, 1.21), Vector3(x, -.55, 1.45), .087, "e5ac5c")
	beam(Vector3(-.93, -.55, 1.45), Vector3(.93, -.55, 1.45), .168, finish)
	lantern(Vector3(-1.45, .27, 2.53), "ffe0ac", 2., 3.)


func weather():
	quad(Vector3.ZERO, Vector2(5.92, 3.32), finish)
	bolt(Vector3(-.38, .79, .041), .367, material("465665", .34, .68))
	box(Vector3(-.38, .79, .18), Vector3(.42, .061, .018), "192634").rotation.z = -.41
	for x in [-2.56, 2.56]:
		box(Vector3(x, 0, .008), Vector3(.037, 3.32, .017), "647278")


func courtyard():
	cam.set_perspective(44., .05, 45.)
	# Reflection rays intersect this specific pane in world space. Keep the
	# opening dimensions in sync with window_light() in the material.
	box(Vector3(0, 2.5, -4.12), Vector3(15., 5., .2), "28374a")
	box(Vector3(0, 1.8, -4.), Vector3(4., 2.6, .03), material("ffd08d", .7, 0., 2.))
	for x in [-2., -1., 0., 1., 2.]:
		box(Vector3(x, 1.8, -3.94), Vector3(.11, 2.78, .09), "21384e")
	for y in [.5, 1.8, 3.1]:
		box(Vector3(0, y, -3.94), Vector3(4.23, .115, .09), "21384e")
	var paving = PlaneMesh.new()
	paving.size = Vector2(14., 11.)
	paving.subdivide_width = 140
	paving.subdivide_depth = 110
	mesh(paving, Vector3(0, 0, 1.5), finish)
	sun.rotation_degrees = Vector3(-55, -39, 0)


func lodge():
	eye = Vector3(3.85, 2.47, 6.75)
	box(Vector3(0, -.59, 0), Vector3(3.35, 1.32, 2.16), coating(1))
	# Ridge runs along X. Roof and vertical planks share one world-up test.
	for z in [-1., 1.]:
		box(Vector3(0, .55, z * .64), Vector3(3.86, .145, 1.69), finish).rotation.x = z * .62
	# Fill the gable with progressively shorter siding courses.
	for i in 9:
		box(Vector3(0, .111 + .091 * i, 0), Vector3(3.33, .095, 2.21 - .241 * i), coating(1))
	box(Vector3(-1.15, .86, -.15), Vector3(.39, .87, .40), coating(2))
	box(Vector3(-1.15, 1.32, -.15), Vector3(.51, .12, .52), coating(2))
	box(Vector3(0, -1.31, 0), Vector3(3.56, .15, 2.34), "394961")
	for x in [-1.12, 1.12]:
		box(Vector3(x, -.53, 1.091), Vector3(.70, .65, .07), "21354b")
		box(Vector3(x, -.53, 1.142), Vector3(.58, .53, .04), material("ffbb57", .7, 0, .64))
		box(Vector3(x, -.53, 1.167), Vector3(.054, .57, .04), "354250")
	box(Vector3(0, -.71, 1.12), Vector3(.63, 1.05, .12), "17495d")
	ball(Vector3(.206, -.76, 1.20), .053, "efa737")


func shelter():
	eye = Vector3(1.55, 1.10, 6.)
	quad(Vector3.ZERO, Vector2(5.56, 2.80), finish)
	box(Vector3(-1.44, 1.39, .18), Vector3(2.93, .155, .68), "515a68")
	box(Vector3(0, -1.42, .09), Vector3(5.85, .20, .55), "505976")


# Draw a harbor buoy emblem once, then feed the identical image to the
# flat reference and an explicitly unwrapped triangle strip.
func decal():
	var image = Image.create_empty(216, 144, false, Image.FORMAT_RGB8)
	for y in 144:
		for x in 216:
			var p = Vector2(x - 108, y - 72)
			var c = Color("f1cf89")
			if absf(p.x) > 99. or absf(p.y) > 63.:
				c = Color("c55735")
			elif absf(p.y) > 54.:
				c = NAVY
			elif p.length() < 50.:
				c = NAVY
				if p.y > 19. + 4. * sin(p.x * .16):
					c = MINT
				elif absf(p.x) < 11. + p.y * .18 and p.y > -18.:
					c = Color("f5f0d0") if p.y < 4. else Color("f98244")
				if absf(p.x) < 17. and absf(p.y + 19.) < 3.:
					c = Color("fc8b48")
				if absf(p.x) < 9. and absf(p.y + 29.) < 6.:
					c = GOLD
			elif absf(absf(p.x) - 74.) + absf(p.y) < 11.:
				c = NAVY
			image.set_pixel(x, y, c)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func flask():
	var art = decal()
	inset(art, Vector2(24, 91), Vector2(207, 138), "Flat label")
	var glass = material("157773", .25, .27)
	var x = 1.17
	pipe(Vector3(x, -.46, 0), .962, .962, 2.05, glass, null, 84)
	pipe(Vector3(x, .83, 0), .376, .962, .55, glass, null, 84)
	pipe(Vector3(x, 1.25, 0), .376, .376, .35, glass, null, 84)
	pipe(Vector3(x, 1.53, 0), .407, .407, .22, "ce8950", null, 48)
	var paper = material("ffffff")
	paper.albedo_texture = art
	var unwrap = SurfaceTool.new()
	unwrap.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A uses a shifted, stretched island. Its texture wraps where U reaches
	# one. In B the same boundary coincides with the label's left edge.
	for i in 96:
		for corner in [Vector2(0,0), Vector2(1,0), Vector2(0,1), Vector2(0,1), Vector2(1,0), Vector2(1,1)]:
			var u = (i + corner.x) / 96.
			var theta = (u - .5) * 2.38
			var norm = Vector3(sin(theta), 0, cos(theta))
			var uv = Vector2(u, corner.y)
			if not enabled:
				uv.x = .5 + pow(u, 1.64)
			unwrap.set_uv(uv)
			unwrap.set_normal(norm)
			unwrap.add_vertex(norm * .975 + Vector3(0, (.5 - corner.y) * 1.48, 0))
	mesh(unwrap.commit(), Vector3(x, -.45, 0), paper)
	var cut = 0. if enabled else pow(.5, 1. / 1.64)
	var theta_cut = (cut - .5) * 2.38
	var seam = Vector3(x + sin(theta_cut) * 1.012, -.45, cos(theta_cut) * 1.012)
	var marker = material("ffb83e")
	marker.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pipe(seam, .031, .031, 1.66, marker)
	pipe(seam + Vector3.UP * .91, .092, 0., .15, marker)
	rect(Vector2(27, 259), Vector2(28, 4), GOLD)
	label("UV seam", Vector2(64, 246), 18, GOLD)


func brick_panels():
	# Downsample a common source so fine clay pores and rough edges are lost
	# only as a consequence of the lower texel density.
	var original = brick_map(192).get_image()
	original.clear_mipmaps()
	var pores = FastNoiseLite.new()
	pores.seed = 302
	pores.frequency = .18
	for y in 192:
		for x in 192:
			var p = original.get_pixel(x, y)
			var grain = pores.get_noise_2d(x, y)
			var pit = smoothstep(.24, .50, grain)
			var clay = p.darkened(.14 + .16 * grain + .48 * pit)
			original.set_pixel(x, y, clay)
	for i in 2:
		var res = 24 if (not enabled and i == 1) else 192
		var panel = material("ffffff", 1.)
		panel.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		var source = original.duplicate()
		if res < 192:
			source.resize(res, res, Image.INTERPOLATE_LANCZOS)
		source.generate_mipmaps()
		panel.albedo_texture = ImageTexture.create_from_image(source)
		box(Vector3((i - .5) * 2.082, .07, -.11), Vector3(2.045, 2., .20), "65473a")
		quad(Vector3((i - .5) * 2.082, .07, 0), Vector2(2., 2.), panel)
		# Display two-by-two repeats across a two-meter panel.
		panel.uv1_scale = Vector3(2., 2., 1.)
		label("%d texels / m" % res, Vector2(91 + i * 270, 287), 18, MINT)


func tick(frame, keys, manual):
	clock = frame / 60.
	if manual:
		inspection = (inspection + Vector2(keys.x, keys.z) * .014).clamp(Vector2(-1, -1), Vector2.ONE)
		if keys.jump:
			inspection = Vector2.ZERO
		progress = (inspection.x + 1.) * .5
	else:
		progress = smoothstep(12., 102., frame)
	match id:
		101:
			var angle = lerpf(.54, 1.039, progress)
			eye = Vector3(2.6 * sin(angle), .33, 2.6 * cos(angle))
		108:
			paint_stroke(progress)
		121:
			eye = Vector3(.17, -.09, lerpf(4.38, 1.03, progress))
			focus = Vector3(eye.x, eye.y, 0)
		132, 137:
			var level = progress if enabled or id == 132 else 0.
			finish.set_shader_parameter("amount", level)
			meter.size = Vector2(275 * level, 8)
			reading.text = ("Grime" if id == 132 else "Vein variation") + "   %d%%" % roundi(level * 100.)
		134:
			eye = Vector3(lerpf(-1.65, 1.65, progress), .98, 3.4)
			focus = Vector3(0, .26, -.85)
	if manual:
		cam.size = framing * (1. + .26 * inspection.y)
		cam.fov = 40. + inspection.y * 10.
		if id not in [101, 108, 121, 132, 134, 137]:
			aim(eye.rotated(Vector3.UP, inspection.x * .43), focus)
			return
	aim(eye, focus)
