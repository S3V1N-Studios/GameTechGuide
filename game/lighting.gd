extends "res://base.gd"
## The workshop's lighting stages. Unrelated workshop replays use their original setup.
const LIGHT_EXAMPLES = [
	1, 2, 11, 13, 14, 15, 16, 17, 23, 24, 26, 27, 28, 29, 30, 31, 32, 34, 39, 41,
	43, 47, 48, 55, 56, 57, 63, 66, 68, 69, 70, 75, 77, 270, 274, 279, 282, 283
]
const GOLD_INK = Color("ffb83e")
const MINT_INK = Color("39dfc6")
const STAGE_BLUE = "273e56"
var stage_lamp: Light3D
var stage_fill: Light3D
var stage_edge: Light3D
var stage_target: Node3D
var stage_probe: ReflectionProbe
var stage_note: Label
var inset_view: SubViewport
var inset_eye: Camera3D
var pan_offset := 0.0


func build_lighting():
	sun.light_energy = 0.
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("102134")
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c5d9f3")
	env.ambient_light_energy = .24
	cam.fov = 42.
	match id:
		1, 11, 14, 15, 27: _ball_study()
		2, 13, 39, 279: _partition_study()
		16, 17: _sky_opening()
		23, 24, 26, 41, 270, 274: _lamp_study()
		28, 29, 30, 31, 32, 282, 283: _portrait_study()
		34: _cluster_study()
		43, 47, 48, 55: _shadow_study()
		56, 57, 63: _occlusion_study()
		66, 68, 69, 70, 75, 77: _reflection_study()


