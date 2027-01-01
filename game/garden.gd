extends "res://base.gd"
## Hillside building kits, repeatable scenery and playable routes.
const NAVY = "193448"
const MINT = "39dfc6"
const GOLD = "ffb83e"
const CREAM = "ffedc2"
const CORAL = "d94134"
const GRASS = "669759"

var progress := 0.0
var parts := []
var copy_labels := []
var sequence := []
var current_build := -1
var slots_by_color := {}
var tree_layer: Node3D
var tree_count := 0
var visible_trees := 0
var roof: StandardMaterial3D
var curve := Curve3D.new()
var handles: Node3D
var road: MeshInstance3D
var bend: Node3D
var second: Node3D
var second_legs := []
var second_arms := []
var second_progress := 0.0


func build(n, side, vp):
	super.build(n, side, vp)
	sun.rotation_degrees = Vector3(-55, -28, 0)
	sun.directional_shadow_max_distance = 38
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	match id:
		154: tugboat()
		155: floor_plans()
		384: seed_stage()
		474: tower()
		547: village()
		548: lots()
		550: spline()
		551: road_builder()
		563: crossing()


func stage(height, center, offset, color):
	cam.size = height
	aim(center + offset, center)
	box(Vector3(0, -.16, 0), Vector3(64, .32, 64), color)


func caption(x, y, width, text):
	var l = label(text, Vector2(x - width * .5, y), 21)
	l.size.x = width
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func tick(f, keys, manual):
	clock = f / 60.
	# Take over the same demonstration in both panels, including the assembly steps.
	var duration = 187.5 if id == 563 else 140.
	if manual:
		progress = clampf(progress + (keys.x - keys.z) / duration, 0., 1.)
		if keys.jump:
			progress = 1.
	else:
		progress = clampf(f / duration, 0., 1.)
	match id:
		154:
			var t = progress if enabled else 0.
			parts[0].position = Vector3(-2.36, 2.63, 0).lerp(
				Vector3(-1.05, 1.62, 0), smoothstep(.08, .51, t)
			)
			parts[1].position = Vector3(.08, 2.95, 0).lerp(
				Vector3(-1.05, 2.03, 0), smoothstep(.50, .92, t)
			)
		155, 474:
			if manual:
				# A small orbit lets players inspect wall joints and block edges.
				var center = Vector3.UP * (2.0 if id == 474 else .46)
				var a = (keys.x - keys.z) * .018
				aim(center + (cam.position - center).rotated(Vector3.UP, a), center)
		384: regrow()
		547:
			tree_layer.visible = enabled and progress >= .23 and progress < .77
			visible_trees = tree_count if tree_layer.visible else 0
			hud.text = "Pines   %s   ·   %d visible" % [
				"ON" if tree_layer.visible else "OFF", visible_trees
			]
		548:
			for i in parts.size():
				parts[i].visible = progress >= .15 + i * .16
				copy_labels[i].visible = parts[i].visible
			roof.albedo_color = Color(GOLD if progress >= .64 else CORAL)
		550:
			ride()
			handles.visible = enabled and progress > .10 and progress < .87
		551: reshape(lerpf(-2.3, 2.3, smoothstep(.18, .82, progress)))
		563: cross_routes()


