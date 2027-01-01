extends "res://base.gd"
## Coastal workshop. The player can walk between the lamps and retrieve rings.
var orb
var key
var door
var spot
var stone
var sample
var panel
var material_cases = [
	17,
	19,
	20,
	62,
	63,
	66,
	68,
	69,
	70,
	75,
	76,
	77,
	94,
	95,
	96,
	97,
	98,
	99,
	100,
	101,
	105,
	110,
	111,
	112,
	113,
	114,
	115,
	116,
	118,
	120,
	121,
	124,
	137,
	149,
	152,
	254,
	255,
	264,
	265,
	271,
	272,
	282,
	309,
	468,
	469,
	472
]


func pattern(kind):
	if textures.has(kind):
		return textures[kind]
	var image = Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var u = x / 128.0
			var v = y / 128.0
			var p = sin(4 * TAU * u) * sin(4 * TAU * v)
			var h = clamp(.5 + .5 * p, 0., 1.)
			var normal = (
				Vector3(-cos(4 * TAU * u) * sin(4 * TAU * v), -sin(4 * TAU * u) * cos(4 * TAU * v), 1)
				. normalized()
			)
			var col = Color(h, h, h)
			match kind:
				"normal":
					col = Color(.5 + .5 * normal.x, .5 + .5 * normal.y, .5 + .5 * normal.z)
				"bent":
					col = Color(.5 + .45 * normal.x, .5 + .45 * normal.y, .85)
				"cloth":
					col = Color("e6ba68") if p > .0 else Color("227e81")
				"mask":
					col = Color(1, 1, 1, 1 if p > .1 else 0)
				"cookie":
					col = Color.WHITE if x % 25 > 8 and y % 30 > 6 else Color.BLACK
				"brick":
					var mortar = (x + (32 if y % 64 > 31 else 0)) % 64 < 3 or y % 32 < 3
					col = Color("362536") if mortar else Color("bf6b3b").lightened(.095 * p)
			image.set_pixel(x, y, col)
	image.generate_mipmaps()
	var t = ImageTexture.create_from_image(image)
	textures[kind] = t
	return t


func sky_map():
	# Linear floating-point radiance, including a bright rectangle above the horizon.
	var pano = Image.create_empty(256, 128, false, Image.FORMAT_RGBAF)
	for y in 128:
		for x in 256:
			var a = Color(.018, .025, .044) if y > 65 else Color(.31, .57, .87)
			if y > 22 and y < 51 and x % 67 < 18:
				a = Color(8, 5, 2.3) if enabled else Color.WHITE
			pano.set_pixel(x, y, a)
	var sky = PanoramaSkyMaterial.new()
	sky.panorama = ImageTexture.create_from_image(pano)
	env.sky.sky_material = sky