func _caption(words, center_x, y, ink = Color.WHITE):
	var l = label(words, Vector2(center_x - 140, y), 20, ink)
	l.size = Vector2(280, 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _insert(title, debug, span = 145):
	# The secondary camera lives in the same 3D world, with an independent canvas.
	inset_view = SubViewport.new()
	inset_view.size = Vector2i(span, span)
	inset_view.world_2d = World2D.new()
	inset_view.debug_draw = debug
	inset_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(inset_view)
	inset_eye = Camera3D.new()
	inset_view.add_child(inset_eye)
	inset_eye.transform = cam.transform
	inset_eye.fov = cam.fov
	inset_eye.near = cam.near
	inset_eye.current = true
	var frame = ColorRect.new()
	frame.position = Vector2(564 - span, 12)
	frame.size = Vector2(span + 2, span + 2)
	frame.color = MINT_INK
	add_child(frame)
	var image = TextureRect.new()
	image.texture = inset_view.get_texture()
	image.position = Vector2.ONE
	image.size = Vector2(span, span)
	frame.add_child(image)
	_caption(title, 565 - span * .5, span + 14, MINT_INK)


func _key_beam(p, target, power, angle, tint = "ffe0af"):
	var light = SpotLight3D.new()
	add_child(light)
	light.position = p
	light.look_at(target)
	light.light_color = Color(tint)
	light.light_energy = power
	light.spot_angle = angle
	light.spot_range = 13.
	light.shadow_enabled = true
	return light


func _broad_light(p, target, power, size, tint):
	var light = AreaLight3D.new()
	add_child(light)
	light.position = p
	light.look_at(target)
	light.area_normalize_energy = true
	light.area_size = size
	light.light_energy = power
	light.light_color = Color(tint)
	light.area_range = 10.
	return light


func _bounce(on, strength):
	env.sdfgi_enabled = on
	env.sdfgi_use_occlusion = true
	env.sdfgi_read_sky_light = false
	env.sdfgi_min_cell_size = .075
	env.sdfgi_energy = strength
	env.sdfgi_bounce_feedback = .55
	env.ambient_light_energy = 0.
	for surface in find_children("*", "MeshInstance3D", true, false):
		surface.gi_mode = GeometryInstance3D.GI_MODE_STATIC


func _ball_study():
	var center = Vector3(0, .88, 0)
	var white = material("f3f2ee", .88)
	white.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	stage_target = ball(center, .86, white, null, 64)
	box(Vector3(0, -.18, 0), Vector3(10, .36, 10), "c4c5c3")
	var back_wall = box(Vector3(0, 2., -2.6), Vector3(11, 4.1, .35), STAGE_BLUE)
	# A fixed low-power fill survives SDFGI replacing the environment ambient term.
	stage_fill = lantern(Vector3(2.3, 2.75, 3.2), "d7e9ff", 1.45, 8.)
	stage_fill.light_bake_mode = Light3D.BAKE_DISABLED
	stage_fill.light_specular = 0.
	stage_lamp = lantern(Vector3(-.46, 2.9, -.08), "fff5e7", 3.6, 6.)
	stage_lamp.light_indirect_energy = 2.3
	stage_lamp.shadow_enabled = true
	aim(Vector3(1.6, 1.52, 3.42), Vector3(-.22, .88, 0))
	if id == 15:
		stage_fill.visible = false
		env.background_mode = Environment.BG_SKY
		sky_mat.sky_horizon_color = Color("9acaf9")
		sky_mat.ground_horizon_color = Color("617fa0")
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY if enabled else Environment.AMBIENT_SOURCE_DISABLED
		env.ambient_light_energy = .85
		stage_lamp.position = Vector3(-2.2, 2.3, .05)
		stage_lamp.light_energy = 6.5
		box(Vector3(-3.3, 1.6, -1.3), Vector3(3.4, 3.3, .2), "384555")
		box(Vector3(2.1, 1.6, -1.3), Vector3(5.14, 3.3, .2), STAGE_BLUE)
		box(Vector3(-1., .62, -1.3), Vector3(1.3, 1.3, .2), STAGE_BLUE)
		for x in [-1.6, -.47]:
			box(Vector3(x, 2.1, -1.15), Vector3(.075, 2., .17), "986748")
		box(Vector3(-1., 1.7, -1.15), Vector3(1.3, .075, .2), "986748")
		# Open the top corner to the actual sky.
		back_wall.position.y -= 2.7
		aim(Vector3(.4, .67, 3.45), Vector3(-.28, 1.12, 0))
		return
	var wall = material("858585", .96)
	if active([14]):
		# Same Rec.709 linear luminance as the painted red panel.
		wall.albedo_color = Color("fb362f")
	elif id == 14:
		var luminance = Color("fb362f").srgb_to_linear().get_luminance()
		wall.albedo_color = Color(luminance, luminance, luminance).linear_to_srgb()
	if id == 11:
		wall = material("ff7928", .9, 0., 1.7)
		env.ssil_enabled = enabled
		env.ssil_intensity = 6.
		env.ssil_radius = 2.4
		env.ambient_light_energy = .055
	elif id == 27:
		wall = material("ff786b", .9, 0., 1.3)
		stage_lamp.visible = false
	var panel_size = Vector3(.26, 1.9, 2.5) if id == 27 else Vector3(.28, 4., 4.4)
	if id == 11:
		panel_size.z = 1.36
	var wall_node = box(Vector3(-1.29, panel_size.y * .5 + .035, .72 if id == 11 else -.14), panel_size, wall)
	if id == 27:
		box(wall_node.position + Vector3(-.14, 0, 0), panel_size + Vector3(.13, .16, .15), STAGE_BLUE)
	if id != 11:
		_bounce(enabled or id == 14, 1.17 if id != 27 else 1.7)
		stage_target.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC


func _partition_study():
	box(Vector3(0, -.16, 0), Vector3(10, .32, 9), "c5c8c8")
	box(Vector3(0, 1.6, -2.4), Vector3(9, 3.2, .3), "becbce")
	for edge in [-3.2, 3.2]:
		box(Vector3(edge, 1.6, 0), Vector3(.3, 3.2, 5.), "9fadb8")
	var source = Vector3(-1.65, 1.35, -.43)
	# A very dim ambient-independent fill keeps the unlit geometry legible.
	stage_fill = lantern(Vector3(1., 3., 2.7), "b4d9ff", .34, 8.)
	stage_fill.light_bake_mode = Light3D.BAKE_DISABLED
	if id == 13:
		box(Vector3(-1., 1.4, 1.), Vector3(.34, 2.8, 3.5), "e1e2dc")
		box(Vector3(.86, 1.4, -.65), Vector3(.34, 2.8, 3.4), "e1e2dc")
		box(Vector3(0, 1.4, 2.6), Vector3(6.4, 2.8, .3), "becbce")
		source = Vector3(-2.36, .97, 1.22)
		aim(Vector3(0., 9.4, .6), Vector3.ZERO)
		_caption("First turn", 180, 13, GOLD_INK)
		_caption("Far turn", 403, 284, MINT_INK)
	elif id == 39:
		box(Vector3(0, 1.53, -.62), Vector3(8., 3.06, .18), "98a9ba")
		source = Vector3(0., .38, -1.09)
		box(Vector3(0., .08, -.44), Vector3(8., .16, .16), "798b99")
		aim(Vector3(1.37, 1.12, 2.38), Vector3(0, .35, -.35))
	else:
		box(Vector3(-.7, 1.45, .77), Vector3(.3, 2.9, 2.72), "a6b2bf")
		pipe(Vector3(.63, .13, -.15), .72, .82, .26, "68818c", null, 48)
		ball(Vector3(.63, .87, -.15), .61, "eae6da", null, 48)
		aim(Vector3(.25, 1.76, 5.3), Vector3(.22, 1.13, 0))
		if id == 2:
			stage_note = _caption("Lamp off", 98, 18, GOLD_INK)
		else:
			_insert("SDFGI probes" if enabled else "Direct light", Viewport.DEBUG_DRAW_SDFGI_PROBES if enabled else Viewport.DEBUG_DRAW_DISABLED)
	stage_lamp = lantern(source, "ffcd89", 2.45 if id != 39 else 2.6, 7.)
	stage_lamp.light_indirect_energy = 3.55 if id != 39 else 2.8
	stage_lamp.light_bake_mode = Light3D.BAKE_DYNAMIC
	stage_lamp.shadow_enabled = true
	_bounce(enabled or id in [13,39], 2.2 if id == 13 else 1.55)
	if id == 13:
		env.sdfgi_bounce_feedback = 1. if enabled else 0.
	if id == 39:
		env.sdfgi_use_occlusion = enabled
		env.sdfgi_min_cell_size = .135


# Static diffuse lighting bake. The roof, wall and post meshes are all
# axis-aligned boxes, so their world bounds are exact ray-intersection shapes.
const BAKE_RESOLUTION := Vector2i(72, 60)
const SKY_RAYS := 144
var sky_floor: MeshInstance3D
var sky_occluders: Array[MeshInstance3D] = []
var sky_samples := PackedVector3Array()
var sky_visibility := PackedFloat32Array()
var sky_normals := PackedVector3Array()
var sky_pixels: Image
var blue_aperture: MeshInstance3D


func _sky_opening():
	env.ambient_light_energy = 1.1
	var slot := id == 17
	var deck := PlaneMesh.new()
	deck.size = Vector2(5., 4.) if slot else Vector2(9., 6.)
	var finish = material("ffffff")
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.texture_repeat = false
	sky_floor = mesh(deck, Vector3.ZERO, finish)
	if slot:
		sky_occluders.append(box(Vector3(.65, .52, -1.21), Vector3(2.82, 1.04, .18), "284063"))
		sky_occluders.append(box(Vector3(.68, 1.05, .1), Vector3(2.92, .26, 3.04), "456687"))
		sky_occluders.append(box(Vector3(1.68, .46, .22), Vector3(.18, .92, 2.8), "254567"))
		box(Vector3(.68, .96, 1.621), Vector3(2.89, .055, .012), "f3b754")
		blue_aperture = box(Vector3(-1.42, .67, -.75), Vector3(1.2, 1.34, .08),
			material("339cff", .8, 0, 2.4))
		blue_aperture.rotation.y = .6
		aim(Vector3(-.78, .91, 3.46), Vector3(.08, .41, 0.))
	else:
		env.background_mode = Environment.BG_SKY
		sky_occluders.append(box(Vector3(0, .57, -2.5), Vector3(11, 1.3, .2), STAGE_BLUE))
		sky_occluders.append(box(Vector3(-2., 1.84, -.22), Vector3(4., .24, 4.12), "2b676a"))
		for x in [-3.2, -.1]:
			sky_occluders.append(box(Vector3(x, .86, 1.58), Vector3(.15, 1.72, .15), STAGE_BLUE))
		for x in 9:
			box(Vector3(-.22 - x * .46, 1.84, 1.84), Vector3(.455, .24, .025),
				"e7b457" if x%2 else "45b9af")
		aim(Vector3(0., 1.75, 5.05), Vector3(0, .8, 0))
		_caption("Covered", 133, 274)
		_caption("Open sky", 442, 274)
	_bake_sky()


func _floor_point(u: float, v: float) -> Vector3:
	var size: Vector2 = sky_floor.mesh.size
	return sky_floor.to_global(Vector3((u-.5)*size.x, .001, (v-.5)*size.y))


func _sky_ray_sum(origin: Vector3, obstacles: Array[AABB]) -> Vector3:
	# Uniform solid-angle samples. The vector sum gives the mean unblocked
	# direction. Its y component integrates the diffuse cosine on this floor.
	var unblocked := Vector3.ZERO
	for ray in sky_samples:
		var hit := false
		for obstacle in obstacles:
			if obstacle.intersects_ray(origin, ray) != null:
				hit = true
				break
		if not hit:
			unblocked += ray
	return unblocked


func _sky_radiance(open_fraction: float, normal: Vector3) -> Color:
	var albedo := Color("cfc8b9").srgb_to_linear()
	if id == 16:
		return albedo * env.ambient_light_color.srgb_to_linear() * env.ambient_light_energy * open_fraction
	# Diffuse environment with a neutral upper hemisphere and a blue side
	# lobe. Steer just the lookup direction, keeping visibility fixed.
	var portal: StandardMaterial3D = blue_aperture.material_override
	var side := portal.emission.srgb_to_linear() * portal.emission_energy_multiplier
	var to_opening := blue_aperture.global_position - sky_floor.global_position
	var horizon := to_opening.slide(sky_floor.global_basis.y).normalized()
	var incidence := maxf(normal.dot(horizon), 0.)
	return albedo * (Color(.095, .14, .21) + side * incidence) * open_fraction


func _bake_sky():
	var obstacles: Array[AABB] = []
	for item in sky_occluders:
		obstacles.append(item.global_transform * item.mesh.get_aabb())
	var full_weight := 0.
	for i in SKY_RAYS:
		# Pair opposite azimuths to remove any directional bias in open sky.
		var y := (2. * floori(i * .5) + 1.) / SKY_RAYS
		var a := floori(i * .5) * 2.39996323 + (i % 2) * PI
		var r := sqrt(1. - y*y)
		sky_samples.append(Vector3(r*cos(a), y, r*sin(a)))
		full_weight += y
	var w := BAKE_RESOLUTION.x
	var h := BAKE_RESOLUTION.y
	sky_pixels = Image.create_empty(w, h, false, Image.FORMAT_RGB8)
	for row in h:
		for col in w:
			var origin := _floor_point((col+.5)/w, (row+.5)/h)
			var integral := _sky_ray_sum(origin, obstacles)
			var visibility := clampf(integral.y / full_weight, 0., 1.)
			var bent := integral.normalized() if not integral.is_zero_approx() else Vector3.UP
			sky_visibility.append(visibility)
			sky_normals.append(bent)
			if id == 16 and not enabled:
				visibility = 1.
			var normal := bent if id == 17 and enabled else Vector3.UP
			var radiance := _sky_radiance(visibility, normal)
			sky_pixels.set_pixel(col, row, radiance.linear_to_srgb())
	sky_floor.material_override.albedo_texture = ImageTexture.create_from_image(sky_pixels)


func _lamp_study():
	env.ambient_light_energy = .062
	if id == 23:
		aim(Vector3(0., 1.6, 5.), Vector3(0., 1.6, 0))
		for i in 3:
			var x = (i - 1) * 2.12
			var shape = i if enabled else 0
			var target = Vector3(x, 1.66, 0)
			var pos = target + Vector3(0., 0., .55)
			var wall = box(target, Vector3(2.04, 3.3, .08), "c0c2c0")
			var lamp
			match shape:
				0: lamp = lantern(pos, "ffdb92", .55, 3.6)
				1: lamp = _key_beam(pos, target, .55, 45., "ffdb92")
				2: lamp = _broad_light(pos, target, .55, Vector2(1.92, .16), "ffdb92")
			wall.layers = 1 << i
			lamp.light_cull_mask = wall.layers
			_caption(["Point", "Spot", "Rectangle"][shape], 109 + 179 * i, 271, GOLD_INK)
		return
	box(Vector3(0, -.12, 0), Vector3(12., .24, 9.), "4d5966")
	box(Vector3(0, 2., -1.), Vector3(11., 5., .24), STAGE_BLUE)
	aim(Vector3(0, 1.47, 4.), Vector3(0, 1.22, 0))
	match id:
		24:
			var width = 2.25 if enabled else .11
			pipe(Vector3(0, 1.25, 0), .84, .84, 2.4, material("bb9c78", .26, .78), null, 96)
			for h in [.16, 2.35]:
				pipe(Vector3(0, h, 0), .875, .875, .105, "2f5154", null, 96)
			_broad_light(Vector3(-1.6, 1.52, 2.85), Vector3(0, 1.3, 0), 1.45, Vector2(.11, width), "ffdc9e")
			_broad_light(Vector3(2.6, 3.2, .1), Vector3(0, 1.3, 0), .50, Vector2(1., 3.), "90dcff")
		26:
			box(Vector3(0, 1.5, -.73), Vector3(8., 4.6, .16), "b5aea7")
			for x in [-2.5, 2.5]:
				box(Vector3(x, 1.45, -.54), Vector3(.23, 3.2, .2), "4e3729")
			stage_lamp = _key_beam(Vector3(-.4, 1.72, 2.6), Vector3(0, 1.47, -.6), 17., 28.)
			if enabled:
				var image = Image.create_empty(128, 128, true, Image.FORMAT_RGB8)
				for y in 128:
					for x in 128:
						image.set_pixel(x, y, Color.WHITE if y % 21 < 14 and abs(x-64)>3 else Color.BLACK)
				image.generate_mipmaps()
				stage_lamp.light_projector = ImageTexture.create_from_image(image)
		41:
			box(Vector3(0, 1.3, 0), Vector3(3.2, 2., .1), "212930")
			box(Vector3(0, 1.3, .06), Vector3(2.98, 1.8, .04), "a6a6a6")
			for i in 5:
				box(Vector3((i-2)*.48, .77, .095), Vector3(.47, .35, .025), Color.WHITE * (.2 + .2*i))
			# Query Godot's own color calculation in physical units. Restore
			# immediately so neither this light nor another scene changes scale.
			var flag = "rendering/lights_and_shadows/use_physical_light_units"
			var prior = ProjectSettings.get_setting(flag)
			ProjectSettings.set_setting(flag, true)
			var light = OmniLight3D.new()
			light.light_temperature = 11500 if enabled else 2800
			var tint = light.get_correlated_color()
			light.free()
			ProjectSettings.set_setting(flag, prior)
			lantern(Vector3(0., 1.55, 2.75), tint, 1.97, 12.)
		270:
			box(Vector3(0, 1.44, -.75), Vector3(4.5, 2.7, .1), "7c8995")
			for x in [-1., 1.]:
				box(Vector3(x, 1.27, -.6), Vector3(1.52, 1.75, .15), "e2e0d9")
			box(Vector3(.025, 1.55, .27), Vector3(.14, 3.1, 2.04), "47616d")
			stage_lamp = lantern(Vector3(-1.1, 1.65, .96), "ffcf79", 4. if enabled else 0., 6.)
			stage_lamp.shadow_enabled = true
			_caption("Exposed", 174, 264)
			_caption("Blocked", 394, 264)
		274:
			# Two real point lights. Separate masks isolate the tests while
			# keeping the visible cards and their shading properties identical.
			for i in 2:
				var x := (i - .5) * 2.55
				var layer := 1 << (i + 1)
				var matte = material("acacac", 1.)
				matte.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
				matte.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
				matte.disable_ambient_light = true
				var card = box(Vector3(x, 1.25, 0), Vector3(2., 1.72, .09), matte)
				card.layers = layer
				var center := _card_face(card)
				var source = lantern(center + Vector3.BACK * (i + 1.), "ffffff", 1., 256.)
				source.light_cull_mask = layer
				source.omni_attenuation = 2. if enabled else .25
				falloff_cards.append(card)
				falloff_lamps.append(source)
				falloff_distances.append(_caption("", 154 + i*268, 20, MINT_INK))
				falloff_values.append(_caption("", 154 + i*268, 274, GOLD_INK))
			_measure_falloff(1.)


var falloff_cards: Array[MeshInstance3D] = []
var falloff_lamps: Array[OmniLight3D] = []
var falloff_distances: Array[Label] = []
var falloff_values: Array[Label] = []


func _card_face(card: MeshInstance3D) -> Vector3:
	return card.to_global(Vector3.BACK * card.mesh.size.z * .5)


func _center_irradiance(source: OmniLight3D, card: MeshInstance3D) -> float:
	# Relative linear irradiance, before the material and tone curve.
	# Forward+ fades finite-range lights near the edge of their sphere.
	var delta := source.global_position - _card_face(card)
	var distance := delta.length()
	var incidence := maxf(card.global_basis.z.dot(delta.normalized()), 0.)
	var fade := maxf(1. - pow(distance / source.omni_range, 4.), 0.)
	return source.light_energy * incidence * fade * fade / pow(distance, source.omni_attenuation)


func _measure_falloff(base_distance: float):
	for i in falloff_cards.size():
		var card := falloff_cards[i]
		var source := falloff_lamps[i]
		source.global_position = _card_face(card) + card.global_basis.z * (base_distance * (i + 1.))
		var distance := source.global_position.distance_to(_card_face(card))
		falloff_distances[i].text = "%.2f m" % distance
		falloff_values[i].text = "%.2f linear" % _center_irradiance(source, card)


func _desk_lamp(p):
	var metal = material("4f847f", .36, .34)
	pipe(Vector3(p.x-.45, .084, p.z), .33, .38, .105, metal)
	var joint_a = Vector3(p.x-.46, .135, p.z)
	var joint_b = p + Vector3(-.77, -.37, 0)
	var crown = p + Vector3(0, .39, 0)
	beam(joint_a, joint_b, .045, "df9e4e")
	beam(joint_b, crown, .048, metal)
	ball(joint_b, .119, metal)
	pipe(crown, .088, .128, .21, "dd9e3d")
	pipe(p + Vector3.UP * .19, .16, .41, .29, metal)
	pipe(p + Vector3.UP * .038, .411, .412, .035, material("ffbf54", .5, 0., 1.))
	ball(p, .15, material("ffe3a3", .35, 0., 2.8))


func _portrait_study():
	var wall_color = "222e3d" if id == 31 else STAGE_BLUE
	box(Vector3(0, 1.45, -2.1), Vector3(12., 5., .22), wall_color)
	env.ambient_light_energy = .04
	box(Vector3(0, -.11, 0), Vector3(14., .22, 10.), "785342" if id in [28, 29] else "335660")
	if id in [28,29]:
		var pos = Vector3(-.86, 1.62, .24)
		if enabled or id == 29:
			_desk_lamp(pos)
		if id == 28:
			box(Vector3(.15, .08, 0), Vector3(1.45, .15, .95), "237d73")
			for x in [-.175, .49]:
				box(Vector3(x, .17, 0), Vector3(.625, .06, .87), "f6ecd5")
				for line in 6:
					box(Vector3(x, .202, -.28 + .103*line), Vector3(.43, .008, .03), "765e42")
			aim(Vector3(.6, 2.29, 3.5), Vector3(-.25, .98, 0))
		else:
			courier(Vector3(.61, 0, 0))
			aim(Vector3(.15, 1.32, 3.3), Vector3(-.1, 1.12, 0))
		stage_lamp = lantern(pos if enabled or id == 28 else Vector3(2.08, 1.62, .24), "ffb359", 4.9, 4.5)
		return
	if id == 282:
		for x in range(-5,6):
			box(Vector3(x, .001, 0), Vector3(.028, .002, 7.), "223b48")
		env.ambient_light_energy = .43
		lantern(Vector3(0., 3.8, 2.), "ffe5ac", 6., 6.)
		courier(Vector3(-1.48, 0, 0))
		var dab = PlaneMesh.new()
		dab.size = Vector2(1.86, 1.32)
		var ink = material("11151f")
		var radial = GradientTexture2D.new()
		radial.fill = GradientTexture2D.FILL_RADIAL
		radial.fill_from = Vector2(.5, .5)
		radial.fill_to = Vector2(.99, .5)
		radial.gradient = Gradient.new()
		radial.gradient.offsets = PackedFloat32Array([0., .52, 1.])
		radial.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.83),Color(1,1,1,0)])
		ink.albedo_texture = radial
		ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		stage_target = mesh(dab, Vector3.ZERO, ink)
		stage_target.visible = enabled
		aim(Vector3(0., 2.55, 5.2), Vector3(0., 1.1, 0))
		return
	if id == 283:
		courier(Vector3(-.97, 0, 0))
		actor.rotation.y = -PI/2
		stage_target = actor.duplicate()
		add_child(stage_target)
		stage_target.position.x = .97
		for part in stage_target.find_children("*", "MeshInstance3D", true, false):
			part.layers = 2
		stage_lamp = lantern(Vector3(0, 2.65, 1.9), "ffda96", 8., 5.)
		stage_lamp.light_cull_mask = 1 if enabled else 3
		aim(Vector3(0., 1.1, 3.25), Vector3(0., .82, 0))
		_caption("Layer 1", 162, 270, GOLD_INK)
		_caption("Layer 2", 414, 270, MINT_INK)
		return
	courier(Vector3.ZERO)
	actor.rotation.y = -PI/2
	var focus = Vector3(0., 1.29, 0.)
	for part in actor.find_children("*", "MeshInstance3D", true, false):
		part.layers = 2
		var surface = part.material_override
		if surface.emission_enabled:
			surface.emission_enabled = false
			surface.albedo_color = Color("cef9f0")
		if id == 31 and not surface.albedo_color == Color("cef9f0"):
			part.material_override = material("33485f", .66)
	if id in [30,32]:
		# The raised nose guard physically shades the far eye.
		var guard = box(Vector3(.412, 1.42, 0), Vector3(.115, .184, .041), "263846", actor)
		guard.layers = 2
	stage_lamp = lantern(Vector3(-1.75, 2.16, .77), "ffdb9d", 3.17, 5.)
	stage_lamp.shadow_enabled = true
	stage_lamp.light_cull_mask = 2
	stage_fill = _broad_light(Vector3(1.8, 1.56, 1.56), focus, 1.28, Vector2(1.4,1.4), "bed8ff")
	stage_edge = lantern(Vector3(1.08, 1.9, -.56), "95f6ff", 6.9, 3.)
	for lamp in [stage_edge, stage_fill]:
		lamp.light_cull_mask = 2
	if id == 31:
		stage_lamp.light_energy = 1.28
		env.ambient_light_energy = .17
	aim(Vector3(0., 1.41, 1.35 if id == 32 else 1.97), focus + Vector3(0, .085 if id == 32 else 0., 0.))
	if id == 30:
		stage_note = _caption("Key", 288, 278, GOLD_INK)