# A cut-down fishing hull, a stationary steam boiler and a factory stack.
func tugboat():
	stage(5.65, Vector3(0, 2.05, 0), Vector3(5, 5, 17), "226780")
	for i in 92:
		var p = Vector3(rng.randf_range(-6, 6), .004, rng.randf_range(-13, 7))
		box(p, Vector3(rng.randf_range(.24, .92), .01, .048), "4597a6")
	# Hull sections taper toward the waterline.
	for band in [[.18, .52, 2.44, 2.74, CORAL], [.6, .4, 2.74, 3.02, NAVY],
			[.855, .11, 3., 3.1, CREAM], [.965, .11, 3.09, 3.09, "995337"]]:
		pipe(Vector3.UP * band[0], band[3], band[2], band[1], band[4], null, 10).scale.z = .355
	# Wheelhouse and rubber fenders belong to the hull on both sides.
	box(Vector3(1.07, 1.6, 0), Vector3(1.51, 1.19, 1.46), CREAM)
	box(Vector3(1.07, 2.26, 0), Vector3(1.84, .17, 1.77), "168b88")
	for x in [.74, 1.4]:
		box(Vector3(x, 1.85, .74), Vector3(.49, .49, .05), NAVY)
	for z in [-.33, .33]:
		box(Vector3(1.83, 1.85, z), Vector3(.05, .49, .49), NAVY)
	for x in [-1.32, 0., 1.32]:
		var tire = TorusMesh.new()
		tire.inner_radius = .15
		tire.outer_radius = .30
		mesh(tire, Vector3(x, .64, 1.02 - .10 * abs(x)), "182739").rotation.x = PI / 2
	var boiler = joint(Vector3.ZERO)
	var stack = joint(Vector3.ZERO)
	parts = [boiler, stack]
	beam(Vector3.LEFT * .96, Vector3.RIGHT * .96, .56, GOLD, boiler)
	for x in [-.74, .74]:
		beam(Vector3(x - .07, 0, 0), Vector3(x + .07, 0, 0), .59, "39576a", boiler)
		box(Vector3(x, -.42, 0), Vector3(.2, .36, .83), NAVY, boiler)
	beam(Vector3.BACK * .48, Vector3.BACK * .66, .28, NAVY, boiler)
	beam(Vector3.BACK * .66, Vector3.BACK * .69, .212, CREAM, boiler)
	beam(Vector3(0, 0, .7), Vector3(.105, .11, .7), .026, CORAL, boiler)
	pipe(Vector3.UP * .65, .33, .39, 1.3, CORAL, stack)
	pipe(Vector3.UP * .82, .36, .38, .245, CREAM, stack)
	pipe(Vector3.UP * .12, .49, .49, .24, NAVY, stack)
	pipe(Vector3.UP * 1.27, .43, .43, .21, NAVY, stack)
	pipe(Vector3.UP * 1.38, .29, .29, .02, "0e1927", stack)


func floor_plans():
	stage(7.55, Vector3.UP * .46, Vector3(1.5, 16, 8), NAVY)
	# Identical inventory per plan. The sockets are one unit apart.
	var wall = joint(Vector3.ZERO)
	box(Vector3.UP * .47, Vector3(1, .94, .2), "159d9d", wall)
	box(Vector3.UP * .99, Vector3(1, .11, .23), CREAM, wall)
	for x in [-.456, .456]:
		box(Vector3(x, .47, .10), Vector3(.074, .94, .07), "247274", wall)
	var corner = joint(Vector3.ZERO)
	box(Vector3.UP * .6, Vector3(.34, 1.2, .34), GOLD, corner)
	box(Vector3.UP * 1.23, Vector3(.43, .12, .43), "ff933a", corner)
	var door = joint(Vector3.ZERO)
	for x in [-.42, .42]:
		box(Vector3(x, .52, 0), Vector3(.16, 1.04, .25), CORAL, door)
	box(Vector3.UP * 1.11, Vector3(1, .18, .32), CORAL, door)
	for plan in 2:
		var w = 3 + plan
		var h = 3 - plan
		var room = joint(Vector3(-3.13 if plan == 0 else 2.84, .07, 0))
		var step = 1. if enabled else 1.36
		for x in w:
			for z in h:
				box(Vector3(x + .5 - w * .5, -.04, z + .5 - h * .5),
					Vector3(.98, .08, .98), "d9a96f" if (x + z) % 2 else "d9b781", room)
		for d in [-1, 1]:
			for e in [-1, 1]:
				snap(room, corner, Vector3(d * w, 0, e * h) * step * .5, 0)
			for i in w:
				var unit = door if d == 1 and i == 1 else wall
				snap(room, unit, Vector3(i + .5 - w * .5, 0, d * h * .5) * step, 0)
			for i in h:
				snap(room, wall, Vector3(d * w * .5, 0, i + .5 - h * .5) * step, PI / 2)
	for unit in [wall, corner, door]:
		unit.free()


func snap(room, part, p, angle):
	var copy = part.duplicate()
	room.add_child(copy)
	copy.position = p
	copy.rotation.y = angle


func pine(p, s, parent):
	var t = joint(p, parent)
	pipe(Vector3.UP * .48, .12, .2, .96, "794831", t)
	for j in 2:
		pipe(Vector3.UP * (1.18 + j * .55), .0, .8 - j * .16, 1.5,
			"177057" if j == 0 else "26aa77", t, 8)
	t.scale = Vector3.ONE * s
	return t


