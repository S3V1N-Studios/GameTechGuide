extends Node2D
## Material bench. Textures, meshes projected onto the canvas and test patterns
## are generated here so both views always use exactly the same source artwork.
const DARK = Color("122539")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const LIGHT = Color("f0f7ff")
const SUBTLE = Color("b5cedf")
const FLAT = Color("58728a")
const ROUGHNESS = [0.15, 0.65, 1.0]
const METAL = preload("res://shaders/texture_metal.gdshader")
const GLASS = preload("res://shaders/texture_glass.gdshader")
const TILE = preload("res://shaders/texture_tile.gdshader")
const MASK = preload("res://shaders/texture_mask.gdshader")
var id: int
var enabled: bool
var materials: Array[ShaderMaterial] = []
var images: Array[Texture2D] = []
var sources: Array[Rect2] = []
var motion := Vector2.ZERO
var accent: Color
var ramp_midpoint: Color
var checker_mean: Color


func build(n: int, side: bool, vp: SubViewport):
	id = n
	enabled = side
	accent = MINT if enabled else GOLD
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	match id:
		119:
			for i in 3:
				var m = _surface(METAL, Rect2(15+192*i, 39, 162, 162))
				m.set_shader_parameter("roughness", ROUGHNESS[i])
				m.set_shader_parameter("enabled", enabled)
		122: _loot()
		123: _doors()
		133, 262: _hatch()
		261: _tiles()
		266: _spark()
		267, 268: _panes()
		275: _ramp()
	queue_redraw()


func _surface(shader: Shader, rect: Rect2) -> ShaderMaterial:
	var m = ShaderMaterial.new()
	m.shader = shader
	var surface = ColorRect.new()
	surface.position = rect.position
	surface.size = rect.size
	surface.material = m
	add_child(surface)
	materials.append(m)
	return m


func _box(x, y, w, h, c):
	draw_rect(Rect2(x,y,w,h),c)


func _text(x, baseline, w, s, size = 19, c = LIGHT):
	draw_string(ThemeDB.fallback_font,Vector2(x,baseline),s,HORIZONTAL_ALIGNMENT_CENTER,w,size,c)


func _draw():
	_box(0,0,576,324,DARK)
	match id:
		119: _metal_readout()
		122: _shelf()
		123: _facade()
		133: _curvature()
		261: _seams()
		262: _channels()
		266: _grounds()
		267, 268: _layer_key()
		275: _midpoint()


func tick(f, keys, manual):
	var old = motion
	if manual:
		motion = (motion + Vector2(keys.x,keys.z)*0.018).clamp(Vector2(-1,-1), Vector2(1,1))
	elif id == 267:
		motion.x = -cos(f*TAU/160.0)
	if f > 0 and old == motion:
		return
	match id:
		119, 262:
			for m in materials:
				m.set_shader_parameter("angle",motion.x*0.7 - (0.45 if id == 262 else 0.0))
		261: materials[0].set_shader_parameter("offset_x",motion.x*0.8)
		266:
			for i in 2:
				get_child(i).position = Vector2(150 + 276*i,155) + motion*Vector2(33,48)
		267, 268:
			for m in materials:
				m.set_shader_parameter("orbit",motion.x*0.43)
	queue_redraw()


# 119. With V = N the half-vector Jacobian cancels and only Smith G1(L)
# remains. Measure the same integral in a uniform unit environment so it
# is independent of the position of the studio lights over the spheres.
func _white_return(roughness: float) -> float:
	var a2 = pow(roughness,4.0)
	var total = 0.0
	for j in 192:
		var u = (j+0.5)/192.0
		var nl = 2.0*(1.0-u)/(1.0-u+a2*u)-1.0
		if nl>0:
			total += 2.0*nl/(nl+sqrt(nl*nl*(1.0-a2)+a2))
	return total/192.0


func _metal_readout():
	for i in 3:
		var x = 192*i
		_text(x,28,192,"Roughness %.2f" % ROUGHNESS[i],18)
		var energy = _white_return(ROUGHNESS[i])
		var gain = 1.0/energy if enabled else 1.0
		var fraction = energy*gain
		_box(x+24,215,144,10,Color("355269"))
		_box(x+24,215,fraction*144,10,accent)
		_text(x,257,192,"%d%%" % roundi(fraction*100),23,accent)
	_text(0,302,576,"Light returned head-on in a uniform white room",19,SUBTLE)


