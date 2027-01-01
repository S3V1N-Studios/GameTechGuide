extends Node2D
## Small software renderers and resident sets for the speed chapter.
## Every changing counter comes from the local example, never elapsed GPU time.
const NAVY = Color("122539")
const INK = Color("0c1b2d")
const SLATE = Color("294661")
const PALE = Color("b9d9ea")
const WHITE = Color("fff9e8")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const RED = Color("fc795c")
const SKY = Color("72c6df")
const GRASS = Color("548558")
const BARK = Color("85442e")
const GREEN = Color("146451")
const TILES = ["Pines", "Copper", "Frost"]
var id: int
var enabled: bool
var frame := 0
var t := 0.0
var images := []
var atlas := []
var dynamic_texture: ImageTexture
var faces := []
var source: Image
var payload := PackedByteArray()
var target := []
var history := []
var request := -1
var arrival := -1
var finished_at := -1
var walk := 0
var stalled := 0
var longest := 0
var packed_rows := []
var decoded := PackedByteArray()
var imported := {}
var detail := {}
var level_maps := []
var previous := {}
var resident := {}
var font: Font


func build(n, side, vp):
	id = n
	enabled = side
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	font = ThemeDB.fallback_font
	if id==160 and not enabled:
		for j in 3:
			visit(j)
	elif id in [146,147,206]:
		tree_mesh(false)
		if id == 147:
			for i in 8:
				atlas.append(bake(i*PI/4))
				images.append(ImageTexture.create_from_image(atlas.back()))
		else:
			source = bake(0)
			images.append(ImageTexture.create_from_image(source))
			if id == 206:
				tree_mesh(true)
				images.append(bake(0))
	elif id == 158:
		depth_levels()
	elif id in [161,162,164,263,332]:
		prepare_maps()
	elif id in [327,328,329,545]:
		pack_level()
	elif id == 331:
		sign_asset()
	elif id in [233,247,248]:
		fragments()
	elif id in [330,333]:
		cook()


func tick(f, keys, manual):
	frame = clampi(frame + keys.x * 2,0,180) if manual else f
	t = clampf(frame/150.0,0,1)
	if id in [327,328,545]:
		frame = f
		load_step(f, keys.x if manual else 1)
	elif id in [160,234]:
		visit(int(t*2.99))
	elif id == 544:
		partition()
	queue_redraw()


func _draw():
	box(0,0,576,324,NAVY)
	match id:
		140,141: clusters()
		145: woods()
		146,147,206: tree_view()
		157: chairs()
		158: hierarchy()
		160,234: route()
		161,162: pages()
		164: props()
		233,247,248: shade_view()
		263,332: texture_view()
		327,328,545: loading()
		329: unpack()
		330,333: mesh_view()
		331: sign_view()
		334: vertex_order()
		340: origin()
		341: portals()
		544: partition_view()


func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)


func edge(x,y,w,h,c,width=2):
	draw_rect(Rect2(x,y,w,h),c,false,width)


func line(x,y,u,v,c,width=2):
	draw_line(Vector2(x,y),Vector2(u,v),c,width,true)


func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,c,true,-1,true)


func say(x,y,s,size=18,c=WHITE):
	draw_string(font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)


func poly(coords,c):
	draw_colored_polygon(PackedVector2Array(coords),c)


func pic(tex,x,y,w,h,alpha=1.0):
	draw_texture_rect(tex,Rect2(x,y,w,h),false,Color(1,1,1,alpha))


func bar(x,y,w,h,fraction,c):
	box(x,y,w,h,SLATE)
	box(x,y,round(w*clampf(fraction,0,1)),h,c)


func accent():
	return MINT if enabled else GOLD


func pine(x,y,s,c=GREEN):
	box(x-s*.08,y-s*.48,s*.16,s*.51,BARK)
	for k in 3:
		var r = (.39-.062*k)*s
		var b = y-s*(.17+.23*k)
		poly([Vector2(x-r,b),Vector2(x,b-s*.45),Vector2(x+r,b)],c.lightened(k*.064))
		poly([Vector2(x,b),Vector2(x,b-s*.45),Vector2(x+r,b)],c.darkened(.18))


func sky(h,offset=0.0):
	box(0,0,576,h,SKY)
	dot(474,47,29,Color("ffe09d"))
	for i in 6:
		var x = fposmod(i*143.0-offset*.17,760)-85
		var y = 21+(i%3)*22
		box(x,y,68,10,WHITE)
		dot(x+18,y,10,WHITE)
		dot(x+36,y,15,WHITE)
	for k in 2:
		for i in 7:
			var x = fposmod(i*136.0-offset*(.33+k*.28),952)-156
			var y = h*(.24+.26*k+.07*(i%3))
			poly([Vector2(x-125,h),Vector2(x,y),Vector2(x+136,h)],Color("5696a9") if not k else Color("387780"))
			if not k:
				poly([Vector2(x-25,lerpf(y,h,.2)),Vector2(x,y),Vector2(x+27,lerpf(y,h,.2)),Vector2(x+3,lerpf(y,h,.15))],PALE)
	box(0,h-20,576,20,GRASS)


func runner(x,y,phase):
	# Courier with a swinging stride and trailing scarf.
	for j in [-1,1]:
		var d = 8*sin(phase)*j
		line(x,y-13,x+d,y-2,INK,6)
		box(x+d-3,y-4,10,5,INK)
	box(x-10,y-29,19,18,Color("d63d33"))
	box(x-14,y-30,26,5,GREEN)
	box(x-33,y-27+sin(phase)*3,22,5,MINT)
	dot(x,y-39,14,GOLD)
	box(x-15,y-43,32,4,Color("ffe18d"))
	box(x-1,y-39,15,9,INK)
	dot(x+9,y-35,2,MINT)


# Two triangles per grid square on the surface of a turned stone idol.
func corner(a,y,r):
	var radius = (.63+.08*cos(PI*4*y)+.12*cos(PI*2*y)) if id==140 else (.86-.43*abs(y))
	return Vector2(164+sin(a)*r*radius,151+y*r)


