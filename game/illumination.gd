extends Node2D
## Small software lighting experiments in the Beacon Run depot.
## Every inset uses the data that shades the corresponding world surface.
const NAVY = Color("122539")
const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const ICE = Color("69bcff")
const INK = Color("091722")
const WHITE = Color("f6fcff")
const TILE = Color("354c63")
const RED = Color("ff694e")
var id: int
var enabled: bool
var step := 0
var travel := 0.0
var maps := {}
var samples := []
var colors := []
var weights := []
var cache := {}
var hits := 0
var fresh := 0
var station := -1
var level := 0.0
var grid := {}
var bulbs := []
var rng := RandomNumberGenerator.new()
var last_hit := false
var station_reused := {}
var shadow_history := []
var last_position := -1000.0
var cost := 0
var reused := false
var facing := 1.


func build(n, side, vp):
	id = n
	enabled = side
	vp.disable_3d = true
	rng.seed = 423451
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	match id:
		3: _bake()
		4: _bench_map()
		5, 6, 8: _probe_array()
		9: _surfels()
		10, 278: _inject()
		18: _helmet()
		25: _fixture()
		33: _window_rays()
		35, 36, 37, 38: _rig()
		46: _pages()
		281: _moments()


func tick(f, keys, manual):
	step = f
	var previous = travel
	var t = clampf((f - 10.0) / 100.0, 0, 1)
	if manual:
		travel = clampf(travel + keys.x * .011, 0, 1)
	else:
		travel = smoothstep(0., 1., t)
		if id == 8:
			travel = 1.0 - absf(1.0 - clampf((f - 5.) / 75., 0, 2))
		if id == 280:
			travel = smoothstep(50., 80., f)
	if travel != previous: facing = signf(travel-previous)
	match id:
		5, 6: _blend_probes()
		7: _door_rays()
		8: _lookup()
		37:
			if f % 15 == 0: _reservoirs()
		38:
			if f % 5 == 0: _light_screen()
		278:
			# Pause briefly on the three labelled slices.
			if f in [20,25,30,35,40,45,70,75,80,85,90,95]:
				_propagate()
		280: _crate_shadow()
	queue_redraw()


func _draw():
	box(0, 0, 576, 324, NAVY)
	match id:
		3: _alcove()
		4: _bench()
		5, 6, 8: _hall()
		7: _shutter()
		9: _desk()
		10, 278: _cutaway()
		12: _mirror()
		18: _head()
		25: _photometry()
		33: _corner()
		35, 36, 38: _stage()
		37: _reuse()
		40: _meter()
		46: _boot()
		280: _warehouse()
		281: _shadow_test()


func box(x, y, w, h, c):
	draw_rect(Rect2(x,y,w,h),c)


func outline(x, y, w, h, c, width = 2):
	draw_rect(Rect2(x,y,w,h),c,false,width)


func line(a, b, c, width = 2):
	draw_line(a,b,c,width,true)


func dot(p, radius, c):
	draw_circle(p,radius,c,true,-1.,true)


func poly(points, c):
	draw_colored_polygon(PackedVector2Array(points),c)


func text(x, y, s, c = WHITE, size = 18):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)


func panel(x, y, w, h):
	box(x,y,w,h,Color("0c1b2bee"))
	outline(x,y,w,h,Color("55738c"),1)


func wash(rect, a, b):
	var p = rect.position
	var s = rect.size
	draw_polygon(PackedVector2Array([p,p+Vector2(s.x,0),p+s,p+Vector2(0,s.y)]),PackedColorArray([a,a,b,b]))


func glow(p, radius, c, strength = .38):
	for i in range(16,0,-1):
		dot(p,radius*i/16.,Color(c,strength/16.))


func image(w,h):
	return Image.create_empty(w,h,false,Image.FORMAT_RGBA8)


func store(key, img):
	if maps.has(key):
		maps[key].update(img)
	else:
		maps[key] = ImageTexture.create_from_image(img)


func patch(key, x, y, w, h):
	draw_texture_rect(maps[key],Rect2(x,y,w,h),false)


func plane(key, pts):
	draw_polygon(PackedVector2Array(pts),PackedColorArray([WHITE]),
		PackedVector2Array([Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]),maps[key])


func window(x, y, w, h, color):
	box(x-7,y-7,w+14,h+15,INK)
	wash(Rect2(x,y,w,h),color,WHITE)
	for i in 4:
		var ht = (i * 7 + 3) % 17 + 5
		box(x+i*w*.25,y+h-ht,w*.25,ht,color.darkened(.27))
	box(x+w*.47,y,5,h,TILE)
	box(x,y+h*.45,w,4,TILE)
	box(x-9,y+h,w+18,6,Color("8ba2ad"))
	glow(Vector2(x+w*.5,y+h*.5),h*.9,color,.18)


func floorboards(y, top = TILE):
	wash(Rect2(0,y,576,324-y),top,NAVY)
	for i in range(-5,6):
		line(Vector2(288+i*70,y),Vector2(288+i*114,324),Color(INK,.38))
	for i in [0.,.23,.58]:
		box(0,y+i*(324-y),576,2,Color(INK,.5))


func crate(x, y, s):
	box(x,y,s,s,Color("975333"))
	for i in 4:
		box(x+3+i*s/4.,y,s/4.-3,s,Color("b9743d"))
	line(Vector2(x+5,y+s-5),Vector2(x+s-5,y+5),Color("edaa61"),s*.13)
	outline(x+2,y+2,s-4,s-4,Color("f4bd78"),5)
	for i in [7,s-7]:
		for j in [7,s-7]: dot(Vector2(x+i,y+j),2,INK)


