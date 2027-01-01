extends "res://base.gd"
## A tabletop in the workshop. All samples share an orthographic camera:
## one world unit occupies 100 pixels at the fixed capture resolution.
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const INK = Color("122539")
const BENCH = preload("res://shaders/surfaces.gdshader")
const LIGHT = preload("res://shaders/surfaces_light.gdshader")
const FILTER = preload("res://shaders/surfaces_filter.gdshader")

var drive := 0.0
var finishes: Array[ShaderMaterial] = []
var target: Node3D
var pointer: Line2D
var angle_text: Label
var card: StandardMaterial3D


func build(n, side, vp):
	super.build(n, side, vp)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.24
	aim(Vector3(0, 0, 8), Vector3.ZERO)
	env.background_mode = Environment.BG_COLOR
	env.background_color = INK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c7dcff")
	env.ambient_light_energy = 0.31
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	sun.light_color = Color.WHITE
	sun.light_energy = 2.45
	sun.rotation_degrees = Vector3(-32, -35, 0)
	sun.shadow_enabled = false
	match n:
		19, 20:
			_panorama()
		94, 95, 96, 97, 111, 120, 271:
			_samples()
		99, 110, 112, 127, 128, 129:
			_bodywork()
		114, 115, 116, 118:
			_scattering()
		205, 264, 265:
			_window()
		272:
			_lambert()