func clusters():
	var zoom = id==140
	var r = lerpf(57,145,t) if zoom else 127.0
	var spin = .04+t*(.51 if zoom else PI*1.45)
	var nx = 16 if zoom else 12
	var ny = 8 if zoom else 5
	var fine = 4 if zoom else 2
	var step = TAU/nx
	var submitted = 0
	var total = 0
	var debug = 208.0/nx
	# The backing mesh here is procedural. The dictionary holds the selected patches.
	var live = {}
	for i in nx:
		var a = (i-nx/2)*step + spin
		var facing = cos(a+step*.5)
		for j in ny:
			var y = -1.0+2.0*j/ny
			var active = facing>0
			var div = fine
			if enabled and zoom:
				var span = r*step*facing*(.77+.09*cos(y*4*PI))
				div = 4 if span>24 else (2 if span>12 else 1)
			var sent = active or not enabled
			var hue = Color.from_hsv(fposmod(.10+i*.045+j*.07,.91),.62,.93)
			if zoom:
				hue = [SLATE,Color("6199c6"),GOLD,WHITE,MINT][div]
			box(344+i*debug,79+j*debug,debug-1,debug-1,hue if sent else SLATE)
			if not sent:
				continue
			submitted += 1
			var key = Vector3i(i,j,div)
			if not resident.has(key):
				var patch = []
				for iy in div:
					for ix in div:
						var p = Vector2(ix,iy)/div
						var d = 1.0/div
						patch.append([p,p+Vector2(d,0),p+Vector2(d,d),p+Vector2(0,d)])
				resident[key] = patch
			live[key] = resident[key]
			total += live[key].size()*2
			if not active:
				continue
			for quad in live[key]:
				var pts = PackedVector2Array()
				for p in quad:
					pts.append(corner(a+step*p.x,y+p.y*2.0/ny,r))
				var shade = hue.darkened(.12+.35*(1-facing))
				if zoom:
					shade = Color("e3a755").darkened(.06+.4*(1-facing)+.14*abs(sin(y*7)))
				poly([pts[0],pts[1],pts[2]],shade)
				poly([pts[2],pts[3],pts[0]],shade.lightened(.075))
				if zoom:
					draw_polyline(pts,Color("362e3560"),.75)
			var corners = PackedVector2Array([corner(a,y,r),corner(a+step,y,r),corner(a+step,y+2.0/ny,r),corner(a,y+2.0/ny,r),corner(a,y,r)])
			draw_polyline(corners,hue if zoom else INK,1.6)
	resident = live
	if zoom:
		for j in [-1,1]:
			dot(164+j*r*.34,151-r*.2,r*.133,BARK)
			dot(164+j*r*.34,151-r*.2,r*.085,INK)
			dot(164+j*r*.34,151-r*.2,r*.042,MINT)
		poly([Vector2(164-r*.13,151),Vector2(164+r*.13,151),Vector2(164,151+r*.24)],INK)
	say(344,36,"Resident patches" if zoom else "Submitted groups",20)
	say(344,62,"%d of %d" % [submitted,nx*ny],18,accent())
	say(344,219,"%d triangles" % total,21,accent())
	if zoom:
		for i in 3:
			box(345,239+i*24,13,13,[Color("6199c6"),GOLD,MINT][i])
			say(368,252+i*24,["Coarse","Medium","Fine"][i],16)
	else:
		say(344,255,"Dark = skipped",17,PALE)
		say(344,285,"8 triangles per group",16,PALE)


func woods():
	var x0 = round(105+55*t)
	sky(211,150*t)
	var kept = 0
	for layer in 2:
		for g in 7:
			var hidden = layer==0 and g*82+10>x0 and g*82+74<x0+323
			var skip = hidden and enabled
			if not skip:
				kept += 1
				for k in 3:
					pine(g*82+23+k*18,148+layer*56-k%2*7,42+3*k,Color("225d51") if layer else Color("447765"))
			box(17+g*47,235+layer*31,44,28,SLATE if skip else Color("266655"))
			for j in 3:
				dot(26+g*47+13*j,249+layer*31+sin(j*3.9)*5,5,SLATE if skip else MINT)
		if not layer:
			poly([Vector2(x0-51,186),Vector2(x0,89),Vector2(x0+200,70),Vector2(x0+323,89),Vector2(x0+365,186)],Color("946852"))
			poly([Vector2(x0,89),Vector2(x0+201,70),Vector2(x0+323,89),Vector2(x0+166,120)],Color("db9d63"))
			poly([Vector2(x0+166,120),Vector2(x0+323,89),Vector2(x0+365,186)],BARK)
	box(17+x0*.57,261,184,6,GOLD)
	say(17,317,"Overhead    •    dark groups skipped",16,PALE)
	say(375,257,"%d / 14" % kept,23,accent())
	say(375,285,"groups sent",18)


# A projected triangle mesh and CPU-baked RGBA views of that very mesh.
func crown(p,size3,c,n):
	for j in 4:
		for k in n:
			var pts = []
			for uv in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var a = TAU*(k+uv.x)/n
				var b = PI*((j+uv.y)/4.0-.5)
				pts.append(p+size3*Vector3(sin(a)*cos(b),sin(b),cos(a)*cos(b)))
			var tint = c.darkened(.095*j+.06*sin(k))
			if j!=0:
				faces.append([pts[0],pts[1],pts[2],tint])
			if j!=3:
				faces.append([pts[2],pts[3],pts[0],tint.lightened(.035)])


func tree_mesh(simple):
	faces = []
	crown(Vector3(0,41,0),Vector3(9,57,9),Color("a75830"),6)
	if simple:
		crown(Vector3(-5,-22,0),Vector3(71,64,61),Color("4a9945"),5)
		return
	for p in [Vector3(-27,9,0),Vector3(17,-5,23),Vector3(39,24,-8)]:
		for j in 6:
			var a = TAU*j/6
			var b = a+TAU/6
			var u = Vector3(cos(a)*7,47,sin(a)*7)
			var v = Vector3(cos(b)*7,47,sin(b)*7)
			faces.append([u,v,p*1.6-Vector3(0,27,0),BARK])
	for p in [Vector3(-50,-12,0),Vector3(50,-4,-4),Vector3(26,-21,32),Vector3(2,-49,-15),Vector3(-25,-59,9),Vector3(-7,-35,50)]:
		var c = Color("83c253") if p.y< -30 else (Color("f4ae35") if p.x>40 else Color("42a65c"))
		crown(p,Vector3(36,35,37),c,9)


func project_tree(a):
	var triangles = []
	for face in faces:
		var pts = PackedVector2Array()
		var z = 0.0
		for i in 3:
			var p = face[i].rotated(Vector3.UP,a)
			pts.append(Vector2(100+p.x,100+p.y))
			z += p.z
		var area = (pts[1]-pts[0]).cross(pts[2]-pts[0])
		if absf(area)>.01:
			triangles.append([z,pts,face[3]])
	triangles.sort_custom(func(a1,b1): return a1[0]<b1[0])
	return triangles


func bake(a):
	var im = Image.create_empty(200,200,false,Image.FORMAT_RGBA8)
	im.fill(Color.TRANSPARENT)
	for tri in project_tree(a):
		var p = tri[1]
		for y in range(ceili(min(p[0].y,p[1].y,p[2].y)),ceili(max(p[0].y,p[1].y,p[2].y))):
			var left = 200.0
			var right = 0.0
			for i in 3:
				var u = p[i]
				var v = p[(i+1)%3]
				if (u.y<=y)!=(v.y<=y):
					var x = lerp(u.x,v.x,(y-u.y)/(v.y-u.y))
					left = minf(left,x)
					right = maxf(right,x)
			if left<=right:
				im.fill_rect(Rect2i(floori(left),y,ceili(right)-floori(left),1),tri[2])
	return im


func upload_frame(im):
	# Canvas commands retain the RID. Keep its texture alive through submission.
	if dynamic_texture == null:
		dynamic_texture = ImageTexture.create_from_image(im)
	else:
		dynamic_texture.update(im)
	return dynamic_texture


func blended_view(a,b,w):
	var result = a.duplicate()
	for y in 200:
		for x in 200:
			var ca = a.get_pixel(x,y)
			var cb = b.get_pixel(x,y)
			if ca.a == cb.a:
				if ca.a>0:
					result.set_pixel(x,y,ca.lerp(cb,w))
			else:
				var color = ca if ca.a>0 else cb
				color.a = lerpf(ca.a,cb.a,w)
				result.set_pixel(x,y,color)
	return upload_frame(result)


