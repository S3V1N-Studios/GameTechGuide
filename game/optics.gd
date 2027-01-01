extends "res://base.gd"
## Workshop optics, lighting and surface experiments. All distances are world
## units. Projected arrows and the focus plane come from the live camera.
const PAINT = preload("res://shaders/optics_surface.gdshader")
const INK = preload("res://shaders/optics_ink.gdshader")
const LENS = preload("res://shaders/optics_lens.gdshader")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const NAVY = Color("122539")
var subject
var surface
var pins = []
var key_light
var chart
var meter
var vectors = []
var previous = []
var card
var gain := 1.
var far_sign := Vector3(2.24, 1.56, -4.2)
var motion_x := 0.


func build(n, side, vp):
	super.build(n, side, vp)
	env.background_mode = Environment.BG_COLOR
	env.background_color = NAVY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ccdfff")
	env.ambient_light_energy = .47
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	sun.rotation_degrees = Vector3(-43, -32, 0)
	sun.light_energy = 1.25
	cam.near = .04
	match id:
		149, 243, 246, 469: exhibit()
		171, 173: shafts()
		172: froxels()
		183: causeway()
		195, 211, 212: hillside()
		223: movement()
		239, 240: tiles()
		252: lamp_lists()
		309: outline()
		438, 439, 440, 441: light_chart()
		443, 444, 445, 447: exposure()
		450, 451, 459, 467: lenses()
		472: lighthouse()


func paint(which):
	var m = ShaderMaterial.new()
	m.shader = PAINT
	m.set_shader_parameter("lesson", which)
	m.set_shader_parameter("applied", enabled)
	return m


func ink(which, level = Vector3.ZERO):
	var m = ShaderMaterial.new()
	if which == 246 and enabled:
		# Use rasterizer culling on the same open shell.
		var s = Shader.new()
		s.code = INK.code.replace("cull_disabled", "cull_back")
		m.shader = s
	else:
		m.shader = INK
	m.set_shader_parameter("lesson", which)
	m.set_shader_parameter("source", level)
	m.set_shader_parameter("applied", enabled)
	return m


func rect(x, y, w, h, tint):
	var r = ColorRect.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.color = tint
	add_child(r)
	return r


func rule(a, b, tint, width = 2.):
	var l = Line2D.new()
	l.points = PackedVector2Array([a, b])
	l.default_color = tint
	l.width = width
	l.antialiased = true
	add_child(l)
	return l


func arrow(a, b, tint):
	var d = (b-a).normalized()
	var c = b-d*10.
	var side = d.orthogonal()*6.
	var shaft = rule(a, b, tint, 3.)
	var tip = Polygon2D.new()
	tip.polygon = PackedVector2Array([c+side,b+d*2.,c-side])
	tip.color = tint
	shaft.add_child(tip)
	return shaft


func stage():
	box(Vector3(0,-.12,0), Vector3(18,.24,16), "394659")
	box(Vector3(0,2.,-4.7), Vector3(18,8,.3), "284957")
	for i in range(-6,7,2):
		box(Vector3(i,2.,-4.47),Vector3(.08,8,.16),"233345")
	for j in [.4,3.4]:
		box(Vector3(0,j,-4.39),Vector3(14,.075,.14),"965a3b")


func pedestal():
	pipe(Vector3(0,.14,0),1.04,1.18,.28,"273b51",null,40)
	pipe(Vector3(0,.305,0),.99,1.04,.065,"d8853e",null,40)


func exhibit():
	stage()
	pedestal()
	aim(Vector3(.0,1.61,2.94), Vector3(0,1.2,0))
	var segs = 8 if active([149]) else 64
	surface = ink(id) if id in [246,469] else material("35b9b1",.57)
	if id == 243:
		surface = material("fb9237")
		surface.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		surface.no_depth_test = not enabled
		surface.render_priority = 9
		box(Vector3(.23,1.35,1.14),Vector3(.38,3.,.12),"188a87")
	subject = ball(Vector3(0,1.24,0),.9,surface,null,segs)
	if id == 149:
		var count = subject.mesh.get_faces().size()/3
		rect(12,248,185,65,NAVY)
		label("%d radial segments" % segs, Vector2(22,253),17)
		label("%s triangles" % count, Vector2(22,279),19,MINT)
		label("Rim",Vector2(444,35),18,GOLD)
		arrow(Vector2(444,59),Vector2(357 if enabled else 372,83),GOLD)
	if id == 469:
		label("Light", Vector2(18,16),17,GOLD)
		meter = arrow(Vector2.ZERO,Vector2.RIGHT*58.,GOLD)
		meter.position = Vector2(89,30)


func shafts():
	stage()
	sun.light_energy = 0.
	env.ambient_light_energy = .32
	env.volumetric_fog_enabled = enabled or id == 173
	env.volumetric_fog_length = 11.
	env.volumetric_fog_density = .055
	env.volumetric_fog_ambient_inject = .06
	var lamp = SpotLight3D.new()
	add_child(lamp)
	lamp.position = Vector3(-2.62,3.47,-.42)
	lamp.look_at(Vector3(.86,0.,-.56))
	lamp.light_energy = 22.
	lamp.light_color = Color("ffcc87")
	lamp.light_volumetric_fog_energy = 1.55
	lamp.spot_range = 8.
	lamp.spot_angle = 19.
	lamp.shadow_enabled = true
	lamp.shadow_normal_bias = .08
	lamp.shadow_bias = .015
	var can = pipe(Vector3(0.,0.,.21),.13,.29,.46,"bf813a",lamp)
	can.rotation.x = PI/2.
	can.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ball(Vector3.ZERO,.12,ink(0,Vector3(2.,1.4,.6)),lamp).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if id == 173:
		# The slats run across the beam in the lamp's local XY plane.
		for a in [-1.,1.]:
			box(Vector3(a*.55,0,-1.18),Vector3(.05,1.,.085),"b98642",lamp)
		if enabled:
			for j in [-1,0,1]:
				box(Vector3(0,j*.226,-1.18),Vector3(1.08,.112,.08),"844d36",lamp)
	# Face out of the beam so the visor stays readable.
	courier(Vector3(1.56,.0,.32)).rotation.y = -1.82
	aim(Vector3(0,1.78,4.18),Vector3(0,1.66,0))
	lantern(Vector3(1.66,2.,1.75),"bce6ff",2.,3.).light_volumetric_fog_energy = 0.
	crate(Vector3(-1.96,0,-1.),.79)