# 122. Game items, authored here at their native 16-pixel size.
const LOOT = [
	[
		"................", "................", "..kkkkk..kkkkk..", ".krppprkkrppprk.",
		".kpwwpprrpppppk.", ".kpwppppppppprk.", ".krpppppppppprk.", ".krrpppppppprrk.",
		"..krrpppppprrk..", "...krrpppprrk...", "....krrpprrk....", ".....krrrrk.....",
		"......krrk......", ".......kk.......", "................", "................",
	],
	[
		"................", "....kkkkkkkk....", "...kwwbbbbbbk...", "..kwtwwbbbbbdk..",
		".kwtttwwbbbdddk.", ".kwwwwwwbbbbbbk.", "..kwttwbbbbbdk..", "...kttwbbbbdk...",
		"....ktwbbbdk....", ".....kwbbdk.....", "......kwdk......", ".......kk.......",
		"................", "................", "................", "................",
	],
	[
		"................", ".........kkkkk..", "........kgwwwgk.", ".......kgwygyyk.",
		".......kwykkgyk.", ".......kwykkgyk.", "......kgwyggyyk.", ".....kgwyygygk..",
		"....kgwygkkkk...", "...kgwygk.......", "..kgwyyyk.......", ".kgwygkgk.......",
		".kyyykkk........", "..kggk..........", "...kk...........", "................",
	],
	[
		".......kk.......", "......kggk......", ".....kgyygk.....", ".....kywwyk.....",
		".....kggggk.....", "....kdwwwbdk....", "...kdwppppbdk...", "..kdwpprrrrbdk..",
		"..kwpppppppprk..", "..kwtppppppprk..", "..kwppppppprrk..", "..kdpwpppprrdk..",
		"...kdbrrrrrdk...", "....kddddddk....", ".....kkkkkk.....", "................",
	],
]
const INK = {
	"k":"071525", "w":"fff7cc", "p":"ff5867", "r":"b42b4e", "b":"38cace",
	"t":"9bffc9", "d":"2b7aa6", "g":"bc6929", "y":"ffc742"
}


func _loot():
	var sheet = Image.create_empty(64,16,false,Image.FORMAT_RGBA8)
	for i in 4:
		for y in 16:
			for x in 16:
				var key = LOOT[i][y][x]
				if key in INK:
					sheet.set_pixel(i*16+x,y,Color(INK[key]))
		var region = Rect2i(16*i,0,16,16)
		if not enabled:
			images.append(ImageTexture.create_from_image(sheet.get_region(region)))
		sources.append(Rect2(region) if enabled else Rect2(0,0,16,16))
	if enabled:
		images.append(ImageTexture.create_from_image(sheet))


func _shelf():
	_box(0,0,576,159,Color("1c3851"))
	for j in 26:
		_box((j*71)%575,12+((j*43)%105),3,3,Color("45657b"))
	for i in 4:
		var x = 81+138*i
		# Float above the pedestals. Each draw uses the texture shown below it.
		var tex = images[0 if enabled else i]
		_box(x-49,133,98,26,Color("284b62"))
		_box(x-55,126,110,11,Color("478292"))
		_box(x-55,125,110,4,Color("79bdbd"))
		_box(x-17,141,34,4,Color("142e46"))
		draw_texture_rect_region(tex,Rect2(x-56,7+motion.y*10,112,112),sources[i])
		if not enabled:
			draw_rect(Rect2(x-40,180,80,80),GOLD,false,3)
			draw_texture_rect(tex,Rect2(x-32,188,64,64),false)
	if enabled:
		draw_rect(Rect2(152,180,272,80),MINT,false,3)
		draw_texture_rect(images[0],Rect2(160,188,256,64),false)
	var noun = "shared texture" if enabled else "separate textures"
	_text(0,301,576,"%d %s" % [images.size(),noun],22,accent)