# Actual Forward shading for the 6 × 3 screen tiles and four depth slices.
# Each texel in the first emitter row holds xyz and a finite radius. The
# second row holds linear RGB intensity. Each list row starts with its count.
const GRID_SHAPE := Vector3i(6, 3, 4)
const GRID_CORNER := Vector3(-4.8, -2.7, -1.5)
const CELL_SIZE := Vector3(1.6, 1.8, 1.)
const TILE_PIXELS := Vector2(96, 108)
var cluster_emitters: Image
var cluster_lists: Image
var cluster_surface: ShaderMaterial
var cluster_walls: Array[MeshInstance3D] = []
var cluster_rings: Array[MeshInstance3D] = []
var cluster_marker: Control
var cluster_selection := Vector2i(3, 1)
var cluster_held := false


func _cluster_row(cell: Vector3i) -> int:
	return (cell.z * GRID_SHAPE.y + cell.y) * GRID_SHAPE.x + cell.x


func _cell_at(point: Vector3) -> Vector3i:
	return Vector3i(((point - GRID_CORNER) / CELL_SIZE).floor()).clamp(
		Vector3i.ZERO, GRID_SHAPE - Vector3i.ONE)


func _build_light_lists():
	var n := cluster_emitters.get_width()
	var cells := GRID_SHAPE.x * GRID_SHAPE.y * GRID_SHAPE.z
	cluster_lists = Image.create_empty(n + 1, cells, false, Image.FORMAT_RF)
	for z in GRID_SHAPE.z:
		for y in GRID_SHAPE.y:
			for x in GRID_SHAPE.x:
				var cell := Vector3i(x, y, z)
				var row := _cluster_row(cell)
				var low := GRID_CORNER + Vector3(cell) * CELL_SIZE
				var count := 0
				for i in n:
					var lamp := cluster_emitters.get_pixel(i, 0)
					var pos := Vector3(lamp.r, lamp.g, lamp.b)
					var nearest := pos.clamp(low, low + CELL_SIZE)
					if pos.distance_squared_to(nearest) < lamp.a * lamp.a:
						count += 1
						cluster_lists.set_pixel(count, row, Color(float(i), 0., 0.))
				cluster_lists.set_pixel(0, row, Color(float(count), 0., 0.))


