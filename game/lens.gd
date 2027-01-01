extends "res://harbor.gd"
## Projection, sampling and screen effects in Beacon Bay. All coordinates for
## the pixel tests are authored at 576 × 324, before the page scales the image.
const EDGES = [213, 214, 216, 218, 219, 220, 222, 285, 286, 287]
const UPSCALE = [214, 216, 286, 287]
const PLATE = [218, 219, 220, 222, 285, 286]
const INK = Color("122539")
const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const VIEW = Vector2(576, 324)
const SAMPLES = [Vector2(-.25,-.25), Vector2(.25,-.25), Vector2(.25,.25), Vector2(-.25,.25)]
var ui: Node2D
var tower_node
var model
var marker
var crop := Rect2()
var factor := 0
var origin := Vector2.ZERO
var detail := ""
var native_view: SubViewport
var native_camera: Camera3D
var step_number := 0
var offset_sample := Vector2.ZERO
var drag := Vector2.ZERO
var focus_mark := Vector3.ZERO
var rails: Array = []
var phase := 0.
var time_tick := 0
var prior_pixel := 0
var live_pixel := 0
var fetched_pixel := 0
var old_row := PackedColorArray()
var new_row := PackedColorArray()
var row_result := PackedColorArray()
var prior_anchor := Vector2.ZERO



func plain(color):
	var m = material(color)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func lettering(image, text, x, y, s, color, row_height = 0):
	if row_height == 0:
		row_height = s
	var bits = {"P":"111101111100100","I":"111010010010111","E":"111100110100111",
		"R":"110101110101101","7":"111001010010010","1":"010110010010111"}
	for c in text:
		for i in 15:
			if bits[c][i] == "1":
				image.fill_rect(Rect2i(x+(i%3)*s, y+(i/3)*row_height,s,row_height), color)
		x += 4*s


func deck():
	var tile := Image.create_empty(256,1024 if id == 259 else 256,false,Image.FORMAT_RGB8)
	tile.fill(INK)
	if id == 259:
		for x in range(6,256,20):
			if x < 84 or x > 167:
				tile.fill_rect(Rect2i(x,0,8,1024), Color("f2a331"))
		# Tall stencil strokes compensate for the short projected road axis.
		# Leave the near tile blank where an oversized digit would be cut off.
		for row in 3:
			lettering(tile,"17",107,48+row*256,6,Color.WHITE,32)
		tile.resize(256,3072,Image.INTERPOLATE_NEAREST)
	else:
		var s = 4 if id == 163 else 8
		for y in range(0,256,s):
			for x in range(0,256,s):
				if ((x+y)/s)%2 == 0:
					tile.fill_rect(Rect2i(x,y,s,s),Color("ffc775"))
	tile.generate_mipmaps()
	var road = plain("ffffff")
	road.albedo_texture = ImageTexture.create_from_image(tile)
	road.uv1_scale = Vector3(2,10,1)
	road.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if id == 163 and not enabled:
		road.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	if id == 259:
		road.uv1_scale = Vector3.ONE
		if enabled:
			road.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if id == 258:
		var levels := ShaderMaterial.new()
		levels.shader = preload("res://shaders/lens_road.gdshader")
		levels.set_shader_parameter("checks",road.albedo_texture)
		levels.set_shader_parameter("blend_mips",enabled)
		road = levels
	var path = PlaneMesh.new()
	path.size = Vector2(7,32)
	mesh(path,Vector3(0,0,-8),road)
	for x in [-3.57,3.57]:
		box(Vector3(x,0,-8),Vector3(.14,.18,32),"e5c792")
		for z in range(-20,8,3):
			pipe(Vector3(x,.25,z),.075,.11,.6,"713f2e")
			pipe(Vector3(x,.55,z),.084,.084,.14,"fdf0c9")


