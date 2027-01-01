extends "res://base.gd"
## Beacon Bay from the terrain editor to the finished route.
const Terrain = preload("res://layout_terrain.gd")
const PIER = "be8149"
const TIMBER = "663e36"
const INK = "122539"
const GOLD = "ffb83e"
const MINT = "39dfc6"
const PALETTES = [
	["74adcf", "2888a1", "a37549"],
	["83cfe9", "29749e", "6c7493"],
	["8b4357", "362e59", "923c3c"],
	["ffc483", "429493", "cb7145"]
]
var terrain
var guide = []
var swatches = []
var surf: StandardMaterial3D
var boards: StandardMaterial3D
var bolt: Node3D
var beat := -1
var walk_pos := Vector3(0, 0, 5.6)
var speed_y := 0.
var on_floor := true
var jumped := false
var run_distance := 0.
var walk_start: Vector3
var lamp


# Both terrain tools use an indexed surface and the corresponding Godot height map.
# The front of the grid is +Z. One uniform scale gives each cell a two-meter stride.
const CELL = 2.0
const RIDGE_HEIGHT = 32.0
var nx: int
var nz: int
var heights := PackedFloat32Array()
var vertices := PackedVector3Array()
var top_indices := PackedInt32Array()
var top_uv := PackedVector2Array()
var perimeter := PackedInt32Array()
var land: MeshInstance3D
var shape: HeightMapShape3D
var top_material: StandardMaterial3D
var edge_material: StandardMaterial3D


func terrain_material(color: Color) -> StandardMaterial3D:
	var m = material(color)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func prepare_landform():
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(INK)
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	viewport.msaa_3d = Viewport.MSAA_4X
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	top_material = terrain_material(Color("348f80") if id == 391 else Color.WHITE)
	edge_material = terrain_material(Color("225763"))
	if id == 391:
		nx = Terrain.ROW.size()
		nz = 6
		cam.size = 12.8
		aim(Vector3(5.4, 13.2, 35.), Vector3(0, 1.86, 0))
	else:
		# Every second painted texel is also a vertex. The intervening colors
		# retain detail in the contour lines on this moving surface.
		nx = terrain.surface.get_width() / 2
		nz = terrain.surface.get_height() / 2
		top_material.albedo_texture = terrain.tex
		top_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		cam.size = 172.
		cam.far = 650.
		aim(Vector3(0, 245, 156), Vector3(0, 6, 0))
	land = MeshInstance3D.new()
	add_child(land)
	var body = StaticBody3D.new()
	var collider = CollisionShape3D.new()
	shape = HeightMapShape3D.new()
	shape.map_width = nx
	shape.map_depth = nz
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	body.scale = Vector3.ONE * CELL
	heights.resize(nx * nz)
	var center = Vector2(nx - 1, nz - 1) * .5
	for z in nz:
		for x in nx:
			var j = z * nx + x
			vertices.append(Vector3(x - center.x, 0, z - center.y) * CELL)
			top_uv.append(Vector2((x + .25) / nx, (z + .25) / nz))
			if x < nx - 1 and z < nz - 1:
				top_indices.append_array([j, j + 1, j + nx, j + nx, j + 1, j + nx + 1])
	for x in nx:
		perimeter.append(x)
	for z in range(1, nz):
		perimeter.append(z * nx + nx - 1)
	for x in range(nx - 2, -1, -1):
		perimeter.append((nz - 1) * nx + x)
	for z in range(nz - 2, 0, -1):
		perimeter.append(z * nx)
	update_landform(0, nx)