# One offline pass over a sunlit floor patch. The ceiling samples this texture
# for the rest of the run. There is no per-frame bounce routine on either side.
func _bake():
	var img = image(72,22)
	for y in 22:
		for x in 72:
			var e = 0.
			if enabled:
				for j in 6:
					for i in 10:
						var d2 = Vector3(x-13-i*2., 19, y-7-j*1.5).length_squared()
						e += 3100. * 19. * 19. / (d2*d2*600.)
			img.set_pixel(x,y,Color("273447").lerp(Color("ffd28b"),minf(e*1.75,1)))
	store("bake",img)


func _alcove():
	wash(Rect2(0,0,576,324),TILE,INK)
	plane("bake",[Vector2(5,0),Vector2(571,0),Vector2(475,100),Vector2(101,100)])
	poly([Vector2(0,0),Vector2(101,100),Vector2(101,230),Vector2(0,324)],Color("476278"))
	poly([Vector2(576,0),Vector2(475,100),Vector2(475,230),Vector2(576,324)],Color("263c51"))
	box(101,100,374,131,Color("364d5f"))
	box(102,100,372,8,NAVY)
	for x in [121,286,450]:
		box(x,108,10,122,TILE.darkened(.16))
	floorboards(230,Color("8b7663"))
	window(31,97,56,103,GOLD)
	poly([Vector2(15,268),Vector2(132,233),Vector2(334,233),Vector2(242,286)],Color("ffda88"))
	line(Vector2(75,250),Vector2(279,258),Color("977553"),5)
	line(Vector2(120,276),Vector2(236,233),Color("977553"),5)
	crate(308,165,76)
	crate(259,190,55)
	panel(389,203,172,106)
	text(404,230,"Ceiling bake" if enabled else "No bake",WHITE,17)
	patch("bake",403,241,144,52)


# Orthographic projection from a broad source. The seat and each upright
# contribute soft occlusion to a single unwrapped floor texture.
func _bench_map():
	var img = image(144,81)
	for y in 81:
		for x in 144:
			var p = Vector2(x*4,y*4)
			var shade = 0.
			if enabled:
				var edge = (p - Vector2(285,159)).abs() - Vector2(137,44)
				shade = .57*(1.-smoothstep(-17.,20.,maxf(edge.x,edge.y)))
				for foot in [Vector2(101,142),Vector2(319,142),Vector2(133,224),Vector2(351,224)]:
					var q = Geometry2D.get_closest_point_to_segment(p,foot,foot+Vector2(65,-24))
					shade = maxf(shade,.88*(1.-smoothstep(5.,19.,q.distance_to(p))))
			img.set_pixel(x,y,Color("e5c89a").lerp(NAVY,shade))
	store("floor",img)


func _bench():
	# Same affine UV mapping for the floor and all four contact points.
	patch("floor",0,85,576,239)
	wash(Rect2(0,0,576,85),NAVY,TILE)
	box(0,77,576,8,INK)
	for p in [Vector2(101,142),Vector2(319,142),Vector2(133,224),Vector2(351,224)]:
		box(p.x-10,p.y*239./324.-8,20,93,Color("4c3934"))
		box(p.x-10,p.y*239./324.-8,6,93,Color("916142"))
	for i in 3:
		var p = Vector2(69,86)+i*Vector2(12,21)
		poly([p,p+Vector2(279,0),p+Vector2(290,19),p+Vector2(11,19)],Color("cd7a3d"))
		line(p+Vector2(11,19),p+Vector2(290,19),Color("713922"),4)
	box(104,148,281,13,Color("814531"))
	for x in [130,350]: dot(Vector2(x,154),3,GOLD)
	panel(395,12,168,125)
	text(407,38,"Floor texture",WHITE,17)
	patch("floor",407,47,144,81)


func _probe_array():
	for i in 8:
		colors.append(GOLD.lerp(ICE,smoothstep(.25,.75,i/7.)))
	if id == 8: return
	if id == 5:
		samples = colors.duplicate()
		return
	# Opposite corners vary in height and depth as well as across the corridor.
	for z in 2:
		for y in 2:
			for x in 2:
				samples.append((GOLD if x == 0 else ICE).lerp(WHITE,.08+y*.22).darkened(z*.16))


func _blend_probes():
	if id == 5:
		# Line of samples between the two banks of windows.
		colors[0] = samples[roundi(travel*7)] if enabled else Color("bdc6d0")
		return
	var pos = Vector3(travel,.48+.1*sin(travel*PI*3),.35)
	weights.clear()
	var tint = Color.BLACK
	for i in 8:
		var w = 1.
		for a in 3:
			var t = pos[a] if enabled else round(pos[a])
			w *= t if (i >> a)&1 else 1.-t
		weights.append(w)
		tint += samples[i]*w
	tint.a = 1.
	colors[0] = tint


func _lookup():
	var index = roundi(travel*7)
	if index == station: return
	station = index
	if enabled and cache.has(index):
		hits += 1
		last_hit = true
		colors[index] = cache[index]
	else:
		fresh += 1
		last_hit = false
		var tint = Color("223650")
		for s in 8:
			var d = (index-s)*1.22
			var source = GOLD if s < 4 else ICE
			tint += source * (.28 / (1.+d*d))
		tint.a = 1.
		colors[index] = tint
		if enabled: cache[index] = tint
	station_reused[index] = last_hit


func _courier(x, y, tint):
	draw_set_transform(Vector2(x,y+absf(sin(travel*PI*10))*4.),0.,Vector2(facing,1)*1.12)
	var stride = sin(travel*PI*10)*14.
	for sign_x in [-1,1]:
		var foot = Vector2(sign_x*(9+stride),0)
		line(Vector2(0,-35),foot,INK,14)
		line(foot-Vector2(6,0),foot+Vector2(12,0),Color("563930"),12)
	box(-36,-83,27,41,Color("8d4e30"))
	box(-36,-76,22,7,GOLD)
	poly([Vector2(-20,-88),Vector2(20,-88),Vector2(28,-29),Vector2(-28,-29)],tint)
	poly([Vector2(-20,-88),Vector2(-8,-84),Vector2(-13,-29),Vector2(-28,-29)],tint.darkened(.25))
	box(-26,-43,52,8,INK)
	box(1,-43,9,8,GOLD)
	line(Vector2(9,-75),Vector2(15-stride,-55),tint.lightened(.16),15)
	dot(Vector2(15-stride,-55),8,Color("714633"))
	line(Vector2(-8,-88),Vector2(-57,-78+stride*.28),MINT,10)
	dot(Vector2(0,-111),30,GOLD)
	dot(Vector2(9,-107),23,INK)
	box(-32,-128,68,9,Color("ffe085"))
	for dx in [5,21]: box(dx,-114,5,12,MINT)
	box(-22,-91,46,9,MINT)
	draw_set_transform(Vector2.ZERO)


