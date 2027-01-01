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
		119: _metal()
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
			_project_glass(motion.x*0.43)
	queue_redraw()


# 119. Kulla–Conty compensation for an ideal conductor (F = 1).
# Tabulate the directional albedo E(mu) of the single-scatter GGX lobe.
# The same samples and masking function are used by texture_metal.gdshader.
const GGX_SAMPLES = 384
const COSINE_BINS = 64
var albedo_curves: Array[Image] = []
var mean_albedos: Array[float] = []
var white_returns: Array[Vector2] = []


func _single_scatter(mu: float, roughness: float) -> float:
	var a2 := pow(roughness, 4.0)
	var tangent := sqrt(maxf(0.0, 1.0 - mu*mu))
	var view_mask := 2.0*mu / (mu + sqrt(mu*mu*(1.0-a2) + a2))
	var total := 0.0
	for j in GGX_SAMPLES:
		var u := (j + 0.5) / GGX_SAMPLES
		var nh := sqrt((1.0-u) / (1.0-u + a2*u))
		var vh := mu*nh + tangent*sqrt(1.0 - nh*nh)*cos(j*2.399963229728653)
		var nl := 2.0*vh*nh - mu
		if nl > 0.0:
			var light_mask := 2.0*nl / (nl + sqrt(nl*nl*(1.0-a2) + a2))
			total += view_mask*light_mask*vh/(mu*nh)
	return clampf(total/GGX_SAMPLES, 0.0, 1.0)


func _extra_scatter(e_in: float, e_out: float, mean: float) -> float:
	return (1.0-e_in)*(1.0-e_out) / (PI*maxf(1.0-mean, 0.000001))


func _white_return(index: int, mu: float) -> Vector2:
	# Integrate the extra BRDF against uniform incident radiance. The first
	# component is direct reflection, the second is the additional energy.
	var first := _single_scatter(mu, ROUGHNESS[index])
	var extra := 0.0
	if enabled:
		for j in COSINE_BINS:
			var incoming := albedo_curves[index].get_pixel(j,0).r
			var nl := (j+0.5)/COSINE_BINS
			extra += _extra_scatter(incoming,first,mean_albedos[index])*nl
		extra *= TAU/COSINE_BINS
	return Vector2(first,extra)


func _metal():
	for i in ROUGHNESS.size():
		var curve := Image.create_empty(COSINE_BINS,1,false,Image.FORMAT_RF)
		var mean := 0.0
		for j in COSINE_BINS:
			var mu := (j+0.5)/COSINE_BINS
			var energy := _single_scatter(mu,ROUGHNESS[i])
			curve.set_pixel(j,0,Color(energy,0,0))
			mean += 2.0*mu*curve.get_pixel(j,0).r/COSINE_BINS
		albedo_curves.append(curve)
		mean_albedos.append(mean)
		white_returns.append(_white_return(i,1.0))
		var m := _surface(METAL, Rect2(15+192*i,39,162,162))
		m.set_shader_parameter("roughness",ROUGHNESS[i])
		m.set_shader_parameter("enabled",enabled)
		m.set_shader_parameter("albedo_lut",ImageTexture.create_from_image(curve))
		m.set_shader_parameter("mean_albedo",mean)


func _metal_readout():
	for i in 3:
		var x = 192*i
		_text(x,28,192,"Roughness %.2f" % ROUGHNESS[i],18)
		var energy := white_returns[i]
		var divider := roundi(energy.x*144)
		_box(x+24,215,144,10,Color("355269"))
		_box(x+24,215,divider,10,GOLD)
		if energy.y*144 >= 0.5:
			_box(x+24+divider,215,roundi(energy.y*144),10,MINT)
		_text(x,253,192,"%d%%" % roundi((energy.x+energy.y)*100),22,LIGHT)
	_text(0,280,576,"Light returned head-on in a uniform white room",18,SUBTLE)
	_box(123,297,16,12,GOLD)
	_text(142,309,120,"First bounce",17)
	_box(284,297,16,12,MINT)
	_text(302,309,150,"Extra scattering",17)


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
# finite differences give the surface slope and signed mean curvature.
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


# 133. On a lifted height field the signed mean curvature is one half
# the divergence of the upward unit normal's x and y components. Distances
# are in texels in all three axes. Convex ridges have positive curvature.
const CURVE_THRESHOLD = 0.035
var curvature_image: Image
var wear_mask: Image
var clean_paint: Image
var painted: Image