func update_landform(first: int, last: int):
	# Edit only the affected columns, then publish one coherent drawing and collision state.
	for z in nz:
		for x in range(maxi(0, first), mini(nx, last)):
			var j = z * nx + x
			var y = 0.
			if id == 391:
				if enabled:
					y = Terrain.ROW[x] * (1. - .04 * (nz - 1 - z))
			else:
				y = terrain.carving[z * nx * 4 + 2 * x] * RIDGE_HEIGHT
			vertices[j].y = y
			heights[j] = y / CELL
	shape.map_data = heights
	var mesh_data = []
	mesh_data.resize(Mesh.ARRAY_MAX)
	mesh_data[Mesh.ARRAY_VERTEX] = vertices
	mesh_data[Mesh.ARRAY_TEX_UV] = top_uv
	mesh_data[Mesh.ARRAY_INDEX] = top_indices
	var surface = ArrayMesh.new()
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	surface.surface_set_material(0, top_material)
	# Expose the cut edge, including any height edit reaching the outermost row.
	var skirt = PackedVector3Array()
	for j in perimeter:
		var point = vertices[j]
		skirt.append(point)
		point.y = -.92 if id == 391 else -8.
		skirt.append(point)
	skirt.append(skirt[0])
	skirt.append(skirt[1])
	var sides = []
	sides.resize(Mesh.ARRAY_MAX)
	sides[Mesh.ARRAY_VERTEX] = skirt
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, sides)
	surface.surface_set_material(1, edge_material)
	land.mesh = surface


func brush_point(texel: Vector2) -> Vector2:
	# Intersect the brush with the two actual triangles of its cell.
	var pos = (texel * .5).clamp(Vector2.ZERO, Vector2(nx - 1, nz - 1))
	var x = mini(floori(pos.x), nx - 2)
	var z = mini(floori(pos.y), nz - 2)
	var d = pos - Vector2(x, z)
	var j = z * nx + x
	var a = vertices[j]
	var b = vertices[j + 1]
	var c = vertices[j + nx]
	var e = vertices[j + nx + 1]
	var p = a + (b - a) * d.x + (c - a) * d.y
	if d.x + d.y > 1.:
		p = e + (c - e) * (1. - d.x) + (b - e) * (1. - d.y)
	return cam.unproject_position(p)


func build(n, side, vp):
	super.build(n, side, vp)
	if n in [385, 386, 387, 391, 549]:
		terrain = Terrain.new()
		add_child(terrain)
		terrain.setup(n, side)
		if n in [391, 549]:
			prepare_landform()
		return
	viewport.msaa_3d = Viewport.MSAA_4X
	surf = material("247e99", .46)
	boards = material(PIER)
	if n != 558:
		box(Vector3(0,-.91,0), Vector3(130,.25,130), surf)
		if n != 564 or side:
			for i in range(-9, 10):
				var h = rng.randf_range(3., 10.)
				pipe(Vector3(i*5., -1., -38), .7, 7., h, "698ba3", null, 6)
			for i in 75:
				var p = Vector3(rng.randf_range(-13,13), -.77, rng.randf_range(-13,6))
				box(p, Vector3(rng.randf_range(.16,.92), .01, .052), "71b9bf")
	match n:
		552, 553, 560:
			loading_area()
		554:
			compose()
		555, 561:
			corridor()
		556:
			values()
		557:
			color_script()
		558:
			silhouette()
		559:
			tower(Vector3.ZERO, 1.55)
			pier(0, -4, 4, 11.)
			courier(Vector3(1.22, 0, 2.14)).rotation.y = -2.0
			actor.visible = enabled
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = 16.8
			aim(Vector3(5.2, 8.5, 19), Vector3(5.2, 6.95, 0))
			entrance_inset()
		562:
			fork()
		564:
			jump_route()
	if actor:
		walk_start = actor.position


func slab(at, size, tint):
	var panel = ColorRect.new()
	panel.position = at
	panel.size = size
	panel.color = tint
	add_child(panel)
	return panel


func pier(x, start, finish, width):
	for z in range(start, finish):
		var wood = boards if id == 557 or z % 2 else mat("cd9058")
		box(Vector3(x, -.13, z + .5), Vector3(width, .26, .975), wood)
	for k in [-1, 1]:
		var p = Vector3(x + k * (width * .5 - .22), -.38, (start + finish) * .5)
		box(p, Vector3(.3, .3, finish - start), TIMBER)
		for z in range(start, finish, 3):
			pipe(Vector3(p.x, -.64, z + .28), .14, .17, 1.26, TIMBER)