func _cluster_study():
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = GRID_SHAPE.y * CELL_SIZE.y
	aim(Vector3(0, 0, 8), Vector3.ZERO)
	cluster_surface = ShaderMaterial.new()
	cluster_surface.shader = preload("res://shaders/room_cluster.gdshader")
	cluster_emitters = Image.create_empty(GRID_SHAPE.x * GRID_SHAPE.y, 2, false, Image.FORMAT_RGBAF)
	var hoop := TorusMesh.new()
	hoop.inner_radius = .23
	hoop.outer_radius = .267
	for y in GRID_SHAPE.y:
		for x in GRID_SHAPE.x:
			# Recessed and raised panels actually shade in different slices.
			var depth := .08 if (x+y)%3 == 0 else -1.11
			var center := GRID_CORNER + Vector3(x+.5, y+.5, 0.) * CELL_SIZE
			center.z = depth
			var face = box(center - Vector3.BACK*.075, Vector3(1.58, 1.78, .15), cluster_surface)
			cluster_walls.append(face)
			var pos := center + Vector3.BACK * .94
			var tint := Color(["ffae45", "49debf", "739eff"][(x+y*2)%3])
			var i := y * GRID_SHAPE.x + x
			cluster_emitters.set_pixel(i, 0, Color(pos.x, pos.y, pos.z, 1.82))
			var power := tint.srgb_to_linear() * 1.47
			cluster_emitters.set_pixel(i, 1, power)
			# A small dark bezel keeps the emitter and its candidate ring legible.
			pipe(center + Vector3.BACK*.16, .30, .33, .22, "273349", null, 32).rotation.x = PI*.5
			ball(pos, .123, material(tint, .7, 0., 1.4))
			var mark = mesh(hoop, pos, material(tint, .9, 0., 1.8))
			mark.rotation.x = PI*.5
			cluster_rings.append(mark)
	_build_light_lists()
	cluster_surface.set_shader_parameter("emitters", ImageTexture.create_from_image(cluster_emitters))
	cluster_surface.set_shader_parameter("light_lists", ImageTexture.create_from_image(cluster_lists))
	cluster_surface.set_shader_parameter("grid_corner", GRID_CORNER)
	cluster_surface.set_shader_parameter("cell_size", CELL_SIZE)
	cluster_surface.set_shader_parameter("grid_shape", GRID_SHAPE)
	cluster_surface.set_shader_parameter("clustered", enabled)
	for x in range(1, GRID_SHAPE.x):
		_grid_line(Vector2(TILE_PIXELS.x*x, 0), Vector2(1, 324))
	for y in range(1, GRID_SHAPE.y):
		_grid_line(Vector2(0, TILE_PIXELS.y*y), Vector2(576, 1))
	cluster_marker = Control.new()
	add_child(cluster_marker)
	for side in 2:
		for horizontal in [true, false]:
			var edge := ColorRect.new()
			edge.color = GOLD_INK
			edge.size = Vector2(TILE_PIXELS.x, 3) if horizontal else Vector2(3, TILE_PIXELS.y)
			edge.position = (TILE_PIXELS - edge.size) * side
			cluster_marker.add_child(edge)
	_grid_line(Vector2(193,278), Vector2(190,34), Color("142437"))
	stage_note = _caption("", 288, 279, MINT_INK)
	_select_cluster()