func seed_stage():
	stage(6.72, Vector3.UP * 1.49, Vector3(0, 8, 15), NAVY)
	hud = caption(288, 19, 348, "")
	for i in 6:
		var x = (i - 2.5) * 1.85
		pipe(Vector3(x, .13, 0), .88, .83, .26, "c1885a", null, 8)
		pipe(Vector3(x, .33, 0), .88, .88, .14, "91c25e", null, 8)


func regrow():
	var build_index = int(progress >= .5)
	var seed_number = 43 if enabled or build_index == 0 else 42
	if current_build != build_index:
		# Even an identical seed gets a brand new generator and six new props.
		current_build = build_index
		for item in parts:
			item.free()
		parts.clear()
		sequence.clear()
		var generator = RandomNumberGenerator.new()
		generator.seed = seed_number
		hud.text = "Build %d    ·    Seed %d" % [build_index + 1, seed_number]
		for i in 6:
			var p = Vector3((i - 2.5) * 1.85, .4, 0)
			var choice = generator.randi_range(0, 2)
			sequence.append(choice)
			match choice:
				0: parts.append(crate(p, 1.29))
				1: parts.append(pine(p, .96, self))
				2:
					var gem = joint(p)
					pipe(Vector3.UP * .57, .77, 0, 1.12, CORAL, gem, 6)
					pipe(Vector3.UP * 1.36, .46, .77, .46, "ff7853", gem, 6)
					parts.append(gem)
	for i in 6:
		var scale_factor = smoothstep(.49 + i * .012, .57 + i * .012, progress)
		if build_index == 0:
			scale_factor = 1. - smoothstep(.405, .495, progress)
		parts[i].scale = Vector3.ONE * maxf(.001, scale_factor) * [1.29, .96, 1.][sequence[i]]


func tower():
	stage(5.79, Vector3.UP * 2.0, Vector3(6.7, 5, 15), "23485b")
	pipe(Vector3.UP * .06, 2.43, 2.46, .12, "9ab47b", null, 48)
	var tower_root = joint(Vector3.UP * .12)
	# Both outlines are specified in cells, including the door arch and eaves.
	tower_root.scale = Vector3.ONE * .227
	var courses = [
		[0, 1, 7.25, 7.25, "af6744"],
		[1, 9, 6.56, 6.56, "f2c27a"],
		[10, 1, 7.25, 7.25, "af6744"],
		[11, 1, 8.45, 8.45, CORAL],
		[12, 7, 8.45, .54, CORAL],
		[19, 1, .65, .65, GOLD]
	]
	for course in courses:
		var bottom = course[0]
		var height = course[1]
		if not enabled:
			pipe(Vector3.UP * (bottom + height * .5), course[3], course[2], height,
				course[4], tower_root, 72)
			continue
		for y in range(bottom, bottom + height):
			var radius = lerpf(course[2], course[3], (y + .5 - bottom) / height)
			for x in range(-8, 9):
				for z in range(-8, 9):
					var r = Vector2(x, z).length()
					if z == 7 and y == 0 and abs(x) <= 2:
						continue
					if z == 5 and abs(x) == 4 and y in [7, 8, 9]:
						continue
					if r <= radius and (r >= radius - 2.7 or y in [10, 11, 18, 19]):
						voxel(Vector3(x, y + .5, z), course[4])
	if enabled:
		for y in 7:
			for x in range(-2, 3):
				if y < 5 or Vector2(x, y - 4).length() <= 2.3:
					voxel(Vector3(x, y + .5, 7), "216070")
		voxel(Vector3(1, 2.5, 8), GOLD)
		for d in [-1, 1]:
			for y in [7, 8, 9]:
				voxel(Vector3(d * 4, y + .5, 5), NAVY)
		for color in slots_by_color:
			var blocks = MultiMesh.new()
			blocks.transform_format = MultiMesh.TRANSFORM_3D
			var cell = BoxMesh.new()
			cell.size = Vector3.ONE * .988
			blocks.mesh = cell
			blocks.instance_count = slots_by_color[color].size()
			for i in blocks.instance_count:
				blocks.set_instance_transform(i, Transform3D(Basis.IDENTITY, slots_by_color[color][i]))
			var batch = MultiMeshInstance3D.new()
			batch.multimesh = blocks
			batch.material_override = mat(color)
			tower_root.add_child(batch)
	else:
		box(Vector3(0, 2.12, 6.72), Vector3(4.72, 4.24, 1.42), "216070", tower_root)
		pipe(Vector3(0, 4.2, 6.72), 2.36, 2.36, 1.4, "216070", tower_root, 48).rotation.x = PI / 2
		ball(Vector3(1., 2.5, 7.48), .48, GOLD, tower_root)
		for d in [-1, 1]:
			box(Vector3(d * 4, 8.5, 5.19), Vector3(1, 3, .4), NAVY, tower_root).rotation.y = d * .66