func tower(p, factor):
	var t = joint(p)
	for j in 5:
		pipe(Vector3(0,.68+1.36*j,0), 1.26-.1*j, 1.36-.1*j, 1.36,
			"fff2d2" if j%2==0 else "d93731", t, 24)
		if j in [2,4]:
			box(Vector3(0,.68+1.36*j,1.34-.1*j), Vector3(.37,.72,.12), INK, t)
	pipe(Vector3(0,6.95,0), 1.36, 1.03, .36, INK, t)
	pipe(Vector3(0,7.7,0), .89, .89, 1.2, material(GOLD,.5,0,2.), t)
	for j in 8:
		var angle = TAU * j / 8.
		pipe(Vector3(.91*cos(angle),7.7,.91*sin(angle)),.07,.07,1.18,INK,t)
	pipe(Vector3(0,8.78,0),.06,1.33,1.05,"b73834",t)
	ball(Vector3(0,9.35,0), .15, GOLD,t)
	# The doorway keeps the same human scale across building sizes.
	var z = 1.36 * factor
	box(p + Vector3(0,1.11,z), Vector3(1.48,2.22,.18), INK)
	box(p + Vector3(0,1.02,z+.1), Vector3(1.19,2.04,.09), "2b877b")
	ball(p + Vector3(.4,.95,z+.18),.075,GOLD)
	t.scale = Vector3.ONE * factor


func shed(x, z, goal):
	box(Vector3(x,1.51,z), Vector3(5.3,3.02,3.6), "407183")
	for sign_x in [-1, 1]:
		var edge = Vector3(x + sign_x * 1.32, 3.55, z)
		box(edge, Vector3(3.32,.27,4.04), "9f4538").rotation.z = -sign_x * .45
		for j in 3:
			var p = Vector3(x + sign_x*(1.28+.37*j), 1.65, z+1.84)
			box(p, Vector3(.31,1.12,.09), "aeced2")
	box(Vector3(x,3.19,z),Vector3(3.76,.84,3.57),"407183")
	box(Vector3(x,1.26,z+1.85), Vector3(2.03,2.53,.17), INK)
	box(Vector3(x,1.15,z+1.95), Vector3(1.63,2.3,.1),
		material(GOLD,.6,0,.36) if goal else mat("214855"))
	if goal:
		for sign_x in [-1, 1]:
			beam(Vector3(x,1.52,z+2.04),Vector3(x+.43*sign_x,1.08,z+2.04),.08,INK)


func coil(p):
	for j in 4:
		var shape = TorusMesh.new()
		shape.inner_radius = .18 + .1*j
		shape.outer_radius = .28 + .1*j
		shape.rings = 32
		shape.ring_segments = 8
		mesh(shape, p + Vector3.UP * .063, "f2c67f")


func barrel(p, s = 1.):
	var b = joint(p)
	pipe(Vector3(0,.5,0),.38,.38,.95,"a56234",b)
	for y in [.12,.82]:
		pipe(Vector3(0,y,0),.404,.404,.095,INK,b)
	pipe(Vector3(0,.98,0),.35,.35,.03,"e7a766",b)
	b.scale = Vector3.ONE * s


func loading_area():
	pier(0,-8,6,6.4)
	if id == 553:
		spill()
		aim(Vector3(1.32, 3.85, 4.6), Vector3(1.35, .1, -.15))
		return
	# Keep the handling space left of the clear center lane.
	if enabled or id == 560:
		crate(Vector3(-2.25,0,-2.9),1.32)
		crate(Vector3(-2.15,1.32,-2.9),1.)
		crate(Vector3(-1.88,0,-1.55),1.1)
		barrel(Vector3(-2.56,0,-.51))
		coil(Vector3(-1.73,0,.64))
		var p = Vector3(-2.78,0,1.18)
		pipe(p+Vector3.UP*.34,.23,.26,.68,INK)
		pipe(p+Vector3.UP*.7,.33,.33,.15,INK)
		beam(p+Vector3.UP*.16,Vector3(-2.2,.09,.64),.062,"f2c67f")
	if id == 552:
		courier(Vector3(.82,0,-.5)).rotation.y = -2.55
		aim(Vector3(-.47,3.6,4.7), Vector3(-.54,.39,-.87))
	else:
		ring(Vector3(0,.78,.15)).scale *= 1.45
		courier(Vector3(.25,0,2.7)).rotation.y = PI/2.
		aim(Vector3(2.75,4.42,5.8),Vector3(0,.42,-.42))
		if enabled:
			for j in 5:
				var p = Vector3(1.65 + .25*sin(j*3.8),0,2.34-j*1.24)
				if j%2:
					coil(p)
				else:
					barrel(p, .79)
			crate(Vector3(-1.44,0,1.97),.73)
		clutter_inset()