func _select_cluster():
	var x := cluster_selection.x
	var y := cluster_selection.y
	var wall := cluster_walls[y * GRID_SHAPE.x + x]
	var row := _cluster_row(_cell_at(_card_face(wall)))
	cluster_marker.position = Vector2(x, GRID_SHAPE.y - 1 - y) * TILE_PIXELS
	var tests := cluster_emitters.get_width()
	for mark in cluster_rings:
		mark.visible = not enabled
	if enabled:
		tests = int(cluster_lists.get_pixel(0, row).r)
		for i in tests:
			var index := int(cluster_lists.get_pixel(i+1, row).r)
			cluster_rings[index].visible = true
	stage_note.text = "%d lights tested" % tests


func _grid_line(pos, extent, ink = Color(1,1,1,.42)):
	var line = ColorRect.new()
	line.color = ink
	line.position = pos
	line.size = extent
	add_child(line)


func _shadow_study():
	env.ambient_light_energy = .12
	box(Vector3(0., -.08, 0.), Vector3(16., .16, 12.), "dfd2b6" if id == 48 else "dedfdb")
	var p = Vector3(-2.25, 3.68, -1.47)
	stage_lamp = _key_beam(p, Vector3(.28, .03, .44), 21., 41.)
	stage_lamp.shadow_blur = .0
	match id:
		43:
			crate(Vector3(-.65, 0, 0), 1.21)
			stage_lamp.shadow_enabled = enabled
			aim(Vector3(1.45, 3., 4.25), Vector3(.32, .26, .38))
			_insert("Light depth", Viewport.DEBUG_DRAW_DISABLED)
			inset_eye.transform = stage_lamp.transform
			inset_eye.fov = stage_lamp.spot_angle * 2.
			# This inset visualizes a freshly rendered depth buffer from the
			# light's projection, including in A where it is not used for shading.
			var depth = ShaderMaterial.new()
			depth.shader = preload("res://shaders/lamp_depth.gdshader")
			var quad = QuadMesh.new()
			quad.size = Vector2(2,2)
			var surface = mesh(quad, Vector3(0,0,-1), depth, inset_eye)
			surface.layers = 1 << 19
			surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cam.set_cull_mask_value(20, false)
		47:
			stage_target = box(Vector3(-.4, .84, -.5), Vector3(1.09, .08, 2.), "29475a")
			stage_target.rotation.y = .33
			stage_target.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			viewport.positional_shadow_atlas_size = 512
			var quality = ProjectSettings.get_setting("rendering/lights_and_shadows/positional_shadow/soft_shadow_filter_quality")
			assert(quality > RenderingServer.SHADOW_QUALITY_HARD)
			stage_lamp.shadow_blur = 2.8 if enabled else 0.
			aim(Vector3(.7, 1.86, 1.29), Vector3(.79, 0, .23))
		48:
			# A continuous rail rises from sand, with three shorter parallel rails.
			for j in 4:
				var foot = Vector3(-1.55 + .26*j, .045, .68 - .33*j)
				beam(foot, foot + Vector3(2.45, 1.11, 0.), .064, "5c392a")
			for k in [0., 1.]:
				var foot = Vector3(-1.55, .045, .68) + Vector3(2.45, 1.11, 0.) * k
				beam(foot, foot + Vector3(.78, 0., -.99), .078, "bd714b")
			stage_lamp.position = Vector3(-.9, 4.35, -2.31)
			stage_lamp.look_at(Vector3(.25, 0., .28))
			stage_lamp.light_size = 1.12 if enabled else 0.
			stage_lamp.shadow_blur = 1.45
			stage_lamp.light_energy = 19.
			aim(Vector3(1.25, 3.78, 4.3), Vector3(.06, .45, .41))
			_caption("Contact", 95, 266, GOLD_INK)
			_caption("Raised tip", 452, 27, MINT_INK)
		55:
			lantern(Vector3(.65, 1.2, 1.45), "c4deff", .59, 3.3)
			var boot = box(Vector3(0, .135, .04), Vector3(.58, .27, .85), "673c2b")
			box(Vector3(0, .25, .02), Vector3(.55, .14, .74), "9d5939", boot)
			box(Vector3(0., .51, -.14), Vector3(.55, .57, .46), "3d5464")
			box(Vector3(0., .065, .04), Vector3(.6, .13, .86), "203048")
			for h in [.47,.62]:
				box(Vector3(0., h, .102), Vector3(.49, .05, .04), "ffbc4e")
			viewport.positional_shadow_atlas_size = 1024
			aim(Vector3(1.35, .79, 1.53), Vector3(.12, .26, .13))
			stage_note = _caption("", 288, 267, GOLD_INK)


