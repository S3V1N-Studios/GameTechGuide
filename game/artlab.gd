extends Node2D
## Art bench. Fixed frames drive every light, flipbook and particle update.
const STUDIO_IDS = [150,151,152,468,473,505]
const INK = Color("122539")
const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const PALE = Color("d6edef")
const WALL = Rect2(242,0,54,173)
const BEAM = Rect2(239,107,99,22)
const STRIKE = 40
const IMPACT = Vector2(288,160)
const SQUARE = 96

var id: int
var enabled: bool
var studio
var frame = 0
var phase = 0.
var lamp: PointLight2D
var inset: Texture2D
var overlay: Node2D
var sheet: Texture2D
var rng = RandomNumberGenerator.new()
var motes: Array = []
var crossed = -100
var pressed = false
var elapsed = 0
var playing = false
var joy = -1
var pulse_trace: Array[float] = []
var puff_icon: Texture2D
var fire_icon: Texture2D

func build(n, side, vp):
	id = n
	enabled = side
	rng.seed = 473503
	if n in STUDIO_IDS:
		studio = preload("res://artlab_studio.gd").new()
		add_child(studio)
		studio.build(n,side,vp)
		return
	vp.disable_3d = true
	match id:
		306,307:
			_light_scene()
		311:
			_type()
		504:
			_atlas()
		503,507:
			puff_icon = _falloff(64,.34)
			fire_icon = _falloff(48,.02)
			if id==507:
				# Prime the flow so the frame starts with a lit brazier.
				for i in range(-106,0):
					_flow(i,false)
		524:
			pulse_trace.resize(121)
			pulse_trace.fill(0.)

func tick(f, keys, manual):
	frame = f
	var hit = manual and keys.jump and not pressed
	pressed = manual and keys.jump
	if id in STUDIO_IDS or id in [306,307]:
		if manual:
			phase = clampf(phase + keys.x/120.,0.,1.)
			if hit: phase = .5
		else:
			phase = clampf(f/120.,0.,1.)
		if studio:
			studio.animate(phase)
			return
		if id==306:
			lamp.position = Vector2(58+330*phase,192-87*sin(PI*phase))
		else:
			lamp.rotation = lerpf(-.79,.28,phase)
		overlay.queue_redraw()
	elif id == 503:
		if hit or f==0:
			_burst()
			elapsed = 0
		else: elapsed+=1
		_sparks()
	elif id == 504:
		elapsed = 0 if hit else elapsed+int(f>0)
	elif id == 507:
		_flow(f,pressed if manual else f>=34 and f<64)
	elif id == 524:
		_motor_input(f,keys,manual,hit)
	queue_redraw()

func _draw():
	if studio: return
	draw_rect(Rect2(0,0,576,324),INK)
	match id:
		307: _corridor()
		311: _type_stage()
		503: _draw_sparks()
		504: _draw_atlas()
		507: _draw_brazier()
		524: _draw_press()

