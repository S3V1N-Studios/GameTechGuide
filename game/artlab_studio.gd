extends "res://base.gd"
## Matched 3D geometry for the material, style and intersection examples.
var studio: ShaderMaterial
var inset: Node2D
var puff: MeshInstance3D
var sprite: Sprite3D
const INK = Color("122539")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")

func build(n: int, side: bool, vp: SubViewport):
	super.build(n, side, vp)
	vp.msaa_3d = Viewport.MSAA_4X
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("193047")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bcd7fb")
	env.ambient_light_energy = .68
	if id in [150,151,152]:
		studio = ShaderMaterial.new()
		studio.shader = preload("res://shaders/artlab_studio.gdshader")
		studio.set_shader_parameter("experiment", id)
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 4.55
		_enamel()
		inset = Node2D.new()
		add_child(inset)
		inset.draw.connect(_cross_section)
		pipe(Vector3(-.95,-1.52,0), 2.3,2.38,.13,"334d62",self,64)
		pipe(Vector3(-.95,-1.66,0), 2.37,2.37,.15,"183147",self,64)
	elif id == 468:
		_vase()
	elif id == 473:
		_forest()
	elif id == 505:
		_step()

func _enamel():
	# Extrude the footprint, splitting vertices at the two hard caps.
	var x = 1.87
	var z = .96
	var c = 0.0 if id == 150 and not enabled else .18
	var ring_points = [Vector3(x,0,z),Vector3(x,0,-z),Vector3(-x,0,-z),Vector3(-x,0,z)]
	if c > 0.0:
		ring_points = [
			Vector3(x-c,0,z), Vector3(x,0,z-c), Vector3(x,0,-z+c), Vector3(x-c,0,-z),
			Vector3(-x+c,0,-z), Vector3(-x,0,-z+c), Vector3(-x,0,z-c), Vector3(-x+c,0,z)]
	if id == 152:
		ring_points.clear()
		for i in 14:
			ring_points.append(Vector3(1.57,0,0).rotated(Vector3.UP, TAU*i/14.0))
	var body = SurfaceTool.new()
	body.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h = Vector3.UP*1.45
	for i in ring_points.size():
		var a: Vector3 = ring_points[i]
		var b: Vector3 = ring_points[(i+1)%ring_points.size()]
		var face = Vector3.UP.cross(a-b).normalized()
		var na = face
		var nb = face
		if id == 151 or (id == 152 and enabled):
			var prev: Vector3 = ring_points[i-1]
			var next: Vector3 = ring_points[(i+2)%ring_points.size()]
			na = _average(prev,a,b)
			nb = _average(a,b,next)
		# Keep the middle portion planar so a bent reflection at the
		# shoulders is easy to compare with the true angle of the stripe.
		if id == 151 and face.z > .99:
			var left = a.lerp(b,.24)
			var right = a.lerp(b,.76)
			_surface(body,a,left,h,na,face)
			_surface(body,left,right,h,face,face)
			_surface(body,right,b,h,face,nb)
		else:
			_surface(body,a,b,h,na,nb)
		for point in [h,b+h,a+h]:
			body.set_normal(Vector3.UP)
			body.add_vertex(point)
		for point in [-h,a-h,b-h]:
			body.set_normal(Vector3.DOWN)
			body.add_vertex(point)
	mesh(body.commit(),Vector3(-.95,0,0),studio)

func _surface(tool, a, b, h, na, nb):
	for i in [0,1,2,2,1,3]:
		tool.set_normal(na if i<2 else nb)
		tool.add_vertex([a-h,a+h,b-h,b+h][i])

func _average(a,b,c):
	# Equal-height quads have area proportional to segment length.
	var l = Vector3.UP.cross(a-b)
	var r = Vector3.UP.cross(b-c)
	return (l+r).normalized() if id == 151 and enabled else (l.normalized()+r.normalized()).normalized()

