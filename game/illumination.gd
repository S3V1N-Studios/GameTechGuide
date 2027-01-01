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
# Keep the CPU buffers that feed the visible textures for headless verification.
var fields := {}
var stats := {}
var probes := []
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
		12: _mirror_lookup()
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
	fields[key] = img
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


# Orthographic floor coordinates in the same units as the 72 by 22 ceiling.
# The visible patch and bake share a footprint and the two window bars.
const SUN_PATCH = Rect2(6, 1, 27, 13)
const CEILING_HEIGHT = 19.


func _sun_screen(p: Vector2) -> Vector2:
	return Vector2(80 + 8*p.x - 5.5*p.y, 230 + 3.6*p.y)


func _bake():
	# One Lambertian radiosity pass before the first tick. Integrate both
	# cosine terms over the direct sun patch, omitting mullion shadows.
	var emitters: Array[Vector3] = []
	var center = SUN_PATCH.get_center()
	for j in 13:
		for i in 27:
			var uv = SUN_PATCH.position + Vector2(i+.5,j+.5)
			if absf(uv.x-center.x)<.5 or absf(uv.y-center.y)<.5: continue
			emitters.append(Vector3(uv.x,0,uv.y))
	var img = image(72,22)
	var height2 = CEILING_HEIGHT * CEILING_HEIGHT
	for y in 22:
		for x in 72:
			var energy = 0.
			if enabled:
				var p = Vector3(x+.5,CEILING_HEIGHT,y+.5)
				for source in emitters:
					var r2 = source.distance_squared_to(p)
					energy += height2 / (PI*r2*r2)
			var value = minf(1.,energy*5.6)
			img.set_pixel(x,y,Color("273447").lerp(Color("ffd28b"),value))
	stats.bake_passes = 1 if enabled else 0
	stats.lit_patches = emitters.size()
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
	var a = SUN_PATCH.position
	var b = SUN_PATCH.end
	var c = SUN_PATCH.get_center()
	poly([_sun_screen(a),_sun_screen(Vector2(b.x,a.y)),_sun_screen(b),
		_sun_screen(Vector2(a.x,b.y))],Color("ffda88"))
	line(_sun_screen(Vector2(a.x,c.y)),_sun_screen(Vector2(b.x,c.y)),Color("977553"),4)
	line(_sun_screen(Vector2(c.x,a.y)),_sun_screen(Vector2(c.x,b.y)),Color("977553"),5)

	crate(308,165,76)
	crate(259,190,55)
	panel(389,203,172,106)
	text(404,230,"Ceiling bake" if enabled else "No bake",WHITE,17)
	patch("bake",403,241,144,52)


# Ortho projection with a sheared floor. Bench geometry is in lightmap space
# before the shear. The same seat and four feet define the occluders and art.
const SEAT = Rect2(69,142,279,82)
const BENCH_HEIGHT = 104.
const BENCH_FEET = [Vector2(101,142), Vector2(319,142), Vector2(101,224), Vector2(319,224)]


func _floor_uv(p: Vector2) -> Vector2:
	return Vector2(p.x+(p.y-SEAT.position.y)*.4,p.y)


func _floor_point(p: Vector2) -> Vector2:
	return Vector2(p.x,85.+p.y*239./324.)


func _bench_map():
	var img = image(144,81)
	var solids: Array[AABB] = [
		AABB(Vector3(SEAT.position.x,BENCH_HEIGHT-13.,SEAT.position.y),
			Vector3(SEAT.size.x,13.,SEAT.size.y))
	]
	for foot in BENCH_FEET:
		solids.append(AABB(Vector3(foot.x-10,0,foot.y-10),Vector3(20,BENCH_HEIGHT,20)))
	var rays: Array[Vector3] = []
	# Stratified points on the apparent disk of a broad directional source.
	for i in 32:
		var v = Vector2.from_angle(i*2.39996323)*sqrt((i+.5)/32.)
		rays.append(Vector3(-92.+v.x*34.,112.,25.+v.y*34.))
	stats.occluded = 0
	stats.penumbra = 0
	for y in 81:
		for x in 144:
			var uv = Vector2(x*4+2,y*4+2)
			var origin = Vector3(uv.x-(uv.y-SEAT.position.y)*.4,.01,uv.y)
			var blocked = 0
			if enabled:
				for ray in rays:
					for shape in solids:
						if shape.intersects_segment(origin,origin+ray)!=null:
							blocked += 1
							break
			stats.occluded += blocked
			if blocked>0 and blocked<rays.size(): stats.penumbra += 1
			var shade = .84*blocked/rays.size()
			img.set_pixel(x,y,Color("e5c89a").lerp(NAVY,shade))
	store("floor",img)


func _bench():
	patch("floor",0,85,576,239)
	wash(Rect2(0,0,576,85),NAVY,TILE)
	box(0,77,576,8,INK)
	for loc in BENCH_FEET:
		var foot = _floor_point(_floor_uv(loc))
		box(foot.x-10,foot.y-BENCH_HEIGHT,20,BENCH_HEIGHT,Color("4c3934"))
		box(foot.x-10,foot.y-BENCH_HEIGHT,6,BENCH_HEIGHT,Color("916142"))
	var lift = Vector2.UP*BENCH_HEIGHT
	for i in 3:
		var loc = SEAT.position+Vector2(0,i*SEAT.size.y/3.)
		var rear = _floor_point(_floor_uv(loc))+lift
		var front = _floor_point(_floor_uv(loc+Vector2(0,SEAT.size.y/3.)))+lift
		var width = Vector2(SEAT.size.x,0)
		poly([rear,rear+width,front+width,front],Color("cd7a3d"))
		line(front,front+width,Color("713922"),4)
	var edge = _floor_point(_floor_uv(SEAT.end))+lift
	box(edge.x-SEAT.size.x,edge.y,SEAT.size.x,13,Color("814531"))
	for foot in BENCH_FEET.slice(2): dot(Vector2(_floor_uv(foot).x,edge.y+6),3,GOLD)
	panel(395,12,168,125)
	text(407,38,"Floor texture",WHITE,17)
	patch("floor",407,47,144,81)