func _hall():
	wash(Rect2(0,0,576,250),INK,TILE)
	var offset = (travel-.5)*218 if id == 6 else 0.
	for i in range(-1,5):
		var x = i*139+28-offset
		window(x,59,94,114,GOLD if i < 2 else ICE)
		box(x-27,0,8,240,Color("263b51"))
	floorboards(235)
	for i in 2:
		poly([Vector2(i*288-offset,235),Vector2((i+1)*288-offset,235),
			Vector2((i+1)*288+55-offset,324),Vector2(i*288+55-offset,324)],Color(GOLD if i==0 else ICE,.22))
	var x = 71+434*travel-offset
	var tint = colors[station] if id==8 else colors[0]
	for i in 9:
		line(Vector2(x-35-i,258+i*.3),Vector2(x+35+i,258+i*.3),Color(INK,.16),6)
	glow(Vector2(x,194),84,tint,.25)
	_courier(x,253,tint)
	if id == 8:
		panel(14,9,548,40)
		text(29,36,"Fresh  %d" % fresh,GOLD,19)
		text(229,36,"Reused  %d" % hits,MINT,19)
		text(399,36,"Return" if facing<0 else "Outbound")
		# Each stop keeps the state of its latest visit. Save the actual
		# radiance only on the caching side, even on the outbound journey.
		for i in 8:
			var p = Vector2(71+434*i/7.,293)
			var state = TILE
			if station_reused.has(i):
				state = MINT if station_reused[i] else GOLD
			box(p.x-24,p.y-18,48,36,INK)
			box(p.x-22,p.y-16,44,32,state)
			dot(p,13,INK)
			if station_reused.has(i): dot(p,9,colors[i])
			if station == i:
				outline(p.x-25,p.y-19,50,38,WHITE,3)
	else:
		panel(180,7,216,73)
		if id == 6:
			for i in 8:
				var p = Vector2(218+(i&1)*118+(i>>2)*23,56-((i>>1)&1)*31+(i>>2)*9)
				if weights[i] > 0.001:
					dot(p,7+weights[i]*4,WHITE)
					dot(p,5+weights[i]*4,samples[i])
				else: dot(p,3,TILE)
		else:
			text(199,33,"Probes",WHITE,17)
			for i in 8:
				var p = Vector2(203+24*i,55)
				dot(p,7,samples[i])
			if enabled:
				draw_arc(Vector2(203+24*roundi(travel*7),55),10,0,TAU,28,WHITE,2,true)


func _door_rays():
	if not enabled and step>0: return
	var open_paths = 0.
	# Rays from the probe to a sunlit wall cross the sliding panel at x=158.
	for i in 48:
		var y = lerpf(154.,46.+i*3.7,(251.-158.)/(251.-45.))
		if y > 44.+travel*181.: open_paths += 1.
	level = open_paths/48.


func _shutter():
	wash(Rect2(0,0,576,324),INK,TILE)
	window(12,43,123,181,GOLD)
	box(143,0,29,44,INK)
	box(143,44,29,181*travel,Color("628098"))
	for i in 11:
		if i*16 < 181*travel: box(143,44+i*16,29,3,INK)
	box(139,42+181*travel,37,6,RED)
	box(345,38,208,188,Color("293d53").lerp(Color("ffd68e"),level*.89))
	for x in [345,413,481,549]: box(x,38,4,188,Color(INK,.18))
	box(343,224,212,6,INK)
	floorboards(230)
	poly([Vector2(0,225),Vector2(145,225),Vector2(309,278),Vector2(0,300)],Color(GOLD,.64*(1.-travel)))
	glow(Vector2(252,154),74,GOLD,level*.54)
	dot(Vector2(251,154),22,INK)
	dot(Vector2(251,154),17,NAVY.lerp(GOLD,level))
	line(Vector2(272,154),Vector2(343,154),NAVY.lerp(GOLD,level),3)
	text(218,200,"Probe")
	crate(404,191,73)


func _surfels():
	# Lambertian form factor between perpendicular red wall and desk samples.
	for j in 4:
		for i in 7:
			var receiver = Vector3(34+i*48,0,12+j*21)
			var light = 0.
			if enabled:
				for a in 4:
					for b in 4:
						var delta = Vector3(0,22+a*37,b*24)-receiver
						var dist2 = delta.length_squared()
						light += 37.*24.*(-delta.x)*delta.y/(PI*dist2*dist2)
			colors.append(Color("7b8da2").lerp(Color("ff4936"),minf(1.,light*2.6)))
	var img = image(7,4)
	for i in 28: img.set_pixel(i%7,i/7,colors[i])
	store("desk",img)