func entrance_inset():
	# A second orthographic view enlarges the doorway without changing the
	# relative scale of the courier and entrance in the full-height shot.
	var inset = SubViewport.new()
	inset.size = Vector2i(222, 186)
	inset.render_target_update_mode = viewport.render_target_update_mode
	inset.msaa_3d = viewport.msaa_3d
	add_child(inset)
	var second = Camera3D.new()
	inset.add_child(second)
	second.projection = Camera3D.PROJECTION_ORTHOGONAL
	second.size = 2.95
	second.position = Vector3(.55, 1.86, 11.)
	second.look_at(Vector3(.55, 1.09, 2.14))
	second.current = true
	slab(Vector2(328, 48), Vector2(230, 224), Color(INK))
	var image = TextureRect.new()
	image.texture = inset.get_texture()
	image.position = Vector2(332, 82)
	add_child(image)
	label("At the entrance", Vector2(374, 52), 18)


func clutter_inset():
	# Render an extra version of the same pickup from a second camera.
	# The main pass ignores layer two, including its shadows.
	cam.cull_mask = 1
	for j in 10:
		var angle = j*TAU/10.
		var c = crate(Vector3(1.04*cos(angle),0,.15+.86*sin(angle)),.74)
		if j in [1,5,7]:
			c.scale *= 1.45
		c.rotation.y = angle
		for m in c.find_children("*","MeshInstance3D",true,false):
			m.layers = 2
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var inset = SubViewport.new()
	inset.size = Vector2i(179,117)
	inset.render_target_update_mode = viewport.render_target_update_mode
	add_child(inset)
	var second = Camera3D.new()
	inset.add_child(second)
	second.cull_mask = 3
	second.position = Vector3(1.44,1.91,3.16)
	second.look_at(Vector3(0,.72,.15))
	second.fov = 43
	second.current = true
	slab(Vector2(385,9),Vector2(185,149),Color(INK))
	var image = TextureRect.new()
	image.texture = inset.get_texture()
	image.position = Vector2(388,38)
	add_child(image)
	label("Overfilled",Vector2(432,11),17)


func spill():
	crate(Vector3(-1.88,0,-1.42),1.25)
	crate(Vector3(-.51,0,-1.45),1.25)
	var parcel = joint(Vector3(-.37,0,.24))
	box(Vector3(0,.08,0), Vector3(1.74,.16,1.34), TIMBER, parcel)
	for d in [-1,1]:
		for j in 2:
			box(Vector3(0,.22+.27*j,d*.66), Vector3(1.74,.21,.1),"d08a46",parcel)
			var board = box(Vector3(.83*d,.22+.27*j,0),Vector3(.11,.21,1.29),PIER,parcel)
			if enabled and d == 1:
				board.position = Vector3(1.2+.41*j, .064, -.25+.69*j)
				board.rotation.z = PI*.5
				board.rotation.y = .69 + .18*j
	var trail = [
		Vector3(-.88,.36,-.06),Vector3(-.77,.36,.51),Vector3(-.27,.36,.22),
		Vector3(.19,.36,.12),Vector3(.55,.20,-.37),Vector3(.91,.20,.72),
		Vector3(1.15,.20,-.02),Vector3(1.71,.20,.48),Vector3(2.26,.20,.21),
		Vector3(2.69,.20,.89),Vector3(3.08,.20,.49),Vector3(3.92,-.70,.91)
	]
	for j in 12:
		var p = Vector3(-.96+(j%4)*.4,.36,.24+(floor(j/4.)-1)*.4)
		if enabled:
			p = trail[j]
		ball(p,.2,material("fa5720",.57,0,.18),null,12)
		ball(p+Vector3(.04,.19,0),.07,"297958",null,8).scale = Vector3(1.35,.53,.8)