func tree_view():
	sky(224,155*t)
	for j in 5:
		pine(25+112*j,219,49,Color("316956"))
	box(0,220,576,13,Color("709044"))
	var p = 188
	var u = clampf((frame-25)/80.0,0,1)
	if id==147:
		p = 154
		# The eight equatorial samples on an octahedral map form a diamond.
		var a = TAU*t+.65*sin(TAU*t)
		var hemi = Vector2(sin(a),cos(a))
		var uv = hemi/(absf(hemi.x)+absf(hemi.y))
		var sector = floori(a*4/PI)%8
		var current = sector if enabled else 0
		var next = (sector+1)%8 if enabled else 0
		# Interpolate along the diamond edge from one sample to its neighbor.
		var weight = absf(uv.x)*2 if sector in [0,3,4,7] else absf(uv.y)*2
		if sector%2:
			weight = 1.0-weight
		weight = clampf(weight,0,1)
		var tree = blended_view(atlas[current],atlas[next],weight) if enabled else images[0]
		pic(tree,p-100,22,200,200)
		box(318,4,250,224,NAVY)
		for k in 8:
			var v = Vector2(sin(k*PI/4),cos(k*PI/4))
			v = v/(absf(v.x)+absf(v.y))
			var x = 443+v.x*94
			var y = 116-v.y*84
			box(x-23,y-21,46,42,SLATE)
			pic(images[k],x-20,y-20,40,40)
			if k==current or k==next:
				edge(x-23,y-21,46,42,accent() if k==current else PALE,3)
		dot(443,116,24,INK)
		line(443,116,443+hemi.x*23,116-hemi.y*23,WHITE,4)
		say(20,267,"Orbit  %d°" % roundi(rad_to_deg(a)),23)
		say(322,267,("Blend  %d → %d" % [current+1,next+1]) if enabled else "Fixed tile  1",20,accent())
		say(20,302,"Follow the gold branch around the tree.",18,PALE)
	elif id==146:
		if enabled:
			pic(images[0],p-100,24,200,200)
		else:
			for tri in project_tree(0):
				poly(Transform2D(0,Vector2(p-100,24))*tri[1],tri[2])
		box(349,20,206,177,NAVY)
		say(366,48,"Top view",18)
		if enabled:
			line(379,97,525,97,MINT,5)
		else:
			for face in faces:
				var a = face[0]
				var b = face[1]
				line(451+.81*a.x,97+.58*a.z,451+.81*b.x,97+.58*b.z,GOLD,1)
		line(385,105,452,174,PALE)
		line(517,105,452,174,PALE)
		dot(452,174,6,WHITE)
		say(20,269,"%d triangles" % (2 if enabled else faces.size()),23,accent())
		say(312,269,"%d saved" % (faces.size()-2 if enabled else 0),23)
		say(20,302,"Tree only     •     same viewing direction",17,PALE)
	else:
		# Pause on the half-covered sample, then resume the same walking speed.
		u = clampf((mini(frame,60)+maxi(0,frame-90)-20)/80.0,0,1)
		var f = u if enabled else float(u>=.5)
		var mix_image = source.duplicate()
		var mask = [0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5]
		for y in 200:
			for x in 200:
				if mask[x%4+(y%4)*4]<f*16:
					mix_image.set_pixel(x,y,images[1].get_pixel(x,y))
		var tex = upload_frame(mix_image)
		var w = round(205-46*u)
		pic(tex,p-w/2,224-w,w,w)
		edge(p-w*.37,224-w*.85,w*.20,w*.20,WHITE)
		box(338,18,190,190,SKY)
		draw_texture_rect_region(tex,Rect2(338,18,190,190),Rect2(26,30,40,40))
		edge(338,18,190,190,WHITE)
		say(25,270,"Coarse tree    %d%%" % roundi(100*f),22,accent())
		say(338,270,"Detail crop",19)
		bar(25,289,500,10,u,accent())
		box(274,282,3,24,WHITE)


func chairs():
	var start = 109+round(126*t)
	var end = start+244
	var count = 0
	box(0,0,576,155,Color("83acac"))
	box(0,155,576,51,Color("d9a776"))
	for j in 14:
		line(j*47,155,j*51-32,206,BARK,1)
	for j in 5:
		var x = 63+j*111
		var hidden = (x-31>=start and x+31<=end)
		var send = not enabled or not hidden
		box(x-29,232,58,29,SLATE if not send else accent())
		box(x-29,232,58,7,INK)
		if not send:
			continue
		count+=1
		for signum in [-1,1]:
			box(x+signum*21-4,128,8,53,BARK)
		box(x-24,76,48,70,BARK)
		box(x-19,81,38,47,GOLD)
		box(x-30,124,60,18,Color("d85635"))
		box(x-30,124,60,6,Color("ffb363"))
	box(start,12,end-start,181,Color("704a41"))
	for y in 6:
		for i in 5:
			var x = start+i*60-30*(y%2)
			box(max(x,start)+1,14+y*29,min(x+57,end)-max(x,start)-1,26,Color("b46043").lightened(.05*((i+y)%3)))
	box(start-3,8,250,12,Color("f9bc79"))
	box(start,273,end-start,9,Color("ca7651"))
	say(18,312,"Overhead",17,PALE)
	say(304,312,"%d of 5 chairs drawn" % count,19,accent())


func depth_levels():
	# 1 = near pier, 9 = far sky. Max reduction keeps a hole from hiding an object.
	var data = []
	for y in 32:
		for x in 32:
			var z = 9
			if y>23 or (x>=4 and x<28 and y>4 and (x<16 or y<11 or x>=24)):
				z = 1
			if y>=2 and y<=4 and x>4-y and x<27+y:
				z = 2
			data.append(z)
	level_maps.append(data)
	for n in [16,8,4]:
		var reduced = []
		for y in n:
			for x in n:
				var i = 4*y*n+2*x
				reduced.append(max(data[i],data[i+1],data[i+2*n],data[i+2*n+1]))
		level_maps.append(reduced)
		data = reduced


func hierarchy():
	var chosen = 3 if enabled else 0
	var probes = 0
	var hidden = true
	for k in 4:
		var n = 32>>k
		var s = [8,8,14,21][k]
		var x0 = [20,316,455,395][k]
		var y0 = [18,22,22,168][k]
		for y in n:
			for x in n:
				var z = level_maps[k][y*n+x]
				var candidate = x>=n/4 and x<n/2 and y>=n/4 and y<n/2
				var color = [INK,Color("4183a2"),Color("68b7c4")][z] if z<3 else SLATE
				if candidate and k==chosen:
					probes += 1
					hidden = hidden and z<5
					color = accent()
				box(x0+x*s,y0+y*s,s-int(k==chosen),s-int(k==chosen),color)
		edge(x0+n*s*.25,y0+n*s*.25,n*s*.25,n*s*.25,WHITE)
		edge(x0-3,y0-3,n*s+6,n*s+6,accent() if k==chosen else SLATE,3)
		if k>0:
			say(x0+5,y0+20,"%d × %d" % [n,n],15,WHITE)
	say(20,309,"32 × 32    depth",18)
	say(261,309,"%d %s    •    %s" % [probes,"test" if probes==1 else "tests","hidden" if hidden else "visible"],20,accent())


func visit(zone):
	var limit = 2 if id==234 else 3
	if not resident.has(zone):
		if enabled and resident.size()>=(2 if id==234 else 1):
			resident.erase(resident.keys()[0])
		if resident.size()<limit:
			var asset = PackedByteArray()
			asset.resize(32768)
			for i in asset.size():
				asset[i] = (i*17+(i>>5)*13+zone*21)%255
			resident[zone] = asset
	if history.size()<=frame and frame<=150:
		history.append(resident.keys())