func _occlusion_study():
	if id == 63:
		# The metal is a separate layer. Its pure metallic central disc has
		# no diffuse lobe, so the isolated inset shows only reflected radiance.
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		env.ambient_light_energy = .42
		var axle = material("d4dfeb", .22, 1.)
		axle.disable_specular_occlusion = not enabled
		axle.ao_enabled = true
		var ao = Image.create_empty(128, 128, false, Image.FORMAT_L8)
		for y in 128:
			for x in 128:
				var val = .026 + .95 * smoothstep(.31,.82, y/128.)
				ao.set_pixel(x,y,Color(val,val,val))
		axle.ao_texture = ImageTexture.create_from_image(ao)
		box(Vector3(0., 1., -.54), Vector3(9, 4., .22), "243442")
		pipe(Vector3(0., 1., 0.), .99, .99, .48, "243040", null, 64).rotation.x = PI*.5
		var hub = ball(Vector3(0., 1., .25), .745, axle, null, 64)
		hub.scale.z = .46
		hub.layers = 2
		for n in 8:
			var a = n*TAU/8.
			ball(Vector3(.54*cos(a), 1.+.54*sin(a), .5), .055, "e1b365")
		for j in range(-7,8):
			var a = j*.15
			var arm = box(Vector3(1.15*sin(a), 1.+1.15*cos(a), .18), Vector3(.19,.17,.92), "d3652e")
			arm.rotation.z = -a
		aim(Vector3(1.28, 1.42, 3.46), Vector3(.34, 1.12, .1))
		_insert("Reflection", Viewport.DEBUG_DRAW_DISABLED)
		inset_eye.cull_mask = 2
		inset_eye.look_at(Vector3(0., 1., .25))
		inset_eye.fov = 26.
		return
	box(Vector3(0., -.1, 0.), Vector3(8., .2, 8.), "adb3aa")
	box(Vector3(0., 1.4, -1.22), Vector3(8., 3.3, .2), "91b6c0")
	box(Vector3(-1.72, 1.4, 0.), Vector3(.2, 3.3, 4.), "648991")
	crate(Vector3(-.72, .01, -.36), 1.42)
	crate(Vector3(.51, .01, -.6), .92)
	env.ambient_light_energy = .95
	env.ssao_enabled = enabled
	env.ssao_radius = 1.16
	env.ssao_intensity = 3.5
	env.ssao_power = 1.65
	env.ssao_detail = 1.15
	aim(Vector3(.75, 1.83, 2.6), Vector3(-.32, .43, -.18))
	if id == 57:
		pipe(Vector3(-1.49, .95, .7), .13, .18, 1.9, "3a6781")
		_insert("SSAO mask" if enabled else "No mask", Viewport.DEBUG_DRAW_SSAO)
		# With the pass disabled, every sample transmits all ambient light.
		if not enabled:
			inset_view.debug_draw = Viewport.DEBUG_DRAW_DISABLED
			inset_eye.cull_mask = 0
			inset_eye.environment = Environment.new()
			inset_eye.environment.background_mode = Environment.BG_COLOR
			inset_eye.environment.background_color = Color.WHITE