func compose():
	pier(1.72,-7,5,5.3)
	pier(-6,-10,-4,5.)
	tower(Vector3(-6.,0,-6.8), .59)
	courier(Vector3(1.72,0,1.88)).rotation.y = -2.16
	# Pan the camera around a fixed eye. Lens, materials and poses are unchanged.
	var eye = Vector3(0,1.39,6.)
	var yaw = .395 if enabled else -.022
	aim(eye,eye+Vector3(sin(yaw),-.089,-cos(yaw)))
	for x in [192,384]:
		guide.append(slab(Vector2(x,0),Vector2(2,324),Color.WHITE))
	for y in [108,216]:
		guide.append(slab(Vector2(0,y),Vector2(576,2),Color.WHITE))
	var center = cam.unproject_position(actor.position+Vector3.UP*.97)
	for d in [-1,1]:
		guide.append(slab(center+Vector2(d*56-1,-79), Vector2(3,158), Color(MINT)))
		guide.append(slab(center+Vector2(-56,d*79-1), Vector2(113,3), Color(MINT)))


func corridor():
	pier(0,-10,7,5.8 if id == 561 else 4.1)
	shed(0,-9.95,true)
	if id == 555:
		for d in [-1,1]:
			for z in range(-8,6,2):
				var p = Vector3(1.93*d,0,z)
				pipe(p+Vector3.UP*.15,.122,.17,2.02,TIMBER)
				pipe(p+Vector3.UP*1.12,.146,.146,.12,"ead4ad")
				if enabled and z < 4:
					for y in [.47,1.03]:
						beam(p+Vector3.UP*y,p+Vector3(0,y,2),.085,INK)
						if y > 1:
							beam(p+Vector3.UP*1.115,p+Vector3(0,1.115,2),.047,GOLD)
		aim(Vector3(0,1.85,5.6),Vector3(0,.98,-6.8))
	else:
		for d in [-1,1]:
			var x = d * (1.94 if enabled else .75)
			for j in 2:
				crate(Vector3(x,1.4*j,0),1.4)


func values():
	pier(0,-6,6,8.)
	shed(-1,-4.6,false)
	for j in range(-3,4):
		crate(Vector3(j*1.18,0,-1.6),1.1)
		if j%2:
			crate(Vector3(j*1.18,1.1,-1.6),1.1)
	courier(Vector3(-.94,0,.62)).rotation.y = -1.12
	if enabled:
		# Scale scenery values before lighting and keep the courier's own materials.
		for m in find_children("*", "MeshInstance3D", true, false):
			if actor.is_ancestor_of(m):
				continue
			var base = m.material_override.duplicate()
			var col = base.albedo_color
			base.albedo_color = Color(col.r*.35, col.g*.35, col.b*.35)
			m.material_override = base
		sky_mat.sky_horizon_color = Color("24465b")
		sky_mat.sky_top_color = Color("1f354a")
	aim(Vector3(0,1.75,4.4),Vector3(0,.94,.24))
	var crop = slab(Vector2(384,33),Vector2(181,257),Color.WHITE)
	crop.material = ShaderMaterial.new()
	crop.material.shader = preload("res://shaders/layout_crop.gdshader")
	var center = cam.unproject_position(actor.position + Vector3.UP*.91)
	crop.material.set_shader_parameter("center_px", center)
	label("Grayscale",Vector2(428,3),18)


func color_script():
	pier(0,-10,6,4.6)
	shed(0,-10,true)
	courier(Vector3(0,0,2.35))
	actor.rotation.y = PI/2
	aim(Vector3(2.31,2.34,6.),Vector3(0,1.22,-3.9))
	env.background_mode = Environment.BG_COLOR
	# A lightning flash interrupts the crossing on both sides.
	bolt = joint(Vector3(-3.,0,-3))
	var line = [Vector3(-.1,6.,0),Vector3(-1.,2.54,0),Vector3(-.25,2.77,0),Vector3(-1.46,-.59,0)]
	for j in 3:
		beam(line[j],line[j+1],.105,material("fff7ce",.3,0,3.),bolt)
	lamp = lantern(Vector3(-3.1,1.6,-3),"ffe4b0",9.,8.)
	hud.visible = true
	hud.add_theme_font_size_override("font_size",22)
	slab(Vector2(174,277),Vector2(228,36),Color(INK))
	for j in 3:
		swatches.append(slab(Vector2(180+j*73,282),Vector2(70,26),Color.WHITE))