# 123. Both routes lay the same repeating relief along the lintel and jambs.
# A owns two full RGBA frames. B remaps each run into one molding strip.
const FRAMES = [Rect2i(77,28,132,172),Rect2i(298,66,214,134)]
const BAND = 18
const PERIOD = 30


func _strip():
	var strip = Image.create_empty(PERIOD,BAND,false,Image.FORMAT_RGBA8)
	var bands = ["452930","a85a36","ffe09a","e5a556","93442c","5f3540","754039","9b5734",
		"ad6a38","ad6a38","9b5734","754039","5f3540","93442c","ffe09a","e5a556","a85a36","452930"]
	for x in PERIOD:
		for y in BAND:
			var c = Color(bands[y])
			var d = abs(x-15)*0.55 + abs(y-8.5)
			if d<4.5:
				c = Color("ffdc82") if y<9 else Color("dc853a")
				if d<2.5:
					c = Color("52ead2") if y<9 else Color("26a998")
			elif (x==0 or x==PERIOD-1) and y>3 and y<14:
				c = Color("58383b")
			strip.set_pixel(x,y,c)
	return strip


func _doors():
	var strip = _strip()
	if enabled:
		images.append(ImageTexture.create_from_image(strip))
		return
	for r in FRAMES:
		var frame = Image.create_empty(r.size.x,r.size.y,false,Image.FORMAT_RGBA8)
		for x in r.size.x:
			for y in r.size.y:
				if y<BAND:
					frame.set_pixel(x,y,strip.get_pixel(x%PERIOD,y))
				elif x<BAND or x>=r.size.x-BAND:
					var px = x if x<BAND else x-r.size.x+BAND
					frame.set_pixel(x,y,strip.get_pixel((y-BAND)%PERIOD,BAND-px-1))
		images.append(ImageTexture.create_from_image(frame))


func _repeat_strip(origin: Vector2, length: int, angle: float):
	draw_set_transform(origin,angle)
	for t in range(0,length,PERIOD):
		var w = mini(PERIOD,length-t)
		draw_texture_rect_region(images[0],Rect2(t,0,w,BAND),Rect2(0,0,w,BAND))
	draw_set_transform(Vector2.ZERO)


func _facade():
	for row in 8:
		for col in 10:
			var brick = Color("304960").lightened(0.018*((row+col*7)%4))
			_box(col*69-34*(row%2),row*26,67,24,brick)
	for i in 2:
		var r = FRAMES[i]
		var center = r.get_center()
		draw_rect(r,Color("102033"))
		for x in range(r.position.x+BAND+3,r.end.x-BAND-5,13):
			_box(x,r.position.y+22,11,r.size.y-22,Color("205665"))
		_box(center.x-2,r.position.y+BAND,4,r.size.y-BAND,DARK)
		for dx in [-1,1]:
			var knob = Vector2(center.x+dx*13,center.y+19)
			draw_circle(knob,8,DARK)
			draw_circle(knob,5,GOLD)
			draw_circle(knob-Vector2(1,1),2,LIGHT)
		if enabled:
			_repeat_strip(r.position,r.size.x,0)
			for dx in [BAND,r.size.x]:
				_repeat_strip(r.position+Vector2i(dx,BAND),r.size.y-BAND,PI/2.0)
		else:
			draw_texture(images[i],r.position)
		draw_rect(Rect2(r.position.x+28,r.position.y-3,94,24),accent,false,2)
	_box(0,200,576,8,Color("789099"))
	_box(0,208,576,6,Color("40576a"))
	if enabled:
		draw_texture_rect(images[0],Rect2(71,234,120,72),false)
		draw_rect(Rect2(68,231,126,78),accent,false,2)
	else:
		for i in 2:
			var size = Vector2(FRAMES[i].size)*0.42
			draw_texture_rect(images[i],Rect2(Vector2(58+i*102,270)-size*0.5,size),false)
	_text(218,276,346,"One repeated strip" if enabled else "Two frame textures",21,accent)


# 133 and 262. Relief on a painted hatch. Height is sampled once, then
# finite differences give the surface slope and a signed curvature proxy.
const WIDTH = 184