# The parent calls this hook when the harbor is ready. Set each feature once,
# without inheriting the parent scene's alternative camera or post effects.
func settings():
	if id == 213:
		viewport.use_taa = enabled
	if active([218]):
		viewport.msaa_3d = Viewport.MSAA_4X
	if active([219]):
		viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	if active([220]):
		viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	if active([285]):
		viewport.scaling_3d_scale = 2.
	if active([325]):
		viewport.scaling_3d_scale = .5
	if id in UPSCALE:
		viewport.scaling_3d_scale = .48
		if enabled:
			viewport.scaling_3d_mode = (Viewport.SCALING_3D_MODE_FSR2 if id in [214,287]
				else Viewport.SCALING_3D_MODE_FSR)
		elif id == 286:
			viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST
		elif id == 287:
			viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	if id in [442,463]:
		var card := ColorRect.new()
		card.position = Vector2(16,234)
		card.size = Vector2(96,50)
		card.color = Color(.5,.5,.5) if id == 442 else Color(.91,.91,.91)
		add_child(card)
	if id in EDGES or id in [163,259,260,310,442,448,449,452,454,455,456,457,458,463,475,515]:
		post = ShaderMaterial.new()
		post.shader = preload("res://shaders/camera.gdshader")
		post.set_shader_parameter("mode",id if enabled or id in [442,458,463] else 0)
		post.set_shader_parameter("strength",float(enabled))
		var fx := ColorRect.new()
		fx.size = VIEW
		fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx.material = post
		add_child(fx)


func magnify(center, scale_px, title, rect=Rect2(324,45,234,150)):
	crop = rect
	factor = scale_px
	detail = title
	post.set_shader_parameter("zoom",float(factor))
	post.set_shader_parameter("inset",Vector4(crop.position.x,crop.position.y,crop.size.x,crop.size.y))
	pick(center)


func pick(center):
	origin = (center - .5*crop.size/factor).round().clamp(Vector2.ZERO,VIEW-crop.size/factor)
	post.set_shader_parameter("source",origin)


func clear_stage():
	for node in get_children():
		if node is Node3D and node != sun and node != cam:
			node.visible = false
	sun.shadow_enabled = false


# Place real 3D meshes in a calibrated front plane. Subpixel cables, a
# striped sign texture and a wider steel rail react to different AA passes.
func pin(x,y,depth=6.):
	return Vector3(x-288.,162.-y,0.) * (2.*depth*tan(deg_to_rad(51.)*.5)/324.) + Vector3(0,0,6.-depth)


func girder(start, end, width, paint, depth=6.):
	var a = pin(start.x,start.y,depth)
	var b = pin(end.x,end.y,depth)
	var w = width*depth*2.*tan(deg_to_rad(51.)*.5)/324.
	var center = (a+b)*.5
	if id in [454,457]:
		center.y += 1.56
	var bar = box(center, Vector3((b-a).length(),w,.003),plain(paint))
	bar.rotation.z = (b-a).angle_to(Vector3.RIGHT) * (-1 if b.y<a.y else 1)
	return bar