func play_beats(f, manual):
	var stage = mini(int(f / 65.), 2)
	if beat != stage:
		beat = stage
		var colors = PALETTES[beat+1 if enabled else 0]
		env.background_color = Color(colors[0])
		surf.albedo_color = Color(colors[1])
		boards.albedo_color = Color(colors[2])
		for j in 3:
			swatches[j].color = Color(colors[j])
		hud.text = ["Morning", "Danger", "Relief"][beat]
	bolt.visible = beat == 1 and (f < 90 or f > 100)
	lamp.visible = bolt.visible
	if manual:
		return
	var step = clampf(f/170.,0.,1.)
	actor.position.z = lerpf(2.35,-7.05,step)
	stride(f*.22,1. if step < 1. else 0.)


func silhouette():
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("ace5ef")
	var dark = material(INK)
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box(Vector3(0,-.19,0), Vector3(7.,.38,2.),dark)
	courier(Vector3(-.25,0,0))
	scarf.rotation.z = .56
	# Swing the same bent arm from depth into profile. The bag hangs vertically in both poses.
	arms[1].visible = false
	var pivot = joint(arms[1].position, actor)
	pivot.rotation.y = 0. if enabled else -1.38
	var elbow = Vector3(.34,-.13,0)
	var grip = Vector3(.81,-.055,0)
	beam(Vector3.ZERO,elbow,.102,dark,pivot)
	beam(elbow,grip,.079,dark,pivot)
	ball(grip,.105,dark,pivot)
	var hand = pivot.transform * grip
	var bag = joint(hand,actor)
	for d in [-1,1]:
		beam(Vector3.ZERO, Vector3(d*.15,-.22,0), .033,dark,bag)
	box(Vector3(0,-.43,0),Vector3(.52,.43,.35),dark,bag)
	box(Vector3(0,-.26,0),Vector3(.58,.1,.4),dark,bag)
	for m in actor.find_children("*","MeshInstance3D",true,false):
		m.material_override = dark
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.55
	aim(Vector3(0,.91,5.),Vector3(0,.91,0))


func fork():
	pier(0,0,15,4.)
	pier(0,-3,0,16.)
	for d in [-1,1]:
		pier(d*6,-14,-3,4.)
		pier(d*6,-16,-12,9.)
		shed(d*6,-14.,false)
		shed(d*10,-6.,false)
	pier(0,-10,-3,7.)
	shed(0,-6.,false)
	if enabled:
		tower(Vector3(6,0,-9.), .94)
	hud.visible = true
	hud.add_theme_font_size_override("font_size",19)


func bearing(f, keys, manual):
	if manual:
		walk_pos = (walk_pos + .086*Vector3(keys.x,0,keys.z)).clamp(Vector3(-6.,0,-1.5),Vector3(6.,0,12.))
		aim(walk_pos + Vector3.UP*3.8,Vector3(walk_pos.x,2.38,-5))
		hud.text = "At the fork"
		return
	var at_fork = f >= 70
	hud.text = "At the fork" if at_fork else "At the pier"
	if at_fork:
		var z = 9.8 - 2.4 * smoothstep(70,140,f)
		aim(Vector3(0,3.8,z),Vector3(0,2.38,-5))
	else:
		aim(Vector3(10.7,3.49,2.5-.014*f),Vector3(5.6,3.91,-9.))


func jump_route():
	# The ledge edges at +/-1.2 and the top plane at zero drive both the art and the landing test.
	for d in [-1,1]:
		var x = 4.2 * d
		if enabled:
			pier(x,-2,2,6.)
			for post_x in [x-2.7,x,x+2.7]:
				pipe(Vector3(post_x,-.65,1.64),.19,.19,1.27,TIMBER)
			crate(Vector3(x+d*1.32,0,-1.18),.88)
			box(Vector3(d*1.36,.005,0),Vector3(.18,.03,3.94),GOLD)
		else:
			box(Vector3(x,-.61,0),Vector3(6.,1.22,4.),"a7b6bf")
			box(Vector3(x+d*1.32,.44,-1.18),Vector3.ONE*.88,"718592")
	if not enabled:
		surf.albedo_color = Color("465965")
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("9bafbf")
	courier(Vector3(-4.6,0,0))
	aim(Vector3(0,2.72,10.5),Vector3(0,1.,0))