const HALL_CENTERS = [Vector2(75,116),Vector2(214,116),Vector2(353,116),Vector2(492,116)]
const HALL_WINDOW_SIZE = Vector2(94,114)


func _hall_position(t: float, height = .48, depth = .35) -> Vector3:
	return Vector3(71.+434.*t, 224.-76.*height, 70.+90.*depth)


func _hall_light(pos: Vector3) -> Color:
	# Area lights on z=0. Integrate radiance arriving at a white diffuse coat
	# facing the windows. Each window is sampled by 24 equally sized patches.
	var irradiance = Vector3.ZERO
	var area = HALL_WINDOW_SIZE.x*HALL_WINDOW_SIZE.y/24.
	for w in HALL_CENTERS.size():
		var tint = GOLD if w<2 else ICE
		var intensity = Vector3(tint.r,tint.g,tint.b)
		for j in 6:
			for k in 4:
				var uv = Vector2((k+.5)/4.-.5,(j+.5)/6.-.5)
				var patch_center = HALL_CENTERS[w] + uv*HALL_WINDOW_SIZE
				var source = Vector3(patch_center.x,patch_center.y,0)
				var d2 = source.distance_squared_to(pos)
				irradiance += intensity * area * pos.z*pos.z/(PI*d2*d2)
	# Apply one exposure to all probes. Limit only overbright highlights.
	var rgb = irradiance*4.6+Vector3(.04,.055,.08)
	rgb /= maxf(1.,maxf(rgb.x,maxf(rgb.y,rgb.z)))
	return Color(rgb.x,rgb.y,rgb.z)


func _probe_array():
	colors.resize(8)
	if id == 8: return
	for i in 8:
		var pos = _hall_position(i/7.) if id==5 else _hall_position(i&1,(i>>1)&1,i>>2)
		samples.append(_hall_light(pos))
	stats.blended_steps = 0
	stats.stops = 0


func _blend_probes():
	if id == 5:
		# Line of samples between the two banks of windows.
		var nearest = roundi(travel*7)
		if station!=nearest:
			stats.stops += 1
			station = nearest
		colors[0] = samples[nearest] if enabled else Color("bdc6d0")
		return
	var pos = Vector3(travel,.48+.1*sin(travel*PI*3),.35)
	stats.coat_y = _hall_position(pos.x,pos.y,pos.z).y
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
	if weights.max()<.99 and is_equal_approx(weights.reduce(func(a,b): return a+b),1.):
		stats.blended_steps += 1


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
		var tint = _hall_light(_hall_position(index/7.))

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
		window(x,59,HALL_WINDOW_SIZE.x,HALL_WINDOW_SIZE.y,GOLD if i < 2 else ICE)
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
	_courier(x,253+stats.get("coat_y",187.52)-187.52,tint)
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


# DDGI in a rectangular room. Positions are in the same units as the side
# view. We need irradiance for a single wall normal (-X) and distance moments
# toward that wall (+X). Each grid point stores these directional channels.
const DOOR_X = 158.
const SOURCE_X = 32.
const BACK_X = 357.
const RAY_COUNT = 192


func _probe_frame(origin: Vector3, shutter: float) -> Vector3:
	var irradiance = 0.
	var distance_sum = 0.
	var distance_squared = 0.
	var total = 0.
	for i in RAY_COUNT:
		# Equal-area spherical Fibonacci sequence. Rotate between updates.
		var x = 1. - 2.*(i+.5)/RAY_COUNT
		var yz = Vector2.from_angle(2.39996323*i+step*.28) * sqrt(1.-x*x)
		var ray = Vector3(x,yz.x,yz.y)
		var t = ((SOURCE_X if x<0 else BACK_X)-origin.x)/x
		if x<0:
			var hit = origin + t*ray
			if hit.y<43 or hit.y>225 or hit.z< -62 or hit.z>172: continue
			var crossing = origin.y + (DOOR_X-origin.x)*ray.y/ray.x
			if crossing <= shutter: continue
			# Direct sunlight reflected by the diffuse patch behind the opening.
			# The cosine response divided by pi cancels pi in the sphere PDF.
			var incident = 1. - .28*absf(hit.y-134.)/91.
			irradiance += incident*(-x)*4./RAY_COUNT
		else:
			# First intersection in a convex box, projected into a forward lobe.
			if absf(ray.y)>.00001:
				t = minf(t, ((230. if ray.y>0. else 20.)-origin.y)/ray.y)
			if absf(ray.z)>.00001:
				t = minf(t, ((172. if ray.z>0. else -62.)-origin.z)/ray.z)
			var w = pow(x,8.)
			total += w
			distance_sum += t*w
			distance_squared += t*t*w
	return Vector3(irradiance,distance_sum/total,distance_squared/total)


func _wall_gather(y: float, z: float) -> float:
	var v = clampf((y-54.)/79.,0.,2.)
	var cell = mini(1,int(v))
	var light = 0.
	var sum = 0.
	for i in 8:
		var xi = i&1
		var yi = (i>>1)&1
		var zi = i>>2
		var probe = probes[xi+2*(cell+yi)+6*zi]
		var data = probe.data
		var weight = (.78 if xi else .22)*(z if zi else 1.-z)
		weight *= (v-cell) if yi else (1.-v+cell)
		var delta = Vector3(BACK_X,y,106.*z)-probe.origin
		# Ignore probes occluded by the room. Bound visibility from moments.
		var excess = maxf(0.,delta.length()-data.y)
		var variance = maxf(1.,data.z-data.y*data.y)
		var visible = variance/(variance+excess*excess)
		weight *= maxf(.002,visible*visible*visible)
		light += weight*data.x
		sum += weight
	return light/maxf(.00001,sum)