const FOG_GRID = Vector3i(24,14,10)
const FOG_FRONT = .9
const FOG_STEP = .65
const EXTINCTION = .25
var integrated_fog: Image
var slice_colors := PackedVector3Array()


func full_screen(effect):
	var quad = QuadMesh.new()
	quad.size = Vector2(2,2)
	var screen = mesh(quad,Vector3(0,0,-.3),effect,cam)
	screen.extra_cull_margin = 10.
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func linear_color(c):
	var rgb = c.srgb_to_linear()
	return Vector3(rgb.r,rgb.g,rgb.b)


func fog_ray(x,y):
	var half_height = tan(deg_to_rad(cam.fov*.5))
	var aspect = float(viewport.size.x)/viewport.size.y
	return Vector3((2.*x/FOG_GRID.x-1.)*aspect*half_height,
		(1.-2.*y/FOG_GRID.y)*half_height,-1.)


func froxels():
	# A view-aligned 3D light grid. Integrate front-to-back until each
	# depth boundary, then resolve to the visible surface in the fragment pass.
	aim(Vector3(0,1.5,4.4),Vector3(0,1.5,0))
	key_light = lantern(Vector3(.94,1.36,-.15),"ffad47",6.4,2.65)
	var emission = linear_color(key_light.light_color)*key_light.light_energy
	integrated_fog = Image.create_empty(FOG_GRID.x,FOG_GRID.y*(FOG_GRID.z+1),false,Image.FORMAT_RGBAF)
	slice_colors.resize(FOG_GRID.x*FOG_GRID.z)
	for y in FOG_GRID.y:
		for x in FOG_GRID.x:
			var ray = fog_ray(x+.5,y+.5)
			var attenuation = exp(-EXTINCTION*FOG_STEP*ray.length())
			var scatter = Vector3.ZERO
			var transmission = 1.
			integrated_fog.set_pixel(x,y,Color(0,0,0,1))
			for z in FOG_GRID.z:
				var depth = FOG_FRONT+(z+.5)*FOG_STEP
				var p = cam.to_global(ray*depth)
				var distance = key_light.global_position.distance_to(p)
				var cutoff = max(0.,1.-pow(distance/key_light.omni_range,2.))
				var source = Vector3(.029,.066,.126)+emission*cutoff*cutoff/(.47+distance*distance)
				if y == FOG_GRID.y/2:
					slice_colors[z*FOG_GRID.x+x] = source
				scatter += source*transmission*(1.-attenuation)
				transmission *= attenuation
				integrated_fog.set_pixel(x,y+(z+1)*FOG_GRID.y,Color(scatter.x,scatter.y,scatter.z,transmission))
	if not enabled:
		stage()
		sun.light_energy = .45
		courier(Vector3(-.87,0,1.)).rotation.y = -1.05
		crate(Vector3(-2.3,0,-1.),.85)
		pipe(key_light.position-Vector3.UP*.68,.04,.055,1.37,"351f19")
		ball(key_light.position,.145,ink(0,emission))
		surface = ShaderMaterial.new()
		surface.shader = preload("res://shaders/optics_fog.gdshader")
		surface.set_shader_parameter("volume",ImageTexture.create_from_image(integrated_fog))
		surface.set_shader_parameter("layers",FOG_GRID.z)
		surface.set_shader_parameter("front_plane",FOG_FRONT)
		surface.set_shader_parameter("layer_depth",FOG_STEP)
		full_screen(surface)
		label("Light through 10 slices",Vector2(12,8),17,MINT)
		return
	# Cut through the actual middle row before accumulation. Geometry is
	# built in capture-camera space, then surveyed with an overhead camera.
	for z in FOG_GRID.z:
		for x in FOG_GRID.x:
			var verts = PackedVector3Array()
			for dz in [.04,.96]:
				var d = FOG_FRONT+(z+dz)*FOG_STEP
				for dx in [.055,.945]:
					verts.append(fog_ray(x+dx,FOG_GRID.y/2.+.5)*d)
			var s = SurfaceTool.new()
			s.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in [0,1,2,2,1,3]:
				s.add_vertex(verts[i])
			mesh(s.commit(),Vector3.ZERO,ink(0,slice_colors[z*FOG_GRID.x+x]))
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 8.65
	aim(Vector3(0,12,-4.31),Vector3(0,0,-4.35))
	label("Debug   ·   horizontal slice",Vector2(12,8),17,MINT)
	label("Eye",Vector2(270,284),17,GOLD)
	arrow(Vector2(245,292),Vector2(245,236),GOLD)
	label("Depth",Vector2(175,251),16,GOLD)