func platform(f, keys, manual):
	var dx = keys.x if manual else float(f < 123)
	var jump = keys.jump if manual else f == 39
	if on_floor and jump and not jumped:
		on_floor = false
		speed_y = .15
	jumped = jump
	var p = actor.position
	p.x = clampf(p.x + .075*dx, -7.,7.)
	if absf(p.x) < 1.2:
		on_floor = false
	if not on_floor:
		var from = p.y
		speed_y -= .006
		p.y += speed_y
		if from >= 0. and p.y <= 0. and absf(p.x) >= 1.2:
			p.y = 0.
			speed_y = 0.
			on_floor = true
	if p.y < -2.5:
		p = walk_start
		on_floor = true
		speed_y = 0.
	actor.position = p
	if dx:
		actor.rotation.y = 0. if dx > 0 else PI
	stride(f*.23,absf(dx) if on_floor else .47)


func tick(f, keys, manual):
	clock = f/60.
	if terrain:
		terrain.step(f,keys,manual)
		return
	match id:
		554:
			var strength = smoothstep(65.,92.,f) * (1. - smoothstep(122.,144.,f))
			for i in guide.size():
				guide[i].modulate.a = strength * (.34 if i < 4 else 1.)
		555, 561:
			if manual:
				var next = walk_pos + Vector3(keys.x,0,keys.z)*.067
				var spread = 1.94 if enabled else .75
				if id == 561 and absf(next.z)<.96 and absf(absf(next.x)-spread)<.98:
					next = walk_pos
				walk_pos = next.clamp(Vector3(-1.65,0,-7.),Vector3(1.65,0,6.))
			elif id == 561:
				walk_pos.z = 5.6 - 3. * smoothstep(0.,105.,f)
			if id == 561 or manual:
				var eye = walk_pos + Vector3.UP * 1.64
				aim(eye,eye+Vector3(0,-.045,-1))
		557:
			play_beats(f,manual)
		562:
			bearing(f, keys, manual)
		564:
			platform(f,keys,manual)
	if manual and actor and id in [552,554,556,557,559,560]:
		var move = Vector3(keys.x,0,keys.z).normalized()
		run_distance += move.length() * .067
		actor.position += move * .067
		if move.length() > 0.:
			actor.rotation.y = atan2(-move.z,move.x)
		stride(run_distance*3.,move.length())
		if id == 560:
			collect()


func verify_implementation() -> bool:
	match id:
		385, 386:
			return terrain.verify_profiles()
		387:
			return terrain.verify_cells()
		391, 549:
			return verify_landform()
		_:
			# Other harbor scenes can include a second camera for an inset.
			return viewport.get_camera_3d() == cam and cam.transform.is_finite()


func verify_landform() -> bool:
	# Inspect what was handed to Godot, not just the source array.
	if land.mesh.get_surface_count() != 2:
		return false
	var surface = land.mesh.surface_get_arrays(0)
	var submitted = surface[Mesh.ARRAY_VERTEX]
	var collision = shape.map_data
	if collision.size() != nx * nz or submitted.size() != collision.size():
		return false
	if surface[Mesh.ARRAY_INDEX].size() != (nx - 1) * (nz - 1) * 6:
		return false
	var lowered = 0
	for z in nz:
		for x in nx:
			var j = z * nx + x
			var v: Vector3 = submitted[j]
			if not v.is_equal_approx(vertices[j]) or not is_equal_approx(v.y, collision[j] * CELL):
				return false
			if id == 391:
				var expected = Terrain.ROW[x] * (1. - .04 * (nz - 1 - z)) if enabled else 0.
				if not is_equal_approx(v.y, expected):
					return false
			else:
				var original = terrain.ground[4 * z * nx + 2 * x] * RIDGE_HEIGHT
				if v.y > original + .0001:
					return false
				if v.y < original - .0001:
					# The replay only touches a 29-texel radius around the vertical stroke.
					var nearest = Vector2(144, clampi(2 * z, 31, 131))
					if Vector2(2 * x, 2 * z).distance_to(nearest) >= 29.:
						return false
					lowered += 1
	if id == 391:
		var row = (nz - 1) * nx
		return [submitted[row + 1].y, submitted[row + 4].y, submitted[row + 6].y] == (
			[1., 6., 3.] if enabled else [0., 0., 0.]
		)
	var crest = terrain.ground[84 * 288 + 144] * RIDGE_HEIGHT
	var pass_height = submitted[42 * nx + 72].y
	if enabled:
		return lowered > 1000 and is_equal_approx(pass_height, crest * .08)
	return lowered == 0 and is_equal_approx(pass_height, crest)
