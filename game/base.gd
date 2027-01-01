extends Node3D
## Common geometry, lighting, character and fixed-step input for both sides.
var id: int
var enabled: bool
var viewport: SubViewport
var cam: Camera3D
var env: Environment
var sky_mat
var sun: DirectionalLight3D
var actor: Node3D
var legs: Array = []
var arms: Array = []
var scarf: Node3D
var rng := RandomNumberGenerator.new()
var mats := {}
var textures := {}
var rings := []
var score := 0
var hud: Label
var clock := 0.0
var post
var direction := Vector3.ZERO


func active(ids: Array) -> bool:
	return enabled and id in ids


func build(n: int, side: bool, vp: SubViewport):
	id = n
	enabled = side
	viewport = vp
	rng.seed = 840186
	env = Environment.new()
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-43, -36, 0)
	sun.light_color = Color("ffedcd")
	sun.light_energy = 1.7
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("397ac7")
	sky_mat.sky_horizon_color = Color("f4e6c2")
	sky_mat.ground_horizon_color = Color("a8bdcc")
	sky_mat.ground_bottom_color = Color("405171")
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	cam = Camera3D.new()
	cam.near = 0.08
	cam.far = 250
	add_child(cam)
	cam.current = true
	cam.fov = 51
	hud = label("", Vector2(13, 10), 15)
	hud.visible = false


func label(text: String, pos: Vector2, size = 18, color = Color.WHITE):
	var l = Label.new()
	l.position = pos
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color("172335"))
	l.add_theme_color_override("font_color", color)
	add_child(l)
	return l


func material(c, rough = 0.74, metal = 0.0, glow = 0.0):
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(c) if c is String else c
	m.roughness = rough
	m.metallic = metal
	if glow > 0:
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = glow
	return m


func mat(c):
	if c is Material:
		return c
	if not mats.has(c):
		mats[c] = material(c)
	return mats[c]


func joint(p, parent = null):
	var node = Node3D.new()
	(parent if parent else self).add_child(node)
	node.position = p
	return node


func mesh(shape, p, surface, parent = null):
	var node = MeshInstance3D.new()
	node.mesh = shape
	node.material_override = mat(surface)
	(parent if parent else self).add_child(node)
	node.position = p
	return node


func box(p, size, c, parent = null):
	var shape = BoxMesh.new()
	shape.size = size
	return mesh(shape, p, c, parent)


func ball(p, radius, c, parent = null, seg = 24):
	var shape = SphereMesh.new()
	shape.radius = radius
	shape.height = radius * 2
	shape.radial_segments = seg
	shape.rings = max(3, seg / 2)
	return mesh(shape, p, c, parent)


func pipe(p, top, bottom, h, c, parent = null, seg = 12):
	var shape = CylinderMesh.new()
	shape.top_radius = top
	shape.bottom_radius = bottom
	shape.height = h
	shape.radial_segments = seg
	return mesh(shape, p, c, parent)


func beam(a, b, r, c, parent = null):
	var x = pipe((a + b) * 0.5, r, r, a.distance_to(b), c, parent, 8)
	x.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return x


func lantern(p, c, power = 5.0, r = 6.0):
	var l = OmniLight3D.new()
	add_child(l)
	l.position = p
	l.light_color = Color(c)
	l.light_energy = power
	l.omni_range = r
	return l


func aim(p, target):
	cam.position = p
	cam.look_at(target, Vector3.UP)


func crate(p, s = 1.0):
	var root = joint(p)
	box(Vector3(0, 0.5, 0), Vector3.ONE, "ac6739", root)
	for edge in [-0.46, 0.46]:
		for sign_dir in [-1, 1]:
			box(Vector3(edge, 0.5, sign_dir * 0.5), Vector3(.09, 1.02, .09), "633e31", root)
			box(Vector3(0, .5 + edge, sign_dir * 0.5), Vector3(1.04, .09, .09), "e3a268", root)
	box(Vector3(0, .5, .514), Vector3(1.26, .12, .063), "e3a268", root).rotation.z = .77
	root.scale = Vector3.ONE * s
	return root