func _text(caption, x, y, size = 18, color = Color.WHITE) -> Label:
	var l = label(caption, Vector2(x - 135, y), size, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size.x = 270
	return l


func _rect(x, y, w, h, c) -> ColorRect:
	var r = ColorRect.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.color = c
	add_child(r)
	return r


func _image(tex, x, y, w, h):
	_rect(x-3, y-3, w+6, h+6, Color("69849c"))
	# Scale a sprite explicitly. A Control can retain its texture's original
	# minimum size, making the preview overflow its frame and its markers.
	var t = Sprite2D.new()
	t.texture = tex
	t.centered = false
	t.position = Vector2(x, y)
	t.scale = Vector2(w, h) / tex.get_size()
	add_child(t)


func _line(points, color = GOLD, width = 3.0) -> Line2D:
	var line = Line2D.new()
	line.points = PackedVector2Array(points)
	line.default_color = color
	line.width = width
	line.antialiased = true
	add_child(line)
	return line


func _flat(c):
	var m = material(c)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _program(code):
	var m = ShaderMaterial.new()
	m.shader = code
	m.set_shader_parameter("example", id)
	m.set_shader_parameter("feature", enabled)
	finishes.append(m)
	return m


func _surface(color, rough = 0.46, metal = 0.0):
	var m = _program(BENCH)
	m.set_shader_parameter("tint", Color(color))
	m.set_shader_parameter("roughness", rough)
	m.set_shader_parameter("metalness", metal)
	return m


func _display(x, y, radius, finish):
	var p = Vector3(x, y, 0)
	var foot = p - Vector3.UP*(radius-0.015)
	pipe(foot, radius*0.38, radius*0.48, 0.10, "536783", null, 48)
	pipe(foot-Vector3.UP*0.066, radius*0.49, radius*0.49, 0.032, _flat("4b9fa3"), null, 48)
	return ball(p, radius, finish, null, 96)


func _panorama():
	# Linear floating point source. The preview shows the same source cropped
	# to display white, independently of the radiance used for lighting.
	var image = Image.create_empty(256, 128, false, Image.FORMAT_RGBAF)
	var preview = Image.create_empty(256, 128, false, Image.FORMAT_RGBA8)
	var hot = 1.0 if id == 20 and not enabled else 13.0
	for y in 128:
		for x in 256:
			var c = Color(0.018, 0.039, 0.064)
			if y < 67:
				c = Color(0.055, 0.16, 0.32).lerp(Color(0.25, 0.35, 0.53), y / 67.0)
			if x % 128 >= 90 and x % 128 < 123 and y >= 24 and y < 59:
				c = Color(hot, hot, hot)
				if (x % 128) in [105, 106] or y in [40, 41]:
					c = Color(0.022, 0.044, 0.066)
			elif y >= 34 and y < 66 and x % 64 < 5:
				c = Color(0.22, 0.58, 0.77)
			if y in [67, 68, 69]:
				c = Color(0.38, 0.22, 0.098)
			image.set_pixel(x, y, c)
			preview.set_pixel(x, y, c.linear_to_srgb())
	var sky = PanoramaSkyMaterial.new()
	sky.panorama = ImageTexture.create_from_image(image)
	env.sky.sky_material = sky
	env.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	if enabled or id == 20:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		env.ambient_light_energy = 0.78
	else:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	sun.light_energy = 0.85 if id == 19 else 0.0
	_image(ImageTexture.create_from_image(preview), 186, 12, 204, 62)
	for x in [255, 357]:
		_line([Vector2(x, 21), Vector2(x, 44), Vector2(x+32, 44), Vector2(x+32, 21), Vector2(x, 21)], GOLD, 2)
	if id == 20:
		_text("Window  ×%d" % hot, 476, 29, 17, GOLD)
	_display(-1.28, -0.18, 0.97, material("e68b53", 0.20, 1.0))
	var chalk = material("f1e7da", 1.0)
	chalk.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_display(1.28, -0.18, 0.97, chalk)
	_text("Copper", 160, 290)
	_text("Chalk", 416, 290)


func _samples():
	match id:
		94:
			var names = ["Chalk", "Plastic", "Copper"]
			for i in 3:
				var x = (i-1)*1.84
				var m = _surface(["e7e3d4","10abb4","ec7936"][i], [0.93,0.29,0.34][i], float(i==2))
				_display(x, -0.04, 0.84, m)
				_text(names[i], 288+x*100, 270)
			_line([Vector2(69,36), Vector2(507,36)], Color("476682"), 2)
			pointer = _line([Vector2(-18,0), Vector2(18,0)], GOLD, 8)
		95:
			env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
			for j in 2:
				var rough = 0.76 if j else 0.18
				_display(0.62, 0.8-j*1.56, 0.68, material("e2904b", rough, float(enabled)))
				_text("Rough" if j else "Smooth", 136, 56+j*156, 20)
				_text("Roughness  %.2f" % rough, 136, 85+j*156, 17, MINT)
		96:
			var pigment = "0eb6a7" if enabled else "b9b9b9"
			_display(-0.62, 0.04, 1.30, material(pigment, 0.28))
			_rect(406,99,118,106,Color.WHITE)
			_rect(409,102,112,100,Color(pigment))
			_text("Base color", 465, 216)
		97:
			var m = material("db9358", 0.42)
			m.normal_texture = _normal_tiles()
			m.normal_enabled = enabled
			_display(-0.61, 0.02, 1.30, m)
			var rim = []
			for i in 36:
				rim.append(Vector2(227,160) + Vector2.RIGHT.rotated(-0.49 + i*0.028)*134.0)
			_line(rim)
			_line([Vector2(366,160), Vector2(392,160)], GOLD, 2)
			_text("Same rim", 461, 146, 19, GOLD)
		111:
			_display(-0.68, 0.04, 1.31, _surface("dfad74",0.42,1.0))
			pointer = _line([Vector2(-47,0),Vector2(47,0),Vector2(35,-8),Vector2(47,0),Vector2(35,8)])
			pointer.position = Vector2(465,145)
			_text("Brush axis",465,211,18,GOLD)
		120:
			_display(-0.8, 0.04, 1.32, _surface("efa456",0.57,1.0))
			_profile()
		271:
			for j in 2:
				_display(-1.28+2.56*j, 0.09, 1.03, _surface("24bcb8",0.27 if j else 1.0))
				_text("Glossy" if j else "Matte",160+256*j,275)


func _normal_tiles():
	var im = Image.create_empty(128,128,false,Image.FORMAT_RGB8)
	for y in 128:
		for x in 128:
			var u = TAU*x/16.0
			var v = TAU*y/32.0
			var d = Vector3(cos(u)*sin(v), cos(v)*sin(u), 1.45).normalized()
			im.set_pixel(x,y,Color(0.5+0.5*d.x,0.5+0.5*d.y,0.5+0.5*d.z))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _profile():
	_text("Mirror tilts",464,61,17)
	_line([Vector2(393,100),Vector2(393,224),Vector2(536,224)],Color("597891"),2)
	var path = []
	var a = pow(0.57,4.0)
	for i in 141:
		var c = cos(i*0.008)
		var d = pow(a/(1.0+(a-1.0)*c*c),2) if enabled else pow(c,2.0/a-2.0)
		path.append(Vector2(394+i,222-119*d))
	_line(path,MINT)
	_text("0°                 64°",466,229,15)


# Build a curved panel with continuous UVs. UVs run left to right and top
# to bottom. The hull strip keeps its surface length when unwrapped.
func _skin(finish, width, height, radius, offset = Vector3.ZERO):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across = 160
	var down = 36 if id in [110,112] else 1
	for j in down+1:
		for i in across+1:
			var u = float(i)/across
			var v = float(j)/down
			var x = (u-0.5)*width
			var y = (0.5-v)*height
			var z = 0.0
			if radius > 0.0:
				var a = x/radius
				x = sin(a)*radius
				z = cos(a)*radius
			if id == 110:
				z += 0.095*sin(v*PI)
				y += 0.17*cos((u-0.5)*PI)
			if id == 112:
				var phase = u*TAU*4.4 + 0.46*sin(v*4.4+u*6.0)
				z = (0.16+0.11*v)*sin(phase)
				y += 0.066*cos(phase)*v + 0.075*cos(TAU*u)
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(x,y,z))
			if i and j:
				var k = j*(across+1)+i
				for vertex in [k-across-2,k-across-1,k,k-across-2,k,k-1]:
					st.add_index(vertex)
	st.generate_normals()
	return mesh(st.commit(),offset,finish)