func causeway():
	env.background_mode = Environment.BG_SKY
	env.fog_enabled = enabled
	env.fog_density = .049
	env.fog_light_color = Color("f7c289")
	env.fog_light_energy = 1.28
	env.fog_sky_affect = .46
	box(Vector3(0,-.26,-35), Vector3(145,.5,120),"b47842")
	box(Vector3(0,-.01,-35), Vector3(6,.05,106),"665949")
	for i in 15:
		var z = 1.-i*4.
		for s in [-1,1]:
			var x = s*2.68
			pipe(Vector3(x,.86,z),.095,.125,1.72,"342c31")
			pipe(Vector3(x,1.45,z),.11,.11,.25,"ffda70")
			if i%2 == 1:
				var b = ball(Vector3(s*rng.randf_range(7.,11.),.2,z),2.7,"a34e32",null,8)
				b.scale = Vector3(1.7,rng.randf_range(.8,2.4),1.2)
		box(Vector3(0,.023,z),Vector3(.125,.014,1.6),"f5da96")
	courier(Vector3(-.88,.02,0)).rotation.y = PI/2.
	aim(Vector3(0,1.73,4.84),Vector3(0,1.,-5.))


func landscape_weight(x,z):
	var path = 1.-smoothstep(.36,.86,abs(x-.85*sin(1.12*z)))
	var ridge = smoothstep(1.,2.12,x-z*.29+.16*sin(6.*z))
	return Color((1.-ridge)*(1.-path),path*(1.-ridge),ridge)


func hillside():
	env.background_mode = Environment.BG_SKY
	if id == 212:
		var terrain = PlaneMesh.new()
		terrain.size = Vector2(11,9)
		terrain.subdivide_width = 99
		terrain.subdivide_depth = 79
		var a = terrain.get_mesh_arrays()
		var weights = PackedColorArray()
		for i in a[Mesh.ARRAY_VERTEX].size():
			var v = a[Mesh.ARRAY_VERTEX][i]
			v.y = -.24*v.z+.155*sin(v.x*2.+v.z)+.4*cos(v.z)*sin(.73*v.x)
			a[Mesh.ARRAY_VERTEX][i] = v
			weights.append(landscape_weight(v.x,v.z))
		a[Mesh.ARRAY_COLOR] = weights
		var shape = ArrayMesh.new()
		shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		var builder = SurfaceTool.new()
		builder.create_from(shape,0)
		builder.generate_normals()
		mesh(builder.commit(),Vector3.ZERO,paint(id))
		aim(Vector3(0,3.55,3.66),Vector3(.25,0.,-.38))
		# Same top-down weights as the mesh. Key colors replace RGB in
		# the inset so grass reads as grass and rock reads as stone.
		var map = Image.create_empty(140,116,false,Image.FORMAT_RGB8)
		for y in 116:
			for x in 140:
				var w = landscape_weight((x-70)*.05,(y-58)*.05) if enabled else Color(1,0,0)
				map.set_pixel(x,y,Color("5ba946")*w.r+Color("e89342")*w.g+Color("adc7d7")*w.b)
		rect(9,9,148,153,NAVY)
		var inset = TextureRect.new()
		inset.position = Vector2(13,42)
		inset.texture = ImageTexture.create_from_image(map)
		add_child(inset)
		label("Layer weights",Vector2(20,13),16)
		return
	var water = material("177581",.18,.24)
	var floor_mat = water if id == 195 else paint(210)
	box(Vector3(0,-.1,0),Vector3(38,.2,38),floor_mat)
	for i in range(9):
		var pos = Vector3(i*.84-3.5,.015,-2.38+sin(i)*.33)
		var small = ball(pos,.52,paint(id),null,10)
		small.scale = Vector3(1.,rng.randf_range(.35,1.26),.76)
	subject = ball(Vector3(0,.16,0),1.38,paint(id),null,24)
	subject.scale = Vector3(1.07,1.,.77)
	subject.rotation = Vector3(.12,.18,-.2)
	if id == 195:
		# A long sky reflection and low sun catch the dark, wet band.
		sun.rotation_degrees = Vector3(-20,-21,0)
		for j in 26:
			var p = Vector3(rng.randf_range(-3.,3.),.011,rng.randf_range(-2.,3.))
			box(p, Vector3(rng.randf_range(.12,.39),.005,.024),"83c4cd")
		aim(Vector3(.25,1.53,3.28),Vector3(0,.66,0))
	else:
		aim(Vector3(.61,1.22,2.46),Vector3(0,.15,.67))


var moving_parts = []
var old_transforms = {}
var sensors = []
var samples = []
var displacement = []
var sensor_motion = []
var saw_boot_reversal = false


func movement():
	stage()
	courier(Vector3(-1.76,0,0))
	aim(Vector3(0,1.15,3.56),Vector3(0,1.,0))
	crate(Vector3(0,0,-2.),.64)
	# Each rigid mesh has its own pair of transforms, including the two
	# boots and the swinging scarf. The static room has zero motion.
	for part in actor.find_children("*","MeshInstance3D",true,false):
		moving_parts.append(part)
		if enabled:
			var overlay = ShaderMaterial.new()
			overlay.shader = preload("res://shaders/optics_vectors.gdshader")
			part.material_overlay = overlay
		if part.mesh is SphereMesh and is_equal_approx(part.mesh.radius,.385):
			sensors.append(part)
			samples.append(Vector3(0,0,.385))
		elif part.mesh is CylinderMesh and is_equal_approx(part.mesh.height,.59):
			sensors.append(part)
			samples.append(Vector3(0,0,.2755))
		elif part.get_parent() == legs[1] and part.mesh is BoxMesh:
			sensors.append(part)
			samples.append(Vector3(.09,0,.1125))
	if enabled:
		rect(10,10,352,42,NAVY)
		label("1 tick    × 20",Vector2(24,17),18)
		arrow(Vector2(161,31),Vector2(201,31),GOLD)
		label("2 pixels right",Vector2(218,17),18,GOLD)
		for i in sensors.size():
			var marker = arrow(Vector2.ZERO,Vector2.RIGHT*40.,GOLD)
			marker.visible = false
			vectors.append(marker)


func project_sample(mvp, local):
	var h = mvp * Vector4(local.x, local.y, local.z, 1.)
	return (Vector2(h.x,-h.y)/h.w+Vector2.ONE)*Vector2(viewport.size)*.5