func build(n, side, vp):
	super.build(n, side, vp)
	var gi = id in [1, 2, 13, 14, 16, 27, 39, 279]
	sun.light_energy = 0.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bfd1eb")
	env.ambient_light_energy = .11 if gi else .38
	if id == 15:
		env.ambient_light_source = (
			Environment.AMBIENT_SOURCE_SKY if enabled else Environment.AMBIENT_SOURCE_DISABLED
		)
	if id in [19, 20]:
		if id == 20:
			sky_map()
		if id == 19 and not enabled:
			env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	if id in [1, 2, 13, 14, 16, 27, 39, 279]:
		env.sdfgi_enabled = enabled if id not in [13, 16, 39] else true
		env.sdfgi_use_occlusion = enabled if id in [16, 39] else true
		env.sdfgi_read_sky_light = id in [16, 39]
		env.sdfgi_bounce_feedback = (1.0 if enabled else 0.0) if id == 13 else .7
		env.sdfgi_energy = 1.85
		env.sdfgi_min_cell_size = .106
	if active([11]):
		env.ssil_enabled = true
		env.ssil_intensity = 4.0
	if active([56, 57, 63]):
		env.ssao_enabled = true
		env.ssao_radius = .9
		env.ssao_intensity = 4.
		env.ssao_light_affect = .87
	if active([66]):
		env.ssr_enabled = true
		env.ssr_max_steps = 144
	if active([68, 69, 70]) or id == 70:
		var probe = ReflectionProbe.new()
		probe.size = Vector3(9, 5, 11)
		probe.position = Vector3(0, 2, 0)
		probe.interior = true
		probe.enable_shadows = true
		probe.box_projection = enabled if id == 70 else true
		probe.intensity = 1.45
		add_child(probe)
	var floor_mat = material("705147", .54, .15)
	if id in [66, 68, 69, 70, 75, 77]:
		floor_mat = material("697a89", .31 if active([75]) else .045, .78)
		if id == 77 and not enabled:
			floor_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	box(Vector3(0, -.18, 0), Vector3(12, .36, 13), floor_mat)
	for i in range(-5, 6):
		box(Vector3(i, .002, 0), Vector3(.012, .004, 12), "412d2b")
	box(Vector3(0, 2.35, -3.8), Vector3(11, 5, .55), "355460")
	box(Vector3(4.9, 2, 0), Vector3(.6, 5, 11), "536676")
	box(Vector3(-4.9, 2, 0), Vector3(.6, 5, 11), "A03424")
	box(Vector3(0, 4.8, 0), Vector3(12, .5, 13), "382c32")
	for i in range(-4, 5, 2):
		box(Vector3(i, 2.2, -3.45), Vector3(.15, 4.6, .19), "422e2a")
		box(Vector3(i, 4.35, 0), Vector3(.23, .3, 10), "5f3d32")
	for h in [.23, 1.04, 3.83]:
		box(Vector3(0, h, -3.25), Vector3(10, .15, .16), "a76d43")
	for j in [-1, 1]:
		for x in 2:
			for y in 3:
				box(
					Vector3(j * 2.95 + .51 * x - .26, 1.72 + y * .62, -3.25),
					Vector3(.45, .56, .1),
					material("ffc487", .5, 0, 2.3 if id != 27 else 9.)
				)
		crate(Vector3(j * 3.49, 0, -1.72), 1.31)
		crate(Vector3(j * 3.37, 1.31, -1.74), .84)
		if id != 28 or enabled:
			var q = Vector3(j * 2.27, 2.68, -.72)
			beam(q, q + Vector3.UP * 1.8, .029, "22202b")
			pipe(q + Vector3.UP * .19, .09, .32, .24, "795138")
			ball(q, .155, material("ffd27d", .35, .0, 5.))
		if not gi or id == 27:
			lantern(Vector3(j * 2.27, 2.6, -.72), "ffab56", 2.8 if id != 27 else .0, 4.)
	key = lantern(Vector3(-1.9, 2.9, 1.8), "ffd499", 6.3, 8.5)
	key.shadow_enabled = id != 43 or enabled
	if id in [23, 270]:
		key.visible = enabled
	if id in [41]:
		key.light_color = Color("8ac7ff") if enabled else Color("ff832e")
	if id == 274:
		key.omni_attenuation = 2. if enabled else .35
	if id == 283 and enabled:
		key.light_cull_mask = 1
	if id == 29:
		key.position = Vector3(-2.28, 2.5, -.72) if enabled else Vector3(2., .6, 2.7)
	if active([24]):
		var area = AreaLight3D.new()
		area.area_size = Vector2(2.5, 1.)
		area.light_energy = 8.
		add_child(area)
		area.position = Vector3(1, 2.8, 1.8)
		area.look_at(Vector3(0, 1, 0))
	if id in [26, 171, 172, 173, 183]:
		spot = SpotLight3D.new()
		add_child(spot)
		spot.position = Vector3(-2.8, 3.8, 1.)
		spot.look_at(Vector3(.63, .25, -1.2))
		spot.light_energy = 36.
		spot.light_color = Color("ffd29e")
		spot.spot_range = 11.5
		spot.spot_angle = 22.
		spot.shadow_enabled = true
		if active([26]):
			spot.light_projector = pattern("cookie")
		if active([171, 172, 173, 183]):
			env.volumetric_fog_enabled = true
			env.volumetric_fog_length = 15.
			env.volumetric_fog_density = .103 if id != 183 else .054
			env.volumetric_fog_ambient_inject = 0.13
			spot.light_volumetric_fog_energy = 4.5
			key.light_volumetric_fog_energy = 0.1
	if active([30, 31]):
		lantern(Vector3(.2, 1.91, -1.7), "5debff", 11., 4.)
	if active([30, 32]):
		lantern(Vector3(2., 1.47, 1.1), "b7c7ff", 6., 6.)
	if id == 27:
		key.light_energy = .28
	if id in [1, 2, 13, 14, 16, 27, 39, 279]:
		box(
			Vector3(-1.51, 1.55, -.39),
			Vector3(.33, 3.1, 4.7),
			material("ff2914", .95, 0, 2.2 if id == 27 else 0.)
		)
		key.position = Vector3(-.91, 2.4, 1.28)
		key.light_energy = .28 if id == 27 else 12.
		key.light_indirect_energy = 3.
		door = box(Vector3(0, 2.05, .97), Vector3(1.48, .25, 1.73), "402a2a")
		door.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	if id in [30, 31, 32, 28, 29, 171, 172, 173, 183, 282, 252, 34]:
		crate(Vector3(1.57, 0, -.2), .97)
	else:
		showpiece()
	if id in [34, 252]:
		for l in 12:
			lantern(Vector3((l % 6) - 2.5, 1.8, (l / 6) * 2 - 2), "73c9ff", 3., 3.)
		if enabled:
			viewport.debug_draw = Viewport.DEBUG_DRAW_CLUSTER_OMNI_LIGHTS
	if active([282]):
		panel = pipe(Vector3.ZERO, .58, .58, .009, "201a25")
		panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if id == 282:
		key.shadow_enabled = false
	courier(Vector3.ZERO)
	if id == 283:
		for part in actor.find_children("*", "MeshInstance3D", true, false):
			part.layers = 2
	if id == 309 and enabled:
		for obj in actor.find_children("*", "MeshInstance3D", true, false):
			var outline = material("130d1e")
			outline.grow = true
			outline.grow_amount = .026
			outline.cull_mode = BaseMaterial3D.CULL_FRONT
			obj.material_overlay = outline
	ring(Vector3(2.46, .91, 1.28))
	ring(Vector3(-2.38, .91, 1.28))
	if id in [1, 2, 13, 14, 16, 27, 39, 279]:
		for item in find_children("*", "MeshInstance3D", true, false):
			if item != door and not actor.is_ancestor_of(item) and item not in rings:
				item.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	if id == 55:
		key.shadow_normal_bias = 1. if enabled else 7.
	if id == 47:
		key.shadow_blur = 4. if enabled else .0
	if id == 48:
		key.light_size = .63 if enabled else 0.
	if id == 63 and sample:
		sample.disable_specular_occlusion = not enabled
	if id == 223:
		viewport.use_taa = true
		if enabled:
			viewport.debug_draw = Viewport.DEBUG_DRAW_MOTION_VECTORS
	if id in [127, 128] and enabled:
		var decal = Decal.new()
		add_child(decal)
		decal.position = Vector3(0, 1.3, .96)
		decal.rotation_degrees.x = 90.
		decal.size = Vector3(1.6, 1.44, 1.6)
		decal.texture_albedo = pattern("mask")
		decal.modulate = Color("c53021")
	if id == 129 and enabled:
		box(Vector3(0, 1.22, .888), Vector3(.38, .38, .018), "e65c21").rotation.z = .785398
	if id == 443 and enabled:
		var lut = GradientTexture1D.new()
		lut.gradient = Gradient.new()
		lut.gradient.colors = PackedColorArray([Color("180e2d"), Color("95b4fc"), Color("fff2c5")])
		lut.gradient.offsets = PackedFloat32Array([0., .5, 1.])
		env.adjustment_enabled = true
		env.adjustment_color_correction = lut
	if id == 459:
		var physical = CameraAttributesPhysical.new()
		physical.frustum_focus_distance = 5.3
		physical.exposure_aperture = 1.4 if enabled else 16.
		physical.frustum_focal_length = 36.
		cam.attributes = physical
	if id == 447:
		env.glow_enabled = enabled
		env.glow_intensity = 2.8
	if id in [437, 438, 439, 440, 441]:
		env.tonemap_exposure = 2.65
		env.tonemap_mode = (
			(
				{
					439: Environment.TONE_MAPPER_ACES,
					440: Environment.TONE_MAPPER_FILMIC,
					441: Environment.TONE_MAPPER_AGX
				}
				. get(id, Environment.TONE_MAPPER_REINHARDT)
			)
			if enabled
			else Environment.TONE_MAPPER_LINEAR
		)
	if id in [444, 445, 450, 451, 467]:
		var attr = CameraAttributesPractical.new()
		cam.attributes = attr
		if id == 444:
			attr.auto_exposure_enabled = enabled
			attr.auto_exposure_speed = 2.
			attr.exposure_multiplier = .3
		if id == 445:
			attr.exposure_multiplier = pow(2., -(-1.5 if enabled else 0.))
		if active([450, 451, 459, 467]):
			attr.dof_blur_far_enabled = true
			attr.dof_blur_far_distance = 5.1
			attr.dof_blur_far_transition = 1.0
			attr.dof_blur_amount = .51