func pier():
	clear_stage()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("b7e4fa")
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	girder(Vector2(-70,296),Vector2(656,296),195,"327585",12.)
	for x in range(-40,650,33):
		var h = rng.randi_range(14,48)
		girder(Vector2(x,212),Vector2(x,212-h),30,"6895ab",11.)
	for y in [222,234,267]:
		girder(Vector2(-40,y),Vector2(620,y),2,"65b7b6",10.)
	for x in range(14,610,82):
		girder(Vector2(x,273),Vector2(x,177),7,"243349",8.)
	girder(Vector2(-50,184), Vector2(635,184),4,"243349",7.)
	girder(Vector2(-50,209), Vector2(635,209),3,"243349",7.)
	girder(Vector2(-50,314), Vector2(635,314),96,"b2693b",7.)
	for x in range(-40,650,47):
		girder(Vector2(x,317), Vector2(x,271),2,"86482e",6.8)
	girder(Vector2(78,31),Vector2(78,292),12,"0b1625",6.1)
	girder(Vector2(78,52),Vector2(310,116),7,"06101c")
	girder(Vector2(78,33),Vector2(310,97),1.2,"172436")
	girder(Vector2(78,64),Vector2(310,128),.84,"0b1625")
	for x in range(86,310,21):
		var y = 33.+64.*(x-78)/232.
		girder(Vector2(x,y),Vector2(x,y+19),1.5,"172436")
	girder(Vector2(22,130),Vector2(78,41),2,"0b1625")
	girder(Vector2(78,32),Vector2(113,32),11,"e85534")
	var sign := Image.create_empty(96,40,false,Image.FORMAT_RGB8)
	sign.fill(INK)
	lettering(sign,"PIER7",10,10,4,Color("ffeccc"))
	for x in range(2,94,4):
		sign.fill_rect(Rect2i(x,2,2,4),GOLD)
		sign.fill_rect(Rect2i(x,34,2,4),GOLD)
	var surface = plain("ffffff")
	surface.albedo_texture = ImageTexture.create_from_image(sign)
	surface.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	var pane = QuadMesh.new()
	pane.size = Vector2(96,40)*pin(289,162,5.9).x
	var nameplate = mesh(pane,pin(181,119,5.9),surface)
	nameplate.rotation.z = -.063
	for x in [146,216]:
		girder(Vector2(x,79.+(x-146)*.27),Vector2(x,107),2,"102535")
	marker = ball(pin(78,42,5.8),.126,plain("ff6914"))
	marker.visible = id in [213,214,216,287]
	ball(Vector3(0,0,.092),.067,plain("ffff83"),marker)
	match id:
		219,286:
			magnify(Vector2(181,115),3,"3×   PIER SIGN",Rect2(276,44,282,168))
		222:
			magnify(Vector2(178,76),24,"24×   SAMPLE GRID",Rect2(296,45,264,192))
		216:
			magnify(Vector2(180,72),6,"6×   FROM 48%",Rect2(318,40,240,108))
			native_view = SubViewport.new()
			native_view.size = Vector2i(576,324)
			native_view.world_3d = viewport.find_world_3d()
			native_view.world_2d = World2D.new()
			native_view.render_target_update_mode = viewport.render_target_update_mode
			add_child(native_view)
			native_camera = Camera3D.new()
			native_camera.fov = cam.fov
			native_view.add_child(native_camera)
			native_camera.current = true
		218:
			magnify(Vector2(178,91),5,"5×   RAIL + PAINT",Rect2(295,46,265,190))
		_:
			magnify(Vector2(180,72),6,"6×   ROOF" if id == 220 else "6×   RAIL")
	if id == 220:
		# The long black lip of a shelter against open sky.
		girder(Vector2(78,64),Vector2(310,128),15,"ae442b",6.04)
		girder(Vector2(306,121),Vector2(306,280),9,"0b1625",6.08)


func lighthouse_test():
	clear_stage()
	if id in [465,466]:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("29445e")
	tower_node = super.beacon()
	tower_node.position = Vector3(3,0,-10)
	if id == 464:
		box(Vector3(3,-.45,-10),Vector3(6,.86,5),"528b68")
		# With the camera on its mark every point of the scaled copy lies
		# on the same ray as a full tower on the empty island to the left.
		model = super.beacon()
		model.scale = Vector3.ONE*.36
		var spot = Vector3(-3,0,-10)
		model.position = Vector3(0,3,10).lerp(spot,.36) if enabled else spot
		box(Vector3(-3,-.45,-10),Vector3(6,.86,5),"528b68")
		var h = model.position.y
		pipe(model.position-Vector3.UP*(h+.7)*.5,.43,.43,h+.7,"765332")
		# A low rail masks the base of the miniature from the first mark.
		box(Vector3(0,.37,4.2),Vector3(19,3.46,.16),"87432d")
		for x in range(-9,10):
			box(Vector3(x,1.96,5.9),Vector3(.98,.20,3.3),"bf7341" if x%2 else "b06c38")
		box(Vector3(0,2.14,4.2),Vector3(19,.1,.3),"ffbe63")
		box(Vector3(0,-.76,-6),Vector3(300,.1,300),"2b8a98")
	elif id == 465:
		tower_node.position = Vector3(-3,0,-3)
		tower_node.scale = Vector3.ONE*.67
		for x in range(-5,5):
			for z in range(-5,5):
				box(Vector3(x+.5,-.15,z+.5),Vector3(.97,.3,.97),
					"567e7d" if (x+z)%2==0 else "769f8d")
		box(Vector3(1.5,1.5,1.5),Vector3(3,3,3),"df8a46")
		focus_mark = Vector3(3,3,3)
	elif id == 466:
		tower_node.visible = false
		box(Vector3(0,-.2,0),Vector3(2.3,.4,13),"bc7e42")
		for z in [-5.,-2.5,0.,2.5,5.]:
			pipe(Vector3(0,1.1,z),.25,.25,2.2,"263751")
			for h in [.4,1.8]:
				pipe(Vector3(0,h,z),.26,.26,.23,"ffbd48")
			rails.append(Vector3(0,0,z))