func _fingerprint():
	var im = Image.create_empty(256, 192, false, Image.FORMAT_RGB8)
	for y in 192:
		for x in 256:
			var p = Vector2((x-128.0)/72.0,(y-96.0)/80.0).rotated(0.31)
			p.x += 0.14*sin(3.3*p.y)
			var r = Vector2(p.x*1.20,p.y).length()
			var ridge = smoothstep(-0.42,0.3,cos(60*r+1.8*sin(p.y*4.7)))
			var cover = 1.0-smoothstep(0.86,1.04,r)
			var rough = 0.13 + float(enabled)*cover*(0.16+0.55*ridge)
			im.set_pixel(x,y,Color(rough,rough,rough))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _badge():
	var icon = Image.create_empty(192,192,false,Image.FORMAT_RGBA8)
	var bolt = PackedVector2Array([Vector2(102,37),Vector2(62,106),Vector2(91,106),
		Vector2(79,156),Vector2(132,85),Vector2(101,85),Vector2(122,37)])
	for y in 192:
		for x in 192:
			var p = Vector2(x,y)
			var r = p.distance_to(Vector2(96,96))
			var c = Color.TRANSPARENT
			if r < 91:
				c = Color("f25223")
				if (r<84 and r>76) or Geometry2D.is_point_in_polygon(p,bolt):
					c = Color("fff1ba")
			icon.set_pixel(x,y,c)
	icon.generate_mipmaps()
	return icon