func bytes_in_use():
	var total = 0
	for data in resident.values():
		total += data.size()
	return total


func route():
	var dist = t*2.99
	var zone = int(dist)
	sky(137,dist*281)
	for k in 15:
		pine(fposmod(42*k-82*dist,630)-27,126,32+(7*k)%19,Color("396a6d"))
	for j in 3:
		var x = roundi(83+(j-dist)*202)
		for k in 6:
			var h = 43
			if resident.has(j):
				h += resident[j][k*51]%27
			pine(x+34*k,129,h,[GREEN,Color("af682f"),Color("d3eae4")][j])
		box(j*192,145,191,35,SLATE if j!=zone else Color("306f72"))
		say(j*192+47,170,TILES[j],19)
	box(0,130,576,12,Color("865543"))
	runner(107,129,dist*23)
	line(0,186,576,186,SLATE,3)
	dot(clampf(192*dist,8,568),186,7,GOLD)
	if id==160:
		say(16,223,"In memory",19,PALE)
		say(422,223,"%d KiB" % (bytes_in_use()/1024),22,accent())
		for j in 3:
			box(16+j*184,243,173,56,SLATE if resident.has(j) else INK)
			if resident.has(j):
				dot(36+j*184,272,6,accent())
			say(53+j*184,278,TILES[j] if resident.has(j) else "Free",19)
	else:
		line(22,224,304,224,RED,2)
		say(22,217,"64 KiB cap",15,RED)
		line(22,304,304,304,SLATE,2)
		for j in history.size():
			for k in history[j].size():
				box(22+1.87*j,265-40*k,2,39,[GREEN,Color("b56635"),PALE][history[j][k]])
			if j:
				line(22+1.87*(j-1),304-40*history[j-1].size(),22+1.87*j,304-40*history[j].size(),accent(),3)
		say(330,222,"%d KiB in use" % (bytes_in_use()/1024),18)
		var names = []
		for k in resident:
			names.append(TILES[k])
		say(330,252," + ".join(names),17,accent())
		var msg = "Loaded "+TILES[zone] if resident.has(zone) else "Full  •  Frost blocked"
		if enabled and zone==2:
			msg = "Pines out  •  Frost in"
		say(330,291,msg,17,WHITE if resident.has(zone) else RED)


func place():
	return Vector2(.6+8.7*t,2.9+1.54*sin(PI*2*t))


func partition():
	var p = Vector2i(place())
	var now = {}
	for y in 6:
		for x in 10:
			var q = Vector2i(x,y)
			if enabled and (abs(x-p.x)>1 or abs(y-p.y)>1):
				continue
			now[q] = resident.get(q,(x*7+y*3)%5)
	if not now==resident:
		previous = resident
		resident = now


func terrain(x,y,w,k):
	box(x,y,w,w,[Color("568151"),Color("82a85e"),Color("447c65"),Color("a1aa66"),Color("679852")][k])
	pine(x+w*.38,y+w*.7,w*.55)
	pine(x+w*.73,y+w*.86,w*.44)


func partition_view():
	var p = place()
	var entering = 0
	var leaving = 0
	for y in 6:
		for x in 10:
			var q = Vector2i(x,y)
			var xx = 14+x*35
			var yy = 24+y*35
			box(xx,yy,33,33,SLATE)
			if resident.has(q):
				terrain(xx,yy,33,resident[q])
				var new_cell = not previous.has(q) and not previous.is_empty()
				edge(xx,yy,33,33,GOLD if new_cell else MINT,2 if new_cell else 1)
				entering += int(new_cell)
			elif previous.has(q):
				edge(xx,yy,33,33,RED)
				leaving+=1
	dot(14+p.x*35,24+p.y*35,9,INK)
	dot(14+p.x*35,24+p.y*35,6,WHITE)
	box(379,24,185,205,INK)
	say(392,53,"Player view",18)
	for y in 3:
		for x in 3:
			var q = Vector2i(p)+Vector2i(x-1,y-1)
			if resident.has(q):
				terrain(393+x*52,64+y*52,52,resident[q])
	runner(471,155,26*t)
	say(15,268,"%d of 60 cells in memory" % resident.size(),22,accent())
	say(15,305,"Loaded",18,MINT)
	say(183,305,"%d entered" % entering,18,GOLD)
	say(383,305,"%d left" % leaving,18,RED)


func pack_level():
	# Fixed work per step. A row is a real Zstd stream, independent of the others.
	for y in 45:
		var row = PackedByteArray()
		for x in 64:
			var h = 24+int(8*sin(x*.16)+4*cos(x*.49))
			row.append(0 if y<h else (1 if y==h else 2+(x/5+y/4)%3))
		var chunk = row.compress(FileAccess.COMPRESSION_ZSTD)
		packed_rows.append(chunk)
		payload.append_array(chunk)


func load_step(f,direction):
	var async_read = id==327
	var trigger = 25 if async_read or enabled else 80
	if f==0:
		return
	if request<0 and walk>=trigger:
		request = f
	if request>=0 and finished_at<0:
		if f-request<packed_rows.size():
			decoded.append_array(packed_rows[f-request].decompress(64,FileAccess.COMPRESSION_ZSTD))
		if decoded.size()==64*packed_rows.size():
			finished_at = f
	var wait = request>=0 and finished_at<0 and ((async_read and not enabled) or walk>=80)
	if wait:
		stalled+=1
		longest=maxi(stalled,longest)
	else:
		walk=clampi(walk+direction,0,160)
		stalled=0
	if walk>=80 and arrival<0:
		arrival=f


func draw_level(data,x,y,s):
	for j in data.size()/64:
		for i in 64:
			var k = data[j*64+i]
			box(x+i*s,y+j*s,s,s,[SKY,Color("bfe267"),GREEN,GRASS,Color("537745")][k])


func loading():
	sky(167,0)
	for j in 5:
		pine(22+j*50,160,62+j%3*19)
	if finished_at>=0:
		draw_level(decoded,320,-10,4)
	else:
		box(320,0,256,173,SLATE)
		if request<0:
			say(371,92,"Not requested",18,PALE)
		else:
			dot(442,81,38,INK)
			var a = frame*.21
			draw_arc(Vector2(442,81),24,a,a+4.1,25,accent(),5,true)
			say(388,145,"%d / 45 rows" % (decoded.size()/64),16)
	box(0,173,576,23,BARK)
	box(0,165,576,10,Color("d69a5e"))
	if id!=545:
		box(274,31,39,134,Color("6c3e32"))
		box(269,27,49,12,GOLD)
		if finished_at<0:
			box(281,44,24,121,Color("b87045"))
			dot(285,106,5,GOLD)
		else:
			box(275,40,36,125,SKY)
	else:
		for j in 7:
			box(291,j*24,4,15,WHITE)
	runner(38+walk*3.12,164,walk*.25)
	if stalled>0:
		box(16,14,112,33,INK)
		say(25,38,"Waiting",19,GOLD)
	var scale_x = 398.0/maxi(170,frame)
	for k in 3:
		var y = 225+k*32
		var event = [request,arrival,finished_at][k]
		var label = ["Request","Arrival","Ready"][k]
		var c = [GOLD,WHITE,MINT][k]
		line(155,y,553,y,SLATE)
		if event>=0:
			var x = 155+event*scale_x
			if k==0:
				var stop = finished_at if finished_at>=0 else frame
				line(x,y,155+stop*scale_x,y,c,5)
			dot(x,y,5,c)
			say(22,y+5,"%s  %d" % [label,event],16,c)
		else:
			say(22,y+5,label,16,PALE)
	line(155+frame*scale_x,201,155+frame*scale_x,295,WHITE,2)
	say(22,317,"Tick %d" % frame,16)
	say(299,317,"Longest stop   %d ticks" % longest,16,accent())