func _desk():
	wash(Rect2(0,0,576,324),INK,TILE)
	floorboards(257)
	box(140,189,25,98,Color("49352c"))
	box(476,189,25,98,Color("49352c"))
	poly([Vector2(80,126),Vector2(450,126),Vector2(530,211),Vector2(160,211)],Color("5c4632"))
	plane("desk",[Vector2(80,116),Vector2(450,116),Vector2(530,201),Vector2(160,201)])
	box(160,201,370,16,Color("b9794a"))
	poly([Vector2(80,116),Vector2(80,0),Vector2(160,46),Vector2(160,201)],RED.darkened(.12))
	for j in 4:
		for i in 4:
			var p = Vector2(90+20*j,118+21*j-(i+.5)*30)
			dot(p,5,INK)
			dot(p,3,Color("ffd1a1"))
		for i in 7:
			var p = Vector2(90+20*j+(i+.5)*370/7,116+(j+.5)*85/4)
			dot(p,6,INK)
			dot(p,4,colors[j*7+i])
	# A desk lamp illuminates the vertical reflector.
	line(Vector2(243,115),Vector2(243,44),INK,9)
	line(Vector2(243,44),Vector2(201,28),INK,9)
	poly([Vector2(201,15),Vector2(215,46),Vector2(171,70),Vector2(154,27)],GOLD)
	poly([Vector2(154,27),Vector2(171,70),Vector2(145,132),Vector2(116,31)],Color(GOLD,.23))
	text(183,290,"Surface samples",WHITE,20)


# Occupied surface voxels in a cutaway, and a separate six-neighbor LPV.
func _inject():
	for z in 4:
		for x in 14:
			for y in 6:
				var p = Vector3i(x,y,z)
				if id == 278:
					grid[p] = 1. if x==0 and y in [1,2,3] else 0.
				elif y in [0,5] or x==13 or (x==5 and y>=2):
					grid[p] = (1.-x/10.) if x<6 and y==0 else 0.
	if id == 10:
		# Gather radiance from occupied, lit ceiling cells visible over the partition.
		for p in grid:
			if p.x <= 5: continue
			var energy = 0.
			for q in grid:
				if q.y!=0 or q.x>5: continue
				var crossing = p.y*(5.-q.x)/(p.x-q.x)
				if crossing < 1.5:
					energy += grid[q]/(1.+Vector3(p-q).length_squared())
			grid[p] = minf(1.,energy*2.8) if enabled else 0.
		_ball_light()


func _propagate():
	if enabled:
		var old = grid.duplicate()
		for p in grid:
			var total = 0.
			for delta in [Vector3i.LEFT,Vector3i.RIGHT,Vector3i.UP,Vector3i.DOWN,Vector3i.FORWARD,Vector3i.BACK]:
				total += old.get(p+delta,0.)
			grid[p] = maxf(old[p],minf(1.,total*.43))
	fresh += 1


func _ball_light():
	var img = image(112,112)
	for j in 112:
		for i in 112:
			var uv = (Vector2(i,j)-Vector2(55.5,55.5))/56.
			if uv.length_squared()>1.: continue
			var normal = Vector3(uv.x,uv.y,sqrt(1.-uv.length_squared()))
			var pt = Vector3(9,3,1.5)+normal
			var e = 0.
			for q in grid:
				if grid[q] == 0. or q.x<=5: continue
				var d = Vector3(q)-pt
				e += grid[q]*maxf(0.,normal.dot(d.normalized()))/(1.+d.length_squared())
			var c = Color("455b72").lerp(NAVY,uv.y*.38+.35)
			img.set_pixel(i,j,c.lerp(Color("ffcd86"),e/(.37+e)))
	store("orb",img)


func _cutaway():
	wash(Rect2(0,0,576,324),INK,TILE)
	floorboards(245)
	window(13,72,63,132,GOLD)
	if id == 10:
		box(207,105,39,142,TILE)
		box(207,105,6,142,GOLD)
		box(207,105,39,8,Color("a2b3bd"))
		poly([Vector2(246,245),Vector2(486,245),Vector2(576,300),Vector2(272,278)],Color(INK,.68))
		glow(Vector2(114,132),136,GOLD,.55)
		for x in range(6,14):
			var p = Vector2(x*39+24,241)
			glow(p,52,GOLD,.48*grid[Vector3i(x,5,1)])
		for i in 7: line(Vector2(337-i,251+i),Vector2(436+i,251+i),Color(INK,.2),9)
		patch("orb",330,139,112,112)
		panel(288,8,274,119)
		text(302,32,"Occupied cells",WHITE,17)
		for q in grid:
			if q.z!=1: continue
			var x = 301+q.x*18
			var y = 41+q.y*13
			var c = TILE.lerp(GOLD,grid[q])
			box(x,y,15,11,c)
			poly([Vector2(x,y),Vector2(x+4,y-3),Vector2(x+19,y-3),Vector2(x+15,y)],c.lightened(.23))
	else:
		for y in 6:
			for x in 14:
				var e = grid[Vector3i(x,y,2)]
				box(79+x*34,46+y*33,32,31,NAVY.lerp(GOLD,sqrt(e)))
		crate(424,206,67)
		var caption = "Start" if fresh == 0 else "Step %d" % fresh
		if fresh==0 or fresh==6 or fresh>=12: text(94,278,caption,WHITE,21)


func _mirror():
	# Mirror z=x-460. An orthographic eye looks along -Z. Reflection sends the
	# ray down -X. At the reflected lamp center x=460 and z=0.
	var pan = 25.+travel*216.
	var lamp_x = 133.-pan
	var on_screen = lamp_x >= 0.
	var normal = Vector3(-1,0,1).normalized()
	var ray = Vector3(0,0,-1).bounce(normal)
	var origin = Vector3(460,136,0)
	var emitter = Vector3(133,136,0)
	var nearest = origin+ray*maxf(0.,(emitter-origin).dot(ray))
	var fallback = enabled and not on_screen and nearest.distance_to(emitter)<30.
	wash(Rect2(0,0,576,324),INK,TILE)
	floorboards(246)
	for x in range(0,901,112):
		box(x-pan,0,8,246,Color("2e465d"))
	var rx = 460.-pan
	box(rx-106,28,212,217,INK)
	wash(Rect2(rx-98,36,196,201),Color("548099"),Color("213345"))
	poly([Vector2(rx-90,38),Vector2(rx-55,38),Vector2(rx-98,106),Vector2(rx-98,68)],Color(WHITE,.12))
	if on_screen or fallback:
		glow(Vector2(rx,136),81,GOLD,.8)
		dot(Vector2(rx,136),30,GOLD)
		dot(Vector2(rx,136),24,Color("fff6cb"))
	line(Vector2(lamp_x,0),Vector2(lamp_x,109),INK,7)
	glow(Vector2(lamp_x,136),86,GOLD,.69)
	dot(Vector2(lamp_x,136),30,GOLD)
	dot(Vector2(lamp_x,136),24,Color("fff6cb"))
	panel(14,262,548,49)
	outline(50,273,127,27,TILE)
	var sx = 50+lamp_x*.22
	dot(Vector2(sx,286),5,GOLD)
	dot(Vector2(50+rx*.22,286),5,ICE)
	if fallback: line(Vector2(sx,286),Vector2(50+rx*.22,286),MINT,2)
	text(188,294,"Screen hit" if on_screen else ("World ray hit" if fallback else "Screen miss"),MINT if fallback else WHITE,20)


