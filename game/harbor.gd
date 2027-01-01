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
# Purpose-built views keep the tested surface unobstructed.
const BAY_STUDIES = [22, 44, 45, 138, 148, 165, 166, 167, 168, 169, 170, 174, 176, 179, 181, 182, 184]
var bay_overlay
var bay_air
var bay_swatch = {}
var bay_details = []
var bay_target
var bay_flag
var bay_gust = []
var bay_smoke = []
var bay_scan = 0.
var bay_cloud_texture
var bay_slat
var bay_lens
var bay_bands = []
var bay_marker
var bay_mask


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
			8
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
	if id == 460 and enabled:
		var attr = CameraAttributesPhysical.new()
		attr.frustum_focal_length = 51.
		attr.exposure_aperture = 1.4
		attr.frustum_focus_distance = 6.
		cam.attributes = attr
	if id in [21, 42]:
		bay_set_air()
	if id == 177:
		bay_dome()
	if id == 178:
		bay_night()
	if active([188]):
		env.fog_enabled = true
		env.fog_density = .235
		env.fog_light_color = Color("116d84")
	if active([180]):
		bay_precipitation()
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
		var card = ColorRect.new()
		card.color = Color("102137ed")
		card.position = Vector2(12, 12)
		card.size = Vector2(157, 119)
		add_child(card)
		label("Scale\nShadows\nMSAA\nAO", Vector2(23, 18), 18)
		label("100%\nOn\n4×\nOn" if enabled else "47%\nOff\nOff\nOff",
			Vector2(113, 18), 18, Color("39dfc6") if enabled else Color("ffb83e"))
	if active([242]):
		cam.fov = 85.
	if active([461]):
		cam.fov = 28.
	if active([465, 466]):
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 10.
	if id in [515, 457, 455, 454, 456, 452, 458, 310, 448, 449, 442, 557, 463, 475]:
		post_effect()