func _curvature_field(height: Image) -> Image:
	var size := height.get_size()
	var normal := Image.create_empty(size.x,size.y,false,Image.FORMAT_RGF)
	for y in size.y:
		var top := maxi(0,y-1)
		var bottom := mini(size.y-1,y+1)
		for x in size.x:
			var left := maxi(0,x-1)
			var right := mini(size.x-1,x+1)
			var dx := (height.get_pixel(right,y).r - height.get_pixel(left,y).r)/(right-left)
			var dy := (height.get_pixel(x,bottom).r - height.get_pixel(x,top).r)/(bottom-top)
			var n := Vector3(-dx,-dy,1).normalized()
			normal.set_pixel(x,y,Color(n.x,n.y,0))
	var result := Image.create_empty(size.x,size.y,false,Image.FORMAT_RF)
	for y in size.y:
		var top := maxi(0,y-1)
		var bottom := mini(size.y-1,y+1)
		for x in size.x:
			var left := maxi(0,x-1)
			var right := mini(size.x-1,x+1)
			var xx := (normal.get_pixel(right,y).r - normal.get_pixel(left,y).r)/(right-left)
			var yy := (normal.get_pixel(x,bottom).g - normal.get_pixel(x,top).g)/(bottom-top)
			result.set_pixel(x,y,Color((xx+yy)*0.5,0,0))
	return result


func _paint_pixel(x: int, y: int, noise: float, light: float):
	var k := curvature_image.get_pixel(x,y).r if enabled else 0.0
	var paint := Color("248d98").lerp(Color("4fd8cf"),0.34+0.2*noise)
	clean_paint.set_pixel(x,y,paint*light)
	var mask := FLAT
	if k > CURVE_THRESHOLD:
		mask = GOLD
		# Chipping becomes more likely where the surface bends sharply.
		if noise + 0.8*k > 0.06:
			paint = Color("ffd188").lerp(Color("eff4ec"),clampf(noise,0,1))
	elif k < -CURVE_THRESHOLD:
		mask = MINT
		paint = paint.lerp(Color("472e2a"),clampf(0.37-2.7*k+noise,0.12,0.95))
	wear_mask.set_pixel(x,y,mask)
	painted.set_pixel(x,y,paint*light)


func _hatch():
	var height = Image.create_empty(WIDTH,WIDTH,false,Image.FORMAT_RF)
	for y in WIDTH:
		for x in WIDTH:
			var p = Vector2(x+0.5,y+0.5) - Vector2.ONE*(WIDTH*0.5)
			height.set_pixel(x,y,Color(_height(p),0,0))
	var layers: Array[Image] = []
	for j in 4:
		layers.append(Image.create_empty(WIDTH,WIDTH,false,Image.FORMAT_RGB8))
	if id == 133:
		curvature_image = _curvature_field(height)
		wear_mask = layers[0]
		painted = layers[1]
		clean_paint = layers[2]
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
			var noise = flecks.get_noise_2d(x,y)
			if id == 133:
				var normal = Vector3(left-right,up-down,6).normalized()
				var key = normal.dot(Vector3(-0.5,-0.6,0.63).normalized())
				var light = (0.76+key*0.53) * (0.47+0.53*smoothstep(0,3,h))
				_paint_pixel(x,y,noise,light)
			else:
				var bend = 4*h-left-right-up-down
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


# 267 and 268. Orthographic camera, shared world-space surfaces. Every
# screen point maps to a pane-local (u, v) and a positive camera depth.
const CENTERS = [Vector3(-0.27,0.12,0.0),Vector3(0.27,-0.12,0.0),Vector3(0.0,0.03,0.02)]
const TINTS = [Color(1.0,0.19,0.38),Color(0.02,0.86,0.99),Color(1.0,0.73,0.12)]
const DEPTH_FALLOFF = 1.8
const GLASS_SIZE = Vector2i(368,276)
var glass_planes: Array[Basis] = []
var blue_nearer := false
var center_blend := Vector3.ZERO