func _helmet():
	# First two bands of real SH in a coordinate frame with Y up.
	# Broad hemispheres give a constant mean and just one nonzero linear term.
	var hemi_top = Color("62afff")
	var hemi_low = Color("ff9358")
	var c00 = ((hemi_top+hemi_low)*.5)/.282095
	var cy = ((hemi_top-hemi_low)*.5)/.488603
	var img = image(220,220)
	for y in 220:
		for x in 220:
			var n = (Vector2(x,y)-Vector2(109.5,109.5))/110.
			if n.length_squared()>1.: continue
			var rgb = c00*.282095
			if enabled: rgb += cy*(-n.y*.488603)
			rgb.a = 1.
			img.set_pixel(x,y,rgb)
	store("helmet",img)


func _head():
	wash(Rect2(0,0,576,324),Color("24435f"),INK)
	glow(Vector2(205,20),195,ICE,.42)
	glow(Vector2(205,324),195,RED,.4)
	box(123,241,168,83,TILE)
	box(109,255,196,21,INK)
	box(85,11,239,9,ICE)
	box(85,304,239,9,RED)
	patch("helmet",95,37,220,220)
	var yaw = lerpf(-.92,.92,travel)
	var x = 205+sin(yaw)*53
	var w = 75*cos(yaw*.85)
	for i in range(-19,20):
		var dx = w*sqrt(1.-i*i/400.)
		line(Vector2(x-dx,145+2*i),Vector2(x+dx,145+2*i),INK,3)
	for i in [-1,1]:
		line(Vector2(x+i*w*.37,134),Vector2(x+i*w*.37,153),MINT,8)
	var ear = Vector2(205-94*sin(yaw),155)
	if absf(yaw)>.6:
		var r = 20*smoothstep(.6,.92,absf(yaw))
		dot(ear,r,NAVY)
		dot(ear,r*.7,GOLD)
	panel(381,55,162,207)
	text(398,84,"Directions",WHITE,18)
	var p = Vector2(462,173)
	for i in 8:
		var d = Vector2.from_angle(PI/8+i*TAU/8)
		var col = ICE if d.y<0 else RED
		line(p+d*64,p+d*32,col,3)
		poly([p+d*27,p+d*40+d.orthogonal()*6,p+d*40-d.orthogonal()*6],col)
	dot(p,21,WHITE)


# Precision Architectural Lighting, Delgada. Relative photometry, report
# LTL 10333, p. 3, vertical 0..180 every 10 degrees, C0 / C45 / C90.
# https://pal-lighting.com/files/Delgada/DCS02_4_OP_PBW_T5HO_LTL10333_PDF.pdf#page=3
const CANDELA = [
	[1109,1059,944,800,633,453,256,137,57,1,155,377,595,776,932,1058,1148,1205,1220],
	[1109,1094,1046,980,797,563,323,149,57,1,183,690,1129,1341,1332,1259,1222,1222,1220],
	[1109,1122,1164,1098,879,624,281,195,64,1,112,577,1153,1523,1609,1466,1296,1230,1220]
]


func _cd(theta, phi):
	if not enabled: return level
	var u = clampf(theta*.1,0.,17.999)
	var v = clampf(phi/45.,0.,1.999)
	var i = int(u)
	var j = int(v)
	var a = lerpf(CANDELA[j][i],CANDELA[j][i+1],u-i)
	var b = lerpf(CANDELA[j+1][i],CANDELA[j+1][i+1],u-i)
	return lerpf(a,b,v-j)


func _fixture():
	# Match the constant source to the approximate spherical mean intensity
	# of the measured one. Integrate the 10-degree bands and three azimuths.
	var solid_weight = 0.
	for i in range(1,18):
		var weight = sin(deg_to_rad(10.*i))
		level += weight*(CANDELA[0][i]+2*CANDELA[1][i]+CANDELA[2][i])*.25
		solid_weight += weight
	level /= solid_weight
	var img = image(192,162)
	for j in 162:
		for i in 192:
			var d = Vector3(i-96,j-81,50)
			var angle = rad_to_deg(acos(d.normalized().y))
			var cd = _cd(angle,rad_to_deg(atan2(d.z,absf(d.x))))
			var e = cd*pow(d.z/d.length(),3.)/level
			img.set_pixel(i,j,NAVY.lerp(Color("fff0b7"),clampf(e,0.,1.)))
	store("lamp",img)


func _photometry():
	patch("lamp",0,0,384,324)
	box(385,0,191,324,INK)
	text(404,41,"Side profile",WHITE,19)
	var center = Vector2(420,159)
	for r in [31,62,93,124]:
		draw_arc(center,r,-PI/2,PI/2,64,TILE,1,true)
	line(center-Vector2.UP*103,center+Vector2.UP*103,TILE)
	line(center,center+Vector2(128,0),TILE)
	var last = center
	for i in 181:
		var p = center+Vector2(sin(deg_to_rad(i)),cos(deg_to_rad(i)))*_cd(i,90.)*.077
		line(last,p,GOLD,3)
		last = p
	text(404,293,"LTL 10333" if enabled else "Constant cd",MINT,19)


