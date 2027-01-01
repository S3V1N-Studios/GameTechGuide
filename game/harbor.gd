extends "res://base.gd"
## Beacon Bay. Run along the pier, look out to sea, or cross the grass.
const WATER = [186, 187, 189, 190, 191, 192, 193, 194, 196, 367]
const GRASS = [117, 144, 182, 197, 198, 200, 201, 203, 204, 207, 208, 209, 210, 228, 388]
const ROAD = [163, 258, 259, 260]
const SKY = [21, 42, 165, 166, 167, 177, 178, 179, 180]
const LAND = [384, 385, 386, 387, 391, 546, 549]
var sea
var leaves
var launch
var weather = []
var trees = []
var counts
var sun_glow
var clouds = []
var grass_positions = []
var bob = 0.
var buoy_speed = 0.


func evergreen(p, s):
	var root = joint(p)
	pipe(Vector3(0, 1, 0), .12, .21, 2., "75412e", root)
	for k in 3:
		pipe(
			Vector3(0, 1.58 + k * .76, 0),
			.0,
			1.22 - .21 * k,
			2.36 - .23 * k,
			["145658", "197364", "379769"][k],
			root,
			4 if active([138]) and p.distance_to(Vector3(0, 2, 6)) > 17. else 8
		)
	root.scale = Vector3.ONE * s
	trees.append(root)


func beacon():
	var p = joint(Vector3(3.25, .42, -8.95))
	for i in 5:
		pipe(
			Vector3(0, .67 + i * 1.34, 0),
			1.24 - i * .1,
			1.34 - i * .1,
			1.34,
			"fff0cd" if i % 2 == 0 else "df4236",
			p,
			20
		)
		if i % 2 == 0:
			box(Vector3(0, .73 + i * 1.34, 1.33 - .10 * i), Vector3(.39, .69, .16), "18415b", p)
	pipe(Vector3(0, 6.91, 0), 1.36, 1.02, .43, "273649", p)
	pipe(Vector3(0, 7.68, 0), .8, .8, 1.25, material("ffbc47", .24, .0, 2.4), p)
	for i in 8:
		var a = i * TAU / 8
		pipe(Vector3(.84 * cos(a), 7.64, .84 * sin(a)), .06, .06, 1.32, "29354d", p)
	pipe(Vector3(0, 8.74, 0), .04, 1.35, 1.05, "c3362e", p)
	ball(Vector3(0, 9.31, 0), .16, "ffb22c", p)
	return p


func house(p, s):
	var home = joint(p)
	box(Vector3(0, 1.35, 0), Vector3(3.5, 2.7, 3.), "e3a35d", home)
	for d in [-1, 1]:
		box(Vector3(d * .99, 3.19, 0), Vector3(2.54, .24, 3.75), "903732", home).rotation.z = -d * .57
		box(Vector3(d * .99, 1.48, 1.525), Vector3(.76, 1.12, .09), "fff3cb", home)
		for j in [-1, 1]:
			box(Vector3(d * .99 + j * .145, 1.48, 1.59), Vector3(.222, .92, .07), "1a5063", home)
	box(Vector3(0, 1.02, 1.57), Vector3(.83, 2.04, .11), "27796c", home)
	home.scale = Vector3.ONE * s


func field():
	leaves = ShaderMaterial.new()
	leaves.shader = preload("res://shaders/leaf.gdshader")
	leaves.set_shader_parameter("paint", Color("aedc54"))
	leaves.set_shader_parameter("mode", id if enabled else 0)
	var blade = CylinderMesh.new()
	blade.radial_segments = 4
	blade.top_radius = .002
	blade.bottom_radius = .117
	blade.height = .77
	blade.material = leaves
	var samples = []
	for i in 540:
		var p = Vector3(rng.randf_range(-6, 6), .345, rng.randf_range(-4.7, 3))
		if active([208]) and sin(p.x * .84) + cos(p.z) > 0.:
			continue
		if active([388]):
			var skip = false
			for pos in samples:
				if pos.distance_squared_to(p) < .153:
					skip = true
					break
			if skip:
				continue
		samples.append(p)
		var s = rng.randf_range(.6, 1.28)
		grass_positions.append(Transform3D(Basis(Vector3.UP, p.x).scaled(Vector3.ONE * s), p))
	if id in [207, 209, 210] and not enabled:
		return
	if id == 210:
		for i in 40:
			ball(samples[i], rng.randf_range(.19, .58), "607178", null, 7).scale.y = .71
		return
	if id in [144, 200, 228] and not enabled:
		for t in grass_positions:
			mesh(blade, t.origin, leaves).transform = t
	else:
		var multi = MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = blade
		multi.instance_count = grass_positions.size()
		for i in grass_positions.size():
			multi.set_instance_transform(i, grass_positions[i])
		var batch = MultiMeshInstance3D.new()
		batch.multimesh = multi
		add_child(batch)