func move_vectors(frame, keys, manual):
	update_player(frame,keys,manual,Vector3(-1.76,0,0),Vector3(3.08,0,0),120.)
	var vp = cam.get_camera_projection()*Projection(cam.global_transform.affine_inverse())
	var world_points = []
	displacement.clear()
	sensor_motion.clear()
	for part in moving_parts:
		var current = vp*Projection(part.global_transform)
		var old = old_transforms.get(part,current)
		if enabled:
			part.material_overlay.set_shader_parameter("current_mvp",current)
			part.material_overlay.set_shader_parameter("previous_mvp",old)
		var i = sensors.find(part)
		if i >= 0:
			var point = project_sample(current,samples[i])
			var d = point-project_sample(old,samples[i])
			var reference = cam.unproject_position(part.to_global(samples[i]))
			world_points.append(reference)
			displacement.append(d)
			sensor_motion.append(reference-previous[i] if i < previous.size() else Vector2.ZERO)
			if part.get_parent() == legs[1] and d.x < -.1:
				saw_boot_reversal = true
			if enabled:
				vectors[i].visible = d.length() > .15
				vectors[i].position = point
				vectors[i].rotation = d.angle()
				vectors[i].scale.x = d.length()*.5
		old_transforms[part] = current
	previous = world_points


func tiles():
	var plane = PlaneMesh.new()
	plane.size = Vector2(4.8,3.2)
	plane.subdivide_width = 47 if id == 239 else 2
	plane.subdivide_depth = 31 if id == 239 else 1
	surface = paint(id)
	mesh(plane,Vector3.ZERO,surface)
	aim(Vector3(0,2.76,3.47),Vector3(0,0,.26))
	if id == 239:
		for p in [Vector3(-1.6,0,.8),Vector3(0,0,0),Vector3(1.6,0,-.8)]:
			pins.append(ball(p,.077,ink(0,Vector3(1.,.44,.032))))


const CLUSTERS = Vector3i(15,9,18)
const LAMP_COLOR = Vector3(4.9,1.96,.48)
var lamp_positions = PackedVector4Array()
var lamp_table: Image
var grid_start: Vector3
var cell_span: Vector3
var center_lamps = []


func cluster_number(index):
	return index.x+CLUSTERS.x*(index.y+index.z*CLUSTERS.y)


func positive_depth(point):
	return Vector3(point.x,point.y,-point.z)


func cluster_at(view_pos):
	return Vector3i(((positive_depth(view_pos)-grid_start)/cell_span).floor()).clamp(Vector3i.ZERO,CLUSTERS-Vector3i.ONE)


func cluster_lamps(row):
	var indices = []
	for i in int(lamp_table.get_pixel(0,row).r):
		indices.append(int(lamp_table.get_pixel(i+1,row).r))
	return indices


func light_grid():
	# Orthographic view frustum, divided in all three view-space axes.
	# Store each intersecting lamp ID after the list length in an R32F row.
	var height = cam.size
	var width = height*viewport.size.x/viewport.size.y
	grid_start = Vector3(-width*.5,-height*.5,0.)
	cell_span = Vector3(width/CLUSTERS.x,height/CLUSTERS.y,1.)
	lamp_table = Image.create_empty(lamp_positions.size()+1,CLUSTERS.x*CLUSTERS.y*CLUSTERS.z,false,Image.FORMAT_RF)
	for z in CLUSTERS.z:
		for y in CLUSTERS.y:
			for x in CLUSTERS.x:
				var low = grid_start+cell_span*Vector3(x,y,z)
				var row = cluster_number(Vector3i(x,y,z))
				var count = 0
				for k in lamp_positions.size():
					var bulb = lamp_positions[k]
					var center = Vector3(bulb.x,bulb.y,-bulb.z)
					var nearest = center.clamp(low,low+cell_span)
					if center.distance_squared_to(nearest) <= bulb.w*bulb.w:
						count += 1
						lamp_table.set_pixel(count,row,Color(k,0,0))
				lamp_table.set_pixel(0,row,Color(count,0,0))


func forward_material(albedo, lookup):
	var m = ShaderMaterial.new()
	m.shader = preload("res://shaders/optics_forward.gdshader")
	m.set_shader_parameter("indices",lookup)
	m.set_shader_parameter("local_lists",enabled)
	m.set_shader_parameter("lamps",lamp_positions)
	m.set_shader_parameter("energy",LAMP_COLOR)
	m.set_shader_parameter("grid_min",grid_start)
	m.set_shader_parameter("spacing",cell_span)
	m.set_shader_parameter("bins",CLUSTERS)
	m.set_shader_parameter("diffuse",albedo)
	return m


func lamp_lists():
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 7.65
	aim(Vector3(0,9.,4.9),Vector3.ZERO)
	var positions = []
	for j in [-1,0,1]:
		for i in range(-2,3):
			var p = Vector3(2.32*i+.62,.86,2.33*j+.53)
			positions.append(p)
			var local = cam.to_local(p)
			lamp_positions.append(Vector4(local.x,local.y,local.z,2.15))
	light_grid()
	var lookup = ImageTexture.create_from_image(lamp_table)
	var dark = forward_material(Vector3(.043,.055,.082),lookup)
	var lit = forward_material(Vector3(.23,.39,.52),lookup)
	var selected = forward_material(Vector3(.09,.81,.69),lookup)
	# These materials run the actual light loop on every floor and post
	# fragment. There are no duplicate engine lights under the debug view.
	box(Vector3(0,-.25,0),Vector3(15,.42,12),dark)
	for p in positions:
		pipe(p-Vector3.UP*.48,.038,.045,.88,dark)
		ball(p,.128,ink(0,Vector3(1.45,.55,.08)))
	for x in range(-6,7):
		box(Vector3(x*1.1,-.049,0),Vector3(1.078,.0875,10.5),lit)
	for i in range(-5,6):
		box(Vector3(0,.002,i*1.1+.55),Vector3(14,.005,.027),dark)
	box(Vector3.ZERO,Vector3(1.1,.04,1.1),selected)
	var point = Vector3(0,.02,0)
	var center = cam.unproject_position(point)
	var row = cluster_number(cluster_at(cam.to_local(point)))
	center_lamps = cluster_lamps(row) if enabled else range(positions.size())
	for index in center_lamps:
		rule(center,cam.unproject_position(positions[index]),GOLD,2.5)
	for index in center_lamps:
		var dot = cam.unproject_position(positions[index])
		rect(dot.x-8,dot.y-8,16,16,NAVY)
		rect(dot.x-6,dot.y-6,12,12,GOLD)
	rect(center.x-6,center.y-6,12,12,Color.WHITE)
	rect(8,277,328,39,NAVY)
	label("Center checks  %d of %d lamps" % [center_lamps.size(),positions.size()],Vector2(21,281),19,MINT)