func _window_rays():
	# Same area integral estimated with two different proposal densities.
	var img = image(144,64)
	for y in 64:
		for x in 144:
			var e = 0.
			for i in 24:
				var p = Vector2(rng.randf(),rng.randf())
				if enabled: p = Vector2(.04,.15)+p*Vector2(.2,.32)
				if p.x>.24 or p.x<.04 or p.y<.15 or p.y>.47: continue
				var v = Vector2(x/144.,y/64.)-p
				e += (1. if enabled else 1./.064)/pow(1.+v.length_squared()*1.7,2.)
			img.set_pixel(x,y,Color("112335").lerp(Color("e9ce90"),clampf(e/44.,0.,1.)))
	store("indoor",img)


func _corner():
	patch("indoor",0,0,576,256)
	floorboards(256,Color("4b4d4a"))
	window(23,38,115,82,Color("ffda87"))
	box(0,248,576,8,Color(INK,.55))
	crate(102,203,78)
	crate(32,220,67)
	panel(334,267,225,44)
	text(352,296,"24 rays per pixel",WHITE,20)


func _rig():
	if id == 35:
		for y in 3:
			for x in 6:
				bulbs.append(Vector2(42+96*x,43+79*y))
				colors.append([GOLD,ICE,MINT][(x+y)%3])
	else:
		var n = 12 if id == 36 else 8
		for i in n:
			bulbs.append(Vector2((i+.5)*576./n,29))
			colors.append(GOLD if i%3==0 else ICE)
	if id in [35,36]: _light_screen()


func _nearby(tile):
	var result = []
	for i in bulbs.size():
		var pos = bulbs[i]
		var nearest = pos.clamp(tile.position,tile.end)
		if not enabled or nearest.distance_squared_to(pos)<96*96:
			result.append(i)
	return result


func _floor_sample(p, i):
	var d2 = p.distance_squared_to(bulbs[i])
	if id == 35: return colors[i] * (maxf(0.,1.-sqrt(d2)/96.)*.93)
	return colors[i] * (5600./(d2+19000.))


func _screen_tiles():
	var img = image(144,60)
	for tx in 8:
		for ty in 4:
			var area = Rect2(tx*72,ty*60,72,60)
			var ids = _nearby(area)
			if tx==3 and ty==1: samples = ids
			for j in 15:
				for k in 18:
					var p = area.position+Vector2(k*4+2,j*4+2)
					var c = NAVY
					for idx in ids: c += _floor_sample(p,idx)
					c.a = 1
					img.set_pixel(tx*18+k,ty*15+j,c)
	store("lit",img)


func _light_screen():
	if id == 35:
		_screen_tiles()
		return
	var n = 96 if id==38 else 144
	var m = 36 if id==38 else 54
	# Offset each lamp group independently, then cycle through all four
	# choices in every 2 by 2 group of pixels. Filter before clipping.
	var img = Image.create_empty(n,m,false,Image.FORMAT_RGBAF) if id == 38 else image(n,m)
	var starts = [rng.randi_range(0,3),rng.randi_range(0,3)] if id == 38 else []
	var block = Vector2(162+252*travel,133)
	cost = 0
	for j in m:
		for k in n:
			var p = Vector2((k+.5)*576./n,47+(j+.5)*216./m)
			var c = NAVY
			if id == 36:
				# Stratify the 12 lights into four adjacent groups.
				var chosen = []
				var stride = 3 if enabled else 1
				for i in range(0,12,stride):
					var which = i+rng.randi_range(0,stride-1)
					chosen.append(which)
					c += _floor_sample(p,which)*stride
				if k == n/2 and j == m/2: samples = chosen
			else:
				# Both policies test two segments per pixel. The fixed policy
				# treats untested lights as unshadowed. The stochastic policy
				# draws from the two halves of the lamp row and scales by 4.
				for i in range(0,8,4 if enabled else 1):
					var which = i+(starts[i/4]+k%2+2*(j%2))%4 if enabled else i
					if enabled or i in [1,6]:
						cost += 1
						var q = Geometry2D.get_closest_point_to_segment(block,p,bulbs[which])
						if block.distance_squared_to(q)<28*28: continue
					c += _floor_sample(p,which)*(5. if enabled else 1.25)
			c.a = 1
			img.set_pixel(k,j,c)
	if id==38 and enabled:
		var raw = img.duplicate()
		for j in m:
			for k in n:
				var sum = Color(0,0,0,0)
				for y in range(j-1,j+2):
					for x in range(k-1,k+2):
						var weight = (2-abs(x-k))*(2-abs(y-j))
						var u = n-2 if x >= n else absi(x)
						var v = m-2 if y >= m else absi(y)
						sum += raw.get_pixel(u,v)*weight
				img.set_pixel(k,j,sum/16.)
	if id == 38: img.convert(Image.FORMAT_RGBA8)
	store("lit",img)


func _stage():
	if id == 35:
		patch("lit",0,0,576,240)
		for i in 8: box(72*i,0,1,240,Color(INK,.47))
		for j in 4: box(0,60*j,576,1,Color(INK,.47))
		outline(216,60,72,60,INK,8)
		outline(216,60,72,60,WHITE,3)
		text(22,278,"Outlined tile",WHITE,19)
		text(246,278,"%d of %d candidates" % [samples.size(),bulbs.size()],MINT if enabled else GOLD,21)
		text(22,306,"One flat screen grid",Color("91b5ca"),17)
	else:
		patch("lit",0,47,576,216)
		box(0,0,576,47,INK)
		if id == 36:
			outline(281,148,18,18,INK,4)
			outline(281,148,18,18,WHITE,2)
			text(19,300,"Boxed pixel",WHITE,19)
			text(222,300,"%d of 12 lights sampled" % samples.size(),MINT if enabled else GOLD,20)
		else:
			var p = Vector2(162+252*travel,133)
			dot(p,30,INK)
			dot(p,25,TILE)
			draw_arc(p,24,PI,TAU,36,WHITE,4,true)
			dot(p,12,NAVY)
			text(18,300,"%d shadow tests" % cost,WHITE,20)
			text(312,300,"2 per pixel",MINT,20)
	for i in bulbs.size():
		var p = bulbs[i]
		if i in samples:
			if id == 35: draw_arc(p,16,0,TAU,32,INK,6,true)
			draw_arc(p,16,0,TAU,32,WHITE,2.5,true)
		dot(p,10,INK)
		dot(p,8,colors[i])
		dot(p,4,WHITE)