func ground():
	var noise = FastNoiseLite.new()
	noise.seed = 852
	noise.frequency = .064
	noise.noise_type = FastNoiseLite.TYPE_PERLIN if id != 387 else FastNoiseLite.TYPE_CELLULAR
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM if active([386]) else FastNoiseLite.FRACTAL_NONE
	for j in 24:
		for i in 24:
			var h = 1.
			if enabled or id == 386:
				h += noise.get_noise_2d(i, j) * 5.
			if active([549]):
				h += 3.6 * exp(-.055 * (pow(i - 9, 2) + pow(j - 9, 2)))
			if active([387]):
				h += 3.5
			box(
				Vector3((i - 12) * .72, h * .5 - 1., -j * .72),
				Vector3(.72, h + 5., .72),
				"83ad50" if h < 1.45 else "38785b"
			)


func deck():
	var t = Image.create_empty(256, 256, false, Image.FORMAT_RGB8)
	for i in 256:
		for j in 256:
			t.set_pixel(i, j, Color("e8ad6d") if (i / 16 + j / 16) % 2 == 0 else Color("3e3350"))
	t.generate_mipmaps()
	var m = material("ffffff")
	m.albedo_texture = ImageTexture.create_from_image(t)
	m.uv1_scale = Vector3(2., 12., 1.)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if id in [163, 258] and not enabled:
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	if active([259]):
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if active([260]):
		viewport.texture_mipmap_bias = 2.5
	box(Vector3(0, -.15, -7), Vector3(7, .3, 30), m)