func unpack():
	# This visualizes ownership, not a comparative execution time. Both sides
	# actually call the same CPU codec and consume the same number of rows.
	var data = PackedByteArray()
	var n = int(45*t)
	for i in n:
		data.append_array(packed_rows[i].decompress(64,FileAccess.COMPRESSION_ZSTD))
	box(19,49,256,180,SLATE)
	draw_level(data,19,49,4)
	say(19,32,"Level  •  %d bytes packed" % payload.size(),17)
	say(19,258,"%d / 45 rows" % n,20,accent())
	say(308,32,"Read queue",19)
	for i in 45:
		box(308+(i%15)*16,44+(i/15)*16,12,12,SLATE if i<n else GOLD)
	for k in 2:
		var x = 308+k*121
		var active = k==int(enabled)
		line(424,96,x+54,137,accent() if active else SLATE,4)
		box(x,137,109,85,SLATE if active else INK)
		say(x+32,165,["CPU","GPU"][k],19)
		for i in 8:
			box(x+14+i*11,181,7,23,accent() if active and (n+i)%8<4 else NAVY)
	say(306,258,"%d bytes out" % data.size(),19,accent())
	say(19,304,"Queue model    •    Zstd decoded in software on both sides",16,PALE)


func rock_pixel(x,y):
	var v = y+10*sin(x*.027)+6*sin(x*.046+y*.035)+.035*x
	var stratum = floori(v/29)
	var seam = fposmod(v,29)
	var width = 87+13*(stratum%4)
	var gap = fposmod(x+39*stratum+4*sin(y*.08),width)
	var c = [Color("bc7950"),Color("e59452"),Color("c9734c"),Color("eaaa67")][posmod(stratum,4)]
	if gap<4 or seam<4:
		return c.darkened(.53)
	if gap<8 or seam<9:
		return c.lightened(.29)
	return c.darkened(.14*seam/29+.09*fposmod(3*sin(x+y*.81),1))


func badge(n):
	var im = Image.create_empty(n,n,false,Image.FORMAT_RGB8)
	for y in n:
		for x in n:
			var p = Vector2(x,y)/n-.5*Vector2.ONE
			var d = p.length()
			var base = Color("355faa").lerp(Color("f38659"),clampf((p.y+.49+p.x*.15),0,1))
			if (p-Vector2(.16,-.145)).length()<.147:
				base = Color("ffde80")
			for i in 3:
				if p.y>.027+i*.089+.095*sin(p.x*(10+4*i)+i*1.7)+.022*cos(p.x*50):
					base = [Color("706f8b"),Color("365e71"),Color("113b4a")][i]
			if d>.39 and d<.41:
				base=GOLD
			if d>.433:
				base = Color("17404c").lightened(.13*abs(sin(p.angle()*32)))
			im.set_pixel(x,y,base)
	return im


func prepare_maps():
	if id==161:
		source = Image.create_empty(480,288,false,Image.FORMAT_RGB8)
		for y in 288:
			for x in 480:
				source.set_pixel(x,y,rock_pixel(x,y))
		images.append(ImageTexture.create_from_image(source))
	elif id==162:
		source = Image.create_empty(480,288,false,Image.FORMAT_RGB8)
		for y in 288:
			for x in 480:
				var v = x-220-98*sin(y/85.0-.89)
				var r = fposmod(sin(x*17.13+y*13.51)*11532.0,1)
				var ground = GRASS.lightened(.11*sin(y*.09+x*.045)+.17*r)
				var dirt = Color("da9b60").darkened(r*.18)
				var d = 56-absf(v)
				var c = dirt if d>=0 else ground
				if enabled:
					c = ground.lerp(dirt,smoothstep(-17,14,d+r*10))
					if absf(absf(v)-26)<5+r*2:
						c = c.darkened(.13)
					if r>.96 and absf(d)<21:
						c=dirt.lightened(.23)
				for j in 4:
					var p = Vector2(220+98*sin(j*.86-.7)+65*(1 if j%2 else -1),j*73+16)
					var dist = (Vector2(x,y)-p).length()
					if enabled:
						c = c.lerp(Color("928272"),.8*(1-smoothstep(9,37,dist+r*7)))
					if dist<17:
						c = Color("847670") if y>p.y-5 else Color("b7b3a3")
				source.set_pixel(x,y,c)
		images.append(ImageTexture.create_from_image(source))
	elif id==164:
		source=badge(128)
		for i in 4:
			var m = source.duplicate()
			m.resize(128>>i,128>>i,Image.INTERPOLATE_LANCZOS)
			images.append(ImageTexture.create_from_image(m))
	elif id==263:
		source=badge(192)
		# Thin stars and mixed hues stress the shared endpoint palette in BC1.
		for p in [Vector2i(87,47),Vector2i(94,42),Vector2i(93,59),Vector2i(105,38),Vector2i(98,50)]:
			source.set_pixelv(p,WHITE)
			for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				source.set_pixelv(p+offset,MINT if p.x%2 else RED)
		var raw = source.duplicate()
		if enabled:
			source.compress(Image.COMPRESS_S3TC)
		payload=source.get_data()
		images.append(ImageTexture.create_from_image(source))
		var decoded_image = source.duplicate()
		if enabled:
			decoded_image.decompress()
		var peak = 0
		for y in range(35,83):
			for x in range(85,133):
				var a = raw.get_pixel(x,y)
				var b = decoded_image.get_pixel(x,y)
				for channel in 3:
					peak = maxi(peak,roundi(absf(a[channel]-b[channel])*255))
		detail.peak = peak
	else:
		source=badge(128)
		var inputs = source
		if enabled:
			# Extract the KTX2 container from Godot's portable-texture wrapper.
			var portable = PortableCompressedTexture2D.new()
			portable.keep_compressed_buffer=true
			portable.create_from_image(source,PortableCompressedTexture2D.COMPRESSION_MODE_BASIS_UNIVERSAL)
			var bytes = portable.get("_data")
			var magic = PackedByteArray([171,75,84,88,32,50,48,187,13,10,26,10])
			for i in range(bytes.size()-magic.size()+1):
				if bytes.slice(i,i+magic.size())==magic:
					payload=bytes.slice(i)
					break
			inputs=Image.new()
			var result = inputs.load_ktx_from_buffer(payload)
			assert(result==OK)
			if inputs.is_compressed():
				inputs.decompress()
			inputs.convert(Image.FORMAT_RGB8)
		for mode in [Image.COMPRESS_S3TC,Image.COMPRESS_ETC2]:
			var coded=inputs.duplicate()
			coded.compress(mode)
			target.append(coded.get_data_size())
			if not enabled:
				payload.append_array(coded.get_data())
			coded.decompress()
			images.append(ImageTexture.create_from_image(coded))