func _bodywork():
	match id:
		99:
			var m = _surface("060d17")
			var rough = _fingerprint()
			m.set_shader_parameter("data_map",rough)
			_skin(m,3.88,2.58,3.85,Vector3(-0.81,0,-3.85))
			_image(rough,421,103,128,96)
			_text("Roughness",485,208,16)
		110:
			# A rolled wheel arch and dark enamel fender.
			for side in [-1,1]:
				box(Vector3(side*2.14,-0.64,0), Vector3(1.48,1.19,0.12), "741925")
			for i in 4:
				var r = [1.35,1.19,0.84,0.55][i]
				var wheel = pipe(Vector3(0,-1.23,0.11+i*0.08),r,r,0.08,
						["142434","252c36","8497aa","2b394d"][i],null,80)
				wheel.rotation.x = PI/2
			for i in 6:
				var angle = i*TAU/6.0
				ball(Vector3(cos(angle)*0.37,-1.23+sin(angle)*0.37,0.48),0.07,"e4dca2")
			_skin(_surface("871425"),6.72,1.74,3.1,Vector3(0,0.38,-0.76))

		112:
			beam(Vector3(-2.58,1.37,0),Vector3(2.58,1.37,0),0.07,"d79545")
			_skin(_surface("91123e"),4.58,2.58,0.0,Vector3(0,0,0.22))
		127:
			for j in [-1,1]:
				box(Vector3(j*1.193,0,0),Vector3(2.35,2.56,0.2),material("4ea7bc",0.43))
				for y in [-1,1]:
					box(Vector3(j*1.19,y*1.23,0.12),Vector3(2.32,0.09,0.06),"315673")
					for x in [0.20,2.20]:
						ball(Vector3(x*j,y*1.02,0.12),0.069,"a6c1cc")
				box(Vector3(j*2.36,0,0.08),Vector3(0.12,2.67,0.10),"27475e")
				for h in [-0.68,0.68]:
					box(Vector3(j*2.29,h,0.19),Vector3(0.47,0.29,0.10),"ebaa3f")
			if enabled:
				var decal = Decal.new()
				add_child(decal)
				decal.position = Vector3(0,0,0.13)
				decal.rotation.x = PI/2
				decal.size = Vector3(2.00,0.4,2.00)
				decal.texture_albedo = ImageTexture.create_from_image(_badge())
		128:
			_deferred_badge()
		129:
			var hull = material("268e9b",0.32,0.19)
			pipe(Vector3.ZERO,1.62,1.62,2.32,hull,null,96)
			for j in [-1,1]:
				pipe(Vector3(0,1.12*j,0),1.68,1.68,0.14,"48647a",null,96)
				pipe(Vector3(0,0.91*j,0),1.625,1.625,0.04,"b9d9d5",null,96)
			for i in 3:
				var height = 0.46 if i==1 else 0.095
				var m = material("f66424" if i==1 else "fff2ae",0.59)
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				var radius = 1.652 if enabled else 0.0
				_skin(m,3.54,height,radius,Vector3(0,(i-1)*0.26,0 if enabled else 1.652))


func _deferred_badge():
	# Geometry pass. Each pixel stores the front intersection of an
	# orthographic ray with the cylinder and its material.
	var surface = Image.create_empty(300,276,false,Image.FORMAT_RGBA8)
	var normals = Image.create_empty(300,276,false,Image.FORMAT_RGB8)
	var base = Color("358096")
	base.a = 0.17
	surface.fill(base)
	for x in 300:
		var nx = (x-149.5)/264.0
		var nz = sqrt(1.0-nx*nx)
		normals.fill_rect(Rect2i(x,0,1,276),Color(0.5+nx*0.5,0.5,0.5+nz*0.5))
	# Decal pass. Project the bolt into the visible surface records.
	var emblem = _badge()
	emblem.resize(246,246,Image.INTERPOLATE_NEAREST)
	for y in 246:
		for x in 246:
			var c = emblem.get_pixel(x,y)
			if c.a > 0.5:
				c.a = 0.8 if enabled else base.a
				surface.set_pixel(x+27,y+15,c)
	# Lighting pass and diagnostic view consume the same roughness channel.
	var rough = Image.create_empty(300,276,false,Image.FORMAT_RGB8)
	for y in 276:
		for x in 300:
			var r = surface.get_pixel(x,y).a
			rough.set_pixel(x,y,Color(r,r,r))
	var m = ShaderMaterial.new()
	m.shader = preload("res://shaders/surfaces_buffer.gdshader")
	m.set_shader_parameter("surfaces",ImageTexture.create_from_image(surface))
	m.set_shader_parameter("normals",ImageTexture.create_from_image(normals))
	finishes.append(m)
	_rect(62,24,300,276,Color.WHITE).material = m
	_image(ImageTexture.create_from_image(rough),410,85,140,129)
	_text("Roughness",480,223,17)