func showpiece():
	sample = material("f4e8cd", .41)
	if id in [1, 2, 13, 14, 16, 27, 39, 279]:
		sample = material("fefcf2", .95)
	if id in [19, 20, 66, 68, 69, 70, 75, 76, 77, 95, 110, 111, 112, 113, 120]:
		sample = material("cc7442", .27, .81)
	if id == 75:
		sample.roughness = .52 if enabled else .045
	if id == 95 and not enabled:
		sample.metallic = .0
		sample.roughness = .91
	if id == 77 and not enabled:
		sample.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if id in [94, 271, 272] and not enabled:
		sample.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if active([96]):
		sample.albedo_color = Color("05a598")
	if active([97, 100, 101]) or id == 98:
		sample.normal_enabled = true
		sample.normal_texture = pattern("normal")
		sample.normal_scale = 1.4
	if active([99]):
		sample.roughness_texture = pattern("height")
		sample.roughness = 1.
	if active([100, 101]):
		sample.heightmap_enabled = true
		sample.heightmap_texture = pattern("height")
		sample.heightmap_scale = 12.
		sample.heightmap_deep_parallax = id == 101
	if active([17]):
		sample.bent_normal_enabled = true
		sample.bent_normal_texture = pattern("bent")
	if active([110]):
		sample.clearcoat_enabled = true
		sample.clearcoat_roughness = .035
		sample.clearcoat = 1.
	if active([111]):
		sample.anisotropy_enabled = true
		sample.anisotropy = .94
	if active([112]):
		sample.rim_enabled = true
		sample.rim = .89
	if active([114, 115, 116, 118]):
		sample.subsurf_scatter_enabled = true
		sample.subsurf_scatter_strength = 1.
		sample.subsurf_scatter_skin_mode = true
		sample.subsurf_scatter_transmittance_enabled = true
		sample.subsurf_scatter_transmittance_color = Color("ff6642")
		sample.subsurf_scatter_transmittance_depth = .91
		sample.subsurf_scatter_transmittance_boost = 1.
	if id in [114, 115, 116, 118]:
		lantern(Vector3(1.13, 1.63, -1.2), "ffd387", 19., 5.)
		key.light_energy = .58
	if active([116, 118, 265]):
		sample.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sample.albedo_color.a = .42
	if id in [264, 205]:
		sample.albedo_texture = pattern("mask")
		if id == 205 or enabled:
			sample.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		if id == 205:
			viewport.msaa_3d = Viewport.MSAA_4X
			if enabled:
				sample.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	if id in [105, 124, 254, 255]:
		sample.albedo_texture = pattern("brick")
		sample.uv1_scale = Vector3(2.2, 1., 1.) if enabled else Vector3(.56, 1., 1.)
		if id == 105:
			sample.uv1_triplanar = enabled
			sample.uv1_scale = Vector3.ONE * 1.5
		if id == 124:
			sample.texture_repeat = enabled
			sample.uv1_scale = Vector3(3., 2., 1.)
	if active([98, 121, 106]):
		sample.detail_enabled = true
		sample.detail_albedo = pattern("cloth")
		sample.detail_normal = pattern("normal")
		sample.detail_mask = pattern("height")
		sample.uv1_scale = Vector3(3., 2., 1.)
	if active([272]):
		sample.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	if id == 271:
		sample.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if id == 120 and not enabled:
		sample.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if id == 246:
		sample.cull_mode = BaseMaterial3D.CULL_BACK if enabled else BaseMaterial3D.CULL_DISABLED
		sample.albedo_texture = pattern("mask")
		sample.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	if id == 243:
		# A depth-disabled model shows through this vertical foreground plank.
		box(Vector3(.48, 1.25, 1.11), Vector3(.49, 2.5, .09), "19706d")
		sample.no_depth_test = not enabled
		sample.render_priority = 10
		sample.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if id in [151, 152]:
		var surface = CylinderMesh.new()
		surface.radial_segments = 8
		surface.top_radius = .76
		surface.bottom_radius = .88
		surface.height = 1.65
		var tool = SurfaceTool.new()
		tool.create_from(surface, 0)
		if not enabled:
			tool.deindex()
			tool.generate_normals()
		orb = mesh(tool.commit(), Vector3(0, 1.25, 0), sample)
		return
	if active([468, 469]):
		sample.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		sample.specular_mode = BaseMaterial3D.SPECULAR_TOON
	if (
		id
		in [
			64,
			239,
			240,
			102,
			103,
			104,
			107,
			108,
			109,
			125,
			126,
			130,
			131,
			132,
			134,
			135,
			136,
			137,
			195,
			211,
			212
		]
	):
		stone = ShaderMaterial.new()
		stone.shader = preload("res://shaders/stone.gdshader")
		stone.set_shader_parameter("mode", id if enabled else 0)
		var plane = PlaneMesh.new()
		plane.size = Vector2(4.8, 3.6)
		plane.subdivide_width = 1 if (not enabled and id == 103) else 110
		plane.subdivide_depth = plane.subdivide_width
		var surface = plane
		if id == 103:
			stone.set_shader_parameter("mode", 102)
		if id == 108:
			var a = plane.get_mesh_arrays()
			var colors = PackedColorArray()
			for v in a[Mesh.ARRAY_VERTEX]:
				colors.append(Color(smoothstep(-1., 1., v.x + .48 * v.z), 0, 0))
			a[Mesh.ARRAY_COLOR] = colors
			surface = ArrayMesh.new()
			surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		orb = mesh(surface, Vector3(0, .8, 0), stone)
		orb.rotation.x = .51
	else:
		pipe(Vector3(0, .137, 0), 1.21, 1.30, .274, "553e37", null, 32)
		pipe(Vector3(0, .305, 0), 1.14, 1.23, .075, material("de984d", .3, .71), null, 32)
		orb = ball(Vector3(0, 1.235, 0), .88, sample, null, 8 if active([149, 472]) else 64)