func settings():
	if id == 22:
		sun.visible = enabled
	if id == 174:
		sun.rotation_degrees = Vector3(-19, 165, 0)
		if enabled:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = .045
			env.volumetric_fog_length = 39.
			env.volumetric_fog_anisotropy = .74
			sun.light_volumetric_fog_energy = 3.8
	if id == 460 and enabled:
		var attr = CameraAttributesPhysical.new()
		attr.frustum_focal_length = 51.
		attr.exposure_aperture = 1.4
		attr.frustum_focus_distance = 6.
		cam.attributes = attr
	if id == 148:
		var flag = material("ea4f35")
		if enabled:
			flag.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		var q = QuadMesh.new()
		q.size = Vector2(1.65, .78)
		var banner = mesh(q, Vector3(1.23, 2.19, -1.26), flag)
		banner.rotation.y = 1.48
		pipe(Vector3(1.23, 1.1, -1.26), .04, .08, 2.2, "46333a")
	if id == 44:
		sun.directional_shadow_mode = (
			DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if enabled else DirectionalLight3D.SHADOW_ORTHOGONAL
		)
	if id == 45:
		sun.directional_shadow_blend_splits = enabled
	if id in [21, 165, 166, 167] and (enabled or id in [166, 167]):
		var phys = PhysicalSkyMaterial.new()
		if id == 166:
			phys.rayleigh_coefficient = 3.2 if enabled else 0.
		if id == 167:
			phys.mie_coefficient = .09 if enabled else 0.
		sun.rotation_degrees = Vector3(-14, 162, 0)
		env.sky.sky_material = phys
	if id == 177 and not enabled:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("6897b5")
	if id in [178, 179]:
		sky_mat.sky_top_color = Color("070821")
		sky_mat.sky_horizon_color = Color("262c50")
		env.ambient_light_energy = .37
		sun.light_energy = .69 if active([179]) else .0
		sun.light_color = Color("9fb7ff")
		if active([178]):
			var star = material("fffdea", .4, 0, 3.)
			for k in 280:
				ball(
					Vector3(rng.randf_range(-80, 80), rng.randf_range(1., 44.), -73.),
					rng.randf_range(.054, .243),
					star,
					null,
					5
				)
	if active([168, 169, 170, 188]):
		env.fog_enabled = true
		env.fog_density = .048 if id != 188 else .235
		env.fog_light_color = Color("116d84") if id == 188 else Color("baddea")
		if id != 188:
			env.fog_aerial_perspective = .75
		if id in [169, 170]:
			env.fog_height = 1.
			env.fog_height_density = .44
	if id in [180, 181] and enabled:
		var rain = material("c8ebff", .6, 0, .61)
		for i in 380:
			var p = Vector3(rng.randf_range(-10., 10.), rng.randf_range(-1., 11.), rng.randf_range(-7., 5.))
			var drop = box(p, Vector3(.022, .35, .022), rain)
			drop.rotation.z = -.27
			weather.append([drop, p])
	if active([213, 221]):
		viewport.use_taa = true
	if active([218]):
		viewport.msaa_3d = Viewport.MSAA_4X
	if active([219]):
		viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	if active([220]):
		viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	if active([285]):
		viewport.scaling_3d_scale = 1.76
	if id in [214, 216, 286, 287]:
		viewport.scaling_3d_scale = .48
		if enabled:
			viewport.scaling_3d_mode = (
				Viewport.SCALING_3D_MODE_FSR if id in [216, 286] else Viewport.SCALING_3D_MODE_FSR2
			)
		elif id == 286:
			viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
	if active([325]):
		viewport.scaling_3d_scale = .43
	if id == 326:
		viewport.scaling_3d_scale = 1. if enabled else .47
		sun.shadow_enabled = enabled
		viewport.msaa_3d = Viewport.MSAA_4X if enabled else Viewport.MSAA_DISABLED
		env.ssao_enabled = enabled
	if active([242]):
		cam.fov = 85.
	if active([461]):
		cam.fov = 28.
	if active([465, 466]):
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 10.
	if id in [184, 515, 457, 455, 454, 456, 452, 458, 310, 448, 449, 442, 557, 463, 475]:
		post_effect()