func pages():
	var road = id==162
	var crop = Rect2i(roundi(t*241)+7,roundi(40+31*sin(PI*t)),216,192)
	if road:
		crop.position = Vector2i(39+roundi(176*t),roundi(96*t))
	var new_set = {}
	for y in 6:
		for x in 10:
			var r = Rect2i(x*48,y*48,48,48)
			var key = Vector2i(x,y)
			var shown = crop.intersects(r)
			var keep = shown if enabled else not road
			if keep:
				if not resident.has(key):
					resident[key]=ImageTexture.create_from_image(source.get_region(r))
				new_set[key]=resident[key]
			if shown:
				var part = crop.intersection(r)
				var region = Rect2(part.position-(r.position if keep else Vector2i.ZERO),part.size)
				var dest = Rect2(Vector2(15,16)+Vector2(part.position-crop.position)*1.375,Vector2(part.size)*1.375)
				draw_texture_rect_region(resident[key] if keep else images[0],dest,region)
	resident=new_set
	say(331,39,"Texture pages",19)
	draw_texture_rect(images[0],Rect2(330,59,230,138),false,Color(.36,.36,.36))
	for key in resident:
		pic(resident[key],330+key.x*23,59+key.y*23,23,23)
	for x in 11:
		line(330+x*23,59,330+x*23,197,INK,1)
	for y in 7:
		line(330,59+y*23,560,59+y*23,INK,1)
	edge(330+crop.position.x*23/48.0,59+crop.position.y*23/48.0,216*23/48.0,192*23/48.0,WHITE,3)
	say(331,235,"%d of 60" % resident.size(),22,accent())
	say(331,262,"cached" if road else "resident",18,PALE)
	say(15,310,"White outline = camera view",18)
	if road:
		var car = Vector2(15+(220+98*sin((crop.position.y+100)/85.0-.89)-crop.position.x)*1.375,152)
		draw_set_transform(car,-atan(98.0/85*cos((crop.position.y+100)/85.0-.89)))
		box(-21,-24,42,48,INK)
		box(-17,-32,34,64,RED)
		box(-14,-17,28,14,NAVY)
		box(-14,11,28,9,NAVY)
		for s in [-1,1]:
			box(s*10-4,-33,8,6,WHITE)
		draw_set_transform(Vector2.ZERO)


func props():
	var pos = 2.8*t-.4
	sky(177,90*t)
	var size = 0
	for j in 3:
		var x = 32+j*182
		var level = clampi(roundi(absf(pos-j)*2.4),0,3) if enabled else 0
		var w = 128>>level
		size += w*w*3
		resident[j]=images[level]
		box(x-7,24,142,142,BARK)
		pic(resident[j],x,31,128,128)
		edge(x-5,26,138,138,Color("f4bb71"),4)
		for dx in [4,123]:
			for dy in [36,153]:
				dot(x+dx,dy,3,WHITE)
		say(x,211,"Level %d" % level,20,accent())
		say(x,235,"%d × %d" % [w,w],17)
		bar(x,247,128,7,w/128.0,accent())
	dot(96+pos*182,176,8,GOLD)
	say(20,303,"Nearest to player",18,PALE)
	say(296,303,"%s KiB of RGB" % str(size/1024.0).pad_decimals(2),19)


func texture_view():
	if id==263:
		pic(images[0],24,25,192,192)
		say(24,249,"1 to 1",19,PALE)
		edge(109,60,48,48,WHITE)
		draw_texture_rect_region(images[0],Rect2(292,20,240,240),Rect2(85,35,48,48))
		edge(292,20,240,240,WHITE)
		say(24,284,"BC1" if enabled else "RGB8",22,accent())
		say(24,311,"%d bytes" % payload.size(),20)
		say(292,287,"5× crop   •   sky detail",17)
		say(292,312,"Peak channel error   %d / 255" % detail.peak,16,accent())
	else:
		say(21,38,"One KTX2  •  Basis Universal" if enabled else "Two native block streams",21)
		say(21,71,"%d input bytes" % payload.size(),20,accent())
		for k in 2:
			var x = 23+275*k
			pic(images[k],x,107,128,128)
			say(x+138,162,["BC1","ETC2"][k],21)
			say(x+138,189,"%d B" % target[k],17,accent())
			bar(x,255,248,7,float(target[k])/16384,accent())
		say(22,302,"128 × 128 RGB    •    two target formats",18,PALE)


# A tiny rasterizer. Back-to-front for the prepass example, nearest first
# for early depth. The transparent dust passes depth but never writes it.
func fragments():
	var im = Image.create_empty(80,48,false,Image.FORMAT_RGB8)
	var over = Image.create_empty(80,48,false,Image.FORMAT_RGB8)
	var zmap = Image.create_empty(80,48,false,Image.FORMAT_RGB8)
	var shades = 0
	var tests = 0
	var extra = 0
	var hot = 0
	for y in 48:
		for x in 80:
			var layers = [[9,SKY]]
			if y>12+7*sin(x*.12)+4*sin(x*.37):
				layers.append([8,Color("4e8ca2")])
			if y>18+5*cos(x*.23):
				layers.append([7,GREEN])
			if y>37:
				layers.append([6,Color("83ad5e")])
			if x>16 and x<63 and y>9 and y<39:
				var brick = (x+(y/4%2)*5)%10==0 or y%4==0
				layers.append([3,BARK if brick else Color("d57a48")])
			if x>47 and x<53 and y>23 and y<43:
				layers.append([2,INK])
			if id!=247:
				layers.reverse()
			var z = 10
			if enabled and id==247:
				for layer in layers:
					extra+=1
					z=mini(z,layer[0])
			var color=INK
			var count=0
			for layer in layers:
				tests+=1
				if not enabled or layer[0]<=z:
					count+=1
				if layer[0]<=z:
					color=layer[1]
					z=layer[0]
			if id==233:
				for j in 3:
					if Vector2(x-32-j*6,y-31+j*2).length()<11:
						color=color.lerp(GOLD,.27)
						count+=1
			if x==38 and y==28:
				hot=count
			shades+=count
			im.set_pixel(x,y,color)
			zmap.set_pixel(x,y,WHITE.darkened(z*.1))
			over.set_pixel(x,y,[INK,Color("226681"),MINT,Color("bad966"),GOLD,Color("ff873f"),RED,Color("fc4882"),Color("b0356e")][mini(count,8)])
	images=[ImageTexture.create_from_image(im),ImageTexture.create_from_image(over),ImageTexture.create_from_image(zmap)]
	detail={"shades":shades,"tests":tests,"extra":extra,"hot":hot}