func _say(node, p, message, size=18, col=PALE):
	node.draw_string(ThemeDB.fallback_font,p,message,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func _falloff(size, core, cone=false):
	var im = Image.create_empty(size,size,false,Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var v = Vector2(x+.5,y+.5)*(2./size)-Vector2.ONE
			var a = 1.-smoothstep(core,1.,v.length())
			if cone: a *= 1.-smoothstep(.28,.52,absf(v.angle()))
			im.set_pixel(x,y,Color(1,1,1,a))
	return ImageTexture.create_from_image(im)

func _light_scene():
	var shade = CanvasModulate.new()
	shade.color = Color("39476a") if id==307 else Color("586480")
	add_child(shade)
	lamp = PointLight2D.new()
	lamp.texture = _falloff(384, .48 if id==307 else .03,id==307)
	lamp.texture_scale = 2.85 if id==307 else 1.75
	lamp.color = Color("fff2d1")
	lamp.energy = 1.35 if id==307 else 1.9
	lamp.height = 68.
	add_child(lamp)
	if id==307:
		lamp.position = Vector2(108,196)
		lamp.shadow_enabled = enabled
		lamp.shadow_filter = Light2D.SHADOW_FILTER_PCF5
		var blocker = LightOccluder2D.new()
		blocker.occluder = OccluderPolygon2D.new()
		var a = WALL.position
		var b = WALL.end
		blocker.occluder.polygon = PackedVector2Array([a,Vector2(a.x,b.y),b,Vector2(b.x,a.y)])
		add_child(blocker)
	else:
		_shield()
	overlay = Node2D.new()
	var mat = CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	overlay.material = mat
	overlay.draw.connect(_torch)
	add_child(overlay)

func _shield():
	# Derive tangent-space normals by finite differences of a sculpted height map.
	var paint = Image.create_empty(320,320,false,Image.FORMAT_RGBA8)
	var heights = Image.create_empty(320,320,false,Image.FORMAT_RF)
	var normals = Image.create_empty(320,320,false,Image.FORMAT_RGB8)
	normals.fill(Color(.5,.5,1))
	for y in range(8,312):
		for x in range(8,312):
			var v = Vector2(x-160,y-160)
			var r = v.length()
			if r>151: continue
			var a = v.angle()
			var d = absf(fposmod(a+.261799,PI/6.)-PI/12.)
			var rivet = (Vector2.RIGHT.rotated(d)*r-Vector2(128,0)).length()
			var ray = 102.-119.*d+2.*cos(a*6.)
			var h = 4. + 6.*(1.-r/152.)
			var c = Color("288caf")
			if r>109 or (r<ray and r>51):
				c = Color("e48b36")
				h+=.38*maxf(0,minf(16.,minf(ray-r,r-51.)))
			if r>112:
				h+=11.*sin(PI*(r-112.)/39.)
			if r<47:
				h+=23.*sqrt(maxf(0.,1.-r*r/(47.*47.)))
				c=Color("35ceb7")
			if (absf(r-49.)<5. or absf(r-109.)<4. or absf(r-146.)<4.):
				c=Color("ffe08d")
				h+=4.
			if rivet<10:
				c=Color("f2c978")
				h+=sqrt(100.-rivet*rivet)
			paint.set_pixel(x,y,c)
			heights.set_pixel(x,y,Color(h,0,0))
	if enabled:
		for y in range(1,319):
			for x in range(1,319):
				var dx = heights.get_pixel(x+1,y).r-heights.get_pixel(x-1,y).r
				var dy = heights.get_pixel(x,y+1).r-heights.get_pixel(x,y-1).r
				var n = Vector3(-dx,dy,2.).normalized()*.5+Vector3.ONE*.5
				normals.set_pixel(x,y,Color(n.x,n.y,n.z))
	inset = ImageTexture.create_from_image(normals)
	var canvas = CanvasTexture.new()
	canvas.diffuse_texture = ImageTexture.create_from_image(paint)
	canvas.normal_texture = inset
	var shield = Sprite2D.new()
	shield.texture = canvas
	shield.position = Vector2(220,162)
	add_child(shield)

func _torch():
	var p = lamp.position
	if id == 306:
		overlay.draw_rect(Rect2(405,83,150,178),INK)
		overlay.draw_texture_rect(inset,Rect2(412,90,136,136),false)
		_say(overlay,Vector2(425,249),"Normal map",18)
		overlay.draw_line(p+Vector2(-17,44),p,INK,15,true)
		overlay.draw_line(p+Vector2(-17,44),p,Color("aa6437"),8,true)
		overlay.draw_circle(p,13,GOLD)
		overlay.draw_circle(p+Vector2(1,-4),9,Color("fffed0"))
	else:
		overlay.draw_circle(p,22,INK)
		overlay.draw_circle(p,17,GOLD)
		var u = Vector2.RIGHT.rotated(lamp.rotation)
		overlay.draw_line(p,p+u*26,INK,14,true)
		overlay.draw_line(p+u*22,p+u*28,Color.WHITE,13,true)
		overlay.draw_rect(WALL,Color("455d71"))
		overlay.draw_rect(WALL,PALE,false,3)

func _corridor():
	for x in 12:
		for y in 7:
			draw_rect(Rect2(x*48+1,y*48+1,46,46),Color("607e8d") if (x+y)%2 else Color("526c7f"))
	for y in [0,293]:
		draw_rect(Rect2(0,y,576,31),Color("21334a"))
	for p in [Vector2(382,78),Vector2(452,113),Vector2(512,148),Vector2(422,232)]:
		draw_circle(p,15,INK)
		draw_arc(p,11,0,TAU,32,GOLD,6,true)
		draw_line(p+Vector2(-6,-8),p+Vector2(0,-11),Color.WHITE,4,true)
	for x in range(20,576,41):
		draw_rect(Rect2(x,272,25,5),Color("d2dfbc"))

func _rect_sdf(p, h):
	var s = p.abs()-h
	return s.max(Vector2.ZERO).length()+minf(maxf(s.x,s.y),0.)

func _type():
	# One small custom GO! font. Red stores bitmap coverage and green stores
	# signed distance. Both versions use the same bilinear texture sampler.
	var img = Image.create_empty(41,18,false,Image.FORMAT_RGBA8)
	for y in 18:
		for x in 41:
			var p = Vector2(x+.5,y+.5)
			var g = p-Vector2(8,9)
			var arc = absf(g.length()-5.51)-1.5
			var cut = _rect_sdf(g-Vector2(6,-2.18),Vector2(4,1.8))
			var bar = _rect_sdf(g-Vector2(3.64,1.05),Vector2(3.32,1.4))
			var d = minf(maxf(arc,-cut),bar)
			d = minf(d,absf((p-Vector2(24,9)).length()-5.51)-1.5)
			d = minf(d,_rect_sdf(p-Vector2(36,6.6),Vector2(1.85,4.6)))
			d = minf(d,(p-Vector2(36,14.5)).length()-1.68)
			img.set_pixel(x,y,Color(clampf(.5-d,0.,1.),clampf(.5-.13*d,0.,1.),0.,1.))
	var tex = ImageTexture.create_from_image(img)
	var m = ShaderMaterial.new()
	m.shader = preload("res://shaders/artlab_text.gdshader")
	m.set_shader_parameter("distance_field",enabled)
	for i in 3:
		var s = Sprite2D.new()
		s.texture = tex
		s.material = m
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		s.scale = Vector2.ONE*[2,4,12][i]
		s.position = [Vector2(111,49),Vector2(373,49),Vector2(288,209)][i]
		s.modulate = Color.WHITE if i==2 else MINT
		add_child(s)

func _type_stage():
	draw_rect(Rect2(0,91,576,233),Color("1e3c52"))
	draw_line(Vector2(24,91),Vector2(552,91),MINT,2)
	_say(self,Vector2(24,56),"2×",20)
	_say(self,Vector2(244,56),"4×",20)
	_say(self,Vector2(24,119),"12×",20,GOLD)

func _blob(tex, p, radius, tint):
	draw_texture_rect(tex,Rect2(p-Vector2.ONE*radius,Vector2.ONE*radius*2.),false,tint)

func _burst():
	motes.clear()
	rng.seed = 901
	crossed = -100
	for i in 32:
		var power = rng.randf_range(4.55,6.23)
		var dir = Vector2.UP.rotated(rng.randf_range(-.98,.98))
		motes.append({"p":Vector2(288,257),"v":dir*power,"smoke":-1,"life":rng.randi_range(83,108)})

func _sparks():
	for m in motes:
		if m.smoke>=0:
			m.smoke+=1
			m.v = m.v.lerp(Vector2(.45+sin(elapsed*.09)*.23,-.72),.1)
		else:
			m.v = m.v*.992+Vector2(0,.085)
			if enabled and m.v.length()<2.05:
				m.smoke = 0
				if crossed<0: crossed=elapsed
		m.p += m.v
		if m.p.y>257:
			m.p.y=257.
			m.v.y*=-.38

func _draw_sparks():
	draw_rect(Rect2(0,263,576,61),Color("223f54"))
	for i in 14:
		draw_rect(Rect2(i*46,267,36,5),Color("45667a"))
	draw_rect(Rect2(203,259,170,22),Color("7594a3"))
	draw_rect(Rect2(229,281,118,43),Color("38566a"))
	draw_rect(Rect2(207,259,162,4),GOLD)
	for m in motes:
		var p = m.p
		if m.smoke>=0:
			var age = m.smoke
			var a = .72*(1.-smoothstep(31.,84.,age))
			_blob(puff_icon,p,9.+age*.43,Color(.73,.86,.88,a))
			_blob(puff_icon,p+Vector2(-6,-9),6.+age*.31,Color(.95,.97,1.,a*.6))
		else:
			var a = 1.-smoothstep(50.,m.life,elapsed)
			if a<=0.: continue
			_blob(fire_icon,p,16.,Color(1.,.38,.06,.45*a))
			draw_line(p,p-m.v*3.,Color(1.,.54,.12,a),4,true)
			draw_circle(p,2.5,Color(1.,.98,.64,a))
	draw_rect(Rect2(0,0,576,52),Color("0c1c2c"))
	var high = elapsed-crossed<18
	var tint = MINT if high else PALE
	if high: draw_rect(Rect2(190,7,178,38),Color("205050"))
	_say(self,Vector2(35,33),"Launch",19,GOLD)
	_say(self,Vector2(144,33),"→",22)
	_say(self,Vector2(208,33),"Check speed" if enabled else "Run timer",19,tint)
	_say(self,Vector2(372,33),"→",22)
	_say(self,Vector2(420,33),"Slow → puff" if enabled else "Fade out",19,tint)

func _atlas():
	# Eight different exposure drawings in a single row, with transparent margins.
	var im = Image.create_empty(SQUARE*8,SQUARE,false,Image.FORMAT_RGBA8)
	for i in 8:
		var age = i/7.
		for y in SQUARE:
			for x in SQUARE:
				var p = Vector2(x-48,y-48)
				var theta = p.angle()
				var d = p.length()
				var lobes = 1.e5
				for k in 9:
					var angle = k*TAU/9.+.22*age
					var center = Vector2.RIGHT.rotated(angle)*(9.+age*24.+3.*cos(k*6.8))
					center.y-=5.*age
					var r = 10.+5.*sin(PI*age)-4.*age+2.*sin(k*12.5+age*5.)
					lobes = minf(lobes,center.distance_to(p)-r)
				var flare = 14.+17.*sin(PI*age)+8.*cos(theta*9.+age*5.)-age*18.
				var tint = Color.TRANSPARENT
				if lobes<1.:
					tint = Color("ab543d").lerp(Color("7997ae"),age)
					if lobes < -2.: tint = tint.lightened(.29)
					if lobes < -5.: tint = tint.lightened(.32)
					if lobes < -4. and i<4: tint = Color("ff8036")
				if d<flare and i<6: tint = Color("ff9637")
				if d<flare*.77 and i<5: tint = Color("ffec76")
				if d<flare*.47 and i<4: tint = Color("fff9da")
				if i>5: tint.a*=1.-(age-.71)*1.5
				im.set_pixel(x+i*SQUARE,y,tint)
	sheet=ImageTexture.create_from_image(im)

func _tile(where,size,index):
	draw_texture_rect_region(sheet,Rect2(where,Vector2.ONE*size),Rect2(index*SQUARE,0,SQUARE,SQUARE))

func _draw_atlas():
	var active = mini(7,int(elapsed/10)) if enabled else 0
	for i in 8:
		var box = Rect2(20+i*67,251,64,64)
		draw_rect(box,Color("244459"))
		_tile(box.position,64,i)
		draw_rect(box,GOLD if i==active else Color("4c6d7f"),false,4 if i==active else 1)
	draw_rect(Rect2(174,7,228,228),Color("193349"))
	draw_rect(Rect2(174,7,228,228),Color("395970"),2)
	_tile(Vector2(174,7),228,active)
	_say(self,Vector2(431,130),"%d / 8" % [active+1],24,GOLD)

var wind = false

func _flow(step:int,pulse:bool):
	# Reuse the source rhythm every second. Both versions see exactly the same
	# stream of heat parcels. The dynamic version also advects them with air.
	wind = pulse
	rng.seed = 931+posmod(step,60)
	for k in 5:
		var x = rng.randf_range(-25.,25.)
		var heat = rng.randf_range(.76,1.)
		motes.append({"p":Vector2(288+x,266),"v":Vector2(-x*.025,-rng.randf_range(1.8,3.1)),
			"heat":heat,"age":0,"seed":rng.randf_range(0.,TAU)})
	for m in motes:
		var p: Vector2 = m.p
		var vel: Vector2 = m.v
		var air = Vector2(.72*sin(step*TAU/60.+p.y*.054+m.seed*.8),-1.)
		var heat = m.heat
		if enabled:
			# Gust toward the right, with a pair of eddies at the beam ends.
			if pulse: air.x+=4.9
			for s in [-1.,1.]:
				var d = p-Vector2(288+s*53.,108)
				air += Vector2(d.y,-d.x)*s*.082*exp(-d.length_squared()/3200.)
			if p.y>=BEAM.end.y and p.y<167. and abs(p.x-288.)<55:
				air.x+=3.7*signf(p.x-288.)
		vel = vel.lerp(air,.085)
		vel.y-=heat*.31
		vel.x+=.05*sin(m.seed+step*TAU/30.)
		p += vel
		if enabled and BEAM.grow(3.).has_point(p):
			# Slide along the underside until the parcel reaches an end.
			p.y=BEAM.end.y+3.
			vel.y=0.
		m.p=p
		m.v=vel
		m.heat=heat*.976
		m.age+=1
	while motes.size()>530: motes.pop_front()

func _draw_brazier():
	for i in range(10):
		draw_line(Vector2(i*64,0),Vector2(i*64,324),Color("162e45"),3)
	for m in motes:
		var heat = m.heat
		var p = m.p
		if heat<.42:
			var a = (1.-smoothstep(65.,106.,m.age))*.085
			_blob(puff_icon,p,18.+.18*m.age,Color(.71,.82,.9,a))
		else:
			_blob(fire_icon,p,21.+heat*13.,Color(1.,.19,.02,.16))
			var c = Color("fc5424").lerp(Color("fff3a1"),smoothstep(.42,.91,heat))
			c.a=.45*smoothstep(.42,.55,heat)
			_blob(puff_icon,p,5.+heat*11.,c)
	draw_rect(BEAM,Color("5e738e"))
	draw_line(BEAM.position,BEAM.position+Vector2(BEAM.size.x,0),PALE,3)
	draw_line(Vector2(BEAM.position.x,BEAM.end.y),BEAM.end,GOLD,3)
	for i in [250,326]:
		draw_circle(Vector2(i,118),4,INK)
	draw_rect(Rect2(0,302,576,22),Color("203949"))
	draw_colored_polygon(PackedVector2Array([Vector2(221,258),Vector2(355,258),Vector2(331,306),Vector2(245,306)]),Color("3a5163"))
	draw_rect(Rect2(216,259,144,9),GOLD)
	_say(self,Vector2(17,32),"Wind" if wind else "Calm",19,MINT if wind else PALE)
	draw_line(Vector2(18,49),Vector2(156,49),Color("49657c"),5)
	draw_line(Vector2(50,49),Vector2(79,49),MINT,5)
	draw_circle(Vector2(18+clampf(frame/145.,0.,1.)*138.,49),5,Color.WHITE)
	if wind:
		for j in 3:
			var p = Vector2(81.+posmod(frame*3+j*21,46),147+j*30)
			draw_line(p,p+Vector2(64,0),MINT,4,true)
			draw_polyline(PackedVector2Array([p+Vector2(51,-9),p+Vector2(64,0),p+Vector2(51,9)]),MINT,4,true)

# The trace describes the requested envelope. It is never device telemetry.
var last_pulse = 0.
var armed = false
var motor_active = false
var physical_drop = false

func _stop_motor():
	if motor_active and Input.get_connected_joypads().has(joy):
		Input.stop_joy_vibration(joy)
	motor_active = false
	armed = false
	physical_drop = false
	joy = -1

func _exit_tree():
	if id == 524: _stop_motor()

func _motor_input(f,keys,manual,hit):
	# Playback and tests only ever simulate. Live output additionally needs
	# the explicit Up switch and a subsequent Space-triggered drop.
	var live = manual and enabled and DisplayServer.get_name()!="headless" and OS.get_cmdline_user_args().size()<=1
	if not live or (armed and not Input.get_connected_joypads().has(joy)):
		_stop_motor()
	if manual and not playing:
		playing = true
		elapsed = -1
		pulse_trace.fill(0.)
	if live:
		if keys.z>0:
			_stop_motor()
		elif keys.z<0 and Input.is_key_pressed(KEY_UP) and not armed:
			var pads = Input.get_connected_joypads()
			if not pads.is_empty():
				joy = pads[0]
				armed = true
	if not manual:
		elapsed = mini(120,f)
	elif hit:
		physical_drop = live and armed
		elapsed=0
		pulse_trace.fill(0.)
	elif elapsed>=0:
		elapsed+=1
		if elapsed>120: elapsed=-1
	var age = elapsed-STRIKE
	var pulse = 0.
	if enabled:
		if age>=0 and age<9: pulse=.52
		if age>=17 and age<24: pulse=.26
	if live and armed and physical_drop:
		if pulse>0. and last_pulse==0.:
			Input.start_joy_vibration(joy,pulse*.65,pulse,(9. if age==0 else 7.)/60.)
			motor_active=true
		elif pulse==0. and motor_active:
			Input.stop_joy_vibration(joy)
			motor_active=false
	if elapsed>=0: pulse_trace[elapsed]=pulse
	last_pulse = pulse

func _draw_press():
	var t = clampf(elapsed/float(STRIKE),0.,1.)
	var y = 58.+t*t*102.
	for i in [227,341]:
		draw_rect(Rect2(i,12,8,153),Color("456478"))
	draw_rect(Rect2(209,160,158,21),Color("607e8d"))
	draw_rect(Rect2(189,181,198,11),Color("365367"))
	draw_rect(Rect2(208,159,160,6),MINT)
	draw_rect(Rect2(214,y-44,148,44),Color("de743e"))
	draw_rect(Rect2(214,y-44,148,9),GOLD)
	draw_rect(Rect2(208,y-8,160,8),Color("d4dbdb"))
	for i in 6:
		var p = Vector2(223+i*23,y-12)
		draw_line(p,p+Vector2(12,-19),INK,9)
	var age = elapsed-STRIKE
	if age>=0 and age<14:
		for s in [-1.,1.]:
			for j in 4:
				var v = Vector2(s,-.27*j)
				var from = IMPACT+Vector2(77*s,0)+v*(age*5.)
				draw_line(from,from+v*(24.-age),GOLD,4,true)
	_say(self,Vector2(22,33),"Drop",19,PALE)
	_say(self,Vector2(22,58),"Space",19,GOLD)
	if enabled:
		var status = "Preview"
		if playing:
			status = "Output off"
			if armed: status = "Armed"
			elif Input.get_connected_joypads().is_empty(): status="No pad"
		_say(self,Vector2(401,32),status,19,MINT if armed else GOLD)
		_say(self,Vector2(401,58),"Up to enable",17)
		_say(self,Vector2(401,82),"Down to stop",17)
	draw_rect(Rect2(0,204,576,120),Color("0c1c2c"))
	_say(self,Vector2(18,230),"Motor request",18,PALE)
	_say(self,Vector2(18,261),"Firm",17)
	_say(self,Vector2(18,284),"Light",17)
	_say(self,Vector2(18,307),"Off",17)
	for j in 3:
		draw_line(Vector2(83,300-j*23),Vector2(555,300-j*23),Color("304b60"),1)
	var impact_x = 83.+STRIKE*472./120.
	draw_line(Vector2(impact_x,234),Vector2(impact_x,302),GOLD,2)
	_say(self,Vector2(impact_x-30,229),"Impact",17,GOLD)
	var last = Vector2(83,300)
	for i in range(1,121):
		var next = Vector2(83+i*472./120.,300.-88.*pulse_trace[i])
		draw_line(last,next,MINT,4,true)
		last = next
	draw_circle(Vector2(83+maxi(elapsed,0)*472./120.,300.-88.*last_pulse),5,Color.WHITE)