func night():
	sky_mat.sky_top_color = Color("0d173a")
	sky_mat.sky_horizon_color = Color("7d5369") if id == 448 else Color("1a3052")
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sun.light_energy = .32 if id == 448 else .16
	sun.light_color = Color("97bafa")
	env.ambient_light_energy = .3
	if id == 449:
		marker = joint(Vector3.ZERO)
		box(Vector3.ZERO,Vector3(1.25,.52,.91),"e24c2a",marker)
		box(Vector3(0,.44,0),Vector3(.9,.4,.71),"376678",marker)
		for dx in [-.54,.54]:
			ball(Vector3(dx,-.26,.14),.25,"102131",marker)
		pipe(Vector3(0,.14,.5),.22,.22,.16,"714631",marker).rotation.x = PI/2.
		sun_glow.reparent(marker)
		sun_glow.position = Vector3(0,.14,.59)
		sun_glow.scale = Vector3.ONE*.099
		var light = lantern(Vector3.ZERO,"ffc368",2.,2.4)
		light.reparent(marker)
		light.position = Vector3(0,.14,.81)
	else:
		sun_glow.scale = Vector3.ONE*.59


func gate():
	for x in [-240.,0.,240.]:
		if id == 457 and x == 0:
			continue
		girder(Vector2(x+288,-30),Vector2(x+288,354),11,"142134",3.)
		girder(Vector2(x+296,-30),Vector2(x+296,354),5,"fff5e4",3.)
	if id == 457:
		for y in [43.,277.]:
			girder(Vector2(-35,y),Vector2(611,y),9,"19253b",3.)


func build(n,side,vp):
	super.build(n,side,vp)
	for coin in rings:
		coin.visible = false
	actor.visible = id in [224,242,310,325,442,455,460,461,463,543]
	actor.position = Vector3(0,0,.3)
	actor.rotation.y = -.95
	stride(1.2,.48)
	if id in EDGES:
		pier()
	if id in [464,465,466]:
		lighthouse_test()
	if id in [448,449]:
		night()
	if id in [454,457]:
		gate()
	if id in [163,259,260]:
		magnify(Vector2(252,136),3,"3×   ROAD",Rect2(339,39,222,102))
	if id == 221:
		clear_stage()
		env.background_mode = Environment.BG_COLOR
		env.background_color = INK
		old_row.resize(22)
		new_row.resize(22)
		row_result.resize(22)
	if id == 454:
		magnify(Vector2(55,156),5,"5×   OUTER POST",Rect2(338,49,220,160))
	if id == 456:
		var wall = plain("374960")
		box(Vector3(-1.85,1.,2.),Vector3(2.8,2.7,.1),wall)
		for y in [.38,1.68]:
			box(Vector3(-1.85,y,2.08),Vector3(2.8,.09,.1),"315061")
		magnify(Vector2(155,149),3,"3×   SHADOW",Rect2(330,50,225,147))
	if id in [458,475]:
		magnify(Vector2(175,109),4,"4×   ROOF" if id == 458 else "4×   WALL",Rect2(334,41,224,152))
	if id == 543:
		actor.position = Vector3(0,.55,.85)
		actor.rotation.y = 1.3
		stride(1.44,1.15)
		for coin in rings:
			coin.visible = true
			coin.rotation.y = .6
			coin.position += Vector3(.97,1.25,-2.25)
	if id == 242:
		cam.fov = 78. if enabled else 36.
	if id == 461:
		var focal = 50. if enabled else 21.
		cam.fov = rad_to_deg(2.*atan(24./(2.*focal)))
	if id == 460:
		focus_mark = Vector3(.245,1.42,.62)
		var lens = CameraAttributesPhysical.new()
		lens.frustum_focal_length = 60. if enabled else 28.
		lens.frustum_focus_distance = 4. if enabled else 13.
		lens.exposure_aperture = 1.4
		cam.attributes = lens
	ui = Node2D.new()
	ui.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(ui)
	ui.draw.connect(paint)