func _door_rays():
	if step==0:
		for z in 2:
			for y in 3:
				for x in 2:
					probes.append({"origin": Vector3(251+x*68,54+y*79,z*106), "data":Vector3.ZERO})
		stats.updates = 0
	if not enabled and step>0: return
	var shutter = 44.+181.*travel
	for probe in probes:
		var next = _probe_frame(probe.origin,shutter)
		probe.data = next if step==0 else probe.data.lerp(next,.68)
	stats.updates += 1
	# The enlarged debug dot is one of the twelve actual probes.
	level = minf(1.,probes[2].data.x*6.4)
	if step==0: stats.initial_light = level
	var img = image(32,30)
	for j in 30:
		for k in 32:
			var e = _wall_gather(38.+188.*(j+.5)/30.,(k+.5)/32.)
			img.set_pixel(k,j,Color("293d53").lerp(Color("ffd68e"),minf(.98,e*7.)))
	store("wall",img)


func _shutter():
	wash(Rect2(0,0,576,324),INK,TILE)
	window(12,43,123,181,GOLD)
	box(143,0,29,44,INK)
	box(143,44,29,181*travel,Color("628098"))
	for i in 11:
		if i*16 < 181*travel: box(143,44+i*16,29,3,INK)
	box(139,42+181*travel,37,6,RED)
	patch("wall",345,38,208,188)
	for x in [345,413,481,549]: box(x,38,4,188,Color(INK,.18))
	box(343,224,212,6,INK)
	floorboards(230)
	poly([Vector2(0,225),Vector2(145,225),Vector2(309,278),Vector2(0,300)],Color(GOLD,.64*(1.-travel)))
	for i in 6:
		var p = Vector2(probes[i].origin.x,probes[i].origin.y)
		var selected = i==2
		var amount = minf(1.,probes[i].data.x*6.4)
		if selected: glow(p,54,GOLD,amount*.54)
		dot(p,22 if selected else 8,INK)
		dot(p,17 if selected else 5,NAVY.lerp(GOLD,amount))
	text(217,184,"Probe")
	crate(404,191,73)


# Unit normal at the red wall is +X. Evaluate the desk lamp at the
# actual surfels before gathering reflected energy on the desktop (+Y).
func _surfels():
	var lamp = Vector3(86,125,46)
	var albedo = RED.srgb_to_linear()
	for a in 4:
		for b in 4:
			var src = Vector3(0,22+a*37,12+b*24)
			var incoming = lamp-src
			var cos_i = maxf(0.,incoming.normalized().x)
			var energy = 14800.*cos_i/incoming.length_squared()
			samples.append({"center":src,"outgoing":albedo*energy})
	for j in 4:
		for i in 7:
			var receiver = Vector3(34+i*48,0,12+j*21)
			var color = Color("4a627c").srgb_to_linear()
			if enabled:
				for surface in samples:
					var delta = surface.center-receiver
					var dist2 = delta.length_squared()
					# Form factor = area * cos(source) * cos(receiver) / (pi * r²).
					var form = 37.*24.*(-delta.x)*delta.y/(PI*dist2*dist2)
					color += surface.outgoing*(2.05*form)
			color.a = 1.
			colors.append(color.linear_to_srgb().clamp())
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
			dot(p,3,RED.lerp(WHITE,minf(1.,samples[4*i+j].outgoing.r*.4)))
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


# The x/y cutaway shows one layer of a 14 x 6 x 8 voxel scene. Y is down.
const VOLUME_SIZE = Vector3i(14,6,8)
const PARTITION = AABB(Vector3(5,2,0),Vector3(1,4,8))
const FACES = [Vector3i.LEFT, Vector3i.RIGHT, Vector3i.UP, Vector3i.DOWN,
	Vector3i.FORWARD, Vector3i.BACK]
var voxel_mips := []
var wave := {}


func _inject():
	if id==278:
		# SH coefficients in the equivalent Cartesian basis (1, x, y, z).
		# A clamped cosine along +X projects to (1/4, 1/2, 0, 0).
		for z in VOLUME_SIZE.z:
			for x in VOLUME_SIZE.x:
				for y in VOLUME_SIZE.y:
					var p = Vector3i(x,y,z)
					var source = 1. if x==0 and y in [1,2,3] else 0.
					wave[p] = Vector4(.25,.5,0,0)*source
					grid[p] = wave[p].x
		return
	_voxelize()
	_ball_light()


func _propagate():
	# Transport each wave once and accumulate the arriving flux. The face
	# quadrature samples the six axis directions. Each arrival projects a
	# new cosine lobe into its receiving cell for the following sweep.
	if enabled:
		var next = {}
		for p in wave:
			var coefficients = Vector4.ZERO
			for delta in FACES:
				var source = wave.get(p-delta,Vector4.ZERO)
				var d = Vector3(delta)
				var incoming = maxf(0.,source.x+Vector3(source.y,source.z,source.w).dot(d))
				coefficients += Vector4(1.,2.*d.x,2.*d.y,2.*d.z)*incoming*(.88/6.)
			next[p] = coefficients
			grid[p] += coefficients.x
		wave = next
	fresh += 1