func _panes():
	if id == 268:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_peel_backdrop()
		return
	_surface(GLASS,Rect2(12,17,368,276))
	for i in 2:
		var m := _surface(GLASS,Rect2(400,36+i*153,160,120))
		m.set_shader_parameter("detail",true)
		m.set_shader_parameter("reference",i==1)
	for m in materials:
		m.set_shader_parameter("weighted",enabled)
		m.set_shader_parameter("falloff",DEPTH_FALLOFF)
	# 1.28 x 0.96 world units in the shader corresponds to this 40% crop.
	for dx in [-1,1]:
		for dy in [-1,1]:
			var p = Vector2(196+dx*73.6,155+dy*55.2)
			var corner = Line2D.new()
			corner.points = PackedVector2Array([p-Vector2(dx*12,0),p,p-Vector2(0,dy*12)])
			corner.width = 2
			corner.default_color = LIGHT
			add_child(corner)


func _local_hit(origin: Vector3, ray: Vector3, index: int) -> Vector3:
	var theta := [ -0.60, 0.60, 0.0 ][index] as float
	var normal := Vector3(-sin(theta),0,cos(theta))
	var across := Vector3(cos(theta),0,sin(theta))
	var center: Vector3 = CENTERS[index]
	var distance := (center-origin).dot(normal)/ray.dot(normal)
	var hit := origin + ray*distance - center
	var uv := Vector2(hit.dot(across),hit.y)
	if id == 268:
		uv = uv.rotated([0.88,-0.88,0.0][index])
	return Vector3(uv.x,uv.y,distance)


func _project_glass(yaw: float):
	var right := Vector3(cos(yaw),0,-sin(yaw))
	var ray := -Vector3(sin(yaw)*cos(0.24),sin(0.24),cos(yaw)*cos(0.24))
	var up := right.cross(ray)
	var eye := -ray*4.0
	blue_nearer = (CENTERS[1]-eye).dot(ray) < (CENTERS[0]-eye).dot(ray)
	glass_planes.clear()
	for i in (3 if id == 268 else 2):
		var center := _local_hit(eye,ray,i)
		var dx := _local_hit(eye+right,ray,i)-center
		var dy := _local_hit(eye+up,ray,i)-center
		glass_planes.append(Basis(dx,dy,center))
	if id == 268:
		_composite_leaves()
		return
	for i in materials.size():
		var m := materials[i]
		# For weighted blending the main view and upper inset use opposite
		# orders. A sorts by the projected object centers for both views.
		m.set_shader_parameter("blue_first",i==1 if enabled else blue_nearer)
		for j in 2:
			var prefix := "red_" if j==0 else "blue_"
			m.set_shader_parameter(prefix+"origin",glass_planes[j].z)
			m.set_shader_parameter(prefix+"x",glass_planes[j].x)
			m.set_shader_parameter(prefix+"y",glass_planes[j].y)
	center_blend = _tint_fractions(Vector2.ZERO,enabled,blue_nearer and not enabled)


# Compute the actual light fractions for the center readout with the same
# opacity equation, depth weights and projection as the pixel shader.
func _tint_fractions(point: Vector2, weighted: bool, reverse: bool) -> Vector3:
	var result := Vector3(0,0,1)
	for j in 2:
		var i := 1-j if reverse else j
		var q := glass_planes[i]*Vector3(point.x,point.y,1.0)
		var d := Vector2(q.x,q.y).abs()-Vector2(0.96,0.64)
		var inset := 0.08 - d.max(Vector2.ZERO).length() - minf(maxf(d.x,d.y),0.0)
		var etch := 1.0-smoothstep(0.013,0.024,absf(inset-0.075))
		var edge := 1.0-smoothstep(0.018,0.033,inset)
		var alpha := smoothstep(-0.005,0.005,inset)*(0.65+0.32*maxf(edge,etch*0.67))
		var weight := exp(-DEPTH_FALLOFF*(q.z-4.0)) if weighted else result.z
		result[i] += alpha*weight
		result.z *= 1.0-alpha
	if weighted and result.x+result.y>0.0:
		var scale := (1.0-result.z)/(result.x+result.y)
		result.x *= scale
		result.y *= scale
	return result


# 268. Software depth peeling. Cache the rasterized input fragments of
# each planar polygon once, preserving their individual depth and alpha.
# Each subsequent pass traverses all the lists against two depth buffers.
class GlassBuffer:
	var depth := PackedFloat32Array()
	var owner := PackedInt32Array()
	var covered := PackedInt32Array()
	var rgba: Image

	func _init(size: Vector2i):
		var count := size.x*size.y
		depth.resize(count)
		depth.fill(INF)
		owner.resize(count)
		owner.fill(-1)
		rgba = Image.create_empty(size.x,size.y,false,Image.FORMAT_RGBA8)