func motion_sample(frame, manual):
	var dx = int(round(drag.x)) if manual else roundi(6.*sin(frame*.045))
	live_pixel = 10+clampi(dx,-7,7)
	if frame == 0:
		prior_pixel = live_pixel
	for i in 22:
		old_row[i] = (GOLD if i == prior_pixel else MINT if i == prior_pixel-1 else Color("35556c"))
		new_row[i] = (GOLD if i == live_pixel else MINT if i == live_pixel-1 else Color("35556c"))
	for i in 22:
		var source_i = i-(live_pixel-prior_pixel) if enabled else i
		var history = old_row[source_i] if source_i>=0 and source_i<22 else new_row[i]
		row_result[i] = history.lerp(new_row[i],.42)
	fetched_pixel = prior_pixel if enabled else live_pixel


func track_rail(f):
	var movement = 0. if id in PLATE else 2.*smoothstep(.0,1.,phase)-1.
	var shift = Vector2(movement*19.,movement*4.)+drag
	cam.position = pin(288.+shift.x,162.+shift.y)+Vector3(0,0,6)
	cam.rotation = Vector3.ZERO
	if id == 222:
		step_number = int(f/15)%4
		offset_sample = SAMPLES[step_number] if enabled else Vector2.ZERO
		var span = 2.*cam.near*tan(deg_to_rad(51.)*.5)
		# Off-axis projection. At the near plane a pixel spans span/324
		# world units. Positive screen y points down, unlike camera y.
		cam.set_frustum(span,offset_sample*Vector2(1,-1)*span/324.,cam.near,cam.far)
	if marker.visible:
		var u = 124.+116.*phase
		marker.position = pin(u,48.+(u-78.)*64./232.,5.8)
		pick(Vector2(180,72)-shift)
	if native_camera:
		native_camera.transform = cam.transform