func courier(p):
	actor = joint(p)
	# The courier faces +X. Parent-local joints keep the boots on the ground.
	var coat = "e64629"
	pipe(Vector3(0, .81, 0), .235, .316, .59, coat, actor)
	pipe(Vector3(0, .61, 0), .311, .32, .08, "673831", actor)
	box(Vector3(-.27, .93, 0), Vector3(.20, .4, .44), "714534", actor)
	box(Vector3(-.38, 1.03, 0), Vector3(.06, .09, .42), "d9a457", actor)
	ball(Vector3(0, 1.4, 0), .385, "f3af35", actor)
	ball(Vector3(.195, 1.395, 0), .285, "283847", actor).scale = Vector3(.78, .84, 1.07)
	pipe(Vector3(0, 1.595, 0), .40, .43, .09, "ffd15b", actor)
	for j in [-1, 1]:
		ball(Vector3(.388, 1.42, j * .123), .057, material("93f8e9", .24, .2, 1.1), actor)
		var leg = joint(Vector3(0, .56, .141 * j), actor)
		legs.append(leg)
		pipe(Vector3(0, -.21, 0), .109, .098, .41, "223854", leg)
		box(Vector3(.055, -.45, 0), Vector3(.32, .22, .225), "3c2e35", leg)
		var arm = joint(Vector3(0, 1.041, .276 * j), actor)
		arms.append(arm)
		pipe(Vector3(0, -.14, 0), .10, .089, .32, coat, arm)
		ball(Vector3(0, -.35, 0), .103, "442b30", arm)
	pipe(Vector3(0, 1.12, 0), .306, .312, .14, "28afac", actor)
	scarf = joint(Vector3(-.24, 1.13, -.12), actor)
	box(Vector3(-.28, 0, 0), Vector3(.62, .13, .116), "20bfb5", scarf)
	return actor


func stride(phase, amount = 1.0):
	for j in 2:
		var ang = sin(phase) * .7 * (1 if j else -1) * amount
		legs[j].rotation.z = ang
		arms[j].rotation.z = -ang
	scarf.rotation.z = -.17 + .20 * sin(phase * .62) * amount


func ring(p):
	var t = TorusMesh.new()
	t.inner_radius = .22
	t.outer_radius = .325
	t.rings = 24
	t.ring_segments = 8
	var coin = mesh(t, p, material("ffc43d", .24, .38, .73))
	coin.rotation.x = PI / 2
	rings.append(coin)
	return coin


func collect():
	for c in rings:
		c.rotation.y = clock * 2.7
		if c.visible and c.position.distance_to(actor.position + Vector3.UP * .72) < .92:
			c.visible = false
			score += 1
	if rings.size() > 0 and (id in [402, 531] or Input.is_key_pressed(KEY_SPACE)):
		hud.visible = true
		hud.text = "RINGS    %d / %d" % [score, rings.size()]
		if score == rings.size():
			hud.text = "DELIVERY COMPLETE"


func update_player(frame, keys, manual, start, delta, duration = 180.0):
	clock = frame / 60.0
	if manual:
		direction = Vector3(keys.x, 0, keys.z).normalized()
		actor.position += direction * .067
	else:
		actor.position = start + delta * clamp(frame / duration, 0, 1)
		direction = delta.normalized() if frame < duration else Vector3.ZERO
	if direction.length() > 0:
		actor.rotation.y = atan2(-direction.z, direction.x)
	stride(clock * 11, direction.length())
	collect()


func post_effect():
	if not enabled:
		return
	post = ShaderMaterial.new()
	post.shader = preload("res://shaders/camera.gdshader")
	post.set_shader_parameter("mode", id)
	var fx = ColorRect.new()
	fx.size = Vector2(576, 324)
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.material = post
	add_child(fx)
	move_child(fx, 0)


func tick(frame, _keys, _manual):
	clock = frame / 60.0