func _reflection_study():
	env.ambient_light_energy = .48
	if id == 66:
		box(Vector3(0, -.1, 0.), Vector3(18, .2, 18), material("95adc0", .055, .89))
		box(Vector3(0, 2., -2.25), Vector3(13., 4., .25), "315371")
		for i in range(-3,4):
			box(Vector3(1.6*i, 1.4, -2.), Vector3(.19, 3., .15), "548080")
		env.ssr_enabled = enabled
		env.ssr_max_steps = 256
		env.ssr_depth_tolerance = .26
		env.ssr_fade_in = .02
		lantern(Vector3(-1.55, 2.78, 1.), "fff4d5", 6., 6.)
		courier(Vector3.ZERO)
		return
	var glossy = id in [75,77]
	var mirror = id == 70
	var capture = id == 69
	var floor_color = "274052"
	box(Vector3(0., -.12, 0.), Vector3(10., .24, 12.), floor_color)
	box(Vector3(0., 2., -3.), Vector3(10., 5., .26), "385977")
	box(Vector3(0., 4.55, 0.), Vector3(10., .3, 10.), material("486b89", .86, 0., .52))
	for side in [-1, 1]:
		box(Vector3(4.24*side, 2., 0.), Vector3(.3, 5., 10.), material("436378", .74, 0., .16))
	box(Vector3(0., 2., 4.), Vector3(10., 5., .3), material("50667a", .75, 0., .22))
	if mirror:
		# Both sides of the frame are visible. The capture looks from inside
		# the room toward the panes along +Z, the player looks along -Z.
		var window = joint(Vector3(-1.48, 1.42, .76))
		for x in [-1, 0, 1]:
			box(Vector3(x*.52, 0, 0), Vector3(.075, 1.69, .12), "885a39", window)
		for y in [-1, 0, 1]:
			box(Vector3(0, y*.81, 0), Vector3(1.11, .075, .125), "885a39", window)
		for x in [-1,1]:
			for y in [-1,1]:
				box(Vector3(x*.26,y*.405,0), Vector3(.47,.75,.025), material("ffb342", .5, 0., 1.33), window)
	# Both the window frame and its light are in the probe's capture volume.
	if not mirror and not capture and id != 77:
		var frame = joint(Vector3(-1.5, 1.46, .18))
		frame.rotation.y = .81
		box(Vector3.ZERO, Vector3(1.32, 1.95, .11), "50362e", frame)
		for x in [-1,1]:
			for y in [-1,1]:
				var pane = material("ffbe46", .56, 0., 1.65)
				box(Vector3(x*.293, y*.446, .073), Vector3(.517, .81, .05), pane, frame)
		frame.scale = Vector3(.9, .86, 1.)
	if id in [68,69]:
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	if id not in [77] and (id != 68 or enabled):
		stage_probe = ReflectionProbe.new()
		stage_probe.size = Vector3(8.3, 4.62, 7.2)
		stage_probe.position = Vector3(0., 2.2, .45)
		stage_probe.origin_offset = Vector3(.3, -1., -.5)
		if mirror:
			# The front face of the proxy sits on the window. The capture
			# point is deliberately off-centre, near the left of the panel.
			stage_probe.size = Vector3(8.3, 4.62, 3.68)
			stage_probe.position = Vector3(0., 2.2, -1.08)
			stage_probe.origin_offset = Vector3(-1.19, -.78, -.43)
		stage_probe.interior = true
		stage_probe.cull_mask = 1
		stage_probe.box_projection = enabled if mirror else true
		stage_probe.update_mode = ReflectionProbe.UPDATE_ONCE
		stage_probe.intensity = 1.17
		add_child(stage_probe)
	var gloss = material("f5bd85" if glossy else "e8ebee", .44 if active([75]) else .065, .94)
	if mirror:
		var mirror_center = Vector3(.38, 1.42, -1.215)
		box(mirror_center, Vector3(3.8, 2.42, .2), "ae744a").layers = 2
		stage_target = box(mirror_center + Vector3(0., 0., .12), Vector3(3.57, 2.2, .085), gloss)
	else:
		var center = Vector3(-.40 if capture else .34, 1.21, 0.)
		if id == 77:
			center.x = 0.
			gloss.roughness = .264
			gloss.metallic = .55
			if not enabled:
				gloss.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			stage_lamp = lantern(Vector3(-1.2, 2.35, 1.87), "ffdb9e", 2.3, 5.)
		pipe(Vector3(center.x, .127, 0.), 1., 1.13, .254, "425e6c", null, 64)
		stage_target = ball(center, .95, gloss, null, 72)
		if capture:
			aim(Vector3(.52, 1.32, 3.99), Vector3(.16, 1.05, 0))
			_insert("Stored face", Viewport.DEBUG_DRAW_DISABLED, 135)
			inset_eye.position = stage_probe.position + stage_probe.origin_offset
			inset_eye.cull_mask = 1
			inset_eye.look_at(inset_eye.position + Vector3.BACK)
			inset_eye.fov = 90.
			inset_view.render_target_update_mode = SubViewport.UPDATE_ONCE
			stage_note = _caption("Room captured", 180, 277, GOLD_INK)
			box(Vector3(1.11, .175, 1.22), Vector3(1., .35, 1.), "39495b")
		if id == 75:
			_caption("Roughness   %.3f" % gloss.roughness, 288, 278)
	stage_target.layers = 2


func tick_lighting(frame, keys, manual):
	clock = frame / 60.
	if manual:
		pan_offset = clamp(pan_offset + keys.x * .025, -1., 1.)
	var pan = (pan_offset + 1.) * .5 if manual else smoothstep(18., 111., frame)
	match id:
		2:
			var lit = frame >= 45
			stage_lamp.light_energy = 2.45 if lit else 0.
			stage_note.text = "Lamp on  ·  0.75 s" if lit else "Lamp off"
		11:
			aim(Vector3(1.05, 1.53, 3.36), Vector3(lerp(-.57, 1.25, pan), .87, 0.))
		26:
			stage_lamp.look_at(Vector3(.24*sin(clock*2.8), 1.43 + .18*cos(clock*2.8), -.6))
		29:
			actor.rotation.y = lerp(-.8, -2.34, pan)
		30, 31, 32:
			stage_fill.visible = enabled and (id == 32 or id == 30 and frame >= 50)
			stage_edge.visible = enabled and (id == 31 or id == 30 and frame >= 100)
			if id == 30 and enabled:
				stage_note.text = "Key + fill + rim" if frame >= 100 else ("Key + fill" if frame >= 50 else "Key")
		34:
			if manual:
				var move := Vector2i(keys.x, -keys.z)
				if move != Vector2i.ZERO and not cluster_held:
					cluster_selection = (cluster_selection + move).clamp(
						Vector2i.ZERO, Vector2i(GRID_SHAPE.x-1, GRID_SHAPE.y-1))
					_select_cluster()
				cluster_held = move != Vector2i.ZERO
		47:
			stage_target.position.x = lerp(-.68, -.17, pan)
		55:
			var high = frame >= 65
			stage_lamp.shadow_bias = .025 if enabled else (.62 if high else 0.)
			stage_lamp.shadow_normal_bias = 1. if enabled else (9. if high else 0.)
			stage_note.text = "Matched bias" if enabled else ("Too much" if high else "Too little")
		57:
			aim(Vector3(lerp(-1.7, 1.66, pan), 1.58, 2.75), Vector3(-.51, .59, -.1))
			inset_eye.transform = cam.transform
		66:
			update_player(frame, keys, manual, Vector3(-.73, 0, 0), Vector3(1.18,0,0), 105.)
			# Pitch down past the boots while keeping the reflecting floor in shot.
			var tilt = smoothstep(62., 123., frame)
			aim(Vector3(0., 1.12, 4.75), Vector3(0., lerp(.13, -2.53, tilt), 0.))
		68, 70, 75, 77:
			var offset = lerp(-.69, 1.39, pan)
			if id == 70:
				aim(Vector3(lerp(-.22, 1.13, pan), 1.68, 3.78), Vector3(-.29, 1.35, -.55))
			elif id == 77:
				aim(Vector3(offset, 1.48, 3.53), stage_target.position)
			else:
				aim(Vector3(offset, 1.64, 3.78), Vector3(-.19, 1.17, .08))
		69:
			if frame == 50:
				var red = crate(Vector3(1.11, .35, 1.22), .85)
				for piece in red.get_children():
					piece.material_override = material("ff382e" if piece == red.get_child(0) else "991e19", .74, 0, .38)
				stage_note.text = "Crate arrives"
			if frame == 85:
				if enabled:
					# The first six faces are already complete. Invalidate once
					# for the changed room, keeping A's old cubemap intact.
					stage_probe.update_mode = ReflectionProbe.UPDATE_ALWAYS
					inset_view.render_target_update_mode = SubViewport.UPDATE_ONCE
				stage_note.text = "Refreshed" if enabled else "Old capture"
			if frame == 100 and enabled:
				stage_probe.update_mode = ReflectionProbe.UPDATE_ONCE
		274:
			if manual:
				_measure_falloff(1. + pan_offset * .4)
		282:
			update_player(frame, keys, manual, Vector3(-1.48, 0, 0), Vector3(2.96, 0, 0), 115.)
			actor.position.y = .025 + max(0., .98 * sin(PI * clamp((frame - 18.)/84., 0., 1.)))
			stage_target.position = Vector3(actor.position.x, .013, actor.position.z)
			stage_target.scale = Vector3.ONE * (1. - .17*actor.position.y)
	if manual and id not in [11, 29, 34, 57, 66, 68, 70, 75, 77, 274, 282]:
		cam.h_offset = pan_offset*.35