func voxel(p, color):
	if not slots_by_color.has(color):
		slots_by_color[color] = []
	slots_by_color[color].append(p)


func house(p, tiles):
	var building = joint(p)
	box(Vector3(0, .83, 0), Vector3(2.5, 1.66, 2.12), "ffc36e", building)
	for d in [-1, 1]:
		box(Vector3(d * .65, 1.98, 0), Vector3(1.68, .2, 2.47), tiles, building).rotation.z = -.53 * d
		box(Vector3(d * .76, .92, 1.08), Vector3(.51, .64, .1), NAVY, building)
		box(Vector3(d * .76, .92, 1.14), Vector3(.39, .51, .03), "b5f0e6", building)
		box(Vector3(d * .76, .6, 1.12), Vector3(.66, .09, .24), CREAM, building)
	# Fill the triangular gable under the tiled slopes.
	var gable = PrismMesh.new()
	gable.size = Vector3(2.52, .74, 2.12)
	mesh(gable, Vector3(0, 2.02, 0), "ffc36e", building)
	box(Vector3(0, .62, 1.09), Vector3(.63, 1.24, .13), "285860", building)
	ball(Vector3(.19, .61, 1.17), .057, GOLD, building)
	box(Vector3(.78, 2.25, -.42), Vector3(.3, .9, .35), "743f36", building)
	box(Vector3(.78, 2.71, -.42), Vector3(.43, .12, .48), CREAM, building)
	for i in 2:
		box(Vector3(0, .06, 1.38 + .49 * i), Vector3(.92, .12, .41), "eee2bc", building)
	for d in [-1, 1]:
		ball(Vector3(d, .29, 1.34), .37, "20845c", building, 8)
	return building


func village():
	stage(10.38, Vector3.UP * 1.03, Vector3(1, 15, 18), GRASS)
	for i in 3:
		house(Vector3(-4.1 + 4.1 * i, 0, -2.1), CORAL)
	box(Vector3(0, .035, .94), Vector3(32, .07, 1.92), "d6b077")
	for d in [-1, 1]:
		box(Vector3(0, .09, .94 + d * .94), Vector3(32, .11, .16), CREAM)
	for x in range(-10, 11):
		box(Vector3(x, .076, .94), Vector3(.55, .012, .063), CREAM)
	tree_layer = joint(Vector3.ZERO)
	tree_layer.name = "Pines"
	if enabled:
		for z in [-2.88, -.85]:
			for x in [-6.2, -2.03, 2.03, 6.2]:
				pine(Vector3(x, 0, z), rng.randf_range(.93, 1.35), tree_layer)
		for x in [-5.2, -3.12, -1.04, 1.04, 3.12, 5.2]:
			pine(Vector3(x, 0, 4.15), rng.randf_range(.86, 1.22), tree_layer)
	tree_count = tree_layer.get_child_count()
	hud = caption(288, 9, 380, "")