func _window_flux(index: Vector3i) -> float:
	# Direct irradiance of a voxel face, including the partition shadow.
	var normal = Vector3.LEFT
	if index.y == 0: normal = Vector3.UP
	elif index.y == 5: normal = Vector3.DOWN
	var receiver = Vector3(index)+Vector3.ONE*.5+normal*.501
	var e = 0.
	for i in 4:
		for j in 4:
			var source = Vector3(0,i+1.5,j+2.5)
			var delta = source-receiver
			var r2 = delta.length_squared()
			if PARTITION.intersects_segment(receiver,source)!=null: continue
			e += maxf(0.,delta.dot(normal)) * maxf(0.,-delta.x) / (PI*r2*r2)
	return e


func _voxelize():
	# Radiance and opacity share each mip texel. Only occupied surfaces
	# block rays. The dark side of the one-sided partition faces the ball.
	var fine = {}
	for z in VOLUME_SIZE.z:
		for x in VOLUME_SIZE.x:
			for y in VOLUME_SIZE.y:
				var cell = Vector3i(x,y,z)
				if y!=0 and y!=5 and x!=13 and not PARTITION.has_point(Vector3(cell)+Vector3.ONE*.5):
					continue
				var flux = _window_flux(cell)
				grid[cell] = flux/(.025+flux)
				fine[cell] = Vector2(0. if x==5 and y>=2 else flux,1.)
	voxel_mips.append(fine)
	for i in 2:
		var lower = {}
		for cell in voxel_mips[i]:
			var parent = cell/2
			lower[parent] = lower.get(parent,Vector2.ZERO)+voxel_mips[i][cell]/8.
		voxel_mips.append(lower)
	stats.mip_steps = 0


func _voxel_lookup(p: Vector3, lod: int) -> Vector2:
	var q = p/float(1<<lod) - Vector3.ONE*.5
	var base = Vector3i(q.floor())
	var f = q-Vector3(base)
	var result = Vector2.ZERO
	var mip = voxel_mips[lod]
	for k in 8:
		var child = Vector3i(k&1,(k>>1)&1,k>>2)
		var weight = f.x if child.x else 1.-f.x
		weight *= f.y if child.y else 1.-f.y
		weight *= f.z if child.z else 1.-f.z
		result += mip.get(base+child,Vector2.ZERO)*weight
	return result


func _cone(origin: Vector3, direction: Vector3) -> float:
	var distance = .37
	var transmission = 1.
	var light = 0.
	while distance<14. and transmission>.02:
		var p = origin+direction*distance
		if p.x<0 or p.x>14 or p.y<0 or p.y>6 or p.z<0 or p.z>8: break
		var diameter = maxf(1.,.86*distance)
		var lod = minf(2.,log(diameter)/log(2.))
		var lower = int(lod)
		var texel = _voxel_lookup(p,lower)
		if lod>lower:
			texel = texel.lerp(_voxel_lookup(p,lower+1),lod-lower)
			stats.mip_steps += 1
		light += transmission*texel.x
		transmission *= 1.-texel.y
		distance += diameter*.72
	return light


func _ball_light():
	# Gather a normal cone and five inclined cones at each visible surface
	# sample. Reconstruct the smooth sphere independently of the voxel grid.
	var size = 72
	var img = image(size,size)
	for j in size:
		for i in size:
			var uv = (Vector2(i,j)+Vector2(.5,.5))*(2./size)-Vector2.ONE
			if uv.length_squared()>1.: continue
			var n = Vector3(uv.x,uv.y,sqrt(1.-uv.length_squared()))
			var pt = Vector3(9.5,4.,4.)+n
			var e = 0.
			if enabled:
				var axis = Vector3(-n.z,0,n.x).normalized()
				var other = n.cross(axis)
				e = _cone(pt,n)*.25
				for k in 5:
					var angle = k*TAU/5.
					var dir = .55*n+.835*(axis*cos(angle)+other*sin(angle))
					e += _cone(pt,dir.normalized())*.15
			var c = Color("455b72").lerp(NAVY,uv.y*.38+.35)
			img.set_pixel(i,j,c.lerp(Color("ffcd86"),e/(.0032+e)))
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
			glow(p,52,GOLD,.48*grid[Vector3i(x,5,4)])
		for i in 7: line(Vector2(337-i,251+i),Vector2(436+i,251+i),Color(INK,.2),9)
		patch("orb",330,139,112,112)
		panel(288,8,274,119)
		text(302,32,"Occupied cells",WHITE,17)
		for q in grid:
			if q.z!=4: continue
			var x = 301+q.x*18
			var y = 41+q.y*13
			var c = TILE.lerp(GOLD,grid[q])
			box(x,y,15,11,c)
			poly([Vector2(x,y),Vector2(x+4,y-3),Vector2(x+19,y-3),Vector2(x+15,y)],c.lightened(.23))
	else:
		for y in 6:
			for x in 14:
				var e = grid[Vector3i(x,y,4)]
				box(79+x*34,46+y*33,32,31,NAVY.lerp(GOLD,minf(1.,log(1.+2000.*e)/log(501.))))
		crate(424,206,67)
		var caption = "Start" if fresh == 0 else "Step %d" % fresh
		if fresh==0 or fresh==6 or fresh>=12: text(94,278,caption,WHITE,21)


func _mirror_lookup():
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
	stats.screen = on_screen
	stats.fallback = enabled and not on_screen and nearest.distance_to(emitter)<30.
	stats.pan = pan


func _mirror():
	var pan = stats.pan
	var lamp_x = 133.-pan
	var on_screen = stats.screen
	var fallback = stats.fallback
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


const SKY_LIGHT = Color("62afff")
const FLOOR_LIGHT = Color("ff9358")
const SH_DC = .2820947918
const SH_LINEAR = .4886025119