func shade_view():
	if id==248:
		pic(images[0],18,24,320,192)
		edge(166,132,12,12,WHITE)
		line(178,132,360,31,WHITE,1)
		line(178,144,360,210,WHITE,1)
		box(360,23,195,195,INK)
		say(376,57,"One pixel",19)
		box(387,78,61,60,BARK)
		box(416,106,61,60,GREEN)
		edge(387,78,61,60,WHITE)
		box(387,78,61,60,BARK)
		say(398,118,"3",23)
		say(449,156,"7",19)
		say(376,197,"Wall is nearer",17,PALE)
		var steps = ["Shade far pixel","Compare depths","Discard result"]
		if enabled:
			steps=["Compare depths","Discard pixel","Shader skipped"]
		for i in 3:
			box(14+i*184,241,179,50,SLATE if frame>=i*38 else INK)
			say(23+i*184,272,steps[i],16,accent() if frame>=i*38 else PALE)
	else:
		pic(images[0],15,34,266,160)
		pic(images[1] if id==233 or not enabled else images[2],295,34,266,160)
		say(15,24,"Final color",16)
		say(295,24,"Shading count" if id==233 or not enabled else "Extra depth pass",16)
		say(17,233,"%d fragments shaded" % detail.shades,22,accent())
		if id==233:
			edge(415,121,16,16,WHITE)
			say(17,275,"Dust pixel   %d layers" % detail.hot,20)
			for i in 7:
				box(288+i*38,255,38,21,[Color("226681"),MINT,Color("bad966"),GOLD,Color("ff873f"),RED,Color("fc4882")][i])
			say(288,303,"1",17)
			say(531,303,"7",17)
		else:
			say(17,273,"%d depth checks in color pass" % detail.tests,18)
			say(17,305,"%d extra depth checks before color" % detail.extra,18,PALE)


# A deliberately tiny OBJ reader for the faceted gem. Vertex position payloads
# stay separate from the shared indices when comparing precision.
const GEM = """v 0 0.96 0
v -0.94 0.197 0
v -0.4 0.197 0.42
v 0.38 0.197 0.42
v 0.94 0.197 0
v -0.94 0.195 0
v -0.4 0.195 0.42
v 0.38 0.195 0.42
v 0.94 0.195 0
v 0 -0.96 0
f 1 2 3
f 1 3 4
f 1 4 5
f 6 7 10
f 7 8 10
f 8 9 10"""


func read_gem(text):
	var vertices = PackedVector3Array()
	var triangles = PackedInt32Array()
	for row in text.split("\n"):
		var parts = row.split(" ")
		if parts[0]=="v":
			vertices.append(Vector3(float(parts[1]),float(parts[2]),float(parts[3])))
		else:
			for j in range(1,4):
				triangles.append(int(parts[j])-1)
	return [vertices,triangles]


func cook():
	var parsed = read_gem(GEM)
	var verts = parsed[0]
	var worst = 0.0
	var used = PackedVector3Array()
	if id==333 and enabled:
		# One byte per axis over [-1,1]. Compare each reconstructed vertex
		# against its original point in the mesh's coordinate system.
		for v in verts:
			var q = Vector3.ZERO
			for j in 3:
				var b = roundi((v[j]+1)*127.5)
				payload.append(b)
				q[j]=payload[-1]/127.5-1
			worst=maxf(worst,v.distance_to(q))
			used.append(q)
	else:
		payload=verts.to_byte_array()
		used=payload.to_vector3_array()
	detail={"worst":worst,"v":used,"i":parsed[1]}
	if id==330:
		if enabled:
			payload.append_array(parsed[1].to_byte_array())
			detail.v=payload.slice(0,120).to_vector3_array()
			detail.i=payload.slice(120).to_int32_array()
		else:
			payload=GEM.to_utf8_buffer()
			var raw = read_gem(payload.get_string_from_utf8())
			detail.v=raw[0]
			detail.i=raw[1]


func gem_point(v,scale_by):
	return Vector2(151+v.x*scale_by,151-v.y*scale_by+v.z*12)


func mesh_view():
	var colors = [Color("2dabaa"),MINT,Color("83edd7"),Color("19748c"),Color("2593a2"),Color("1a6684")]
	for k in 6:
		var points = []
		for j in 3:
			points.append(gem_point(detail.v[detail.i[k*3+j]],131))
		poly(points,colors[k])
		if id==330:
			draw_polyline(PackedVector2Array(points),WHITE,1)
	if id==330:
		say(310,46,"BeaconGem.obj",21)
		say(310,84,"Build",17,PALE)
		say(310,112,"Parse 16 records" if enabled else "Copy source",19,accent())
		say(310,159,"First use",17,PALE)
		say(310,187,"Read two arrays" if enabled else "Parse 16 records",19,accent())
		say(310,226,"%d input bytes" % payload.size(),19)
		say(310,267,"%d faces ready" % (detail.i.size()/3),18)
		say(22,310,"Work shown by stage    •    no timing estimate",17,PALE)
	else:
		var gap = detail.v[2].y-detail.v[6].y
		edge(117,124,68,13,WHITE)
		line(185,124,312,42,PALE)
		line(185,137,312,165,PALE)
		box(312,42,227,62-gap*3275,MINT)
		box(312,104+gap*3275,227,61-gap*3275,Color("2593a2"))
		edge(312,42,227,123,WHITE)
		say(312,28,"50× seam",17,PALE)
		say(311,204,"Gap  %.4f" % gap,18)
		say(311,237,"%d position bytes" % payload.size(),19,accent())
		say(311,268,"Max error  %.5f" % detail.worst,17)
		say(19,311,"10 vertices   •   coordinates from −1 to +1",17,PALE)


func append_view(doc,bin,data):
	while bin.size()%4:
		bin.append(0)
	doc.bufferViews.append({"buffer":0,"byteOffset":bin.size(),"byteLength":data.size()})
	bin.append_array(data)


func sign_asset():
	# Build a valid glTF 2.0 sign with an embedded PNG and a translation track.
	# Side B imports the GLB itself. Side A binds the same separate resources.
	var pos = PackedFloat32Array([-1,-1,0,1,-1,0,1,1,0,-1,1,0])
	var uv = PackedFloat32Array([0,1,1,1,1,0,0,0])
	var times = PackedFloat32Array([0,1.25,2.5])
	var track = PackedFloat32Array([0,0,0,0,.55,0,0,0,0])
	var png = badge(128).save_png_to_buffer()
	if not enabled:
		var im = Image.new()
		im.load_png_from_buffer(png)
		images.append(ImageTexture.create_from_image(im))
		imported={"times":times,"track":track,"positions":pos,"uv":uv,"names":["Post","Sign"]}
		return
	var doc = {
		"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],
		"nodes":[{"name":"Post","children":[1]},{"name":"Sign","mesh":0}],
		"meshes":[{"primitives":[{"attributes":{"POSITION":0,"TEXCOORD_0":1},"indices":2,"material":0}]}],
		"materials":[{"pbrMetallicRoughness":{"baseColorTexture":{"index":0}}}],
		"textures":[{"source":0}],"images":[{"mimeType":"image/png","bufferView":5}],
		"animations":[{"name":"Bob","channels":[{"sampler":0,"target":{"node":1,"path":"translation"}}],
			"samplers":[{"input":3,"output":4,"interpolation":"LINEAR"}]}],
		"accessors":[
			{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-1,-1,0],"max":[1,1,0]},
			{"bufferView":1,"componentType":5126,"count":4,"type":"VEC2"},
			{"bufferView":2,"componentType":5123,"count":6,"type":"SCALAR"},
			{"bufferView":3,"componentType":5126,"count":3,"type":"SCALAR","min":[0],"max":[2.5]},
			{"bufferView":4,"componentType":5126,"count":3,"type":"VEC3"}],
		"bufferViews":[]}
	var bin = PackedByteArray()
	for chunk in [pos.to_byte_array(),uv.to_byte_array(),PackedByteArray([0,0,1,0,2,0,0,0,2,0,3,0]),times.to_byte_array(),track.to_byte_array(),png]:
		append_view(doc,bin,chunk)
	doc.buffers=[{"byteLength":bin.size()}]
	var json = JSON.stringify(doc).to_utf8_buffer()
	while json.size()%4:
		json.append(32)
	while bin.size()%4:
		bin.append(0)
	payload = PackedInt32Array([0x46546c67,2,28+json.size()+bin.size(),json.size(),0x4e4f534a]).to_byte_array()
	payload.append_array(json)
	payload.append_array(PackedInt32Array([bin.size(),0x004e4942]).to_byte_array())
	payload.append_array(bin)
	var loader=GLTFDocument.new()
	var state=GLTFState.new()
	state.handle_binary_image=GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
	var result=loader.append_from_buffer(payload,"",state)
	assert(result==OK)
	var parsed=state.get_json()
	var data=state.get_buffers()[0]
	var arrays=[]
	for view in parsed.bufferViews:
		var a = int(view.get("byteOffset",0))
		arrays.append(data.slice(a,a+int(view.byteLength)))
	var sampler=parsed.animations[0].samplers[0]
	images.append(state.get_images()[0])
	imported={"times":arrays[int(sampler.input)].to_float32_array(),"track":arrays[int(sampler.output)].to_float32_array(),
		"positions":arrays[0].to_float32_array(),"uv":arrays[1].to_float32_array(),"names":[parsed.nodes[0].name,parsed.nodes[1].name]}