var leaf_inputs: Array[GlassBuffer] = []
var leaf_outputs: Array[GlassBuffer] = []
var glass_background: Image
var leaf_composite: Image


func _peel_backdrop():
	glass_background = Image.create_empty(GLASS_SIZE.x,GLASS_SIZE.y,false,Image.FORMAT_RGBA8)
	for y in GLASS_SIZE.y:
		var stripe := (y%29==0)
		var background := Color("1b354a").lightened((1.0-float(y)/GLASS_SIZE.y)*0.04)
		var line := background.lightened(0.055)
		for x in GLASS_SIZE.x:
			glass_background.set_pixel(x,y,line if stripe or x%29==0 else background)


func _raster_leaf(i: int) -> GlassBuffer:
	var buffer := GlassBuffer.new(GLASS_SIZE)
	var plane := glass_planes[i]
	var pitch := 3.2/GLASS_SIZE.x
	var first := plane*Vector3(-1.6+pitch*0.5,1.2-pitch*0.5,1)
	var step_x := plane.x*pitch
	var step_y := -plane.y*pitch
	var tint: Color = TINTS[i]
	for y in GLASS_SIZE.y:
		var q := first+step_y*y
		for x in GLASS_SIZE.x:
			# A hexagonal leaf from the intersection of six half planes.
			var inset := minf(0.53-absf(q.x),0.76-absf(q.x)*0.81-absf(q.y)*0.76)
			if inset > -0.005:
				var etch := 1.0-smoothstep(0.013,0.024,absf(inset-0.075))
				var edge := 1.0-smoothstep(0.018,0.033,inset)
				var shine := smoothstep(0.32,0.63,q.y-0.29*q.x)
				var pattern := maxf(edge,etch*0.67)
				var c := tint.lerp(Color.WHITE,pattern*0.78 + shine*0.19)
				c.a = smoothstep(-0.005,0.005,inset)*(0.65+0.32*pattern)
				if c.a8>0:
					var k := y*GLASS_SIZE.x+x
					buffer.covered.append(k)
					buffer.rgba.set_pixel(x,y,c)
					buffer.depth[k] = q.z
					buffer.owner[k] = i
			q += step_x
	return buffer


func _peel_pass(previous: GlassBuffer) -> GlassBuffer:
	var layer := GlassBuffer.new(GLASS_SIZE)
	for source in leaf_inputs:
		for pixel in source.covered:
			var z := source.depth[pixel]
			var i := source.owner[pixel]
			# Reject previously extracted fragments. Object ID is only a
			# deterministic tie breaker when two depths are exactly equal.
			if previous != null:
				var lower := previous.depth[pixel]
				if z<lower or (z==lower and i<=previous.owner[pixel]):
					continue
			if z<layer.depth[pixel] or (z==layer.depth[pixel] and i<layer.owner[pixel]):
				if layer.owner[pixel] < 0:
					layer.covered.append(pixel)
				layer.depth[pixel] = z
				layer.owner[pixel] = i
				var x := pixel%GLASS_SIZE.x
				var y := pixel/GLASS_SIZE.x
				layer.rgba.set_pixel(x,y,source.rgba.get_pixel(x,y))
	return layer


func _composite_leaves():
	leaf_inputs.clear()
	leaf_outputs.clear()
	for i in glass_planes.size():
		leaf_inputs.append(_raster_leaf(i))
	if enabled:
		var previous: GlassBuffer
		for i in leaf_inputs.size():
			previous = _peel_pass(previous)
			leaf_outputs.append(previous)
	else:
		leaf_outputs.assign(leaf_inputs)
	# Front-to-back depth layers are composited back-to-front with alpha over.
	leaf_composite = glass_background.duplicate()
	var bounds := Rect2i(Vector2i.ZERO,GLASS_SIZE)
	for i in range(leaf_outputs.size()-1,-1,-1):
		leaf_composite.blend_rect(leaf_outputs[i].rgba,bounds,Vector2i.ZERO)
	images.clear()
	images.append(ImageTexture.create_from_image(leaf_composite))
	for layer in leaf_outputs:
		var preview: Image = glass_background.duplicate()
		preview.blend_rect(layer.rgba,bounds,Vector2i.ZERO)
		images.append(ImageTexture.create_from_image(preview))