func _height(p: Vector2) -> float:
	var q = p.abs()
	var edge = (q-Vector2(65,65)).max(Vector2.ZERO).length() + 65.0
	var face = 4.0*(1.0-smoothstep(82.0,88.0,edge))
	var rim = 4.0*(1.0-smoothstep(2.0,6.5,absf(edge-77.0)))
	var groove = 2.1*(1.0-smoothstep(1.0,4.0,absf(edge-68.0)))
	var rivet = 5.0*(1.0-smoothstep(2.0,8.0,q.distance_to(Vector2(55,55))))
	var wheel = 6.0*(1.0-smoothstep(3.0,8.0,absf(q.length()-44.0)))
	var hub = 4.0*(1.0-smoothstep(11,16,q.length()))
	var spoke = (1.0-smoothstep(2.0,6.0,minf(q.x,q.y)))*(1.0-smoothstep(38,43,q.length()))
	return face+rim-groove+rivet+wheel+hub+spoke*3.0


func _hatch():
	var height = Image.create_empty(WIDTH,WIDTH,false,Image.FORMAT_RF)
	for y in WIDTH:
		for x in WIDTH:
			var p = Vector2(x+0.5,y+0.5) - Vector2.ONE*(WIDTH*0.5)
			height.set_pixel(x,y,Color(_height(p),0,0))
	var layers: Array[Image] = []
	for j in 4:
		layers.append(Image.create_empty(WIDTH,WIDTH,false,Image.FORMAT_RGB8))
	var flecks = FastNoiseLite.new()
	flecks.seed = 506
	flecks.frequency = 0.17
	for y in WIDTH:
		for x in WIDTH:
			var h = height.get_pixel(x,y).r
			var left = height.get_pixel(maxi(0,x-3),y).r
			var right = height.get_pixel(mini(WIDTH-1,x+3),y).r
			var up = height.get_pixel(x,maxi(0,y-3)).r
			var down = height.get_pixel(x,mini(WIDTH-1,y+3)).r
			var bend = 4*h-left-right-up-down
			var noise = flecks.get_noise_2d(x,y)
			if id == 133:
				var ridge = enabled and bend>1.15
				var cavity = enabled and bend< -1.15
				layers[0].set_pixel(x,y,GOLD if ridge else (MINT if cavity else FLAT))
				var normal = Vector3(left-right,up-down,6).normalized()
				var key = normal.dot(Vector3(-0.5,-0.6,0.63).normalized())
				var paint = Color("248d98").lerp(Color("4fd8cf"),0.34+0.2*noise)
				if ridge and noise> -0.055:
					paint = Color("ffd188").lerp(Color("eff4ec"),clampf(noise,0,1))
				if cavity:
					paint = paint.lerp(Color("472e2a"),clampf(0.67+noise,0,1))
				var light = (0.76+key*0.53) * (0.47+0.53*smoothstep(0,3,h))
				layers[1].set_pixel(x,y,paint*light)
			else:
				var occlusion = clampf(0.94 + minf(0.0,bend)*0.18 - maxf(4.0-h,0.0)*0.15,0.15,1.0)
				var rough = clampf(0.79 + noise*0.45 - smoothstep(4.0,7.0,h)*0.60,0.08,1.0)
				var metal = smoothstep(4.3,5.6,h + noise*0.9)
				var packed = Color(occlusion,rough,metal)
				layers[0].set_pixel(x,y,packed)
				for j in 3:
					layers[j+1].set_pixel(x,y,Color(packed[j],packed[j],packed[j]))
	if id == 133:
		for j in 2:
			images.append(ImageTexture.create_from_image(layers[j]))
		return
	# Compile distinct sampling paths. The preview tiles extract components
	# using the very same shader as the larger material at the top left.
	var shader = MASK
	if enabled:
		shader = Shader.new()
		shader.code = MASK.code.replace("// DEFINE_PACKED","#define PACKED")
		images.append(ImageTexture.create_from_image(layers[0]))
	else:
		for i in 3:
			images.append(ImageTexture.create_from_image(layers[i+1]))
	for j in range(-1,3):
		var rect = Rect2(19,10,156,156) if j<0 else Rect2(43+192*j,181,106,106)
		var m = _surface(shader,rect)
		m.set_shader_parameter("preview",j)
		m.set_shader_parameter("first_mask",images[0])
		if not enabled:
			m.set_shader_parameter("second_mask",images[1])
			m.set_shader_parameter("third_mask",images[2])