func _helmet():
	# Project a two-hemisphere environment into the first four real SH bases.
	# Uniform spacing in y and longitude gives equal solid angles per sample.
	var zero = Color(0,0,0,0)
	samples = [zero,zero,zero,zero]
	var solid_angle = 4.*PI/(24*32)
	for j in 24:
		var y = 2.*(j+.5)/24.-1.
		var source = SKY_LIGHT if y>0 else FLOOR_LIGHT
		for i in 32:
			var ring = Vector2.from_angle((i+.5)*TAU/32.)*sqrt(1.-y*y)
			var direction = Vector3(ring.x,y,ring.y)
			var radiance = source.srgb_to_linear()*solid_angle
			samples[0] += radiance*SH_DC
			for k in 3:
				samples[k+1] += radiance*(SH_LINEAR*direction[k])
	# Lambertian convolution divided by pi leaves the DC coefficient alone
	# and multiplies all first-order terms by two thirds.
	var img = image(220,220)
	for y in 220:
		for x in 220:
			var uv = (Vector2(x,y)-Vector2(109.5,109.5))/110.
			if uv.length_squared()>1.: continue
			var normal = Vector3(uv.x,-uv.y,sqrt(1.-uv.length_squared()))
			var rgb = samples[0]*SH_DC
			if enabled:
				for k in 3: rgb += samples[k+1]*(SH_LINEAR*normal[k]*(2./3.))
			rgb.a = 1.
			img.set_pixel(x,y,rgb.linear_to_srgb())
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
		var col = SKY_LIGHT if d.y<0 else FLOOR_LIGHT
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
	var u = clampf(theta*.1,0.,18.)
	var v = clampf(phi/45.,0.,2.)
	var i = mini(17,int(u))
	var j = mini(1,int(v))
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
			# Normal illuminance from a point source at one metre.
			var metres = d.length()/50.
			var lux = cd*(d.z/d.length())/(metres*metres)
			var e = lux/level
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
	text(399,285,"LTL 10333" if enabled else "Uniform",MINT,19)
	text(399,310,"%.0f cd peak" % (_cd(140,90) if enabled else level),WHITE,17)


const PORTAL = Rect2(.04,.15,.2,.32)
const RAYS_PER_PIXEL = 24


func _window_rays():
	# Two parallel planes 0.767 units apart. Sample either the whole wall or
	# only its rectangular aperture. The inverse area density corrects both
	# estimators for their different probabilities of reaching the sky.
	var domain = PORTAL if enabled else Rect2(0,0,1,1)
	var inv_pdf = domain.get_area()
	var img = image(144,64)
	var total = 0.
	var corner_sum = 0.
	var corner_squared = 0.
	stats.sky_rays = 0
	for y in 64:
		for x in 144:
			var receiver = Vector3((x+.5)/144.,(y+.5)/64.,.767)
			var radiance = 0.
			for i in RAYS_PER_PIXEL:
				var p = domain.position+Vector2(rng.randf(),rng.randf())*domain.size
				if not PORTAL.has_point(p): continue
				var ray = receiver-Vector3(p.x,p.y,0.)
				var r2 = ray.length_squared()
				var geometry = ray.z*ray.z/(r2*r2)
				radiance += geometry*inv_pdf/PI
				stats.sky_rays += 1
			var e = radiance*16./RAYS_PER_PIXEL
			total += e
			if x>=128 and y>=48:
				corner_sum += e
				corner_squared += e*e
			img.set_pixel(x,y,Color("112335").lerp(Color("e9ce90"),clampf(e,0.,1.)))
	stats.mean = total/(144*64)
	stats.corner_variance = corner_squared/256.-pow(corner_sum/256.,2.)
	store("indoor",img)


func _corner():
	patch("indoor",0,0,576,256)
	floorboards(256,Color("4b4d4a"))
	window(PORTAL.position.x*576,PORTAL.position.y*256,
		PORTAL.size.x*576,PORTAL.size.y*256,Color("ffda87"))
	box(0,248,576,8,Color(INK,.55))
	crate(102,203,78)
	crate(32,220,67)
	panel(334,267,225,44)
	text(352,296,"24 rays per pixel",WHITE,20)


var proposals := RandomNumberGenerator.new()


func _rig():
	if id==37:
		# A reproducible sequence where the marked pair exchanges the on bulb.
		proposals.seed = 303
		stats.temporal = 0
		stats.spatial = 0
		stats.transfers = 0
		stats.dropped = 0
		stats.max_history = 0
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
	cost = 0
	var img = image(144,60)
	for tx in 8:
		for ty in 4:
			var area = Rect2(tx*72,ty*60,72,60)
			var ids = _nearby(area)
			if tx==3 and ty==1: samples = ids
			cost += ids.size()*18*15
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
				cost += chosen.size()
				# Common exposure before quantization preserves sample differences.
				c = NAVY+(c-NAVY)*.46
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


# One reservoir per coarse shading pixel. A light candidate has proposal
# probability 1/8. Subsequent resampling uses the source's normalization
# W = sum / (count * target) with the target evaluated at the destination.
func _merge(target: Dictionary, source: Dictionary, p: Vector2, origin: String):
	if source.target <= 0.: return
	var importance = _importance(source.light,p)
	if importance <= 0.:
		stats.dropped += 1
		return
	var m = mini(8,source.count) if origin=="history" else source.count
	var multiplier = source.sum/(source.count*source.target)
	var weight = importance * multiplier * m
	target.count += m
	target.sum += weight
	if rng.randf()*target.sum < weight:
		target.light = source.light
		target.target = importance
		target.origin = origin
		if origin=="history": stats.temporal += 1
		else: stats.spatial += 1


func _block_center(index: int) -> Vector2:
	return Vector2(32+64*(index%9),84+35*(index/9))