func build(n, side, vp):
	super.build(n, side, vp)
	for i in range(-9, 10):
		var x = i * 5.
		pipe(
			Vector3(x, -2., -36 - rng.randf_range(0, 7)),
			.2,
			8.,
			rng.randf_range(8., 26.),
			"63849f",
			null,
			7
		)
	for i in range(-4, 5):
		var x = i * 4.1
		ball(Vector3(x, -.43, -13.), 4.5, "629145", null, 10).scale.y = .36
		evergreen(Vector3(x, .61, -12.8), rng.randf_range(.84, 1.66))
		evergreen(Vector3(x + 1., .57, -11.8), rng.randf_range(.76, 1.13))
	if id in LAND:
		ground()
	else:
		house(Vector3(-3.9, .52, -9.7), 1.02)
		house(Vector3(-8., .52, -10.4), .82)
		if id != 562 or enabled:
			var tower = beacon()
			if active([464]):
				tower.scale = Vector3.ONE * .32
				tower.position = Vector3(2.3, 1.08, 1.42)
			if id == 153 and enabled:
				for j in 14:
					var a = j * TAU / 14.
					pipe(Vector3(1.34 * cos(a), 7.47, 1.34 * sin(a)), .048, .048, .82, "353242", tower)
				beam(Vector3(0, 8.8, 0), Vector3(0, 10.83, 0), .069, "623735", tower)
				box(Vector3(.76, 10.31, 0), Vector3(1.47, .72, .16), "ef4230", tower)
		if active([553]):
			for j in 4:
				var c = crate(Vector3(.29 + j * .32, -.52, -2. + j * .28), .63)
				c.rotation.z = .44 + j * .27
			box(Vector3(1.05, .03, -1.7), Vector3(1.04, .12, .7), "562335").rotation.z = .16
	var ocean = PlaneMesh.new()
	ocean.size = Vector2(68., 62.)
	ocean.subdivide_width = 244 if id in WATER else 1
	ocean.subdivide_depth = ocean.subdivide_width
	sea = ShaderMaterial.new()
	sea.shader = preload("res://shaders/sea.gdshader")
	sea.set_shader_parameter("mode", id if enabled else 0)
	mesh(ocean, Vector3(0, -.69, -3), sea)
	if id == 194:
		# SSR requires an opaque receiver with a normal and roughness buffer.
		var mirror = material("34758a", .065, .82)
		for m in find_children("*", "MeshInstance3D", true, false):
			if m.mesh == ocean:
				m.material_override = mirror
		env.ssr_enabled = enabled
	box(Vector3(0, -3.32, -4.), Vector3(78, .38, 68), "256776")
	if id in WATER or id == 188:
		for i in 55:
			var p = Vector3(
				rng.randf_range(-6., 5.), rng.randf_range(-2.76, -1.05), rng.randf_range(-5., 2.)
			)
			ball(p, rng.randf_range(.34, 1.17), "af8761" if i % 2 else "376668", null, 8)
		launch = joint(Vector3(0, -.54, -1))
		pipe(Vector3.ZERO, .48, .32, .47, "e54c2e", launch)
		pipe(Vector3(0, .38, 0), .14, .46, .69, "ffdcab", launch)
		ball(Vector3(0, .82, 0), .14, "ff3b1c", launch)
	if id in GRASS:
		box(Vector3(0, -.25, 0), Vector3(14, .5, 10), "527830")
		if id in [203, 204, 117]:
			sun.rotation_degrees = Vector3(-21, 157, 0)
		field()
	elif id in ROAD:
		deck()
	else:
		for i in range(-10, 8):
			var width = 2.6 if id in WATER or id == 188 else 4.4
			var x = -3.15 if id in WATER or id == 188 else 0.
			box(Vector3(x, -.097, i), Vector3(width, .19, .976), "b77242" if i % 2 else "ca8a52")
			if i % 2 == 0:
				for d in [-1, 1]:
					var q = Vector3(x + d * (width * .5 - .1), -.42, i)
					pipe(q, .13, .17, 2.59, "6a4132")
					pipe(q + Vector3.UP * 1.11, .15, .15, .18, "f0deae")
					if i < 6 and (id != 555 or enabled):
						for dy in [.84, 1.23]:
							beam(q + Vector3.UP * dy, q + Vector3(0, dy, 2.), .048, "7a4931")
	if id not in WATER and id not in GRASS and id not in ROAD and (id not in [552, 560] or enabled):
		for i in 3:
			crate(Vector3(-1.4, 0, -3.9 - i * 1.18))
		crate(Vector3(-1.4, 1, -5.06))
		crate(Vector3(1.42, 0, 1.34), .85)
	if id in [54, 176]:
		for i in 5:
			var cloud = ball(Vector3(i * 4., 5., 0), 3.68, "f3edcc", null, 9)
			cloud.scale.y = .42
			cloud.cast_shadow = (
				GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				if enabled
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			)
			cloud.visible = enabled
			clouds.append(cloud)
	if id in [138, 144, 200, 228]:
		counts = label("", Vector2(14, 282), 17)
	courier(Vector3.ZERO)
	if id not in WATER and id != 188:
		for z in [1., -1.7, -4.4]:
			ring(Vector3(0, 1., z))
	if id == 559:
		actor.visible = enabled
	if active([558]):
		for m in actor.find_children("*", "MeshInstance3D", true, false):
			m.material_override = mat("142232")
	if id == 561 and not enabled:
		crate(Vector3(0., 0., .8), 3.)
	if active([556]):
		var b = material("fd8334", .4, 0., .55)
		for m in actor.find_children("*", "MeshInstance3D", true, false):
			m.material_override = b
		sun.light_energy = .38
		env.ambient_light_energy = .34
	if id == 564 and enabled:
		var grey = material("b1b9bd")
		for node in find_children("*", "MeshInstance3D", true, false):
			node.material_override = grey
	if id in [448, 449]:
		sun_glow = ball(Vector3(10., 11., -29.), 1.6, material("ffffc9", .2, 0, 5.))
	settings()


