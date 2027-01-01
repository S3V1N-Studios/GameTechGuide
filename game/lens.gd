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
	if id == 463:
		_white_card()
	if id == 442:
		var card := ColorRect.new()
		card.position = Vector2(16,234)
		card.size = Vector2(96,50)
		card.color = Color(.5,.5,.5)
		add_child(card)
	if id in EDGES or id in [163,259,260,310,442,448,449,452,454,455,456,457,458,475,515]:
		post = ShaderMaterial.new()
		post.shader = preload("res://shaders/camera.gdshader")
		post.set_shader_parameter("mode",id if enabled or id in [442,458] else 0)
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
		_make_plates()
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


# #221. Three layers of original pixel art are rasterized into a color image
# and a surface-ID buffer. History is the last resolved image, including any
# ghosts accumulated by the uncompensated comparison.
const FILM_SIZE := Vector2i(144,40)
const FERRY_LIGHT := Vector2i(16,3)
const CURRENT_WEIGHT := .42
var plates: Array[Image] = []
var layer_pose: Array[Transform2D] = []
var surfaces := PackedByteArray()
var earlier: Image
var current: Image
var resolved: Image
var previews: Array[ImageTexture] = []
var light_pixel := Vector2i.ZERO
var old_light := Vector2i.ZERO
var lookup := Vector2i.ZERO
var hidden_history := 0
var frames_resolved := 0
var piloting := false


func _make_plates():
	# Sunset, breakwater, distant lamps, striped tower, then the sea.
	var bay := Image.create_empty(208,40,false,Image.FORMAT_RGBA8)
	for y in 24:
		bay.fill_rect(Rect2i(0,y,208,1), Color("274171").lerp(Color("e78968"),y/24.))
	for x in range(0,208,7):
		var h = rng.randi_range(4,10)
		bay.fill_rect(Rect2i(x,24-h,6,h),Color("384568"))
		for j in range(25-h,22,3):
			bay.set_pixel(x+2,j,Color("ffc889"))
			bay.set_pixel(x+4,j,Color("ffa462"))
	for i in 5:
		bay.fill_rect(Rect2i(78,9+3*i,6,3),Color("ef5246") if i%2 else Color("fff3da"))
	bay.fill_rect(Rect2i(77,5,8,4),INK)
	bay.fill_rect(Rect2i(79,6,4,2),GOLD)
	for i in 3:
		bay.fill_rect(Rect2i(79-i,2+i,4+2*i,1),Color("ec5444"))
	bay.fill_rect(Rect2i(0,24,208,16),Color("12516a"))
	for i in 95:
		bay.fill_rect(Rect2i(rng.randi_range(0,202),rng.randi_range(24,39),rng.randi_range(2,6),1),
			Color("418b97") if i%3 else Color("103950"))
	# Ferry. The selected pixel belongs to a lamp mounted on the mast.
	var ferry := Image.create_empty(34,28,false,Image.FORMAT_RGBA8)
	ferry.fill_rect(Rect2i(15,4,3,9),INK)
	ferry.fill_rect(Rect2i(13,0,7,7),INK)
	ferry.fill_rect(Rect2i(14,1,5,5),Color("ee7428"))
	ferry.fill_rect(Rect2i(15,2,3,3),GOLD)
	ferry.fill_rect(Rect2i(9,10,16,8),Color("ffeed3"))
	ferry.fill_rect(Rect2i(8,9,18,2),MINT)
	for x in [10,15,20]:
		ferry.fill_rect(Rect2i(x,12,4,4),INK)
		ferry.fill_rect(Rect2i(x,12,3,2),Color("55b8bb"))
	ferry.fill_rect(Rect2i(4,13,3,6),INK)
	ferry.fill_rect(Rect2i(3,12,5,2),Color("eb5538"))
	ferry.fill_rect(Rect2i(0,18,34,2),Color("fff4de"))
	for i in 6:
		ferry.fill_rect(Rect2i(1+i,20+i,32-2*i,1),Color("e85138") if i<4 else INK)
	ferry.fill_rect(Rect2i(0,26,30,1),Color("94ebd8"))
	ferry.fill_rect(Rect2i(3,27,12,1),Color("49b8b4"))
	# Posts mask part of the hull and expose fresh background as it passes.
	var posts := Image.create_empty(220,40,false,Image.FORMAT_RGBA8)
	for x in range(9,213,46):
		posts.fill_rect(Rect2i(x,27,6,13),INK)
		posts.fill_rect(Rect2i(x-1,26,8,2),Color("f6ba6b"))
		posts.fill_rect(Rect2i(x+1,30,4,1),MINT)
	plates = [bay,ferry,posts]