func outline():
	stage()
	courier(Vector3.ZERO).rotation.y = -1.08
	box(Vector3(0,1.5,-1.41),Vector3(6.,2.4,.3),"f4b24f")
	aim(Vector3(0,1.55,1.31),Vector3(0,1.29,0))
	if enabled:
		var edge = material("100e21")
		edge.cull_mode = BaseMaterial3D.CULL_FRONT
		edge.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		# Scaling each closed piece about its center keeps the brim's cap
		# connected to its sides, even where the normals split at a seam.
		for part in actor.get_children():
			if not part is MeshInstance3D or part.position.y < 1.3:
				continue
			if part.mesh is SphereMesh and part.mesh.radius < .20:
				continue
			var shell = mesh(part.mesh,Vector3.ZERO,edge,part)
			shell.scale = Vector3.ONE + Vector3.ONE * .046 / part.mesh.get_aabb().size
			shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	label("Outer rim",Vector2(16,23),18)
	arrow(Vector2(112,44),Vector2(169,79),NAVY)


func light_chart():
	stage()
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.
	env.tonemap_white = 4.
	if enabled:
		env.tonemap_mode = {438:Environment.TONE_MAPPER_REINHARDT,
			439:Environment.TONE_MAPPER_ACES,440:Environment.TONE_MAPPER_FILMIC,
			441:Environment.TONE_MAPPER_AGX}[id]
	# Exact linear RGB values. No light, specular term or albedo texture
	# contributes to the window. Each color uses the same exposure steps.
	aim(Vector3(0,1.52,3.42),Vector3(0,1.52,0))
	var levels = [.09,.18,.36,.72,1.,1.45,2.3,4.]
	var tones = [Vector3(1.,.065,.013),Vector3(.02,1.,.2),Vector3(.06,.24,1.)]
	box(Vector3(0,1.45,-.2),Vector3(5.25,2.79,.19),"162437")
	for i in levels.size():
		var x = (i-3.5)*.606
		var l = levels[i]
		box(Vector3(x,2.27,0),Vector3(.603,.69,.025),ink(0,Vector3.ONE*l))
		for j in 3:
			var p = Vector3(x,1.6-.489*j,0)
			pipe(p+Vector3.DOWN*.165,.136,.16,.08,"d1a867")
			ball(p,.194,ink(0,tones[j]*l),null,32)
		var u = cam.unproject_position(Vector3(x,2.75,0))
		var legend = label(str(l),Vector2(u.x-30,12),16)
		legend.size.x = 60
		legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label("Linear light level",Vector2(212,288),17,MINT)


func exposure():
	stage()
	sun.light_energy = 0.
	env.ambient_light_energy = .14
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	aim(Vector3(0,1.18,3.25),Vector3(0,1.16,0))
	courier(Vector3(-.75,0,0)).rotation.y = -1.18
	key_light = lantern(Vector3(-.8,2.25,1.91),"ffe4bd",4.,6.)
	crate(Vector3(1.29,.0,-.5),1.18)
	for i in range(-2,3):
		var p = Vector3(i*1.28,2.26,-.76)
		beam(p,p+Vector3.UP*1.3,.018,"1a2430")
		pipe(p+Vector3.UP*.11,.091,.21,.145,"a06738")
		ball(p,.121,ink(0,Vector3(2.15,1.39,.48)))
	if id == 447:
		env.glow_enabled = enabled
		env.glow_intensity = 1.17
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
		env.glow_hdr_threshold = .89
		env.glow_hdr_scale = 1.78
		for j in 4:
			env.set_glow_level(j, .99)
		return
	if id == 443:
		grading_ramp()
		return
	exposure_card()


var card_image: Image
var card_texture: ImageTexture
var gray_surface: MeshInstance3D
var measured = 0.
var meter_baseline = 0.
var meter_peak = 0.
var camera_ev = 0.


func measure_card(image):
	# Geometric mean of scene-linear luminance, before exposure or clipping.
	var total = 0.
	for y in image.get_height():
		for x in image.get_width():
			total += log(max(.000001,image.get_pixel(x,y).get_luminance()))
	return exp(total/(image.get_width()*image.get_height()))


func card_radiance(p,normal):
	var to_lamp = key_light.global_position-p
	var r2 = max(.001,to_lamp.length_squared())
	var window = max(0.,1.-pow(r2/(key_light.omni_range*key_light.omni_range),2.))
	var facing = max(0.,normal.dot(to_lamp.normalized()))
	var incident = linear_color(key_light.light_color)*key_light.light_energy*facing*window*window/r2
	incident += linear_color(env.ambient_light_color)*env.ambient_light_energy
	return incident*.18