func _reservoirs():
	level = 1. if (step/15)%6 in [1,2,3] else 0.
	var temporal = []
	for i in 45:
		var p = _block_center(i)
		# Use a separate generator for proposals so both sides see the exact
		# same candidate stream regardless of how many merges succeed.
		var light = proposals.randi_range(0,7)
		var value = _importance(light,p)
		var candidate = {"light":light, "sum":value*8., "target":value,
			"count":1, "origin":"fresh", "proposal":light}
		if enabled and grid.has(i):
			_merge(candidate,grid[i],p,"history")
		temporal.append(candidate)
	# Ping-pong buffers prevent spatial reuse from cascading down a row.
	grid.clear()
	for i in 45:
		var result = temporal[i].duplicate()
		if enabled and i%9>0:
			_merge(result,temporal[i-1],_block_center(i),"neighbor")
		var norm = result.sum/(result.count*result.target) if result.target>0 else 0.
		result.estimate = result.target*norm
		grid[i] = result
		stats.max_history = maxi(stats.max_history,result.count)
	if _marked_transfer(): stats.transfers += 1


func _marked_transfer() -> bool:
	return enabled and level>0 and grid[21].light==3 and grid[22].light==3 and grid[22].origin=="neighbor"


func _reuse():
	box(0,0,576,55,INK)
	for i in bulbs.size():
		var c = GOLD if i==3 else ICE
		if i == 3 and level == 0: c = TILE
		glow(bulbs[i],29,c,.6)
		dot(bulbs[i],12,c)
	for i in grid:
		var r = grid[i]
		var e = r.estimate/(2.8+r.estimate)
		var c = GOLD if r.light==3 else ICE
		box(2+64*(i%9),68+35*(i/9),60,32,NAVY.lerp(c,e))
	var p = Vector2(224,154)
	var q = Vector2(288,154)
	outline(194,138,60,32,WHITE,2)
	outline(258,138,60,32,WHITE,2)
	if _marked_transfer():
		line(p,q,INK,6)
		line(p,q,MINT,3)
		poly([q,q-Vector2(11,7),q-Vector2(11,-7)],MINT)
	var state = "Bulb on" if level else "Bulb off"
	var status = "Fresh choices"
	if enabled:
		if level:
			status = "Bulb reused" if _marked_transfer() else "Neighbor checked"
		else:
			status = "Dark sample dropped" if stats.dropped>0 else "Waiting for light"
	text(23,289,state,GOLD if level else WHITE,22)
	text(206,289,status,MINT if enabled else WHITE,21)


func _meter_values():
	# Uniform emission inside a 60 degree full cone, normal-incidence meter.
	var lumens = 800.
	var cone = deg_to_rad(60.)
	var cd = lumens/(TAU*(1.-cos(cone*.5)))
	var range_m = 1.+travel
	var value = cd/(range_m*range_m) if enabled else 1.-travel*.35
	return [cone,cd,range_m,value]


func _meter():
	var values = _meter_values()
	var cone = values[0]
	var cd = values[1]
	var range_m = values[2]
	var value = values[3]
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
# Orthographic receiver at depth 1. The side-view boot is built from planar
# facets at different depths. Project its very same outline into light space.
const SHADOW_OFFSET = Vector2(84,108)
const RECEIVER_DEPTH = 1.
const PAGE_WIDTH = 128
var boot_faces := []
var light_triangles := []


func _boot_face(points, color: Color, depth: float):
	var vertices = PackedVector2Array(points)
	boot_faces.append({"points":vertices,"color":color,"depth":depth})
	var indices = Geometry2D.triangulate_polygon(vertices)
	for i in range(0,indices.size(),3):
		var projection = SHADOW_OFFSET*(RECEIVER_DEPTH-depth)
		var a = vertices[indices[i]] + projection
		var b = vertices[indices[i+1]] + projection
		var c = vertices[indices[i+2]] + projection
		var bounds = Rect2(a,Vector2.ZERO).expand(b).expand(c)
		light_triangles.append({"a":a,"b":b,"c":c,"depth":depth,"bounds":bounds})


func _boot_rect(r: Rect2, color: Color, depth: float):
	var a = r.position
	var b = r.end
	_boot_face([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)],color,depth)


func _boot_geometry():
	_boot_rect(Rect2(71,0,109,111),TILE,.64)
	_boot_face([Vector2(58,75),Vector2(183,75),Vector2(195,110),Vector2(256,122),
		Vector2(283,142),Vector2(283,173),Vector2(56,173)],Color("8d452a"),.42)
	_boot_rect(Rect2(57,57,131,24),Color("443034"),.36)
	_boot_rect(Rect2(50,151,240,24),INK,.25)
	for k in range(58,280,24):
		_boot_rect(Rect2(k,174,15,9),INK,.25)


func _new_page(origin: Vector2, size: Vector2i, pitch: float) -> Image:
	var page = image(size.x,size.y)
	page.fill(Color.WHITE)
	var bounds = Rect2(origin,Vector2(size)*pitch)
	# Bin projected triangles to a requested page, rasterize in page-local
	# space and resolve overlapping surfaces with the nearest light depth.
	for tri in light_triangles:
		if not tri.bounds.intersects(bounds): continue
		var clipped = tri.bounds.intersection(bounds)
		var lo = Vector2i((clipped.position-origin)/pitch)
		var hi = Vector2i(((clipped.end-origin)/pitch).ceil())
		for y in range(lo.y,hi.y):
			for x in range(lo.x,hi.x):
				var p = origin+Vector2(x+.5,y+.5)*pitch
				if not Geometry2D.point_is_inside_triangle(p,tri.a,tri.b,tri.c): continue
				if tri.depth < page.get_pixel(x,y).r:
					page.set_pixel(x,y,Color(tri.depth,tri.depth,tri.depth))
	return page