func _hand_mask():
	# The palm, wrist and five fingers share one skin mask. The filter and
	# the thumbnail read the same red channel as the initial lighting pass.
	var im = Image.create_empty(576,324,false,Image.FORMAT_RGB8)
	var fingers = [
		[Vector2(153,191),Vector2(122,58),20.0],
		[Vector2(192,186),Vector2(185,29),21.0],
		[Vector2(231,185),Vector2(246,46),20.0],
		[Vector2(269,185),Vector2(302,86),17.0],
		[Vector2(261,239),Vector2(357,161),24.0],
	]
	for y in 324:
		for x in range(90,385):
			var p = Vector2(x,y)
			var d = ((p-Vector2(213,206))/Vector2(88,83)).length()*86.0-86.0
			if y>235:
				d = minf(d,absf(x-212.0)-56.0)
			for f in fingers:
				var near = Geometry2D.get_closest_point_to_segment(p,f[0],f[1])
				d = minf(d,near.distance_to(p)-f[2])
			var coverage = 1.0-smoothstep(-0.8,0.8,d)
			im.set_pixel(x,y,Color(coverage,coverage,coverage))
	return ImageTexture.create_from_image(im)


func _scattering():
	var m = _program(LIGHT)
	_rect(0,0,576,324,Color.WHITE).material = m
	match id:
		114:
			_text("Thin tip",100,44,18,GOLD)
			_line([Vector2(144,56),Vector2(191,56),Vector2(208,71)],GOLD,2)
			_text("Thick base",458,266,18,MINT)
			_line([Vector2(397,279),Vector2(359,279),Vector2(338,265)],MINT,2)
		115:
			var mask = _hand_mask()
			m.set_shader_parameter("data_map",mask)
			var blur = _program(FILTER)
			blur.set_shader_parameter("data_map",mask)
			_rect(0,0,576,324,Color.WHITE).material = blur
			var crop = mask.get_image().get_region(Rect2i(80, 0, 324, 324))
			_image(ImageTexture.create_from_image(crop),405,66,148,148)
			_text("Skin mask",479,224,18)
		116:
			_rect(94,286,388,7,Color("5d7993"))
			_rect(84,293,408,10,Color("34516d"))
		118:
			_text("Thin",237,4,17,MINT)
			_text("Thick",258,157,17,MINT)
			_text("White card",462,4,17)