func render_card():
	# The software-lit HDR image is both the displayed card and the meter
	# input. Changing the light's angle, range or color affects both.
	var dimensions = gray_surface.mesh.size
	var normal = gray_surface.global_basis.z.normalized()
	for y in card_image.get_height():
		for x in card_image.get_width():
			var u = (x+.5)/card_image.get_width()-.5
			var v = .5-(y+.5)/card_image.get_height()
			var p = gray_surface.to_global(Vector3(u*dimensions.x,v*dimensions.y,0))
			var rgb = card_radiance(p,normal)
			card_image.set_pixel(x,y,Color(rgb.x,rgb.y,rgb.z))
	card_texture.update(card_image)
	measured = measure_card(card_image)


func ev100(aperture,shutter_seconds,iso):
	return log((aperture*aperture/shutter_seconds)*(100./iso))/log(2.)


func exposure_card():
	box(Vector3(.9,1.51,.05),Vector3(1.07,.71,.14),"202d43")
	label("18% gray",Vector2(347,161),17)
	if id == 444:
		env.ambient_light_color = Color.WHITE
		key_light.light_color = Color.WHITE
		card_image = Image.create_empty(24,16,false,Image.FORMAT_RGBAF)
		card_texture = ImageTexture.create_from_image(card_image)
		var quad = QuadMesh.new()
		quad.size = Vector2(.93,.58)
		card = ShaderMaterial.new()
		card.shader = preload("res://shaders/optics_meter.gdshader")
		card.set_shader_parameter("radiance",card_texture)
		gray_surface = mesh(quad,Vector3(.9,1.51,.162),card)
		rect(10,239,556,76,NAVY)
		label("Gray card",Vector2(20,246),15,MINT)
		meter = label("",Vector2(20,272),19)
		rule(Vector2(133,299),Vector2(552,299),Color("7294a0"))
		chart = rule(Vector2(133,299),Vector2(133,299),MINT,3.)
	else:
		card = ink(0,Vector3.ONE*.18)
		box(Vector3(.9,1.51,.14),Vector3(.93,.58,.044),card)
		var lens = CameraAttributesPhysical.new()
		lens.frustum_focal_length = 12./tan(deg_to_rad(cam.fov*.5))
		lens.frustum_focus_distance = -cam.to_local(Vector3(.9,1.51,.162)).z
		lens.exposure_aperture = 4.
		lens.exposure_sensitivity = 100.
		lens.exposure_shutter_speed = 32. if enabled else 64.
		cam.attributes = lens
		# The workshop uses relative brightness units. Calibrate at EV10,
		# then use the camera's actual f-number, time and ISO for exposure.
		camera_ev = ev100(lens.exposure_aperture,1./lens.exposure_shutter_speed,lens.exposure_sensitivity)
		gain = pow(2.,10.-camera_ev)
		env.tonemap_exposure = gain
		rect(57,265,462,49,NAVY)
		var settings = "ISO %d     f/%d     1/%d s      EV%d      ×%d" % [lens.exposure_sensitivity,
			lens.exposure_aperture,lens.exposure_shutter_speed,roundi(camera_ev),roundi(gain)]
		label(settings,Vector2(98,274),20)


func grading_ramp():
	var gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.,.33,.67,1.])
	gradient.colors = PackedColorArray([Color("180d3f"),Color("676acb"),Color("f49eca"),Color("ffdfb1")])
	var lut = GradientTexture1D.new()
	lut.gradient = gradient
	env.adjustment_enabled = enabled
	env.adjustment_color_correction = lut
	rect(10,227,556,88,NAVY)
	for j in 2:
		label(["Input","Output"][j],Vector2(22,236+j*36),16)
		for k in 210:
			var t = k/209.
			var color = gradient.sample(t) if enabled and j == 1 else Color(t,t,t)
			rect(98+1.55*k,236+j*36,1.65,29,color)
		for k in 3:
			var t = (k+1)*.25
			var color = gradient.sample(t) if enabled and j == 1 else Color(t,t,t)
			rect(440+39*k,236+j*36,33,29,color)


func adapt(frame, manual, keys):
	var on = keys.jump if manual else frame >= 40
	key_light.light_energy = 68. if on else 8.5
	env.ambient_light_energy = 1.12 if on else .14
	if manual:
		key_light.position.x = clamp(key_light.position.x+keys.x*.04,-3.,2.)
		key_light.position.z = clamp(key_light.position.z+keys.z*.04,.75,3.)
	render_card()
	if frame == 0:
		meter_baseline = measured
		gain = .18/measured
	if enabled:
		# Filter exposure in stops, using the measured HDR image alone.
		gain = exp(lerp(log(gain),log(.18/max(measured,.000001)),.032))
	env.tonemap_exposure = gain
	var level = measured*gain/.18
	meter_peak = max(meter_peak,level)
	if frame%166 == 0:
		chart.clear_points()
	var stops = log(level)/log(2.)
	chart.add_point(Vector2(133+(frame%166)*2.54,clamp(299-16.*stops,243.,311.)))
	meter.text = "%.2f ×" % level


var pupil: Image


func aperture_samples():
	# Equal-area circular and diamond pupils. Antipodal points cancel
	# centroid drift. A square rotated by 45 degrees samples a diamond
	# uniformly, unlike stretching each spoke of a disk independently.
	pupil = Image.create_empty(400,1,false,Image.FORMAT_RGF)
	for i in 400:
		var p: Vector2
		if enabled:
			var u = (i%20+.5)/20.-.5
			var v = (floori(i/20.)+.5)/20.-.5
			p = Vector2(u+v,u-v)*sqrt(PI*.5)
		else:
			var k = i%200
			var a = k*2.39996323
			p = Vector2(cos(a),sin(a))*sqrt((k+.5)/200.)
			if i >= 200:
				p = -p
		pupil.set_pixel(i,0,Color(p.x,p.y,0))
	return ImageTexture.create_from_image(pupil)