func _pages():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_boot_geometry()
	if not enabled:
		cache[0] = _new_page(Vector2.ZERO,Vector2i(48,40),16.)
		store(0,cache[0])
	var img = image(192,162)
	for j in 162:
		for i in 192:
			var p = Vector2(i*2+1,j*2+1)
			var key = Vector2i(p/PAGE_WIDTH) if enabled else 0
			var uv = Vector2i(p/16.)
			if enabled:
				if not cache.has(key):
					cache[key] = _new_page(Vector2(key)*PAGE_WIDTH,Vector2i(64,64),2.)
					store(key,cache[key])
				uv = Vector2i(p*.5)%64
			var depth = cache[key].get_pixelv(uv).r
			var blocked = depth < RECEIVER_DEPTH-.001
			img.set_pixel(i,j,Color("273747") if blocked else Color("cfae81"))
	store("ground",img)


func _boot():
	patch("ground",0,0,384,324)
	for y in [32,131,286]: box(0,y,384,3,Color(INK,.17))
	for facet in boot_faces: poly(facet.points,facet.color)
	box(71,45,109,9,NAVY)
	poly([Vector2(169,114),Vector2(256,122),Vector2(281,143),Vector2(235,150),Vector2(177,138)],Color("d37b38"))
	box(50,149,240,6,GOLD)
	for i in 3:
		line(Vector2(149+i*7,89+13*i),Vector2(183+i*6,86+13*i),WHITE,4)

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


# Build a float depth map in the light's orthographic view. Both occluders
# are in front of the receiver, with very different depths at their seam.
const SHADOW_TEST_DEPTH = .72


func _blocker_depth(i: int, j: int) -> float:
	var q = (Vector2(i,j)-Vector2(48,36)).rotated(-.25)
	if absf(q.x)>=32 or absf(q.y)>=21: return 1.
	return .08 if q.x<0 else .69


func _moments():
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var first = image(96,72)
	var second = image(96,72)
	var shadow = image(96,72)
	var depth = Image.create_empty(96,72,false,Image.FORMAT_RF)
	# Two summed-area tables share one vector. The extra row and column are
	# zeros so the same four-corner box sum works along the edges.
	var sums = PackedVector2Array()
	sums.resize(97*73)
	for j in 72:
		var row = Vector2.ZERO
		for i in 96:
			var z = _blocker_depth(i,j)
			depth.set_pixel(i,j,Color(z,0.,0.))
			row += Vector2(z,z*z)
			sums[(j+1)*97+i+1] = sums[j*97+i+1]+row
	stats.partial = 0
	for j in 72:
		for i in 96:
			var visibility = 1. if depth.get_pixel(i,j).r > SHADOW_TEST_DEPTH else 0.
			if enabled:
				var left = maxi(0,i-4)
				var right = mini(96,i+5)
				var top = maxi(0,j-4)
				var bottom = mini(72,j+5)
				var pair = sums[bottom*97+right]-sums[top*97+right]
				pair -= sums[bottom*97+left]-sums[top*97+left]
				pair /= float((bottom-top)*(right-left))
				var variance = maxf(0.,pair.y-pair.x*pair.x)
				var offset = SHADOW_TEST_DEPTH-pair.x
				visibility = 1. if offset<=0. else variance/(variance+offset*offset)
				if visibility>.05 and visibility<.95: stats.partial += 1
				first.set_pixel(i,j,Color(pair.x,pair.x,pair.x))
				second.set_pixel(i,j,Color(pair.y,pair.y,pair.y))
			shadow.set_pixel(i,j,NAVY.lerp(Color("e9c688"),visibility))
	store("mask",shadow)
	if enabled:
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


# Compare the actual output texture to a separate full-list light sum.
# Tiled culling must be lossless. Monte Carlo estimates can be noisy but
# should agree on mean energy with the exact solution for this seeded run.
func _verify_light_texture() -> bool:
	var img: Image = fields.lit
	var width = img.get_width()
	var height = img.get_height()
	var reference = Vector3.ZERO
	var result = Vector3.ZERO
	var error = 0.
	for y in height:
		for x in width:
			var p = Vector2(x*4+2,y*4+2+(47 if id==36 else 0))
			var c = NAVY
			for i in bulbs.size():
				c += _floor_sample(p,i)*(.46 if id==36 else 1.)
			c = c.clamp()
			var actual = img.get_pixel(x,y)
			var src = Vector3(c.r,c.g,c.b)
			var dst = Vector3(actual.r,actual.g,actual.b)
			var diff = (src-dst).abs()
			if (id==35 or not enabled) and diff[diff.max_axis_index()]>.004: return false
			error += diff.length()
			reference += src
			result += dst
	var count = width*height
	if id==35:
		return samples.size()==(8 if enabled else 18) and ((cost<count*18)==enabled)
	if cost != count*(4 if enabled else 12): return false
	return result.distance_to(reference)/count<.012 and ((error/count>.025)==enabled)


func _verify_footprint() -> bool:
	var ground: Image = fields.ground
	var transitions = 0
	var prev = false
	for x in ground.get_width():
		# This receiver row spans the projected tread blocks and their gaps.
		var shadow = ground.get_pixel(x,129).r<.3
		if shadow != prev: transitions += 1
		prev = shadow
	if not enabled:
		return cache.size()==1 and cache[0].get_size()==Vector2i(48,40) and transitions<16
	if cache.size()!=9 or transitions<18: return false
	for y in 3:
		for x in 3:
			if not cache.has(Vector2i(x,y)): return false
	# All ten projected treads must have depth and an unshadowed gap after them.
	for x in range(58,280,24):
		var pos = Vector2(x+7,178)+SHADOW_OFFSET*.75
		if ground.get_pixelv(Vector2i(pos/2.)).r>.3: return false
		if ground.get_pixelv(Vector2i((pos+Vector2(13,0))/2.)).r<.7: return false
	return true