func tick(f, keys, manual):
	clock = f/60.
	time_tick = f
	phase = clampf(f/135.,0.,1.)
	if manual:
		drag += Vector2(keys.x,keys.z)*(.2 if id==221 else .67)
		drag = drag.clamp(Vector2(-45,-40),Vector2(45,40))
	ui.queue_redraw()
	if post:
		post.set_shader_parameter("clock",clock)
	if id in EDGES:
		track_rail(f)
		return
	if id == 221:
		# One simulation step is held for the reader. History always comes
		# from the preceding step, even on intervening presentation ticks.
		if f%15 == 0 or manual:
			prior_pixel = live_pixel
			motion_sample(f,manual)
		return
	var eye = Vector3(1.85,2.35,6.2)
	var target = Vector3(0,1.74,-3.)
	if id in ROAD:
		var advance = smoothstep(.0,1.,clampf(f/95.,0.,1.))*3.6 if id == 163 else 0.
		if id == 260:
			advance = .035*f
			viewport.texture_mipmap_bias = (2. if f < 85 else -1.5) if enabled else 0.
		eye = Vector3(0,1.38,5.6-advance)
		target = eye+Vector3(0,-1.89,-8.)
	if id in [224,325]:
		cam.fov = 59.
		target.y = 2.62
		if id == 224:
			viewport.scaling_3d_scale = .5 if enabled and 35<=f and f<110 else 1.
			eye.x += sin(clock*1.7)
			actor.position.z = 1.35-phase*5.
			actor.rotation.y = PI/2.
			stride(clock*11.)
	if id in [242,461]:
		eye = Vector3(.0,2.16,6.4)
		target = Vector3(0,2.80,-7.)
	if id == 448:
		eye = Vector3(0,2.6,6.)
		target = Vector3(0,4.7,-6.)
		sun_glow.position = Vector3(-14.+9.*phase,14.8+3.*phase,-23.)
	if id == 449:
		eye = Vector3(0,1.61,5.6)
		target = Vector3(0,1.03,-5.)
		marker.position = Vector3(-1.26+2.42*phase,.51+.045*sin(clock*7.),-1.9+4.1*phase)
	if id == 452:
		eye = Vector3(4.,2.45,6.8)
		target = Vector3(-5.+11.*smoothstep(.14,.74,phase),2.,-7.5)
	if id in [454,457]:
		eye = Vector3(0,0,6)
		target = Vector3.ZERO
		# Translate the full calibration gate along with the eye height.
		eye.y = 1.56
		target.y = eye.y
		if active([457]):
			post.set_shader_parameter("strength",.55 if f<65 else .18)
	if id == 455:
		eye = Vector3(.15,1.48,4.05)
		target = Vector3(0,1.,.3)
	if id == 456:
		eye = Vector3(0,1.55,5.8)
		target = Vector3(0,1.55,0)
		post.set_shader_parameter("clock",minf(clock,1.5))
	if id in [458,475]:
		eye = Vector3(-.6,2.3,1.9)
		target = Vector3(-1.14,1.9,-7.8)
		if active([458]):
			post.set_shader_parameter("strength",.62 if f<65 else 1.45)
	if id == 460:
		eye = focus_mark+Vector3(.8,0,sqrt(15.36))
		target = focus_mark
	if id == 464:
		eye = Vector3(0,3,10).lerp(Vector3(11.4,7.8,8.4),smoothstep(.37,.94,phase))
		target = Vector3(0,4.,-10.).lerp(Vector3(0,3.35,-4.),smoothstep(.37,.94,phase))
	if id == 465:
		target = Vector3(0,1.7,0)
		eye = target+Vector3(10,10,10)
		if enabled:
			cam.set_orthogonal(15.,.08,250.)
	if id == 466:
		target = Vector3(0,1.,0)
		eye = Vector3(6.2,3.7,8.7)
		cam.fov = 53.
		if enabled:
			cam.set_orthogonal(9.,.08,250.)
	if id == 515:
		eye = Vector3(2.4,2.86,-1.)
		target = Vector3(1.32+3.14*phase,4.11,-8.95)
	if id == 543:
		target = actor.position+Vector3.UP
		var arc = 2.02*smoothstep(.0,.94,phase)
		if manual:
			arc = drag.x*.07
		if not enabled:
			arc = 0.
		var radius = clampf(4.4+drag.y*.05,2.6,6.2) if enabled else 4.4
		eye = target+Vector3(sin(arc)*radius,1.17-.56*arc,cos(arc)*radius)
	elif manual:
		eye += Vector3(drag.x*.04,0,drag.y*.04)
	aim(eye,target)
	if id == 259:
		pick(cam.unproject_position(Vector3(0,0,-4.))+Vector2(0,4))
	if id in [458,475]:
		pick(cam.unproject_position(Vector3(-4.87,3.94,-7.80) if id == 458 else Vector3(-4.51,2.29,-8.13)))
	if id in [448,449]:
		post.set_shader_parameter("light_uv",cam.unproject_position(sun_glow.global_position)/VIEW)
	if id == 452:
		var anchor = cam.unproject_position(Vector3(0,2.,-7.5))/VIEW
		# A single depth reference models rotational camera blur. Integrate
		# the current frame over 0.9 ticks of measured screen displacement.
		post.set_shader_parameter("shutter",.9*(anchor-prior_anchor) if f>0 else Vector2.ZERO)
		prior_anchor = anchor


# All annotation is drawn after the 3D reconstruction and lens pass.
func chip(text, p, tint=Color.WHITE, font_size=16):
	var font = ThemeDB.fallback_font
	var w = font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	ui.draw_rect(Rect2(p,Vector2(w+16,font_size+12)),INK)
	ui.draw_string(font,p+Vector2(8,font_size+4),text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,tint)