func tick(f, keys, manual):
	var start = Vector3(0, 0, 2.63)
	var delta = Vector3(0, 0, -7.8)
	if id in GRASS:
		start = Vector3(-3.6, 0, 0)
		delta = Vector3(7.2, 0, 0)
	if id in WATER or id == 188:
		start.x = -3.07
		delta.z = -4.8
	update_player(f, keys, manual, start, delta)
	sea.set_shader_parameter("clock", clock)
	if leaves:
		leaves.set_shader_parameter("clock", clock)
		leaves.set_shader_parameter("player", actor.position)
	if post:
		post.set_shader_parameter("clock", clock)
	if counts:
		var metric = (
			Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME
			if id == 138
			else Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME
		)
		counts.text = (
			("PRIMITIVES    " if id == 138 else "DRAW CALLS    ")
			+ str(viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, metric))
		)
	if active([42]):
		sun.rotation_degrees.x = -48 + 51 * clamp(clock / 2.45, 0., 1.)
		sun.light_color = Color("ffedcd").lerp(Color("ff672c"), clamp(clock / 2.5, 0., 1.))
		sky_mat.sky_horizon_color = sun.light_color
		sky_mat.sky_top_color = Color("397ac7").lerp(Color("1c153c"), clamp(clock / 2.5, 0., 1.))
	if active([180]):
		var rain = smoothstep(.22, 1.43, clock)
		env.fog_enabled = true
		env.fog_density = .084 * rain
		sun.light_energy = 1.7 - rain * 1.28
	for drop in weather:
		drop[0].visible = id != 180 or clock > .68
		drop[0].position.y = fposmod(drop[1].y - clock * 12., 12.) - 1.
		drop[0].position.x = drop[1].x + drop[0].position.y * .27
	for i in clouds.size():
		clouds[i].position = Vector3(i * 5. - 10. + clock * 3., 5., -6.)
	if id == 367:
		sea.set_shader_parameter("mode", 186)
		if enabled:
			buoy_speed += (-.11 + .29 * sin(-2.05 - clock * 3.) - bob) * .054 - buoy_speed * .19
			bob += buoy_speed
		else:
			bob = max(-2., bob - .0027 * f)
		launch.position.y = -.54 + bob
	if active([224]):
		viewport.scaling_3d_scale = .5 if f > 40 and f < 110 else 1.
	var eye = Vector3(2.57, 2.77, 6.35)
	var focus = Vector3(0, 1.35, -2.7)
	if id in ROAD:
		eye = Vector3(.32, 1.57, 5.72)
		focus = Vector3(0, 0, -1.4)
	if id in SKY:
		eye = Vector3(-1.3, 1.68, 5.8)
		focus = Vector3(0, 3.79, -4.6)
	if id in GRASS:
		eye = Vector3(.69, 1.46, 5.21)
		focus = Vector3(0, .64, 0)
	if id in WATER:
		eye = Vector3(2.48, 2.47, 3.48)
		focus = Vector3(-.35, -.77, -.76)
	if id == 188:
		eye = Vector3(.3, -1.64, 3.42)
		focus = Vector3(.1, -1.33, -3.)
	if id in [148, 213, 214, 221, 222, 224, 287, 452, 457, 448, 449, 326, 216, 44, 45, 138, 543]:
		eye.x += sin(clock * 2.) * 2.2
		if id == 543 and not enabled:
			eye.x = 2.57
	if id == 465 and enabled:
		eye = focus + Vector3(8, 8, 8)
	if id == 554 and enabled:
		focus.x = 2.2
	if active([222]):
		cam.h_offset = (.035 if f % 2 == 0 else -.035)
	if manual:
		eye = actor.position + Vector3(1.9, 2.57, 5.6)
		focus = actor.position + Vector3.UP
	aim(eye, focus)
	if sun_glow and post:
		post.set_shader_parameter("flare_x", cam.unproject_position(sun_glow.position).x / 576.)