func _cross_section():
	var font = ThemeDB.fallback_font
	if id == 152:
		inset.draw_line(Vector2(289,89),Vector2(415,60),GOLD,2,true)
		inset.draw_circle(Vector2(289,89),5,GOLD)
		inset.draw_string(font,Vector2(421,65),"Hard rim",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)
		return
	var col = MINT if enabled else GOLD
	inset.draw_rect(Rect2(391,70,171,177),INK)
	inset.draw_string(font,Vector2(391,227),"Normals" if id==151 else "Top view",HORIZONTAL_ALIGNMENT_CENTER,171,19,Color.WHITE)
	var cut = 0 if id==150 and not enabled else 34
	var a = Vector2(522-cut,131)
	var b = Vector2(522,131+cut)
	inset.draw_polyline(PackedVector2Array([Vector2(411,131),a,b,Vector2(522,195)]),Color.WHITE,4,true)
	if cut:
		inset.draw_line(a,b,col,5,true)
	else:
		inset.draw_circle(a,5,col)
	if id == 151:
		for point in [Vector2(430,131),a]:
			var dir = Vector2.UP
			if point == a:
				# Mirror the opposite half of the broad face across its center.
				var normal = _average(Vector3(-1.69,0,.96),Vector3(1.69,0,.96),Vector3(1.87,0,.78))
				dir = Vector2(normal.x,-normal.z)
			var tip = point+dir*45.
			inset.draw_line(point,tip,col,3,true)
			inset.draw_polyline(PackedVector2Array([tip-dir.rotated(.55)*10.,tip,tip-dir.rotated(-.55)*10.]),col,3,true)

func _vase():
	aim(Vector3(0,2.2,6.4),Vector3(0,1.63,0))
	cam.fov = 34
	pipe(Vector3(0,-.13,0),1.78,1.89,.26,"4b6472",self,64)
	pipe(Vector3(0,-.29,0),1.89,1.89,.07,"d6a75a",self,64)
	pipe(Vector3(0,-.56,0),1.87,1.96,.47,"273c57",self,64)
	var glaze = material("ffffff",.24,.06)
	glaze.albedo_texture = _paint()
	# A lathed ceramic vessel with a swept shoulder and open lip.
	var profile = [
		Vector2(.63,0),Vector2(.68,.11),Vector2(.65,.18),Vector2(1.01,.56),
		Vector2(1.21,.98),Vector2(1.25,1.36),Vector2(1.2,1.78),Vector2(1.04,2.04),
		Vector2(.73,2.28),Vector2(.53,2.47),Vector2(.49,2.76),Vector2(.57,2.94),
		Vector2(.67,3.03),Vector2(.66,3.13),Vector2(.55,3.13),Vector2(.49,3.01),
		Vector2(.425,2.8),Vector2(.426,2.39)]
	var vessel = SurfaceTool.new()
	vessel.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(profile.size()-1):
		for i in 72:
			for k in [0,2,1,2,3,1]:
				var ix = i+k%2
				var iy = j+int(k>=2)
				var a = TAU*ix/72.
				var p:Vector2 = profile[iy]
				var t:Vector2 = profile[mini(iy+1,profile.size()-1)]-profile[maxi(iy-1,0)]
				vessel.set_normal(Vector3(sin(a)*t.y,-t.x,cos(a)*t.y).normalized())
				vessel.set_uv(Vector2(ix/72.,1.-p.y/3.13))
				vessel.add_vertex(Vector3(sin(a)*p.x,p.y,cos(a)*p.x))
	mesh(vessel.commit(),Vector3.ZERO,glaze)
	pipe(Vector3(0,2.46,0),.44,.44,.12,"172337",self,48)

func _paint():
	var art = Image.create_empty(512,256,false,Image.FORMAT_RGB8)
	art.fill(Color("207498"))
	if enabled:
		# Layer short, tapered brush marks over a repeating wave and sun motif.
		for x in 512:
			var a = x*TAU/512.
			var waterline = 139 + 12*sin(8*a) + 3*sin(16*a)
			for y in range(78,223):
				var d = Vector2((x+32)%64-32,(y-117)*.86).length()
				var c = "23386a"
				if d<15: c = "ffb83e"
				if y>waterline: c = "45cec0"
				if y>waterline+5: c = "1d7695"
				if y>waterline+17+8*cos(8*a): c = "143764"
				if y>188: c = "319ba8"
				if y<83 or y>216: c = "ffba46"
				art.set_pixel(x,y,Color(c))
		for i in 2600:
			var x = rng.randi_range(0,511)
			var y = rng.randi_range(1,253)
			var color = art.get_pixel(x,y).lerp(Color("fff7c0") if i%2 else Color("022b40"),rng.randf_range(.05,.22))
			var slope = rng.randf_range(-.52,.52)
			var length = rng.randi_range(3,13)
			for k in length:
				var v = clampi(y+roundi(k*slope),0,254)
				art.set_pixel((x+k)%512,v,color)
				if k<length*.7: art.set_pixel((x+k)%512,v+1,color)
	art.generate_mipmaps()
	return ImageTexture.create_from_image(art)