func crop_frame():
	var outline = Rect2(origin,crop.size/factor)
	ui.draw_rect(outline.grow(1),INK,false,3.)
	ui.draw_rect(outline.grow(1),GOLD,false,1.5)
	ui.draw_rect(crop.grow(1),INK,false,4.)
	ui.draw_rect(crop.grow(1),GOLD,false,1.5)
	chip(detail,crop.position-Vector2(1,29),GOLD)
	if id == 216:
		var raw = Rect2(crop.position+Vector2(0,154),crop.size)
		ui.draw_texture_rect_region(native_view.get_texture(),raw,outline)
		ui.draw_rect(raw.grow(1),INK,false,4.)
		ui.draw_rect(raw.grow(1),MINT,false,1.5)
		chip("6×   NATIVE",raw.position-Vector2(1,29),MINT)
	if id == 222:
		for y in 8:
			for x in 11:
				var cell = Rect2(crop.position+Vector2(x,y)*factor,Vector2.ONE*factor)
				ui.draw_rect(cell,Color(.12,.31,.4,.52),false,1.)
				var dot = cell.get_center()+factor*offset_sample
				ui.draw_circle(dot,2.8,INK)
				ui.draw_circle(dot,1.9,GOLD)
		chip("SAMPLE   %d / %d" % [step_number+1 if enabled else 1,4 if enabled else 1],Vector2(294,246),GOLD)
		chip("x  %+.2f      y  %+.2f  px" % [offset_sample.x,offset_sample.y],Vector2(294,278))


func ruler(base,side):
	var bottom = cam.unproject_position(base)
	var top = cam.unproject_position(base+Vector3.UP*2.2)
	var p = Vector2(bottom.x+side*29,top.y)
	var q = Vector2(p.x,bottom.y)
	ui.draw_line(p,q,GOLD,3.)
	for v in [p,q]:
		ui.draw_line(v-Vector2(6,0),v+Vector2(6,0),GOLD,3.)
	chip("%d px" % roundi(q.y-p.y),p-Vector2(31,34),GOLD)


func paint_history():
	var rows = [old_row,new_row,row_result]
	var captions = ["Previous frame","Now","Blended result"]
	for i in 3:
		var y = 44+100*i
		chip(captions[i],Vector2(17,y-35),Color.WHITE,17)
		for x in 22:
			var block = Rect2(24+24*x,y,22,30)
			ui.draw_rect(block,rows[i][x])
			if (i==0 and x==fetched_pixel) or (i==1 and x==live_pixel):
				ui.draw_rect(block.grow(2),Color.WHITE,false,2.)
	var a = Vector2(35+24*fetched_pixel,78)
	var b = Vector2(35+24*live_pixel,139)
	ui.draw_line(a,b,GOLD,3.,true)
	for dg in [-.55,.55]:
		ui.draw_line(b,b+(a-b).normalized().rotated(dg)*13.,GOLD,3.,true)
	chip("Reuse this column" if not enabled else "Follow the gold pixel",Vector2(342,9),MINT)
	chip("History 58%    Current 42%",Vector2(16,284),MINT)