func build(n, side, vp):
	super.build(n, side, vp)
	if id in BAY_STUDIES:
		bay_build()
		return
	for i in range(-9, 10):
		var x = i * 5.
		pipe(
			Vector3(x, -8. if id in [21, 42] and i in [-5, -4] else -2., -36 - rng.randf_range(0, 7)),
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
	if id == 54:
		bay_clouds()
	if id in [144, 200, 228]:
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
	if id in BAY_STUDIES:
		clock = f / 60.
		if manual:
			bay_scan = clampf(bay_scan + (keys.x - keys.z) * .009, 0., 1.)
		else:
			bay_scan = clampf(f / 150., 0., 1.)
		bay_tick(bay_scan)
		return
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
		counts.text = "DRAW CALLS    " + str(viewport.get_render_info(
			Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
	if id in [21, 42]:
		bay_day(clampf(f / 150., 0., 1.))
	if active([180]):
		var rain = smoothstep(.22, 1.62, clock)
		env.fog_enabled = true
		env.fog_density = .054 * rain
		env.fog_light_color = Color("8496ab")
		sun.light_energy = 1.7 - rain * 1.28
		bay_fall(rain, false)
	for i in clouds.size():
		clouds[i].position.x = -9. + clock * 7.2 + i * 1.34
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
	if id in [21, 42]:
		eye = Vector3(0, 2.05, 6.3)
		focus = Vector3(0, 3.62 if id == 21 else 2.5, -4.3)
	if id == 54:
		eye = Vector3(0, 3.27, 6.5)
		focus = Vector3(0, .98, -3.5)
	if id == 177:
		var t = smoothstep(0., 2.5, clock)
		eye = Vector3(-1.3, 1.68, 5.8)
		focus = eye + Vector3(sin(t*3.3), .11 + t*2.5, -cos(t*3.3))
	if id == 178:
		eye = Vector3(0, 2.4, 12.)
		focus = eye + Vector3(0, .49, -1.)
	if id == 153:
		eye = Vector3(3.25, 8.7, -1.)
		focus = Vector3(3.25, 8.7, -8.95)
	if id == 188:
		eye = Vector3(.3, -1.64, 3.42)
		focus = Vector3(.1, -1.33, -3.)
	if id in [213, 214, 221, 222, 224, 287, 452, 457, 448, 449, 326, 216, 543]:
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


func bay_constant_light():
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b5ccec")
	env.ambient_light_energy = .64
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_exposure = 1.


func bay_set_air():
	bay_constant_light()
	bay_air = ShaderMaterial.new()
	bay_air.shader = preload("res://shaders/harbor_air.gdshader")
	env.sky.sky_material = bay_air
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	if id in [42, 165, 166]:
		bay_overlay = label("", Vector2(17, 265), 28, Color("ffcf80"))


func bay_day(t):
	var move = id == 21 or enabled
	var height = lerpf(28. if id == 21 else 56., 5., t if move else 0.)
	var toward = Vector3(-.53, 0., -1.).normalized()
	var to_sun = toward * cos(deg_to_rad(height)) + Vector3.UP * sin(deg_to_rad(height))
	sun.look_at(-to_sun, Vector3.UP)
	sun.light_color = Color("ffedcf").lerp(Color("ff8134"), 1. - smoothstep(5.,29.,height))
	sun.light_energy = 1.1 + smoothstep(5., 30., height)
	bay_air.set_shader_parameter("to_sun", to_sun)
	var fixed = toward * cos(deg_to_rad(28.)) + Vector3.UP * sin(deg_to_rad(28.))
	bay_air.set_shader_parameter("sky_sun", fixed if id == 21 and not enabled else to_sun)
	# The painted control contains no baked halo at the old disc position.
	bay_air.set_shader_parameter("particles", .0 if id == 21 else .28)
	if id == 42:
		var minutes = roundi(t * 360.)
		bay_overlay.text = "%02d:%02d" % [12 + minutes / 60, minutes % 60]


func bay_atmosphere(t):
	var elevation = 24.
	var altitude = 0.
	var tilt = .0
	if id == 165:
		altitude = 18. * smoothstep(.0,1.,t)
		tilt = -sqrt(2. * altitude / 6371.)
		bay_overlay.text = "%.1f km" % altitude
		bay_air.set_shader_parameter("show_ocean", true)
		bay_air.set_shader_parameter("altitude", altitude if enabled else 0.)
		# Both views track the same curved horizon even when the gradient is frozen.
		bay_air.set_shader_parameter("horizon_shift", -tilt)
		elevation = 11.
	elif id == 166:
		elevation = lerpf(43., 2., t)
		tilt = .391
		bay_overlay.text = "Sun   %d°" % roundi(elevation)
		bay_air.set_shader_parameter("molecules", 1. if enabled else 0.)
		bay_air.set_shader_parameter("particles", 0.)
	elif id == 167:
		elevation = 20.
		tilt = deg_to_rad(elevation)
		bay_air.set_shader_parameter("particles", 1.6 if enabled else 0.)
	var to_sun = Vector3(0, sin(deg_to_rad(elevation)), -cos(deg_to_rad(elevation)))
	bay_air.set_shader_parameter("to_sun", to_sun)
	bay_air.set_shader_parameter("sky_sun", to_sun)
	var eye = Vector3(0, altitude * 1000., 0)
	aim(eye, eye + Vector3(0., sin(tilt), -cos(tilt)) * 10.)


func bay_dome():
	bay_constant_light()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("6897b5")
	if enabled:
		var sky = ShaderMaterial.new()
		sky.shader = preload("res://shaders/harbor_dome.gdshader")
		var dome = ball(Vector3(-1.3,1.68,5.8), 125., sky, null, 64)
		dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func bay_night():
	bay_constant_light()
	sky_mat.sky_top_color = Color("090f30")
	sky_mat.sky_horizon_color = Color("516799")
	sky_mat.sky_curve = .72
	env.ambient_light_color = Color("8293cf")
	env.ambient_light_energy = .21
	sun.light_energy = .0
	if active([178]):
		var star = material("cfe6ff", .4, 0, 2.4)
		for k in 345:
			var p = Vector3(rng.randf_range(-85,85), rng.randf_range(4.,101.), -85.)
			if abs(p.x - 15.) < 22. and abs(p.y - 64.) < 22.:
				continue
			var point = ball(p, rng.randf_range(.12,.35), star, null, 6)
			point.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cluster = material("ffdfa3", .4, 0., 5.)
		# Five bright stars trace a W above the beacon.
		for k in 5:
			var p = Vector3(15.+(k-2)*7., [75.,58.,68.,57.,77.][k], -85.)
			ball(p, .98, cluster, null, 9)


func bay_clouds():
	bay_constant_light()
	sun.rotation_degrees = Vector3(-68, 180, 0)
	sun.light_energy = 2.
	for i in 4:
		var cloud = ball(Vector3(0,5.3,-4.2), [1.5,2.3,1.9,1.2][i],
			material("fff2db",.83,0.,.46), null, 12)
		cloud.scale = Vector3(1.,.49,2.16)
		cloud.cast_shadow = (GeometryInstance3D.SHADOW_CASTING_SETTING_ON if enabled
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		clouds.append(cloud)


func bay_precipitation():
	var rain = material("c8ebff", .6, 0, .95)
	for i in 350:
		var p = Vector3(rng.randf_range(-8.,8.),rng.randf_range(0.,9.),rng.randf_range(-5.,4.7))
		var drop = box(p, Vector3(.023,.34,.023), rain)
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drop.rotation.z = -.26
		weather.append([drop,p,rng.randf()])


func bay_fall(amount, snow):
	var time = clock - (1.65 if snow else .0)
	for item in weather:
		var drop = item[0]
		drop.visible = item[2] < amount
		var p = item[1]
		drop.position.y = fposmod(p.y - time * (2.85 if snow else 12.),9.) - .6
		drop.position.x = p.x + (sin(time*3.+p.y)*.45 if snow else drop.position.y*.27)
		if id == 181:
			drop.scale = Vector3(3.,.21,3.) if snow else Vector3.ONE
			drop.rotation.z = time + p.x if snow else -.26


func bay_build():
	bay_constant_light()
	match id:
		22:
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = 7.6
			sun.visible = enabled
			sun.rotation_degrees = Vector3(-32,-58,0)
			box(Vector3(0,-.72,0), Vector3(28,.25,22), "228595")
			for i in range(-5,6):
				box(Vector3(0,-.19,i*.63),Vector3(11.,.38,.621),"c58b58" if i%2 else "d89e67")
			for i in [-1.,1.]:
				var p = Vector3(i*2.65-1.05, .0, .94)
				pipe(p+Vector3.UP*.97,.24,.33,1.94,"4f3541")
				pipe(p+Vector3.UP*1.74,.31,.31,.26,"ffb83e")
				pipe(p+Vector3.UP*2.04,.33,.33,.23,"fff5dd")
			aim(Vector3(0,11.,5.),Vector3.ZERO)
		44,45:
			bay_shadows()
		138:
			bay_forest()
		148:
			bay_banner()
		165,166,167:
			bay_set_air()
		168,169,170:
			bay_valley()
		174:
			bay_rays()
		176:
			bay_projection()
		179:
			bay_houses()
		181:
			bay_door()
		182:
			bay_wind()
		184:
			bay_heater()


func bay_tick(t):
	match id:
		44,45:
			bay_track_slat(t)
		138:
			bay_distance(t)
		148:
			var angle = lerpf(-1.05,1.05,smoothstep(0.,1.,t))
			aim(Vector3(5.*sin(angle),2.8,5.*cos(angle)),Vector3(0,2.38,0))
		165,166,167:
			bay_atmosphere(t)
		176:
			for m in bay_swatch.values():
				m.set_shader_parameter("cloud_x", -12. + t*21.)
		181:
			var snow = clock >= 1.65
			bay_overlay.text = "Snow" if snow else "Rain"
			bay_fall(1. if enabled else 0., snow)
		182:
			bay_breeze()
		184:
			bay_mask.set_shader_parameter("clock",clock)


# Orthographic shadow maps specialized for a flat receiver. Each texel traces
# back toward the sun to the rail plane. Store whether the ray hits wood.
func bay_shadow_map(corner, width, res):
	var image = Image.create_empty(res,res,false,Image.FORMAT_L8)
	for j in res:
		for i in res:
			var p = corner + Vector2(i+.5,j+.5) * width / res
			var dx = p.x + 1.52
			var y = dx * .5
			var z = -p.y - dx * .46
			var upright = absf(fposmod(z + .52, .95) - .475) < .103
			if y > .0 and y < 1.19 and (upright or absf(y-1.11)<.055 or absf(y-.47)<.05):
				image.set_pixel(i,j,Color.WHITE)
	return ImageTexture.create_from_image(image)


func bay_shadows():
	bay_slat = ShaderMaterial.new()
	bay_slat.shader = preload("res://shaders/harbor_slats.gdshader")
	bay_slat.set_shader_parameter("fine",bay_shadow_map(Vector2(-2,-1),4.,128))
	bay_slat.set_shader_parameter("middle",bay_shadow_map(Vector2(-4,-2),8.,32 if id == 45 else 128))
	bay_slat.set_shader_parameter("coarse",bay_shadow_map(Vector2(-12,-4),24.,128))
	bay_slat.set_shader_parameter("cascaded",id == 45 or enabled)
	bay_slat.set_shader_parameter("blend_edge",active([45]))
	box(Vector3(0,-.14,-7.),Vector3(3.8,.28,19.),bay_slat)
	box(Vector3(0,-.58,-7.),Vector3(68,.12,52),"2b8590")
	sun.shadow_enabled = false
	sun.rotation_degrees = Vector3(-25,-115,0)
	for i in range(-16,3):
		var p = Vector3(-1.52,.59,i*.95-.045)
		box(p,Vector3(.12,1.18,.206),"793f2f")
		box(p+Vector3.UP*.57,Vector3(.145,.12,.22),"ffd58c")
	for y in [.47,1.11]:
		box(Vector3(-1.52,y,-7),Vector3(.125,.11,18.),"b7693f")
	for d in [2.4,5.3] if id == 44 else [2.4]:
		bay_bands.append([d,label("%.1f m" % d,Vector2.ZERO,18,Color("ffcf80"))])
	if id == 44:
		bay_lens = ShaderMaterial.new()
		bay_lens.shader = preload("res://shaders/harbor_detail.gdshader")
		var window = ColorRect.new()
		window.position = Vector2(411,13)
		window.size = Vector2(150,92)
		window.material = bay_lens
		add_child(window)
		label("3×",Vector2(421,16),18)
		bay_marker = label("+",Vector2.ZERO,29,Color("ffcf80"))


func bay_track_slat(t):
	var eye_z = lerpf(1.4,.84,t) if id == 44 else lerpf(2.64,.84,smoothstep(0.,.76,t))
	var eye = Vector3(0,1.23,eye_z)
	aim(eye,eye + Vector3(0,-1.23,-2.6))
	bay_slat.set_shader_parameter("eye_z",eye_z)
	for band in bay_bands:
		var pos = cam.unproject_position(Vector3(0,0,eye_z-band[0]))
		band[1].position = Vector2(16,pos.y-13.)
	if id == 44:
		var spot = cam.unproject_position(Vector3(.08,.0,-1.945+.46*1.6))
		bay_lens.set_shader_parameter("sample_at",spot/Vector2(576,324))
		bay_marker.position = spot - Vector2(12,21)


func bay_forest():
	box(Vector3(0,-.28,-7),Vector3(82,.5,72),"78a846")
	box(Vector3(-2.1,-.02,0),Vector3(2.,.035,45),"d5a561")
	for i in range(-3,4):
		for j in 3:
			var p = Vector3(i*5.,0.,-j*7.)
			for detail in [false,true]:
				var fir = joint(p)
				pipe(Vector3(0,1.,0),.16,.23,2.,"714332",fir,16 if detail else 4)
				var count = 6 if detail else 2
				for k in count:
					var ratio = float(k)/count
					var y = 1.85+ratio*3.8 if detail else 2.2+2.4*k
					pipe(Vector3(0,y,0),0.,1.8-1.2*ratio,2.46 if detail else 3.38,
						"1b8567" if ratio < .5 else "43ac72",fir,20 if detail else 4)
				var tris = 0
				for child in fir.get_children():
					tris += child.mesh.get_faces().size()/3
				bay_details.append([fir,detail,tris])
				if i == 0 and j == 0:
					bay_target = fir
	bay_overlay = label("",Vector2(15,266),25,Color("ffcf80"))
	bay_marker = label("▼",Vector2.ZERO,27,Color("ffcf80"))


func bay_distance(t):
	aim(Vector3(-1.65,3.15,lerpf(20.,9.6,t)),Vector3(0,3.05,0))
	for item in bay_details:
		var distance = cam.position.distance_to(item[0].position)
		item[0].visible = (not enabled or distance <= 13.) == item[1]
		if item[0].visible and item[0].position == bay_target.position:
			bay_overlay.text = "%.1f m     %d triangles" % [distance,item[2]]
	bay_marker.position = cam.unproject_position(Vector3(0,6.34,0)) - Vector2(12,33)


func bay_banner():
	box(Vector3(0,-.12,0),Vector3(35,.2,35),"2f8295")
	box(Vector3(0,-.01,0),Vector3(3.8,.12,4.8),"ca9150")
	pipe(Vector3(0,1.04,0),.067,.093,2.08,"513449")
	pipe(Vector3(0,.23,0),.22,.41,.42,"ffb83e")
	var pixels = Image.create_empty(192,112,false,Image.FORMAT_RGB8)
	for y in 112:
		for x in 192:
			var r = Vector2(x-96,y-56)
			var mark = absf(r.x)+absf(r.y) < 42.
			var edge = mini(mini(x,191-x),mini(y,111-y)) < 5
			pixels.set_pixel(x,y,Color("fff2b4" if mark or edge else "de3b24"))
	var flag = material("ffffff")
	flag.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flag.albedo_texture = ImageTexture.create_from_image(pixels)
	flag.cull_mode = BaseMaterial3D.CULL_DISABLED
	if enabled:
		flag.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var q = QuadMesh.new()
	q.size = Vector2(2.88,1.68)
	var face = mesh(q, Vector3(0,2.84,0),flag)
	face.rotation.y = PI*.5
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func bay_color(c, effect):
	if not bay_swatch.has(c):
		var m = ShaderMaterial.new()
		m.shader = preload("res://shaders/harbor_ground.gdshader")
		m.set_shader_parameter("paint",Color(c))
		m.set_shader_parameter("effect",effect)
		if bay_cloud_texture:
			m.set_shader_parameter("cloud_pattern",bay_cloud_texture)
		bay_swatch[c] = m
	return bay_swatch[c]


func bay_valley():
	var effect = {168:1 if enabled else 0,169:3 if enabled else 2,170:5 if enabled else 4}[id]
	var hills = bay_color("205764",effect)
	var forest = bay_color("13423c",effect)
	box(Vector3(0,-.34,-33.),Vector3(110,.6,95),bay_color("307985",effect))
	for j in range(2,-1,-1):
		var dist = [12.,25.,46.][j] + (15. if id == 170 else 0.)
		var r = [6.5,12.,21.][j]
		var height = [4.8,9.,17.][j] if id != 169 else [7.2,11.,16.][j]
		for sign_x in [-1.,1.]:
			var center = sign_x*(r+.7) + r * [-.56,.56,-.41][j]
			if id == 169:
				center = sign_x*r*.95
			var hill = ball(Vector3(center,-.15,7.-dist),r,hills,null,14)
			hill.scale = Vector3(1.,height/r,.48)
			for k in range(-5,6):
				var x = k*.158
				var y = .95 * height*sqrt(1.-x*x)
				var p = Vector3(center+r*x,y-.27,7.-dist)
				pipe(p,0.,.55,.9+rng.randf_range(.8,2.9),forest,null,6)
	if id == 170:
		var tower = beacon()
		tower.position = Vector3(0,.42,-8.95)
		for part in tower.get_children():
			part.material_override = bay_color(part.material_override.albedo_color.to_html(false),effect)
		aim(Vector3(0,5.,4.),Vector3(0,5.,-9.))
		for h in [0,2,4,6,8]:
			var where = cam.unproject_position(Vector3(1.55,h+.42,-8.95))
			label("—  %d m" % h,where-Vector2(0,13),18)
	else:
		var eye = Vector3(0,8.4 if id == 169 else 4.9,7.)
		aim(eye,Vector3(0,4.3,-15.))
		for x in [-2.8,2.8]:
			pipe(eye+Vector3(x,-2.04,-4.5),.14,.19,1.24,"3b2e39")
		box(eye+Vector3(0,-1.48,-4.5),Vector3(11.,.13,.15),"483738")


func bay_rays():
	box(Vector3(0,-.18,-5),Vector3(37,.32,43),"30535e")
	for k in range(-8,9):
		var x = k*1.75
		evergreen(Vector3(x,0,-9.-rng.randf_range(0.,2.)),rng.randf_range(1.25,1.9))
	for m in trees:
		for part in m.get_children():
			part.material_override = mat("153949")
	var tower = beacon()
	tower.position.x = -6.
	aim(Vector3(0,2.4,7.),Vector3(0,3.9,-7.))
	var fog = ShaderMaterial.new()
	fog.shader = preload("res://shaders/harbor_shafts.gdshader")
	fog.set_shader_parameter("beam_strength",1. if enabled else 0.)
	var q = QuadMesh.new()
	q.size = Vector2(2,2)
	var glass = mesh(q, Vector3.ZERO, fog)
	glass.extra_cull_margin = 60.
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func bay_projection():
	var img = Image.create_empty(128,128,false,Image.FORMAT_L8)
	for j in 128:
		for i in 128:
			var d = Vector2(i-64,j-64)
			var mass = .0
			for center in [Vector2(-16,-23),Vector2(-25,16),Vector2(5,28),Vector2(22,-8)]:
				mass = maxf(mass,1.-smoothstep(13.,34.,d.distance_to(center)))
			img.set_pixel(i,j,Color(mass,mass,mass))
	bay_cloud_texture = ImageTexture.create_from_image(img)
	var effect = 6 if enabled else 0
	box(Vector3(0,-.3,0),Vector3(72,.25,50),bay_color("2ca8b4",effect))
	for i in range(-6,7):
		var p = Vector3(i*2.,-.1,-4.7+cos(i*.84))
		ball(p,4.1,bay_color("e6ba73",effect),null,14).scale.y=.23
		ball(p+Vector3(0,.22,-1.15),3.75,bay_color("9eb84c",effect),null,14).scale.y=.27
		pipe(p+Vector3(0,2.3,-2.),0.,1.,3.2,bay_color("286355",effect),null,7)
		for j in 3:
			box(Vector3(i*1.23,.0,1.5+j*1.8+sin(i)),Vector3(.43,.02,.06),bay_color("a2e1de",effect))
	for i in range(-5,5):
		box(Vector3(.4,.59,i),Vector3(2.4,.24,.95),bay_color("b17440" if i%2 else "d49b5e",effect))
	aim(Vector3(0,12.,10.),Vector3(0,0,-.56))
	sun.rotation_degrees = Vector3(-74,-56,0)


func bay_houses():
	bay_night()
	env.ambient_light_energy = .095
	sun.rotation_degrees = Vector3(-29,-52,0)
	sun.light_color = Color("9dbdff")
	sun.light_energy = .91 if enabled else 0.
	box(Vector3(0,-.19,0),Vector3(50,.35,40),"6e8e84")
	for i in [-1.,1.]:
		var p = Vector3(i*2.57,.0,-4.)
		house(p,1.)
		for x in [-1.,1.]:
			box(p+Vector3(.99*x,1.49,1.65),Vector3(.52,.85,.035),material("ffb852",.56,.0,1.25))
			box(p+Vector3(.99*x,1.49,1.69),Vector3(.05,.85,.035),"593332")
	for x in [-4.7,-1.6,1.5]:
		pipe(Vector3(x,.52,.85),.11,.155,1.04,"d6bf98")
	pipe(Vector3(-1.6,1.1,.85),.18,.18,.14,"d5a852")
	aim(Vector3(0,2.88,8.),Vector3(0,1.45,-3.))


func bay_door():
	box(Vector3(0,-.28,-1),Vector3(30,.52,20),"425567")
	box(Vector3(0,2.9,-5),Vector3(21,6.,2.5),"1b3040")
	box(Vector3(0,2.1,-3.72),Vector3(4.15,4.2,.15),"101f26")
	for i in [-1.,1.]:
		box(Vector3(i*2.14,2.1,-3.56),Vector3(.24,4.25,.28),"935532")
		for j in 3:
			ball(Vector3(i*(4.4+j*1.5),.61,-3.45),1.44,"283745",null,7).scale.y=1.4
		crate(Vector3(i*2.93,0,-1.95),1.32)
	box(Vector3(0,4.25,-3.56),Vector3(4.54,.28,.32),"b26d41")
	box(Vector3(0,3.86,-3.52),Vector3(.75,.14,.18),material("ffcd62",.8,0,1.7))
	bay_precipitation()
	bay_overlay = label("",Vector2(18,12),24,Color("ffcf80"))
	aim(Vector3(0,2.26,6.3),Vector3(0,1.74,-3.))


func bay_wind():
	box(Vector3(0,-.16,0),Vector3(24,.3,25),"62953e")
	for i in 180:
		var base = joint(Vector3(rng.randf_range(-6.,6.),0,rng.randf_range(-1.3,2.1)))
		var h = rng.randf_range(.44,1.18)
		pipe(Vector3(0,h*.5,0),.0,.081,h,"b3df4a" if i%2 else "88c538",base,4)
		bay_gust.append([base,rng.randf_range(.0,TAU)])
	pipe(Vector3(-2.65,1.95,-1.),.066,.1,3.9,"4a3846")
	bay_flag = joint(Vector3(-2.65,3.78,-1.))
	box(Vector3(0,-.87,0),Vector3(.66,1.74,.11),"f24c2f",bay_flag)
	box(Vector3(0,-1.3,0),Vector3(.67,.3,.12),"ffe597",bay_flag)
	pipe(Vector3(1.,.78,-1.45),.38,.48,1.56,"654450")
	pipe(Vector3(1.,1.42,-1.45),.46,.46,.28,"e7ae63")
	for k in 9:
		bay_smoke.append(ball(Vector3.ZERO,.29,"fff3db",null,8))
	aim(Vector3(0,2.45,6.7),Vector3(0,2.,0))
	bay_overlay = label("",Vector2(204,10),21,Color("ffcf80"))


func bay_breeze():
	var push = sin(clock*3.45)
	bay_overlay.text = "Gust    %s" % ("→" if push>0 else "←")
	for item in bay_gust:
		var local = sin(3.3*clock + item[1])
		item[0].rotation.z = -.74*(push+.12*local if enabled else local)
	bay_flag.rotation.z = 1.22*(push if enabled else sin(2.7*clock + 1.6))
	for k in bay_smoke.size():
		var u = fposmod(k/9. + clock*.56,1.)
		var drift = push if enabled else sin(clock*2.2-2.2)
		bay_smoke[k].position = Vector3(1.+u*2.25*drift,1.67+u*2.31,-1.45)
		bay_smoke[k].scale = Vector3.ONE*(.73+u*.85)*(1.-smoothstep(.78,1.,u))


func bay_heater():
	box(Vector3(0,-.21,0),Vector3(33,.4,21),"bf875a")
	box(Vector3(0,1.,-3.5),Vector3(32,7.5,.1),"254959")
	for i in range(-9,10):
		box(Vector3(i*.61,1.04,-1.18),Vector3(.077,2.08,.074),"bd8d51")
	for y in [.61,1.25,1.94]:
		box(Vector3(0,y,-1.12),Vector3(15,.092,.09),"fff2c6")
	box(Vector3(0,.23,.67),Vector3(2.18,.48,1.18),"353847")
	for k in 9:
		box(Vector3((k-4)*.227,.48,.67),Vector3(.16,.08,1.04),material("ff681e",.8,0.,2.))
	lantern(Vector3(0,.62,.8),"ff641e",3.,2.4)
	aim(Vector3(0,2.13,5.4),Vector3(0,1.14,0))
	var point = cam.unproject_position(Vector3(0,.52,.67))
	var size = cam.unproject_position(Vector3(1.22,2.52,.67))-point
	bay_mask = ShaderMaterial.new()
	bay_mask.shader = preload("res://shaders/harbor_heat.gdshader")
	bay_mask.set_shader_parameter("heater",point/Vector2(576,324))
	bay_mask.set_shader_parameter("extent",size.abs()/Vector2(576,324))
	var quad = ColorRect.new()
	quad.size = Vector2(576,324)
	quad.material = bay_mask
	quad.visible = enabled
	add_child(quad)