func _layer_key():
	if id == 267:
		_text(392,26,176,"Reverse order" if enabled else "Center crop",18,accent)
		_text(392,182,176,"Per-pixel sort",18)
		_text(12,317,128,"Center tint",18,SUBTLE)
		var red := roundi(230.0*center_blend.x/maxf(0.0001,center_blend.x+center_blend.y))
		_box(145,302,red,13,TINTS[0])
		_box(145+red,302,230-red,13,TINTS[1])
	elif images.size()==4:
		draw_texture(images[0],Vector2(12,17))
		var caption := "%d peel passes" % leaf_outputs.size() if enabled else "Object order"
		_text(12,317,368,caption,19,accent)
		for i in 3:
			draw_texture_rect(images[i+1],Rect2(432,14+102*i,128,96),false)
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


# Non-rendering checks use the same tables, projection coefficients and
# buffers that are supplied to the canvas. They need no GPU readback.
func verify_implementation() -> bool:
	match id:
		119: return _verify_scattering()
		133: return _verify_curvature()
		267: return _verify_oit()
		268: return _verify_peels()
		122:
			return (sources.size()==4 and images.size()==(1 if enabled else 4)
				and sources[3].position.x==(48 if enabled else 0))
		123:
			return (images.size()==(1 if enabled else 2)
				and images[0].get_width()==(PERIOD if enabled else FRAMES[0].size.x))
		261:
			var array: Texture2DArray = materials[0].get_shader_parameter("separate")
			return array.get_layers()==2 and array.has_mipmaps() and materials[0].get_shader_parameter("enabled")==enabled
		262:
			return (images.size()==(1 if enabled else 3) and materials.size()==4
				and materials[3].get_shader_parameter("preview")==2)
		266:
			var mode := CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA if enabled else CanvasItemMaterial.BLEND_MODE_MIX
			return get_child(0).texture==get_child(1).texture and get_child(0).material.blend_mode==mode
		275:
			return checker_mean.r8==188 and ramp_midpoint.r8==(188 if enabled else 128)
	return false


func _verify_scattering() -> bool:
	# At unit roughness GGX has a constant normal distribution. Integrating
	# the Smith term independently gives E(mu) = 2(1 - ln 2)/(1 + mu).
	if albedo_curves.size()!=3 or white_returns.size()!=3:
		return false
	var exact := 1.0-log(2.0)
	if absf(white_returns[2].x-exact)>0.0001 or absf(mean_albedos[2]-4*exact*exact)>0.001:
		return false
	for i in ROUGHNESS.size():
		var m := materials[i]
		if (m.get_shader_parameter("enabled")!=enabled or m.get_shader_parameter("albedo_lut")==null
			or not is_equal_approx(m.get_shader_parameter("mean_albedo"),mean_albedos[i])):
			return false
		if i>0 and mean_albedos[i]>=mean_albedos[i-1]:
			return false
		for mu in [0.25,0.5,0.75,1.0]:
			var e := _white_return(i,mu)
			if i==2 and absf(e.x-2.0*exact/(1.0+mu))>0.01:
				return false
			if enabled:
				if e.y<0.0 or absf(e.x+e.y-1.0)>0.00001:
					return false
			elif e.y!=0.0:
				return false
	return true


func _verify_curvature() -> bool:
	# Test the signed divergence on a plane, a dome and a bowl. At the
	# center the two off-center unit normals have slopes of +/- 1/4.
	for sign_height in [-1,0,1]:
		var probe := Image.create_empty(7,7,false,Image.FORMAT_RF)
		for y in 7:
			for x in 7:
				var height: float = 0.125*sign_height*Vector2(x-3,y-3).length_squared()
				probe.set_pixel(x,y,Color(height,0,0))
		var center := _curvature_field(probe).get_pixel(3,3).r
		if absf(center+sign_height/sqrt(17.0))>0.00001:
			return false
	# Check the actual uploaded artwork. Flat areas must keep their paint.
	var chipped := 0
	var dirty := 0
	for y in WIDTH:
		for x in WIDTH:
			var value := curvature_image.get_pixel(x,y).r if enabled else 0.0
			var ridge := value>CURVE_THRESHOLD
			var cavity := value< -CURVE_THRESHOLD
			var expected := GOLD if ridge else (MINT if cavity else FLAT)
			if not wear_mask.get_pixel(x,y).is_equal_approx(expected):
				return false
			if clean_paint.get_pixel(x,y)!=painted.get_pixel(x,y):
				if ridge: chipped += 1
				elif cavity: dirty += 1
				else: return false
	return (chipped>0 and dirty>0) if enabled else (chipped==0 and dirty==0)