func tick(frame, keys, manual):
	var center = id in [30, 31, 32, 28, 29, 171, 172, 173, 183, 282, 309]
	update_player(
		frame,
		keys,
		manual,
		Vector3(-.91 if center else -2.55, .025, 1.14),
		Vector3(1.82 if center else .84, 0, 0)
	)
	if center:
		actor.rotation.y = -1.1
	if id == 2 or id == 444:
		key.light_energy = .18 if frame < 43 else 10.
	if id == 2:
		key.light_bake_mode = Light3D.BAKE_DYNAMIC
	if panel:
		panel.position = Vector3(actor.position.x, .022, actor.position.z)
	var eye = Vector3(2.74, 2.48, 5.8)
	if center:
		eye = Vector3(.5, 1.65, 5.3)
	if id in material_cases:
		eye = Vector3(1.36, 1.86, 3.14)
	if stone:
		eye = Vector3(.62, 2.93, 3.71)
		stone.set_shader_parameter("clock", clock)
	if id in [66, 68, 69, 70, 75, 76, 77, 101, 110, 111, 114, 118]:
		eye.x += sin(clock * 2.1) * 1.32
		eye.z = 4.03
	if id in [1, 2, 13, 14, 16, 27, 39, 279]:
		eye = Vector3(1.96, 1.88, 4.62)
	if id == 467 and enabled:
		cam.attributes.dof_blur_far_distance = 4.5 + smoothstep(.5, 2., clock) * 6.
		cam.attributes.dof_blur_near_enabled = true
		cam.attributes.dof_blur_near_distance = cam.attributes.dof_blur_far_distance - 1.
	aim(eye, Vector3(0, 1.02 if not stone else .76, 0))