func _importance(light, p):
	var power = 1. if light!=3 else (18. if level>0 else 0.)
	return power/(1.+bulbs[light].distance_squared_to(p)/18000.)


func _reservoirs():
	# Store the selected light, summed importance weights and candidate count.
	# Re-evaluate reused candidates at their destination and current lamp state.
	level = 1. if (step/15)%6 in [1,2,3] else 0.
	var old = grid.duplicate()
	grid.clear()
	for j in 5:
		for k in 9:
			var i = j*9+k
			var p = Vector2(32+64*k,86+35*j)
			var light = (i*5+step/15)%8
			if k==3 and j==2: light=3
			var w = _importance(light,p)
			var pick = {"light":light,"sum":w,"target":w,"count":1,"from":-1}
			if enabled:
				for source in [grid.get(i-1) if k>0 else null,old.get(i)]:
					if source==null or source.target<=0.: continue
					var next = _importance(source.light,p)
					if next == 0.: continue
					var weight = next*source.sum/source.target
					pick.count += source.count
					pick.sum += weight
					if rng.randf()*pick.sum < weight:
						pick.light = source.light
						pick.target = next
						pick.from = source.light
				# Limit history in the same units as the candidate count.
				if pick.count>12:
					pick.sum *= 12./pick.count
					pick.count = 12
			grid[i] = pick


func _reuse():
	box(0,0,576,55,INK)
	for i in bulbs.size():
		var c = GOLD if i==3 else ICE
		if i == 3 and level == 0: c = TILE
		glow(bulbs[i],29,c,.6)
		dot(bulbs[i],12,c)
	for i in grid:
		var r = grid[i]
		var e = minf(1.,r.sum/r.count*.44)
		var c = GOLD if r.light==3 else ICE
		box(2+64*(i%9),68+35*(i/9),60,32,NAVY.lerp(c,e))
	var p = Vector2(224,154)
	var q = Vector2(288,154)
	outline(194,138,60,32,WHITE,2)
	outline(258,138,60,32,WHITE,2)
	if enabled and level > 0 and grid[22].from == 3:
		line(p,q,INK,6)
		line(p,q,MINT,3)
		poly([q,q-Vector2(11,7),q-Vector2(11,-7)],MINT)
	var state = "Bulb on" if level else "Bulb off"
	var status = "Fresh choices"
	if enabled:
		status = "Dark sample dropped" if not level else ("Bulb reused" if grid[22].from==3 else "Neighbor checked")
	text(23,289,state,GOLD if level else WHITE,22)
	text(206,289,status,MINT if enabled else WHITE,21)


func _meter():
	# Uniform emission inside a 60 degree full cone, normal-incidence meter.
	var lumens = 800.
	var cone = deg_to_rad(60.)
	var cd = lumens/(TAU*(1.-cos(cone*.5)))
	var range_m = 1.+travel
	var value = cd/(range_m*range_m) if enabled else 1.-travel*.35
	var x = 69+range_m*174
	var radius = (x-69)*tan(cone*.5)
	wash(Rect2(0,0,576,324),INK,TILE)
	poly([Vector2(69,164),Vector2(x,164-radius),Vector2(x,164+radius)],Color(GOLD,.3))
	line(Vector2(69,164),Vector2(x,164),GOLD,2)
	box(12,133,43,62,NAVY)
	box(36,120,30,88,TILE)
	box(63,123,9,82,WHITE)
	draw_arc(Vector2(69,164),65,-cone*.5,cone*.5,32,WHITE,2,true)
	text(142,154,"60°",WHITE,21)
	var e = value/cd if enabled else value
	box(x-6,77,13,175,INK)
	box(x-9,80,9,169,NAVY.lerp(WHITE,e))
	glow(Vector2(x,164),57,GOLD,e*.72)
	panel(x+7,119,144,89)
	text(x+20,150,"%.2f m" % range_m)
	text(x+20,184,("%.0f lux" % value) if enabled else ("%.2f gain" % value),MINT,21)
	panel(14,9,360,44)
	text(28,38,"800 lm    ·    %.0f cd" % cd if enabled else "Manual brightness",WHITE,21)
	for i in 2:
		var tx = 243+i*174
		line(Vector2(tx,262),Vector2(tx,279),WHITE,3)
		text(tx-17,306,"%d m" % (i+1),WHITE,18)
	line(Vector2(69,268),Vector2(417,268),WHITE,2)
	dot(Vector2(x,268),7,GOLD)


# A tightly cropped camera sees the shadow of the tread. A single coarse map
# covers the whole 768 x 640 light frustum. Fine pages are generated on demand.
func _sole(p):
	var local = Vector2(p.x-(p.y-168)*.68,p.y)
	var toe = (local-Vector2(246,185))/Vector2(44,19)
	var sole = toe.length_squared()<1. or Rect2(57,167,190,37).has_point(local)
	var heel = Rect2(57,195,74,60).has_point(local)
	var front = Rect2(163,198,98,35).has_point(local)
	var lug = local.y>=232 and local.y<245 and local.x>=163 and local.x<261 and int(local.x-163)%24<15
	return .3 if sole or heel or front or lug else 1.