func _rasterize(poses: Array[Transform2D]) -> PackedByteArray:
	var owners := PackedByteArray()
	owners.resize(FILM_SIZE.x*FILM_SIZE.y)
	current = Image.create_empty(FILM_SIZE.x,FILM_SIZE.y,false,Image.FORMAT_RGBA8)
	for layer in plates.size():
		var image := plates[layer]
		var at := Vector2i(poses[layer].origin)
		var visible_area := Rect2i(at,image.get_size()).intersection(Rect2i(Vector2i.ZERO,FILM_SIZE))
		for y in range(visible_area.position.y,visible_area.end.y):
			for x in range(visible_area.position.x,visible_area.end.x):
				var color := image.get_pixel(x-at.x,y-at.y)
				if color.a>0.:
					current.set_pixel(x,y,color)
					owners[y*FILM_SIZE.x+x] = layer
	return owners


func _advance_film(frame: int, manual: bool):
	# A pixel-art camera scrolls at one pixel per frame. The boat translates
	# independently, and the nearer pier uses a faster parallax scroll.
	var step := roundi(pingpong(float(frame/5),30.))
	var camera := Transform2D(0.,Vector2(-step,0))
	var boat := Vector2(6+4*step,6+roundi(2.*sin(step*.42)))
	if manual:
		if not piloting:
			piloting = true
			if layer_pose.size()>1:
				drag = layer_pose[1].origin-Vector2(51,6)
		boat = Vector2(step+51+drag.x,clampf(6.+drag.y,4.,11.)).round()
	# The flashing lamp also tests temporal blending when the matching
	# surface has a different color in the previous frame.
	var flash = .5+.5*sin(frame*TAU/45.)
	plates[1].fill_rect(Rect2i(15,2,3,3),GOLD.lerp(Color("ffffcb"),flash))
	var poses: Array[Transform2D] = [
		camera, camera*Transform2D(0.,boat), camera*camera
	]
	var owners := _rasterize(poses)
	old_light = light_pixel
	light_pixel = Vector2i(poses[1]*Vector2(FERRY_LIGHT))
	if resolved == null:
		resolved = current
		layer_pose = poses
		surfaces = owners
		old_light = light_pixel
	earlier = resolved
	resolved = Image.create_empty(FILM_SIZE.x,FILM_SIZE.y,false,Image.FORMAT_RGBA8)
	# A local surface point maps through the inverse current pose and the
	# previous pose. We only accept history where the same layer was visible.
	var to_previous: Array[Transform2D] = []
	for layer in plates.size():
		to_previous.append(layer_pose[layer]*poses[layer].affine_inverse())
	var bounds := Rect2i(Vector2i.ZERO,FILM_SIZE)
	for y in FILM_SIZE.y:
		for x in FILM_SIZE.x:
			var pixel := Vector2i(x,y)
			var layer := owners[y*FILM_SIZE.x+x]
			var src := Vector2i(to_previous[layer]*Vector2(pixel)) if enabled else pixel
			var fresh := current.get_pixelv(pixel)
			if pixel == light_pixel:
				lookup = src
			if bounds.has_point(src) and (not enabled or surfaces[src.y*FILM_SIZE.x+src.x]==layer):
				resolved.set_pixelv(pixel,earlier.get_pixelv(src).lerp(fresh,CURRENT_WEIGHT))
			else:
				resolved.set_pixelv(pixel,fresh)
				hidden_history += 1
	layer_pose = poses
	surfaces = owners
	frames_resolved += 1
	for i in 3:
		var image: Image = [earlier,current,resolved][i]
		if previews.size()<=i:
			previews.append(ImageTexture.create_from_image(image))
		else:
			previews[i].update(image)