func lots():
	stage(7.3, Vector3.UP * .68, Vector3(0, 7.6, 15), "365e58")
	roof = material(CORAL)
	var source = house(Vector3(-4.1, 0, 0), roof)
	for i in 3:
		var x = -4.1 + i * 4.1
		box(Vector3(x, -.13, .25), Vector3(3.77, .27, 4.34), GRASS)
		var tile = caption(106 + 182 * i, 258, 158, "Source" if i == 0 else "Copy %d" % i)
		if i == 0:
			continue
		tile.visible = false
		if enabled:
			# The whole hierarchy moves together. Its meshes still share the roof material.
			var copy = source.duplicate()
			add_child(copy)
			copy.position.x = x
			parts.append(copy)
			copy_labels.append(tile)
			if i == 1:
				tile.add_theme_color_override("font_color", Color(MINT))
				var wash = material(Color("39dfc63a"))
				wash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				wash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				for piece in copy.get_children():
					piece.material_overlay = wash
				var highlight = material(MINT, .74, 0., .9)
				for d in [-1, 1]:
					box(Vector3(d * 1.81, .04, .25), Vector3(.12, .07, 4.27), highlight, copy)
					box(Vector3(0, .04, .25 + d * 2.08), Vector3(3.7, .07, .12), highlight, copy)


func meadow():
	stage(8.57, Vector3.UP * .25, Vector3(0, 19, 8), "477c55")
	for i in 86:
		var p = Vector3(rng.randf_range(-8, 8), 0, rng.randf_range(3.6, 5.3))
		if i % 2:
			p.z *= -1.
		pipe(p, .11, .13, .10, "88ac64", null, 5).scale.x = 1.8
	road = MeshInstance3D.new()
	add_child(road)
	curve.bake_interval = .025


# Offsets are measured along the horizontal normal at each sample. Adjacent
# stations share their edge vertices so the strips also join on tight bends.
func pave(strips):
	var surface = ArrayMesh.new()
	var points = PackedVector3Array()
	var colors = PackedColorArray()
	var indices = PackedInt32Array()
	var length = curve.get_baked_length()
	var sections = 144
	for i in range(sections + 1):
		var s = length * i / sections
		var p = curve.sample_baked(s)
		var direction_here = curve.sample_baked(minf(s + .05, length)) - curve.sample_baked(maxf(0., s - .05))
		var across = direction_here.cross(Vector3.UP).normalized()
		for band in strips:
			var offset = points.size()
			for d in [-1, 1]:
				points.append(p + Vector3.UP * band[1] + across * band[0] * d)
				colors.append(Color(band[2]))
			if i > 0:
				var before = offset - 2 * strips.size()
				indices.append_array([before, before + 1, offset, offset, before + 1, offset + 1])
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	road.mesh = surface
	if not road.material_override:
		var m = StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		road.material_override = m


func marker(p, color):
	var node = joint(p)
	pipe(Vector3.UP * .12, .36, .36, .12, NAVY, node, 24)
	pipe(Vector3.UP * .2, .27, .27, .05, color, node, 24)
	return node


func spline():
	meadow()
	handles = joint(Vector3.ZERO)
	for p in [Vector3(-6.23, 0, 1.85), Vector3(-2.1, 0, -2.34),
			Vector3(2.1, 0, 2.34), Vector3(6.23, 0, -1.85)]:
		var interior = absf(p.x) < 3.
		var arm = Vector3.RIGHT * (2.28 if enabled and interior else 0.)
		curve.add_point(p, -arm, arm)
		marker(p, GOLD if interior else CREAM)
		if enabled and interior:
			var pin = p + Vector3.UP * .185
			for d in [-1, 1]:
				var end = pin + arm * d
				beam(pin + Vector3.RIGHT * .32 * d, end, .066, MINT, handles)
				box(end, Vector3(.38, .17, .38), NAVY, handles)
				box(end + Vector3.UP * .09, Vector3(.27, .05, .27), MINT, handles)
	pave([[.4, .027, NAVY], [.175, .054, "ffd87b"]])
	courier(Vector3.ZERO)


func ride():
	var length = curve.get_baked_length()
	var s = progress * length
	var tangent = curve.sample_baked(minf(s + .05, length)) - curve.sample_baked(maxf(0., s - .05))
	actor.position = curve.sample_baked(s) + Vector3.UP * .16
	actor.rotation.y = atan2(-tangent.z, tangent.x)
	stride(progress * 39., 1. if progress < 1. else 0.)


func road_builder():
	meadow()
	for side in [-1, 1]:
		var p = Vector3(6.4 * side, 0, 0)
		marker(p, CREAM)
	curve.add_point(Vector3(-6.4, 0, 0), Vector3.ZERO, Vector3.RIGHT * 2.)
	curve.add_point(Vector3.ZERO, Vector3.LEFT * 2.5, Vector3.RIGHT * 2.5)
	curve.add_point(Vector3(6.4, 0, 0), Vector3.LEFT * 2., Vector3.ZERO)
	bend = marker(Vector3.ZERO, GOLD)