func _verify_variance() -> bool:
	var mask: Image = fields.mask
	if mask.get_pixel(2,2).r < .9 or mask.get_pixel(28,36).r>.1: return false
	if not enabled: return mask.get_pixel(48,36).r<.1 and stats.partial==0
	# Recompute the two means without summed-area tables at the seam.
	var a = 0.
	var b = 0.
	for y in range(32,41):
		for x in range(44,53):
			var depth = _blocker_depth(x,y)
			a += depth/81.
			b += depth*depth/81.
	if absf(fields.m1.get_pixel(48,36).r-a)>.005: return false
	if absf(fields.m2.get_pixel(48,36).r-b)>.005: return false
	var variance = b-a*a
	var bound = variance/(variance+pow(SHADOW_TEST_DEPTH-a,2))
	var expected = NAVY.lerp(Color("e9c688"),bound)
	return absf(mask.get_pixel(48,36).r-expected.r)<.005 and bound>.30 and stats.partial>500


func verify_implementation() -> bool:
	# Called at the last automatic simulation tick. Check numerical results
	# before any drawing, without requiring a renderer or GPU readback.
	match id:
		3:
			var bright = fields.bake.get_pixel(19,7).r
			var far = fields.bake.get_pixel(68,7).r
			return stats.lit_patches==312 and stats.bake_passes==int(enabled) and ((bright-far>.55)==enabled)
		4:
			for p in BENCH_FEET:
				if (fields.floor.get_pixelv(Vector2i(_floor_uv(p)/4.)).r<.3)!=enabled: return false
			if fields.floor.get_pixel(140,78).r<.8: return false
			return stats.penumbra>500 and stats.occluded>1000 if enabled else stats.occluded==0
		5:
			if stats.stops!=8 or samples[0].r<samples[0].b or samples[7].r>samples[7].b: return false
			return colors[0].is_equal_approx(samples[7] if enabled else Color("bdc6d0"))
		6:
			# The final position lies on the blue face of the probe cell.
			var expected = samples[1]
			if enabled:
				var front = samples[1].lerp(samples[3],.48)
				var rear = samples[5].lerp(samples[7],.48)
				expected = front.lerp(rear,.35)
			return colors[0].is_equal_approx(expected) and ((stats.blended_steps>100)==enabled)
		7:
			if probes.size()!=12 or stats.initial_light<.5: return false
			for p in probes:
				if p.data.y<=0 or p.data.z+.01<p.data.y*p.data.y: return false
			var wall = fields.wall.get_pixel(16,15).r
			if enabled: return stats.updates==step+1 and level<.02 and wall<.2
			return stats.updates==1 and level>.6 and wall>.6
		8:
			if fresh+hits!=15 or cache.size()!=(8 if enabled else 0): return false
			for i in 8:
				if not colors[i].is_equal_approx(_hall_light(_hall_position(i/7.))): return false
			return hits==(7 if enabled else 0)
		9:
			if samples.size()!=16 or colors.size()!=28: return false
			if samples[0].outgoing.is_equal_approx(samples[11].outgoing): return false
			var drop = fields.desk.get_pixel(0,1).r-fields.desk.get_pixel(6,1).r
			return drop>.3 if enabled else absf(drop)<.001
		10:
			if voxel_mips.size()!=3 or _window_flux(Vector3i(9,5,4))>0: return false
			if grid[Vector3i(9,5,4)]>0: return false
			var top = grid[Vector3i(9,0,4)]
			var center = fields.orb.get_pixel(36,36).r
			if enabled: return stats.mip_steps>0 and top>.05 and center>.3
			return stats.mip_steps==0 and top>.05 and center<.25
		12:
			# Only a software illustration of the fallback decision.
			return not stats.screen and stats.fallback==enabled and stats.pan>133
		18:
			if absf(samples[1].r)>.001 or absf(samples[3].b)>.001: return false
			if samples[2].r>=0 or samples[2].b<=0: return false
			var top = fields.helmet.get_pixel(110,5)
			var low = fields.helmet.get_pixel(110,214)
			return (top.b>low.b+.45 and low.r>top.r+.45) if enabled else top==low
		25:
			var center = fields.lamp.get_pixel(96,81).r
			if level<600 or level>630: return false
			if enabled:
				return _cd(140,90)==1609 and _cd(90,45)==1 and center<.1 and fields.lamp.get_pixel(96,38).r>.7
			return _cd(90,45)==_cd(140,90) and center>.99
		33:
			if absf(stats.mean-.275)>.006: return false
			if enabled: return stats.sky_rays==144*64*24 and stats.corner_variance<.0003
			return stats.sky_rays<16000 and stats.sky_rays>12000 and stats.corner_variance>.002
		35,36: return _verify_light_texture()
		37:
			if grid.size()!=45 or level!=0.: return false
			for i in grid:
				if grid[i].light==3 and grid[i].estimate!=0.: return false
				if grid[i].target!=_importance(grid[i].light,_block_center(i)): return false
			if not enabled: return stats.max_history==1 and stats.temporal==0 and stats.spatial==0
			return stats.transfers==3 and stats.temporal>0 and stats.dropped>0 and stats.max_history<=18
		38:
			# Match the two software shadow tests per receiver on both sides.
			return cost==2*96*36 and fields.lit.get_size()==Vector2i(96,36)
		40:
			var values = _meter_values()
			return absf(values[3]-(237.59 if enabled else .65))<.02
		46: return _verify_footprint()
		278:
			if fresh!=12 or grid.size()!=14*6*8: return false
			var near = grid[Vector3i(1,2,4)]
			var far = grid[Vector3i(8,2,4)]
			if grid[Vector3i(13,2,4)]!=0.: return false
			if enabled: return near>far and far>0 and grid[Vector3i(12,2,4)]>0
			return near==0 and far==0
		280:
			return fresh==(31 if enabled else 121) and shadow_history.count(true)==(90 if enabled else 0)
		281: return _verify_variance()
	return false