func _curvature():
	draw_texture_rect(images[0],Rect2(33,16,175,175),false)
	draw_texture_rect(images[1],Rect2(246,20,284,284),false)
	for j in 3:
		_box(53,206+37*j,23,23,[GOLD,FLAT,MINT][j])
		_text(80,225+37*j,111,["Ridge","Flat","Cavity"][j],20)


func _channels():
	_text(183,33,382,"1 texture read per pixel" if enabled else "3 texture reads per pixel",20,accent)
	for i in images.size():
		var x = 318 if enabled else 204+i*116
		draw_texture_rect(images[i],Rect2(x,47,108,108),false)
	_box(20,172,536,2,FLAT)
	for j in 3:
		var label = ["Occlusion","Roughness","Metalness"][j]
		if enabled:
			label = ["R   ","G   ","B   "][j] + label
		_text(j*192,312,192,label,19,[Color("ff9196"),MINT,Color("8bc8ff")][j] if enabled else LIGHT)


# 261. Generate the same mip chain for two array layers and their unpadded
# atlas equivalent. The material forces level 3 to magnify the edge footprint.
func _tiles():
	var sheet = Image.create_empty(256,128,false,Image.FORMAT_RGBA8)
	var rng = RandomNumberGenerator.new()
	rng.seed = 7631
	for y in 128:
		for x in 128:
			var row = y/32
			var bx = (x+32*(row%2))%64
			var by = y%32
			var brick = Color("d85f42").lerp(Color("ffad60"),0.22*(((x+32*(row%2))/64+row)%3))
			if bx<4 or by<4:
				brick = Color("713747")
			elif by<8:
				brick = Color("ffb680")
			sheet.set_pixel(x,y,brick.lightened(rng.randf()*0.10))
			var blade = 0.5 + 0.23*sin(0.4*x+0.28*y)+0.21*sin(0.07*x-0.16*y)
			var grass = Color("0e8739").lerp(Color("b0ee47"),blade*0.84+rng.randf()*0.14)
			sheet.set_pixel(x+128,y,grass)
	var layers: Array[Image] = []
	for i in 2:
		var tile = sheet.get_region(Rect2i(i*128,0,128,128))
		tile.generate_mipmaps()
		layers.append(tile)
	sheet.generate_mipmaps()
	var array = Texture2DArray.new()
	var err = array.create_from_images(layers)
	if err != OK:
		push_error("Could not create the brick and grass texture array")
	var m = _surface(TILE,Rect2(16,48,544,228))
	m.set_shader_parameter("atlas",ImageTexture.create_from_image(sheet))
	m.set_shader_parameter("separate",array)
	m.set_shader_parameter("enabled",enabled)
	m.set_shader_parameter("level",3.0)


func _seams():
	_text(16,24,272,"Brick repeats",19)
	_text(288,24,272,"Grass repeats",19)
	for center in [152,424]:
		var x = center-motion.x*0.8*136
		for dy in [-1,1]:
			var tip = Vector2(x,162+dy*115)
			draw_colored_polygon(PackedVector2Array([tip,tip+Vector2(-9,dy*13),tip+Vector2(9,dy*13)]),accent)
	_text(0,312,576,"Mip level 3    ·    16 × 16 pixels per tile",18,SUBTLE)


# 266. One soft sprite, stored premultiplied on both sides. A's default
# straight-alpha blend multiplies the filtered source by alpha once more.
func _spark():
	var sprite = Image.create_empty(48,48,false,Image.FORMAT_RGBA8)
	for y in 48:
		for x in 48:
			var p = (Vector2(x+0.5,y+0.5)-Vector2(24,24))/24.0
			var r = p.length()
			var ray = 0.5+0.5*cos(5*(p.angle()+PI*0.5))
			var distance = r - (0.43 + 0.29*pow(ray,1.7))
			var alpha = 1.0-smoothstep(-0.13,0.21,distance)
			var c = Color("ff9d25").lerp(Color("fff7b6"),1.0-smoothstep(0.09,0.65,r))
			sprite.set_pixel(x,y,Color(c.r*alpha,c.g*alpha,c.b*alpha,alpha))
	var tex = ImageTexture.create_from_image(sprite)
	var blend = CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA if enabled else CanvasItemMaterial.BLEND_MODE_MIX
	for i in 2:
		var star = Sprite2D.new()
		star.texture = tex
		star.material = blend
		star.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		star.scale = Vector2(4.5,4.5)
		add_child(star)