func paint():
	if factor>0:
		crop_frame()
	match id:
		163:
			chip("WALK" if time_tick<95 else "HELD VIEW",Vector2(14,278),GOLD)
		218:
			chip("Texture stripes",Vector2(119,146))
		221:
			paint_history()
		224,325:
			var scale_value = viewport.scaling_3d_scale
			chip("%d × %d   WORLD" % [roundi(576*scale_value),roundi(324*scale_value)],Vector2(12,12),MINT,18)
			chip("H   U   D     576 × 324",Vector2(356,12),Color.WHITE,18)
			ui.draw_rect(Rect2(359,14,24,26),GOLD,false,2.)
			if id == 224:
				var load_on = 35<=time_tick and time_tick<110
				chip("SCRIPTED LOAD" if load_on else "NORMAL",Vector2(14,271),GOLD if load_on else Color.WHITE)
				ui.draw_rect(Rect2(18,304,540,7),INK)
				ui.draw_rect(Rect2(18+35*3.6,304,75*3.6,7),GOLD)
				ui.draw_rect(Rect2(15+min(time_tick,150)*3.6,299,6,17),Color.WHITE)
		242:
			chip("Vertical FOV   %d°" % roundi(cam.fov),Vector2(15,277),MINT,18)
		258:
			chip("Each color marks a mip level",Vector2(13,278),Color.WHITE)
		260:
			chip("MIP BIAS   %+.1f" % viewport.texture_mipmap_bias,Vector2(13,278),GOLD,18)
		285:
			chip("1152 × 648   →   576 × 324" if enabled else "576 × 324   →   576 × 324",Vector2(14,279))
		442,463:
			ui.draw_rect(Rect2(15,233,98,52),Color.WHITE,false,2.)
			chip("Neutral gray" if id == 442 else "White card",Vector2(14,285))
			if id == 463:
				chip("Gains from white patch" if enabled else "Amber lamp",Vector2(120,245))
			else:
				chip("Warm evening" if enabled else "Clear daylight",Vector2(124,245),GOLD)
		452:
			chip("PAN" if .14<phase and phase<.74 else "STOP",Vector2(14,276),MINT)
		454:
			chip("Center post",Vector2(220,266))
		455:
			chip("DELIVERY   1",Vector2(12,12),Color.WHITE)
		456:
			chip("1×   NATIVE" if time_tick<90 else "1×   HELD FRAME",Vector2(85,184),MINT)
		457:
			for x in [48.,528.]:
				ui.draw_dashed_line(Vector2(x,8),Vector2(x,316),Color(1.,.85,.44,.87),2.,6.)
			for y in [43.,277.]:
				ui.draw_dashed_line(Vector2(7,y),Vector2(569,y),Color(1.,.85,.44,.87),2.,6.)
			chip(("Strong" if time_tick<65 else "Subtle") if enabled else "Straight guides",Vector2(205,283))
		458:
			chip(("Moderate" if time_tick<65 else "High") if enabled else "Soft original",Vector2(14,275),GOLD)
		460:
			var lens = cam.attributes
			chip("%d mm    f/1.4    24 mm sensor height" % roundi(lens.frustum_focal_length),Vector2(13,11))
			chip("Focus   %.1f m" % lens.frustum_focus_distance,Vector2(13,277),GOLD)
			# Keep the focus brackets clear of the eyes in the tight shot.
			var point = focus_mark if enabled else Vector3(-3.9,1.75,-7.72)
			var target = cam.unproject_position(point)
			for x in [-1,1]:
				for y in [-1,1]:
					var corner = target+Vector2(x,y)*(Vector2(56,32) if enabled else Vector2(17,22))
					for d in [Vector2(x,0),Vector2(0,y)]:
						ui.draw_line(corner,corner-d*10.,INK,5.)
						ui.draw_line(corner,corner-d*10.,GOLD,2.)
		461:
			chip("%d mm lens    24 mm sensor height" % [50 if enabled else 21],Vector2(13,13),MINT)
			chip("Vertical FOV   %.1f°" % cam.fov,Vector2(13,277))
		464:
			chip("From the mark" if phase<.37 else "Side view",Vector2(15,276),GOLD)
		465:
			var start = cam.unproject_position(focus_mark)
			var axes = [Vector3.LEFT,Vector3.DOWN,Vector3.FORWARD]
			for i in 3:
				var end = cam.unproject_position(focus_mark+axes[i]*3.)
				var tint = [MINT,Color.WHITE,GOLD][i]
				ui.draw_line(start,end,INK,6.,true)
				ui.draw_line(start,end,tint,3.,true)
				chip("%s  %d" % ["XYZ"[i],roundi(start.distance_to(end))],end-Vector2(26,11),tint)
			chip("3 m edges    Length in pixels",Vector2(13,12))
		466:
			ruler(rails.front(),1)
			ruler(rails.back(),-1)
		475:
			chip("Ink + hatch" if enabled else "Painted wall",Vector2(14,274),GOLD)
		515:
			for i in 4:
				ui.draw_arc(Vector2(.53,.44)*VIEW,37.,i*PI/2.-.18,i*PI/2.+.18,10,GOLD,2.)
		543:
			chip("Paused   •   Left / Right orbit   •   Up / Down zoom" if enabled else "Paused   •   Follow camera",Vector2(12,275),MINT)