func paint_history():
	if previews.size()!=3:
		return
	# The two zooms use the same crop. Only the lookup marker moves.
	var start := Vector2(light_pixel)-Vector2(18,6)
	for i in 2:
		var p := Vector2(12+336*i,34)
		var area := Rect2(p,Vector2(216,84))
		chip("Previous blend" if i==0 else "Current frame",p-Vector2(1,32),Color.WHITE,17)
		ui.draw_texture_rect_region(previews[i],area,Rect2(start,Vector2(36,14)))
		ui.draw_rect(area.grow(1),Color("67839b"),false,2.)
		var selected := Vector2(lookup if i==0 else light_pixel)
		var mark := Rect2(p+(selected-start)*6.,Vector2(6,6))
		ui.draw_rect(mark.grow(3),INK,false,4.)
		ui.draw_rect(mark.grow(3),Color.WHITE,false,2.)
	chip("Offset",Vector2(255,15),MINT,16)
	ui.draw_line(Vector2(246,60),Vector2(328,60),MINT,3.)
	ui.draw_polyline(PackedVector2Array([Vector2(318,51),Vector2(328,60),Vector2(318,69)]),MINT,3.)
	chip("%+d, %+d px" % [lookup.x-light_pixel.x,lookup.y-light_pixel.y], Vector2(235,78),MINT,16)
	chip("58% history   +   42% current",Vector2(10,128),GOLD,16)
	chip("Blended result",Vector2(422,128),Color.WHITE,16)
	ui.draw_texture_rect(previews[2],Rect2(0,164,576,160),false)


# #463. Meter the first uncorrected harbor image. The reference is a
# diffuse mesh lit by the same lights as the harbor.
const CARD_AREA := Rect2i(32,244,64,30)
var reference_card: MeshInstance3D
var gains := Vector3.ONE
var patch_read := false
var first_draw := true


func _white_card():
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sun.light_color = Color("ffbe86")
	sun.light_energy = 1.1
	env.ambient_light_color = sun.light_color
	env.ambient_light_energy = .4
	sky_mat.sky_top_color = Color("925f51")
	sky_mat.sky_horizon_color = Color("eac19f")
	var distance = .85
	var pixel = 2.*distance*tan(deg_to_rad(cam.fov)*.5)/VIEW.y
	var quad = QuadMesh.new()
	quad.size = Vector2(96,50)*pixel
	var white = material("ededed",1.)
	white.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	white.metallic_specular = 0.
	reference_card = mesh(quad,Vector3(64-288,162-259,0)*pixel+Vector3.FORWARD*distance,white,cam)
	reference_card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	post = ShaderMaterial.new()
	post.shader = preload("res://shaders/lens_balance.gdshader")
	var apply := ColorRect.new()
	apply.size = VIEW
	apply.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply.material = post
	add_child(apply)
	if viewport.render_target_update_mode != SubViewport.UPDATE_DISABLED:
		RenderingServer.frame_post_draw.connect(_meter_harbor)


func _estimate_gains(image: Image, area: Rect2i) -> Vector3:
	var energy := Vector3.ZERO
	var count := 0
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			var c := image.get_pixel(x,y).srgb_to_linear()
			var linear := Vector3(c.r,c.g,c.b)
			# Ignore unusable dark samples rather than amplify sensor noise.
			if minf(linear.x,minf(linear.y,linear.z))>.001:
				energy += linear
				count += 1
	if count==0:
		return Vector3.ZERO
	var mean := energy/float(count)
	var target := maxf(mean.x,maxf(mean.y,mean.z))
	return Vector3.ONE*target/mean