func _grounds():
	for i in 2:
		var ground = Color("edf4ff") if i else Color("071321")
		_box(12+i*276,12,276,254,ground)
		_text(12+i*276,301,276,"Light ground" if i else "Dark ground",20)


# 267 and 268. A fixed camera and the same ray intersection code also
# produce the magnified comparison crops and layer previews.
func _panes():
	_surface(GLASS,Rect2(12,17,368,276))
	if id == 267:
		for i in 2:
			var m = _surface(GLASS,Rect2(400,36+i*153,160,120))
			m.set_shader_parameter("detail",true)
			m.set_shader_parameter("reference",i==1)
		# 1.28 x 0.96 world units in the shader corresponds to this 40% crop.
		for dx in [-1,1]:
			for dy in [-1,1]:
				var p = Vector2(196+dx*73.6,155+dy*55.2)
				var corner = Line2D.new()
				corner.points = PackedVector2Array([p-Vector2(dx*12,0),p,p-Vector2(0,dy*12)])
				corner.width = 2
				corner.default_color = LIGHT
				add_child(corner)
	else:
		for i in 3:
			var m = _surface(GLASS,Rect2(432,14+102*i,128,96))
			m.set_shader_parameter("preview",i)
	for m in materials:
		m.set_shader_parameter("peeling",id==268)
		m.set_shader_parameter("enabled",enabled)


func _layer_key():
	if id == 267:
		_text(392,26,176,"Center crop",18,accent)
		_text(392,182,176,"Per-pixel sort",18)
		_text(12,317,368,"Weighted blend" if enabled else "Sorted by center",18,SUBTLE)
	else:
		_text(12,317,368,"3 peel passes" if enabled else "1 pass in object order",19,accent)
		for i in 3:
			_text(385,68+102*i,43,str(i+1),22,accent)


# 275. A resized fine checker can be averaged in display space by a browser.
# Keep the original checker visible and compute its linear-light mean here,
# before any resampling. The two solid swatches can then be compared at any size.
func _ramp():
	var ramp = Image.create_empty(513,1,false,Image.FORMAT_RGB8)
	for x in 513:
		var gray = float(x)/512.0
		var c = Color(gray,gray,gray)
		ramp.set_pixel(x,0,c.linear_to_srgb() if enabled else c)
	ramp_midpoint = ramp.get_pixel(256,0)
	images.append(ImageTexture.create_from_image(ramp))
	var checker = Image.create_empty(160,104,false,Image.FORMAT_RGB8)
	var white_pixels = 0
	for y in checker.get_height():
		for x in checker.get_width():
			var white = ((x/4)+(y/4))%2==0
			white_pixels += int(white)
			checker.set_pixel(x,y,Color.WHITE if white else Color.BLACK)
	var average = float(white_pixels)/(checker.get_width()*checker.get_height())
	checker_mean = Color(average,average,average).linear_to_srgb()
	images.append(ImageTexture.create_from_image(checker))


func _midpoint():
	draw_texture_rect(images[0],Rect2(32,40,513,82),false)
	_text(16,29,68,"0%",18)
	_text(238,29,100,"50%",20,accent)
	_text(481,29,78,"100%",18)
	draw_colored_polygon(PackedVector2Array([Vector2(288,125),Vector2(279,140),Vector2(297,140)]),accent)
	draw_texture(images[1],Vector2(24,157))
	_box(200,157,176,104,ramp_midpoint)
	_box(376,157,176,104,checker_mean)
	# Mark the join from outside so matching swatches merge without a line.
	_box(375,149,2,8,LIGHT)
	_box(375,261,2,8,LIGHT)
	_text(24,298,160,"50% white",19)
	_text(200,298,176,"Midpoint   %d" % ramp_midpoint.r8,19,accent)
	_text(376,298,176,"Reference   %d" % checker_mean.r8,19)