func _new_page(origin, size, pitch):
	var page = image(size.x,size.y)
	for y in size.y:
		for x in size.x:
			var depth = _sole(origin+Vector2(x+.5,y+.5)*pitch)
			page.set_pixel(x,y,Color(depth,depth,depth))
	return page


func _pages():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not enabled:
		cache[0] = _new_page(Vector2.ZERO,Vector2i(48,40),16.)
		store(0,cache[0])
	var img = image(192,162)
	for j in 162:
		for i in 192:
			var p = Vector2(i*2+1,j*2+1)
			var key = Vector2i(p/128.) if enabled else 0
			var uv = Vector2i(p/16.)
			if enabled:
				if not cache.has(key):
					cache[key] = _new_page(Vector2(key)*128.,Vector2i(64,64),2.)
					store(key,cache[key])
				uv = Vector2i(p*.5)%64
			var depth = cache[key].get_pixelv(uv).r
			img.set_pixel(i,j,Color("273747") if depth<.9 else Color("cfae81"))
	store("ground",img)


func _boot():
	patch("ground",0,0,384,324)
	for y in [32,131,270]: box(0,y,384,3,Color(INK,.17))
	box(71,0,109,111,TILE)
	box(71,45,109,9,NAVY)
	poly([Vector2(58,75),Vector2(183,75),Vector2(195,110),Vector2(256,122),Vector2(283,142),
		Vector2(283,173),Vector2(56,173)],Color("8d452a"))
	poly([Vector2(169,114),Vector2(256,122),Vector2(281,143),Vector2(235,150),Vector2(177,138)],Color("d37b38"))
	box(50,151,240,24,INK)
	box(50,149,240,6,GOLD)
	box(57,57,131,24,Color("443034"))
	for i in 3:
		line(Vector2(149+i*7,89+13*i),Vector2(183+i*6,86+13*i),WHITE,4)
	for k in range(58,280,24): box(k,174,15,9,INK)
	box(384,0,192,324,INK)
	text(397,59,"Shadow map" if not enabled else "Pages in use",WHITE,19)
	outline(400,83,155,130,TILE)
	if enabled:
		for key in cache: patch(key,401+26*key.x,84+26*key.y,25,25)
		text(397,253,"%d of 30 pages" % cache.size(),MINT,18)
	else:
		patch(0,401,84,153,128)
		text(397,253,"48 × 40 texels",GOLD,18)


func _crate_shadow():
	var x = 66.+travel*225.
	reused = enabled and x==last_position
	shadow_history.append(reused)
	if shadow_history.size() > 121: shadow_history.pop_front()
	if reused: return
	last_position = x
	fresh += 1
	var img = image(144,40)
	for y in 40:
		for i in 144:
			var local = Vector2(i*4-x,y*4)
			var projected = local-Vector2(142,45)*clampf((local.y-58.)/45.,0.,1.)
			var occluded = projected.x>=0 and projected.x<93 and local.y>=58 and local.y<103
			img.set_pixel(i,y,Color("233447") if occluded else Color("9f927a"))
	store("shadow",img)


func _warehouse():
	wash(Rect2(0,0,576,165),INK,TILE)
	patch("shadow",0,164,576,160)
	for x in range(0,576,72): box(x,164,2,160,Color(INK,.16))
	window(25,28,90,79,GOLD)
	poly([Vector2(25,107),Vector2(115,107),Vector2(576,261),Vector2(391,261)],Color(GOLD,.10))
	crate(last_position,131,93)
	panel(242,12,313,109)
	text(259,43,"Shadow draws",WHITE,21)
	text(464,44,str(fresh),WHITE,26)
	text(259,73,"Reused" if reused else "Redrawn",MINT if reused else GOLD,19)
	# Each column records an actual update decision from the replay.
	box(259,85,242,21,TILE)
	for i in shadow_history.size():
		box(259+2*i,85,2,21,MINT if shadow_history[i] else GOLD)


func _moments():
	# Two overlapping blockers both in front of a receiver at depth .72.
	# A large depth spread makes the upper bound loose along the interior seam.
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var depth = image(96,72)
	for j in 72:
		for i in 96:
			var p = Vector2(i,j)-Vector2(48,36)
			var q = p.rotated(-.25)
			var z = 1.
			if absf(q.x)<32 and absf(q.y)<21: z = .08 if q.x<0 else .69
			depth.set_pixel(i,j,Color(z,z*z,0.))
	var first = image(96,72)
	var second = image(96,72)
	var shadow = image(96,72)
	for j in 72:
		for i in 96:
			var a = 0.
			var b = 0.
			for y in range(j-4,j+5):
				for x in range(i-4,i+5):
					var m = depth.get_pixel(clampi(x,0,95),clampi(y,0,71))
					a += m.r/81.
					b += m.g/81.
			var variance = maxf(0.,b-a*a)
			var visibility = 1. if depth.get_pixel(i,j).r>.72 else 0.
			if enabled:
				visibility = 1. if a>=.72 else variance/(variance+pow(.72-a,2))
			shadow.set_pixel(i,j,NAVY.lerp(Color("e9c688"),visibility))
			first.set_pixel(i,j,Color(a,a,a))
			second.set_pixel(i,j,Color(b,b,b))
	store("mask",shadow)
	store("m1",first)
	store("m2",second)


func _shadow_test():
	patch("mask",0,18,384,288)
	box(384,0,192,324,INK)
	if enabled:
		text(408,34,"Mean depth",WHITE,17)
		patch("m1",408,43,144,108)
		text(405,183,"Mean of depth²",WHITE,17)
		patch("m2",408,193,144,108)
		line(Vector2(205,135),Vector2(273,67),INK,4)
		box(240,38,134,37,INK)
		text(252,64,"Light leak",GOLD,18)
	else:
		text(406,108,"Depth test",WHITE,18)
		text(404,151,"Receiver  0.72",ICE,17)
		text(404,193,"Left        0.08",WHITE,17)
		text(404,229,"Right     0.69",WHITE,17)