func _meter_harbor():
	if not is_inside_tree() or not is_instance_valid(viewport):
		RenderingServer.frame_post_draw.disconnect(_meter_harbor)
		return
	# Let the 3D lighting settle for one frame before calibrating.
	if first_draw:
		first_draw = false
		return
	# Read this side's own viewport once after its 3D lighting pass. The
	# shader receives no information about the light's color or intensity.
	var image := viewport.get_texture().get_image()
	if image==null or not Rect2i(Vector2i.ZERO,image.get_size()).encloses(CARD_AREA):
		return
	var estimate := _estimate_gains(image,CARD_AREA)
	if estimate==Vector3.ZERO:
		return
	RenderingServer.frame_post_draw.disconnect(_meter_harbor)
	gains = estimate if enabled else Vector3.ONE
	post.set_shader_parameter("rgb_gain",gains)
	patch_read = true
	ui.queue_redraw()


func verify_implementation() -> bool:
	if id == 221:
		if frames_resolved<2 or resolved==earlier or light_pixel==old_light:
			return false
		if lookup != (old_light if enabled else light_pixel):
			return false
		var expected := earlier.get_pixelv(lookup).lerp(current.get_pixelv(light_pixel),CURRENT_WEIGHT)
		var result := resolved.get_pixelv(light_pixel)
		if absf(expected.r-result.r)>.005 or absf(expected.g-result.g)>.005 or absf(expected.b-result.b)>.005:
			return false
		# Matching fixed-color surfaces should recover exactly. Only the
		# changing lamp should still differ from the current image.
		var lamp_area := Rect2i(light_pixel-Vector2i.ONE,Vector2i(3,3))
		var count := 0
		for y in FILM_SIZE.y:
			for x in FILM_SIZE.x:
				if resolved.get_pixel(x,y)!=current.get_pixel(x,y):
					if enabled and not lamp_area.has_point(Vector2i(x,y)):
						return false
					count += 1
		return (hidden_history>0 and count==9) if enabled else (hidden_history==0 and count>50)
	if id == 463:
		# Verify the card projects over the metering rectangle and that the
		# same estimator used on live frames neutralizes either warm or cool
		# inputs. Different intensities also test averaging in linear space.
		var center := cam.unproject_position(reference_card.global_position)
		if center.distance_to(Vector2(CARD_AREA.get_center()))>1.:
			return false
		var test := Image.create_empty(6,4,false,Image.FORMAT_RGBAF)
		if _estimate_gains(test,Rect2i(0,0,6,4))!=Vector3.ZERO:
			return false
		for cast in [sun.light_color.srgb_to_linear(),Color(.18,.61,.79)]:
			var lit := Color(cast.r*.8,cast.g*.8,cast.b*.8)
			test.fill_rect(Rect2i(1,1,2,2),lit.linear_to_srgb())
			test.fill_rect(Rect2i(3,1,2,2),(lit*.5).linear_to_srgb())
			var correction := _estimate_gains(test,Rect2i(1,1,4,2))
			var balanced := Vector3(lit.r,lit.g,lit.b)*correction
			if absf(balanced.x-balanced.z)>.001 or absf(balanced.x-balanced.y)>.001:
				return false
			if absf(balanced.x-maxf(lit.r,maxf(lit.b,lit.g)))>.001:
				return false
	return true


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
	if post and id != 463:
		post.set_shader_parameter("clock",clock)
	if id in EDGES:
		track_rail(f)
		return
	if id == 221:
		# Each stored 12 Hz image has exactly one preceding image.
		if f%5==0:
			_advance_film(f,manual)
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
				if patch_read:
					chip("RGB gains    %.2f    %.2f    %.2f" % [gains.x,gains.y,gains.z],Vector2(120,282),MINT)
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