func _verify_oit() -> bool:
	if glass_planes.size()!=2 or materials.size()!=3:
		return false
	for i in 3:
		var m := materials[i]
		if m.get_shader_parameter("weighted")!=enabled:
			return false
		if m.get_shader_parameter("blue_first")!=(i==1 if enabled else blue_nearer):
			return false
		for j in 2:
			var prefix := "red_" if j==0 else "blue_"
			if (m.get_shader_parameter(prefix+"origin")!=glass_planes[j].z
				or m.get_shader_parameter(prefix+"x")!=glass_planes[j].x
				or m.get_shader_parameter(prefix+"y")!=glass_planes[j].y):
				return false
	# Changing order must leave weighted tint and transmittance unchanged.
	# Conventional alpha over must change at some of the same sample points.
	var order_sensitive := 0
	for row in range(-4,5):
		for col in range(-6,7):
			var point := Vector2(col,row)*0.18
			var a := _tint_fractions(point,true,false)
			var b := _tint_fractions(point,true,true)
			var over := _tint_fractions(point,false,false)
			if (not a.is_equal_approx(b) or absf(a.x+a.y+a.z-1.0)>0.00001
				or not is_equal_approx(a.z,over.z)):
				return false
			if not over.is_equal_approx(_tint_fractions(point,false,true)):
				order_sensitive += 1
	# At the center both panes have alpha 0.65 and no etched borders.
	var red_share := center_blend.x/(center_blend.x+center_blend.y)
	var dz := glass_planes[0].z.z-glass_planes[1].z.z
	var expected := 1.0/(1.0+exp(DEPTH_FALLOFF*dz)) if enabled else (0.35 if blue_nearer else 1.0)/1.35
	return order_sensitive>0 and absf(red_share-expected)<0.0001 and absf(center_blend.z-0.1225)<0.0001


func _verify_peels() -> bool:
	if leaf_inputs.size()!=3 or leaf_outputs.size()!=3 or images.size()!=4:
		return false
	var remaining := 0
	for source in leaf_inputs:
		remaining += source.covered.size()
	for i in 3:
		var layer := leaf_outputs[i]
		if layer.covered.is_empty():
			return false
		remaining -= layer.covered.size()
		for k in layer.covered:
			var shape := layer.owner[k]
			if shape<0 or layer.depth[k]!=leaf_inputs[shape].depth[k]:
				return false
			if enabled and i>0:
				var previous := leaf_outputs[i-1]
				if layer.depth[k]<previous.depth[k] or (layer.depth[k]==previous.depth[k] and shape<=previous.owner[k]):
					return false
	if remaining!=0:
		return false
	# Independent reference. Sort the original fragments at each sampled
	# pixel, then compare direct alpha-over with the composited output.
	var triple_hits := 0
	for k in range(0,GLASS_SIZE.x*GLASS_SIZE.y,17):
		var x := k%GLASS_SIZE.x
		var y := k/GLASS_SIZE.x
		var visible: Array[int] = []
		for i in 3:
			if leaf_inputs[i].owner[k]>=0:
				visible.append(i)
		if visible.size()==3:
			triple_hits += 1
		if enabled:
			visible.sort_custom(func(a,b):
				var za := leaf_inputs[a].depth[k]
				var zb := leaf_inputs[b].depth[k]
				return a<b if za==zb else za<zb)
		var expected := glass_background.get_pixel(x,y)
		for j in range(visible.size()-1,-1,-1):
			expected = expected.blend(leaf_inputs[visible[j]].rgba.get_pixel(x,y))
		var actual := leaf_composite.get_pixel(x,y)
		for channel in 4:
			if absf(expected[channel]-actual[channel])>0.012:
				return false
	return triple_hits>0