func lenses():
	stage()
	cam.fov = 44.
	var physical = id == 459
	courier(Vector3(-.33 if physical else -.55,0,0)).rotation.y = -PI/2.
	aim(Vector3(0,1.38,2.04),Vector3(0,1.38,0))
	if physical:
		var lens = CameraAttributesPhysical.new()
		lens.frustum_focal_length = 48.
		lens.frustum_focus_distance = eye_depth()
		lens.exposure_aperture = 1.4 if enabled else 22.
		lens.exposure_sensitivity = 100.
		lens.exposure_shutter_speed = 125.
		cam.attributes = lens
		far_sign.x = 1.54
		meter = label("",Vector2(16,276),18)
	if id == 451:
		# Colored point sources fit well inside the gather kernel so that
		# aperture outlines stay distinct even in the small capture.
		sun.light_energy = .22
		env.ambient_light_energy = .13
		lantern(Vector3(-.8,2.1,1.15),"ffc46e",3.,2.7)
		for row in 3:
			for i in 6:
				var p = Vector3(i*1.59-3.86,2.89-1.47*row+.19*sin(i*.95+row),-4.1)
				var c = [Vector3(1.,.34,.04),Vector3(.05,.77,1.),Vector3(.95,.12,.36)][(i+row)%3]
				ball(p,.087,ink(0,c*16.))
		surface = ShaderMaterial.new()
		surface.shader = LENS
		surface.set_shader_parameter("pupil",aperture_samples())
		surface.set_shader_parameter("focus",eye_depth())
		full_screen(surface)
		return
	var sign_scale = .72 if physical else 1.
	var board = joint(far_sign)
	board.scale = Vector3.ONE*sign_scale
	box(Vector3(0,0,-.11),Vector3(3.36,1.54,.11),"fab342",board)
	box(Vector3(0,0,-.04),Vector3(3.2,1.4,.05),"0c444d",board)
	var sign_text = Label3D.new()
	board.add_child(sign_text)
	sign_text.text = "PIER 7"
	sign_text.font_size = 74
	sign_text.pixel_size = .012
	sign_text.outline_size = 6
	sign_text.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	for a in [-1,1]:
		for j in 7:
			box(Vector3((j-3)*.436,a*.57,0),Vector3(.29,.097,.04),"e2b53f",board)
	crate(Vector3(2.,0,-3.),.94)
	if not physical:
		var attr = CameraAttributesPractical.new()
		attr.dof_blur_far_enabled = enabled or id == 467
		attr.dof_blur_near_enabled = enabled or id == 467
		attr.dof_blur_amount = .19 if id == 450 else .28
		attr.dof_blur_far_transition = 1.28
		attr.dof_blur_near_transition = .94
		cam.attributes = attr


func eye_depth():
	return -cam.to_local(actor.to_global(Vector3(.388,1.42,0))).z


func focus(frame, keys, manual):
	var near = eye_depth()
	var far = -cam.to_local(far_sign).z
	if id == 459:
		# Independent controls in play mode. Exposure gain is relative to
		# ISO 100 and 1/125 s. Keep brightness fixed for aperture only.
		var lens = cam.attributes
		var iso_test = manual and keys.z < 0
		var time_test = manual and keys.jump
		lens.exposure_aperture = 8. if iso_test or time_test else (1.4 if enabled else 22.)
		lens.exposure_sensitivity = 400. if iso_test and enabled else 100.
		lens.exposure_shutter_speed = 62.5 if time_test and enabled and not iso_test else 125.
		lens.exposure_multiplier = (lens.exposure_sensitivity/100.)*(125./lens.exposure_shutter_speed)
		meter.text = "f/%.1f     ISO %d     1/%.1f s" % [lens.exposure_aperture,int(lens.exposure_sensitivity),lens.exposure_shutter_speed]
		return
	var t = 0.
	if active([467]):
		t = float(keys.jump) if manual else smoothstep(36.,115.,float(frame))
	var target = lerp(near,far,t)
	cam.attributes.dof_blur_far_distance = target+.43
	cam.attributes.dof_blur_near_distance = target-.48


func lighthouse():
	env.background_mode = Environment.BG_SKY
	var retro = enabled
	var sides = 8 if retro else 48
	box(Vector3(0,-.45,0),Vector3(85,.7,85),"256282")
	aim(Vector3(3.28,2.61,5.28),Vector3(0,1.86,0))
	for i in 24:
		var p = Vector3(sin(i*1.7),0,cos(i*1.7))*rng.randf_range(.83,1.69)
		var rock = ball(p,rng.randf_range(.42,.83),"616879",null,6 if retro else 24)
		rock.scale.y = .72
	var width = 16 if retro else 256
	var image = Image.create_empty(width,width,false,Image.FORMAT_RGB8)
	for y in width:
		for x in width:
			var t = float(x)/width
			var v = float(y)/width
			var stripe = sin(TAU*(t+v*1.75)) > .28
			var color = Color("e55237") if stripe else Color("efe6ce")
			image.set_pixel(x,y,color.darkened(.097*abs(sin(36.*t)*sin(18.*v))))
	var finish = material("ffffff")
	finish.albedo_texture = ImageTexture.create_from_image(image)
	if retro:
		finish.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	pipe(Vector3(0,1.52,0),.67,1.03,2.72,finish,null,sides)
	pipe(Vector3(0,2.95,0),.89,.94,.15,"1a384b",null,sides)
	pipe(Vector3(0,3.39,0),.54,.54,.77,material("ffac4e",.36,0,1.1),null,sides)
	pipe(Vector3(0,3.97,0),.02,.83,.48,"a73525",null,sides)
	for j in 8:
		var a = j*TAU/8.
		pipe(Vector3(sin(a)*.56,3.37,cos(a)*.56),.045,.045,.74,"163243")
	label("%d sides    ·    %d × %d texture" % [sides,width,width],Vector2(12,280),19)