# Tests run with drawing disabled. Inspect the actual baked texels, renderer
# inputs and native light parameters used by the two viewports.
func verify_implementation() -> bool:
	match id:
		16, 17:
			return _verify_sky()
		34:
			return _verify_clusters()
		274:
			return _verify_falloff()
		_:
			return cam.current and cam.transform.is_finite() and cam.get_viewport() == viewport


func _verify_sky() -> bool:
	var texture: Texture2D = sky_floor.material_override.albedo_texture
	if texture == null or texture.get_size() != Vector2(BAKE_RESOLUTION):
		return false
	# An empty hemisphere must give full diffuse visibility and point up.
	var open := _sky_ray_sum(Vector3.ZERO, [])
	if absf(open.y - SKY_RAYS * .5) > .001 or open.normalized().dot(Vector3.UP) < .999:
		return false
	var left := Vector2i(19, 30) if id == 16 else Vector2i(36, 30)
	var right := Vector2i(53, 30)
	var index := left.y * BAKE_RESOLUTION.x + left.x
	var visibility := sky_visibility[index]
	var pixel := sky_pixels.get_pixelv(left).srgb_to_linear()
	if id == 16:
		var outside := sky_visibility[right.y * BAKE_RESOLUTION.x + right.x]
		var reference := sky_pixels.get_pixelv(right).srgb_to_linear()
		if visibility <= 0. or outside - visibility < .3:
			return false
		var ratio := pixel.get_luminance() / reference.get_luminance()
		return absf(ratio - (visibility / outside if enabled else 1.)) < .02
	var bent := sky_normals[index]
	if not bent.is_normalized() or bent.x > -.45 or visibility <= 0.:
		return false
	var up_blue := _sky_radiance(visibility, Vector3.UP).b
	var bent_blue := _sky_radiance(visibility, bent).b
	return bent_blue > 3. * up_blue and absf(pixel.b - (bent_blue if enabled else up_blue)) < .01


func _verify_clusters() -> bool:
	if cluster_surface.get_shader_parameter("clustered") != enabled:
		return false
	var n := cluster_emitters.get_width()
	if cluster_walls.size() != n or cluster_rings.size() != n:
		return false
	# Independently shade a grid of points on each actual wall with all
	# lights and the packed lists. Culling may never discard any radiance.
	var slices := {}
	var tested := 0
	for wall in cluster_walls:
		var face := _card_face(wall)
		var cell := _cell_at(face)
		var row := _cluster_row(cell)
		var count := int(cluster_lists.get_pixel(0, row).r)
		if count <= 0 or count >= n or wall.material_override != cluster_surface:
			return false
		slices[cell.z] = true
		var ids := PackedInt32Array()
		for k in count:
			var lamp := int(cluster_lists.get_pixel(k + 1, row).r)
			if lamp < 0 or lamp >= n or ids.has(lamp):
				return false
			ids.append(lamp)
		if Vector2i(cell.x, cell.y) == cluster_selection:
			tested = count if enabled else n
			for i in n:
				if cluster_rings[i].visible != (not enabled or ids.has(i)):
					return false
		for x in [-.76, 0., .76]:
			for y in [-.85, 0., .85]:
				var point := face + Vector3(x, y, 0.)
				if _cell_at(point) != cell:
					return false
				var full := Vector3.ZERO
				var culled := Vector3.ZERO
				for i in n:
					var lamp := cluster_emitters.get_pixel(i, 0)
					var delta := Vector3(lamp.r, lamp.g, lamp.b) - point
					var d := delta.length()
					if d >= lamp.a or delta.z <= 0.:
						continue
					var power := cluster_emitters.get_pixel(i, 1)
					var fade := 1. - (d / lamp.a) * (d / lamp.a)
					var light := Vector3(power.r, power.g, power.b) * (delta.z / d) * fade * fade / (d*d)
					full += light
					if ids.has(i):
						culled += light
				if full.is_zero_approx() or not full.is_equal_approx(culled):
					return false
	return slices.size() > 1 and tested > 0 and stage_note.text == "%d lights tested" % tested


func _verify_falloff() -> bool:
	if falloff_cards.size() != 2 or falloff_lamps.size() != 2:
		return false
	var distances := PackedFloat64Array()
	var irradiances := PackedFloat64Array()
	for i in 2:
		var source := falloff_lamps[i]
		var card := falloff_cards[i]
		var surface: StandardMaterial3D = card.material_override
		if not source.is_visible_in_tree() or surface.emission_enabled or not surface.disable_ambient_light:
			return false
		if (source.light_cull_mask & card.layers) == 0 or (source.light_cull_mask & falloff_cards[1-i].layers) != 0:
			return false
		var center := _card_face(card)
		var distance := center.distance_to(source.global_position)
		var light := _center_irradiance(source, card)
		if falloff_distances[i].text != "%.2f m" % distance:
			return false
		if light <= 0. or falloff_values[i].text != "%.2f linear" % light:
			return false
		distances.append(distance)
		irradiances.append(light)
	if not is_equal_approx(distances[1], 2. * distances[0]):
		return false
	var expected := .25 if enabled else pow(.5, .25)
	return absf(irradiances[1] / irradiances[0] - expected) < .00001