func _forest():
	var pixels = preload("res://pixels.gd").new()
	sprite = Sprite3D.new()
	sprite.texture = pixels.decode(pixels.HERO)
	pixels.free()
	sprite.pixel_size = .09375
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = enabled
	sprite.position = Vector3(0,7.*sprite.pixel_size,0)
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(sprite)
	env.background_color = Color("9be8e6")
	sun.light_energy = .9
	env.ambient_light_energy = .45
	sun.rotation_degrees = Vector3(-43,-36,0)
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE if enabled else Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 6.
	cam.fov = 42
	# In the flat version the geometry functions as layers of solid-color cutouts.
	_tree_box(Vector3(0,-1.24,0),Vector3(38,2.45,9),"694454")
	_tree_box(Vector3(0,-.10,0),Vector3(38,.2,9),"a2cb57")
	_tree_box(Vector3(0,-.26,0),Vector3(38,.13,9),"4f984e")
	for i in range(-6,7):
		var p = Vector3(i*2.5+1.7,0,-3.6)
		_tree_box(p+Vector3.UP*1.6,Vector3(.6,3.2,.5),"7b4a40")
		for j in 4:
			_tree_box(p+Vector3.UP*(1.5+.56*j+sin(i*4.)*.32),Vector3(2.65-.5*j,.6,1.34),["135663","166963","21835d","8fba4b"][j])
	for i in range(-14,15):
		var p = Vector3(i*.83,0,-1.03+.2*sin(i))
		_tree_box(p+Vector3.UP*.13,Vector3(.2,.26,.11),"32986a")
		_tree_box(p+Vector3(.09,.27,0),Vector3(.23,.19,.22),"ffc343")
	# Foreground trail marker. The same post masks the courier as it passes.
	_tree_box(Vector3(0,.92,1.89),Vector3(.34,1.84,.42),"71483f")
	_tree_box(Vector3(0,1.48,1.89),Vector3(1.4,.51,.51),"ec973d")
	for i in 3:
		_tree_box(Vector3(.39-.12*i,1.48,2.17),Vector3(.14,.1+i*.11,.05),"fff2ba")
	_tree_box(Vector3(-.16,1.48,2.17),Vector3(.4,.1,.05),"fff2ba")

func _tree_box(p,s,c):
	var m = material(c)
	if not enabled: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box(p,s,m)

func _step():
	cam.fov = 41
	aim(Vector3(2.95,3.7,6.4),Vector3(0,1.75,0))
	box(Vector3(0,-.29,0),Vector3(23,.5,9),"214459")
	for i in range(-4,5):
		box(Vector3(i*2,-.01,0),Vector3(.04,.02,9),"396678")
	box(Vector3(0,.37,0),Vector3(7,.74,2.8),"275064")
	box(Vector3(0,.75,0),Vector3(7,.04,2.81),"ffb83e")
	box(Vector3(0,.87,0),Vector3(7,.2,2.82),"35586f")
	for x in range(-3,4):
		box(Vector3(x,.4,1.411),Vector3(.11,.11,.025),"cbd1d7")
	var img = Image.create_empty(160,160,false,Image.FORMAT_RGBA8)
	for y in 160:
		for x in 160:
			var v = Vector2(x-80,y-80)/79.
			var d = v.length()+.08*cos(v.angle()*6)+.04*sin(v.angle()*11)
			var noise = sin(v.x*13.+v.y*3.)*.07 + cos(v.y*17.-v.x*4.)*.06
			img.set_pixel(x,y,Color(.91,.96,1.,(.9+noise)*(1.-smoothstep(.55,.88,d))))
	var m = material("ffffff")
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.proximity_fade_enabled = enabled
	m.proximity_fade_distance = 1.55
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var quad = QuadMesh.new()
	quad.size = Vector2(4.6,4.6)
	puff = mesh(quad,Vector3(0,2.1,.15),m)
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func animate(t: float):
	var center = Vector3(-.95,0,0)
	match id:
		150:
			var a = lerpf(.06,.58,t)
			var target = center+Vector3.RIGHT.rotated(Vector3.UP,a)*.95
			aim(target+Vector3(0,2.55,8).rotated(Vector3.UP,a),target)
		151:
			aim(Vector3(0,2.1,9),Vector3.ZERO)
			studio.set_shader_parameter("sweep",lerpf(-1.04,.49,t))
		152:
			aim(Vector3(0,2.9,9),Vector3.ZERO)
			studio.set_shader_parameter("sweep",lerpf(-1.82,1.82,t))
		468:
			sun.rotation_degrees = Vector3(-26,lerpf(-94.,94.,t),0.)
			sun.light_energy = 3.0
		473:
			var x = lerpf(-3.,3.,t)
			sprite.position.x = x
			aim(Vector3(x,3.35 if enabled else 1.27,7.5),Vector3(x,1.27,0))
		505:
			puff.position.y = lerpf(2.29,.97,minf(1.,t*1.25))