func tick(frame, keys, manual):
	clock = frame/60.
	if manual:
		motion_x += keys.x*.018
	match id:
		223: move_vectors(frame,keys,manual)
		239:
			var phase = motion_x*4. if manual else clock*PI
			surface.set_shader_parameter("phase",phase)
			if enabled:
				for pin in pins:
					var p = pin.position
					pin.position.y = .49*sin(p.x*2.2+p.z*.8-phase)
		246:
			subject.rotation.y = motion_x if manual else .82*sin(clock*PI*.72)
		444: adapt(frame,manual,keys)
		450,459,467: focus(frame,keys,manual)
		469:
			var swing = motion_x if manual else sin(clock*PI)*1.25
			surface.set_shader_parameter("beam",Vector3(sin(swing),.54,cos(swing)))
			meter.rotation = Vector2(-sin(swing),.54).angle()
		_:
			if manual and actor and id != 451:
				actor.position.x += keys.x*.029
				actor.position.z += keys.z*.029
				stride(clock*11.,min(1.,abs(keys.x)+abs(keys.z)))
			elif manual and subject:
				subject.rotation.y = motion_x


# CPU invariants for the game replay checker. No framebuffer readback needed.
func check_fog_integral() -> bool:
	var y = FOG_GRID.y/2
	var brightest = 0.
	var dimmest = INF
	for x in FOG_GRID.x:
		var ray = fog_ray(x+.5,y+.5)
		var accumulated = Vector3.ZERO
		var transmittance = 1.
		for z in FOG_GRID.z:
			# Integrate the displayed cutaway independently. Every slice
			# boundary must agree with the texture consumed by the shader.
			var t = exp(-EXTINCTION*FOG_STEP*ray.length()*(z+1))
			accumulated += slice_colors[z*FOG_GRID.x+x]*(transmittance-t)
			var actual = integrated_fog.get_pixel(x,y+(z+1)*FOG_GRID.y)
			if abs(actual.a-t) > .00001 or t >= transmittance:
				return false
			if accumulated.distance_to(Vector3(actual.r,actual.g,actual.b)) > .0001:
				return false
			transmittance = t
		brightest = max(brightest,accumulated.x)
		dimmest = min(dimmest,accumulated.x)
	return brightest > 10.*dimmest and dimmest > 0.


func check_motion() -> bool:
	if not saw_boot_reversal or sensors.size() != 3 or old_transforms.size() != moving_parts.size():
		return false
	for i in sensors.size():
		# Compare current/previous clip transforms against the camera API.
		if displacement[i].distance_to(sensor_motion[i]) > .001:
			return false
		if enabled:
			var tip = vectors[i].transform.basis_xform(Vector2(40,0))
			if tip.distance_to(20.*sensor_motion[i]) > .025:
				return false
			if not sensors[i].material_overlay:
				return false
	return displacement[0].x > 0 and displacement[2].x < 0


func diffuse_sum(view_position,view_normal,indices):
	var total = 0.
	for index in indices:
		var bulb = lamp_positions[index]
		var ray = Vector3(bulb.x,bulb.y,bulb.z)-view_position
		var t = max(0.,1.-ray.length()/bulb.w)
		total += t*t*max(0.,ray.normalized().dot(view_normal))
	return total


func check_clusters() -> bool:
	if center_lamps.size() != (4 if enabled else 15):
		return false
	var all = range(lamp_positions.size())
	var normal = cam.global_basis.inverse()*Vector3.UP
	var lit_points = 0
	for x in range(-15,16):
		for z in range(-11,12):
			var pos = cam.to_local(Vector3(.38*x,.02,.38*z))
			var row = cluster_number(cluster_at(pos))
			var candidates = cluster_lamps(row)
			var reference = diffuse_sum(pos,normal,all)
			var shaded = diffuse_sum(pos,normal,candidates)
			if abs(reference-shaded) > .000001 or candidates.size() >= all.size():
				return false
			if shaded > 0.:
				lit_points += 1
	return lit_points > 400


func check_pupil() -> bool:
	if pupil.get_width() != 400 or not is_equal_approx(surface.get_shader_parameter("focus"),eye_depth()):
		return false
	var shift = Vector2.ZERO
	var moment = 0.
	for i in pupil.get_width():
		var texel = pupil.get_pixel(i,0)
		var p = Vector2(texel.r,texel.g)
		if enabled and abs(p.x)+abs(p.y) > sqrt(PI*.5)+.00001:
			return false
		if not enabled and p.length() > 1.:
			return false
		shift += p
		moment += p.length_squared()
	# The second moment of a unit disk is 1/2. The equal-area diamond
	# has moment pi/6, with a finite-sample correction for the 20x20 grid.
	var target = PI/6.*399./400. if enabled else .5
	return shift.length() < .001 and abs(moment/400.-target) < .0001


func verify_implementation() -> bool:
	match id:
		172: return check_fog_integral()
		223: return check_motion()
		252: return check_clusters()
		444:
			var measured_gain = measure_card(card_image)*env.tonemap_exposure/.18
			if abs(measured/meter_baseline-8.) > .0001 or meter_peak < 7.:
				return false
			if card_image.get_pixel(0,8).r <= card_image.get_pixel(23,8).r:
				return false
			return abs(measured_gain-(1. if enabled else 8.)) < .05
		445:
			var equivalent = ev100(8.,1./16.,100.)
			return (cam.attributes is CameraAttributesPhysical
				and is_equal_approx(equivalent,ev100(4.,1./64.,100.))
				and is_equal_approx(camera_ev,9. if enabled else 10.)
				and is_equal_approx(env.tonemap_exposure,2. if enabled else 1.))
		451: return check_pupil()
	# The other workshop lessons do not use these algorithms.
	return true