func reshape(z):
	if road.mesh and is_equal_approx(z, bend.position.z):
		return
	bend.position.z = z
	curve.set_point_position(1, bend.position)
	var bands = []
	if enabled:
		bands = [[1.44, .016, "db9854"], [1.16, .034, CREAM], [1.03, .052, "314657"]]
	bands.append([.083, .072, GOLD])
	pave(bands)


func crossing():
	stage(10.35, Vector3.UP * .37, Vector3(6.5, 11.5, 16), "638d50")
	# Both roads and all four exits are playable. Only the east-west one rises.
	box(Vector3(0, .035, 0), Vector3(2.48, .07, 14.1), "215d70")
	for d in [-1, 1]:
		box(Vector3(d * 1.16, .079, 0), Vector3(.13, .018, 14.1), MINT)
		for e in [-1, 1]:
			if enabled:
				box(Vector3(d * 1.71, 1.04, e * .84), Vector3(.43, 2.08, .43), "975336")
				box(Vector3(d * 1.71, 1.92, e * .84), Vector3(.64, .28, .64), "653b32")
		# Exit arrows follow the couriers' two headings.
		beam(Vector3(6.54, .17, 0), Vector3(6.04, .17, d * .47), .083, GOLD)
		beam(Vector3(0, .105, -6.55), Vector3(.47 * d, .105, -6.05), .083, MINT)
		for k in 8:
			var z = d * (1.74 + k * .66)
			box(Vector3(0, .082, z), Vector3(.09, .022, .31), "96efdb")
	for span in [[-7.1, -5.69], [-5.69, -2.], [-2., 2.], [2., 5.69], [5.69, 7.1]]:
		var a = Vector3(span[0], road_height(span[0]), 0)
		var b = Vector3(span[1], road_height(span[1]), 0)
		var deck = joint((a + b) * .5)
		deck.rotation.z = atan2(b.y - a.y, b.x - a.x)
		var length = a.distance_to(b)
		box(Vector3.DOWN * .142, Vector3(length + .003, .284, 2.26), "ac693a", deck)
		if enabled or span[0] != -2.:
			for edge in [-1, 1]:
				box(Vector3(0, .04, edge * 1.07), Vector3(length, .13, .14), GOLD, deck)
		if enabled:
			var n = ceili(length / .41)
			for i in n:
				var x = ((i + .5) / n - .5) * length
				box(Vector3(x, .008, 0), Vector3(.025, .018, 2.06), "724432", deck)
	second = courier(Vector3.ZERO)
	# Separate palettes and articulated limbs for the walker in the lower lane.
	for node in second.get_children():
		if node is MeshInstance3D:
			if node.material_override == mat("e64629"):
				node.material_override = mat("13516e")
			elif node.material_override in [mat("f3af35"), mat("ffd15b")]:
				node.material_override = mat(MINT)
	second_legs = legs
	second_arms = arms
	legs = []
	arms = []
	courier(Vector3.ZERO)


func road_height(x):
	return .14 + (2.31 * clampf((5.69 - absf(x)) / 3.69, 0., 1.) if enabled else 0.)


func cross_routes():
	# The nominal walk includes enough extra time for the crossing to clear.
	var travel = progress * 1.25
	var first = minf(1., travel)
	var x = lerpf(-5.97, 5.97, first)
	actor.position = Vector3(x, road_height(x), 0)
	# At grade the northbound courier yields while the other crosses the
	# middle quarter. Derive the delay from position so the replay reverses too.
	var old = second_progress
	var delay = 0. if enabled else clampf(travel - .375, 0., .25)
	second_progress = minf(1., travel - delay)
	second.position = Vector3(0, .09, lerpf(5.97, -5.97, second_progress))
	second.rotation.y = PI / 2.
	stride(first * 40., 1. if first < 1. else 0.)
	for i in 2:
		var swing = sin(second_progress * 40.) * .72 * (1 if i else -1) if second_progress != old else 0.
		second_legs[i].rotation.z = swing
		second_arms[i].rotation.z = -swing
