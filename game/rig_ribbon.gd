extends MeshInstance3D
## A pinned, stitched grid. Position constraints resist stretch, shear and
## sharp bending. The surface is rebuilt from the same nodes as the solver.
const COLS = 19
const ROWS = 5
const DX = .073
const DY = .055
const ROOT = Vector3(-.225, 1.255, .12)
var points = PackedVector3Array()
var prior = PackedVector3Array()
var links = []
var gust_start = 0
var was_pressed = false


func setup():
	mesh = ImmediateMesh.new()
	var fabric = StandardMaterial3D.new()
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	fabric.vertex_color_use_as_albedo = true
	fabric.vertex_color_is_srgb = true
	fabric.roughness = .72
	material_override = fabric
	for x in COLS:
		for y in ROWS:
			var i = points.size()
			points.append(ROOT - Vector3(DX * x, DY * y, 0))
			if x > 0:
				links.append([i - ROWS, i, DX, 1.])
			if y > 0:
				links.append([i - 1, i, DY, 1.])
			if x > 0 and y > 0:
				var diagonal = Vector2(DX, DY).length()
				links.append([i - ROWS - 1, i, diagonal, .79])
				links.append([i - ROWS, i - 1, diagonal, .79])
			if x > 1:
				links.append([i - 2 * ROWS, i, 2. * DX, .52])
	prior = points.duplicate()
	surface()


func step(f, input):
	var pressed = input != Vector2.ZERO
	if pressed and not was_pressed:
		gust_start = f
	was_pressed = pressed
	for i in range(ROWS, points.size()):
		var p = points[i]
		var x = float(i / ROWS) / (COLS - 1)
		var t = (f - gust_start) / 60. - x * .39
		var gust = sin(PI * t / .48) if t >= 0. and t < .48 else 0.
		var force = Vector3(-.0025, -.002, .0)
		force += Vector3(-.001, .006, .004 * cos(x * TAU)) * gust
		points[i] += .891 * (p - prior[i]) + force
		prior[i] = p
	for _iteration in 6:
		for link in links:
			var a = link[0]
			var b = link[1]
			var d = points[b] - points[a]
			var delta = d * ((1. - link[2] / max(d.length(), .0001)) * link[3])
			if a < ROWS:
				points[b] -= delta
			else:
				points[b] -= delta * .5
				points[a] += delta * .5
	surface()


func surface():
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in COLS - 1:
		for y in ROWS - 1:
			var i = x * ROWS + y
			var normal = (points[i + ROWS] - points[i]).cross(points[i + 1] - points[i]).normalized()
			var c = Color("099a87") if y in [1, 2] else Color("05586a")
			if x == COLS - 3:
				c = Color("f49312")
			for k in [i, i + 1, i + ROWS, i + ROWS, i + 1, i + ROWS + 1]:
				mesh.surface_set_color(c)
				mesh.surface_set_normal(normal)
				mesh.surface_add_vertex(points[k])
	mesh.surface_end()