func sign_view():
	sky(284,t*85)
	for i in 5:
		pine(i*120,278,74+i%2*42)
	box(70,29,17,251,BARK)
	box(48,29,238,17,Color("b96a3a"))
	var tm = t*2.5
	var j = 0 if tm<imported.times[1] else 1
	var lift = lerpf(imported.track[3*j+1],imported.track[3*j+4],inverse_lerp(imported.times[j],imported.times[j+1],tm))
	var y = 164-lift*68
	for x in [125,233]:
		line(x,42,x,y-62,INK,4)
		dot(x,38,5,GOLD)
	box(107,y-72,144,144,BARK)
	var pts = PackedVector2Array()
	var uv = PackedVector2Array()
	for k in 4:
		pts.append(Vector2(179+imported.positions[k*3]*66,y-imported.positions[k*3+1]*66))
		uv.append(Vector2(imported.uv[2*k],imported.uv[2*k+1]))
	draw_colored_polygon(pts,WHITE,uv,images[0])
	box(310,18,251,242,NAVY)
	say(328,51,"Sign.glb" if enabled else "Manual setup",22,accent())
	say(329,91,imported.names[0],19)
	line(340,100,340,120,PALE)
	line(340,120,359,120,PALE)
	say(369,127,imported.names[1],19)
	say(329,164,"Embedded PNG" if enabled else "Separate PNG",17)
	say(329,195,"Embedded track" if enabled else "Separate track",17)
	say(329,232,"%d bytes in GLB" % payload.size() if enabled else "Bind mesh by hand",17,accent())
	say(20,312,"Bob    •    %.2f s" % tm,19)
	bar(170,299,382,10,t,accent())


func vertex_order():
	var tris = [[0,1,2],[2,1,3],[2,3,4],[4,3,5],[4,5,6],[6,5,7]]
	var order = [0,1,2,3,4,5] if enabled else [0,3,1,4,2,5]
	var last = mini(int(t*6),5)
	var runs = 0
	var hits = 0
	var recent = []
	var coords = []
	for k in 8:
		coords.append(Vector2(34+104*(k/2)+14*(k%2),57+(k%2)*124))
	for k in 6:
		var index = order[k]
		var points = PackedVector2Array()
		var center = Vector2.ZERO
		for v in tris[index]:
			points.append(coords[v])
			center+=coords[v]/3
			if k<=last:
				if v in recent:
					hits+=1
					recent.erase(v)
				else:
					runs+=1
				recent.push_front(v)
				if recent.size()>3:
					recent.pop_back()
		poly(points,accent() if k==last else (SLATE if k>last else Color("317e83")))
		points.append(points[0])
		draw_polyline(points,NAVY,3)
		say(center.x-6,center.y+7,index+1,19,INK if k==last else WHITE)
	for k in 8:
		var p = coords[k]
		dot(p.x,p.y,12,INK)
		say(p.x-6,p.y+5,String.chr(65+k),14,MINT if k in recent else WHITE)
	say(398,58,"Cache",19)
	for i in recent.size():
		box(398+i*50,78,45,42,SLATE)
		say(412+i*50,106,String.chr(65+recent[i]),19,MINT)
	say(398,160,"%d reused" % hits,19)
	say(398,193,"%d runs" % runs,21,accent())
	say(27,244,"Triangle order",18,PALE)
	for k in 6:
		box(182+k*60,216,55,42,accent() if k==last else SLATE)
		say(202+k*60,244,order[k]+1,19,INK if k==last else WHITE)
	bar(27,289,510,9,float(runs)/18.0,accent())


func origin():
	var world = 16777216.0+8.0*t
	var base = 16777216.0 if enabled else 0.0
	var cam_local = PackedFloat32Array([world-base])[0]
	sky(187,t*46)
	box(0,152,576,40,Color("945438"))
	for k in 3:
		box(0,85+k*29,576,9,Color("b46437"))
		box(0,85+k*29,576,3,Color("f4b565"))
	var mark = 0.0
	for k in range(-1,12):
		var post = 16777216.0+2.0*k
		var local = PackedFloat32Array([post-base])[0]
		var x = 172+(local-cam_local)*35
		box(x-8,70,16,103,BARK)
		box(x-10,65,20,12,Color("faad69"))
		dot(x,91,4,INK)
		if k==5:
			mark=local
			box(x-10,65,20,11,GOLD)
			box(x-3,28,6,38,INK)
			poly([Vector2(x,28),Vector2(x+34,38),Vector2(x,51)],RED)
	say(21,226,"World camera   %.3f m" % world,19)
	say(21,265,"Local camera   %.3f m" % cam_local,19,accent())
	say(21,303,"Local flag post   %.3f m" % mark,19,accent())


func portals():
	var open = frame>=75
	var candidates = [0]
	if not enabled or open:
		candidates.append(1)
		candidates.append(2)
	box(0,0,576,182,Color("957158"))
	for i in 3:
		var x = i*192
		if i in candidates:
			box(x,0,192,135,Color("477980"))
			for k in 4:
				box(x+19+40*k,4,24,115,Color("508990"))
			box(x+39,93,91,45,BARK)
			box(x+34,90,101,9,GOLD)
			dot(x+88,76,15,GOLD)
			dot(x+88,76,8,Color("477980"))
		if open and i>0:
			box(x-7,0,14,175,INK)
			box(x-7,86,14,81,Color("957158"))
		if not open and i>0:
			box(x,0,192,182,INK)
		box(21+i*184,203,165,63,SLATE if i in candidates else INK)
		edge(21+i*184,203,165,63,accent() if i in candidates else SLATE,2)
		say(83+i*184,241,"R%d" % (i+1),18,WHITE if i in candidates else PALE)
	for i in 2:
		box(183+i*184,226,25,17,MINT if i or open else RED)
	if not open:
		box(184,62,19,112,BARK)
		box(180,68,27,11,GOLD)
	runner(47+88*t,163,20*t)
	say(20,305,"Door open" if open else "Door closed",18,MINT if open else GOLD)
	say(290,305,"%d %s considered" % [candidates.size(),"room" if candidates.size()==1 else "rooms"],19,accent())