func _fence():
	var im = Image.create_empty(64,64,false,Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var a = absf(fposmod(x+y,64.0)-32.0)
			var b = absf(fposmod(x-y,64.0)-32.0)
			var d = minf(a,b)
			var c = Color("24334a") if a<b else Color("3e5873")
			if d<0.8:
				c = Color("547789")
			var width = 1.70 if id == 205 else 4.25
			if id == 264 and d >= width + 1.35:
				c = Color("182a40")
			c.a = 1.0-smoothstep(width-1.35,width+1.35,d)
			im.set_pixel(x,y,c)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _window():
	box(Vector3(0,0,-2.0),Vector3(5.6,3.08,0.1),_flat("ffe3a8"))
	for y in [-1.50,1.50]:
		box(Vector3(0,y,-1.8),Vector3(5.6,0.09,0.1),"6e869c")
	for x in [-2.75,2.75]:
		box(Vector3(x,0,-1.8),Vector3(0.10,3.08,0.1),"6e869c")
	if id == 265:
		for y in [-0.17,1.07]:
			box(Vector3(0,y,-1.7),Vector3(5.6,0.23,0.1),_flat("1b3149"))
		var m = material("0a99b3",0.33)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color.a = 0.42 if enabled else 1.0
		target = ball(Vector3.ZERO,1.28,m,null,96)
		_rect(220, 284, 136, 30, INK)
		_text("Alpha  %.2f" % m.albedo_color.a, 288, 286, 19)
	else:
		if id == 264:
			box(Vector3(0,-1.28,-1.7),Vector3(5.6,0.39,0.1),"4687a3")
			crate(Vector3(-1.65,-1.1,-1.1),1.27)
			courier(Vector3(0.59,-1.1,-1.0))
			actor.rotation.y = -1.32
			actor.scale *= 1.21
		var m = _flat(Color.WHITE)
		m.albedo_texture = _fence()
		m.uv1_scale = Vector3(9,5,1)
		if id == 205 or enabled:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.5
		if id == 205:
			viewport.msaa_3d = Viewport.MSAA_4X
			if enabled:
				m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
				m.alpha_antialiasing_edge = 0.18
		var quad = QuadMesh.new()
		quad.size = Vector2(5.76,3.20)
		target = mesh(quad,Vector3.ZERO,m)
		if id == 205:
			var zoom = _program(FILTER)
			_rect(298,38,246,246,INK)
			_rect(301,41,240,240,Color.WHITE).material = zoom
			_line([Vector2(160,155),Vector2(194,155),Vector2(194,189),Vector2(160,189),Vector2(160,155)],Color("b3301e"),2)
			_line([Vector2(194,155),Vector2(298,38)],Color("b3301e"),2)
			_line([Vector2(194,189),Vector2(298,284)],Color("b3301e"),2)
			_rect(358,284,126,31,INK)
			_text("8× detail",421,287,18)


func _lambert():
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	card = _flat("ffb83e")
	target = box(Vector3(-1.00,0.02,0),Vector3(2.68,1.88,0.045),card)
	# Top view. The lamp and camera face the card along +Z.
	_text("Top view",445,17,18)
	_line([Vector2(445,248),Vector2(445,154)],Color("708ca6"),2)
	_text("Lamp",445,251,17,GOLD)
	pointer = _line([],MINT,3)
	pointer.position = Vector2(445,145)
	angle_text = _text("",188,277,19)


func tick(frame, keys, manual):
	# Left and right scrub the same light, camera or sample on both sides.
	# Scrubbing can also move the lamp in the still comparisons.
	if manual:
		drive = clampf(drive+0.016*(keys.x-keys.z),-1.0,1.0)
	else:
		drive = -cos(PI*clampf(frame/120.0,0.0,1.0))
	for m in finishes:
		m.set_shader_parameter("sweep",drive)
	match id:
		94:
			pointer.position = Vector2(288+219*drive,36)
		99:
			if not manual:
				finishes[0].set_shader_parameter("sweep",0.0)
		111:
			var axis = 0.5+0.5*drive
			finishes[0].set_shader_parameter("sweep",axis)
			pointer.rotation = -axis*PI*0.5
		116:
			if not manual:
				finishes[0].set_shader_parameter("sweep",0.75*drive-0.25)
		129,271:
			var angle = (0.60+drive*0.56) if id==129 else drive*0.51
			aim(Vector3(8*sin(angle),1.73 if id==129 else 0.0,8*cos(angle)),Vector3.ZERO)
		205:
			target.position.x = drive*0.041
		264,265:
			target.position.x = drive*0.2 if manual else 0.0
		272:
			var t = 0.5+0.5*drive
			if not manual:
				t = 0.0
				for j in 3:
					t += smoothstep(15+j*40,34+j*40,frame)/3.0
			var angle = deg_to_rad(75.0*t)
			target.rotation.y = angle
			var factor = cos(angle) if enabled else 1.0
			var pigment = GOLD.srgb_to_linear()*factor
			pigment.a = 1.0
			card.albedo_color = pigment.linear_to_srgb()
			angle_text.text = "%d°    ·    %d%% light" % [roundi(rad_to_deg(angle)),roundi(factor*100)]
			var n = Vector2.DOWN.rotated(-angle)
			var tangent = Vector2.RIGHT.rotated(-angle)
			pointer.points = PackedVector2Array([-64*tangent,64*tangent,Vector2.ZERO,
				78*n,66*n-8*tangent,78*n,66*n+8*tangent])
		_:
			if manual:
				sun.rotation_degrees.y = -35.0+drive*53.0
