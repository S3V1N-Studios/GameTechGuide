extends Node2D
## Art bench. Fixed frames drive every light, flipbook and particle update.
const STUDIO_IDS = [150,151,152,468,473,505]
const INK = Color("122539")
const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const PALE = Color("d6edef")
const WALL = Rect2(242,0,54,173)
const BEAM = Rect2(240,108,96,24)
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
var crossed = -100
var pressed = false
var elapsed = 0
var playing = false
var joy = -1
var pulse_trace := PackedVector3Array()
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
		503:
			puff_icon = _falloff(64,.34)
			fire_icon = _falloff(48,.02)
		507:
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			plume = Plume.new(BEAM)
			# Both sides start with the same fully lit fire.
			for i in range(-155,0):
				plume.advance(i,false)
		524:
			pulse_trace.resize(121)
			pulse_trace.fill(Vector3.ZERO)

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
		editing = manual
		if enabled and manual:
			speed_limit = clampf(speed_limit+keys.x*.03,.5,4.)
		# Update receivers first so the first visible puff sits at the event.
		smoke.step()
		sparks.step()
	elif id == 504:
		elapsed = 0 if hit else elapsed+int(f>0)
	elif id == 507:
		editing = manual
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

# An emitter owns its particles and a configurable stack of operations.
# A producer can feed a separate emitter through a Godot signal. Each receiver
# gets a copy of the event and can apply a different set of spawn operations.
class Emitter:
	signal event(data: Dictionary)
	var spawn_ops: Array[Callable]
	var update_ops: Array[Callable]
	var particles: Array[Dictionary] = []
	var created := 0
	var retired := 0

	func spawn(payload: Dictionary):
		var m := payload.duplicate()
		m.alive = true
		m.age = 0
		m.alpha = 1.
		for op in spawn_ops:
			op.call(m)
		particles.append(m)
		created += 1

	func step():
		for index in range(particles.size()-1,-1,-1):
			var m := particles[index]
			for op in update_ops:
				op.call(m)
				if not m.alive:
					particles.remove_at(index)
					retired += 1
					break

# Artists can reorder modules in the inspector. The same stack compiles for
# both copies, with only the event module disconnected on the timer side.
enum SparkOp { ACCELERATE, MOVE, BOUNCE, SPEED_EVENT, FADE }
@export var spark_stack: Array[SparkOp] = [
	SparkOp.ACCELERATE, SparkOp.MOVE, SparkOp.BOUNCE, SparkOp.SPEED_EVENT, SparkOp.FADE
]
@export_range(.5,4.,.05) var speed_limit := 2.05
@export var spark_drag := .992
@export var spark_acceleration := Vector2(0,.085)
var sparks: Emitter
var smoke: Emitter
var handoffs := {}
var editing := false

func _burst():
	sparks = Emitter.new()
	smoke = Emitter.new()
	sparks.spawn_ops = [_launch_spark]
	smoke.spawn_ops = [_start_smoke]
	smoke.update_ops = [_float_smoke, _advance_particle, _fade_particle]
	var modules := [_accelerate_spark, _advance_particle, _anvil_contact,
		_emit_slow_event, _fade_particle]
	for stage in spark_stack:
		if stage == SparkOp.SPEED_EVENT:
			if not enabled: continue
			if not sparks.event.is_connected(smoke.spawn):
				sparks.event.connect(smoke.spawn)
		sparks.update_ops.append(modules[stage])
	handoffs.clear()
	rng.seed = 901
	crossed = -100
	for index in 32:
		sparks.spawn({"id":index, "p":Vector2(288,257)})

func _launch_spark(m: Dictionary):
	var power := rng.randf_range(4.55,6.23)
	m.v = Vector2.UP.rotated(rng.randf_range(-.98,.98))*power
	m.fade_after = 50
	m.life = rng.randi_range(83,108)

func _accelerate_spark(m: Dictionary):
	m.v = m.v*spark_drag+spark_acceleration

func _advance_particle(m: Dictionary):
	m.p += m.v

func _anvil_contact(m: Dictionary):
	if m.p.y>257:
		m.p.y = 257.
		m.v.y *= -.38

func _emit_slow_event(m: Dictionary):
	if m.v.length()>=speed_limit: return
	if crossed<0: crossed=elapsed
	var payload := {"id":m.id, "p":m.p, "v":m.v, "tick":elapsed, "threshold":speed_limit}
	handoffs[m.id] = payload
	sparks.event.emit(payload)
	m.alive = false

func _start_smoke(m: Dictionary):
	m.origin = m.p
	m.v *= .55
	m.life = 84
	m.fade_after = 31

func _float_smoke(m: Dictionary):
	m.v = m.v.lerp(Vector2(.45+sin(elapsed*.09)*.23,-.72),.1)

func _fade_particle(m: Dictionary):
	m.alpha = 1.-smoothstep(m.fade_after,m.life,m.age)
	m.alive = m.age<m.life
	m.age += 1

func _draw_sparks():
	draw_rect(Rect2(0,263,576,61),Color("223f54"))
	for i in 14:
		draw_rect(Rect2(i*46,267,36,5),Color("45667a"))
	draw_rect(Rect2(203,259,170,22),Color("7594a3"))
	draw_rect(Rect2(229,281,118,43),Color("38566a"))
	draw_rect(Rect2(207,259,162,4),GOLD)
	for m in smoke.particles:
		var a = .72*m.alpha
		_blob(puff_icon,m.p,9.+m.age*.43,Color(.73,.86,.88,a))
		_blob(puff_icon,m.p+Vector2(-6,-9),6.+m.age*.31,Color(.95,.97,1.,a*.6))
	for m in sparks.particles:
		var a = m.alpha
		_blob(fire_icon,m.p,16.,Color(1.,.38,.06,.45*a))
		draw_line(m.p,m.p-m.v*3.,Color(1.,.54,.12,a),4,true)
		draw_circle(m.p,2.5,Color(1.,.98,.64,a))
	draw_rect(Rect2(0,0,576,52),Color("0c1c2c"))
	var high = elapsed-crossed<18
	var tint = MINT if high else PALE
	if high: draw_rect(Rect2(174,7,185,38),Color("205050"))
	_say(self,Vector2(35,33),"Launch",19,GOLD)
	_say(self,Vector2(144,33),"→",22)
	if enabled:
		_say(self,Vector2(184,33),"Under %.2f px/tick" % speed_limit,17,tint)
	else:
		_say(self,Vector2(208,33),"Run timer",19)
	_say(self,Vector2(372,33),"→",22)
	_say(self,Vector2(419,33),"Emit smoke" if enabled else "Fade out",19,tint)
	if editing:
		draw_rect(Rect2(0,285,576,39),INK)
		_say(self,Vector2(22,310),"Space to launch",17)
		if enabled: _say(self,Vector2(215,310),"Left / right to set the speed limit",17,MINT)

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

# Cell-centered fuel, heat and soot share a staggered velocity grid. Each
# velocity component lives on a face. Zero normal flow keeps gas out of solids.
class Plume:
	const W = 86
	const H = 46
	const SIZE = W*H
	const CELL = 6
	const ORIGIN = Vector2(72,-6)
	const PILOT = Rect2(246,246,84,12)
	const BOWL = Rect2(222,258,132,12)

	var gas := PackedVector3Array()
	var carried := PackedVector3Array()
	var u := PackedFloat32Array()
	var v := PackedFloat32Array()
	var next_u := PackedFloat32Array()
	var next_v := PackedFloat32Array()
	var open_x := PackedFloat32Array()
	var open_y := PackedFloat32Array()
	var pressure_weight := PackedFloat32Array()
	var curl := PackedFloat32Array()
	var fluid := PackedInt32Array()
	var burner := PackedInt32Array()
	var obstacle := PackedInt32Array()
	var fuel_consumed := 0.
	var divergence_in := 0.
	var divergence_out := 0.

	func _init(beam: Rect2):
		gas.resize(SIZE)
		carried.resize(SIZE)
		u.resize(SIZE)
		v.resize(SIZE)
		next_u.resize(SIZE)
		next_v.resize(SIZE)
		open_x.resize(SIZE)
		open_y.resize(SIZE)
		pressure_weight.resize(SIZE)
		curl.resize(SIZE)
		open_x.fill(1.)
		open_y.fill(1.)
		for y in range(1,H-1):
			for x in range(1,W-1):
				var i := y*W+x
				var p := ORIGIN + (Vector2(x,y)+Vector2(.5,.5))*CELL
				if beam.has_point(p) or BOWL.has_point(p):
					open_x[i] = 0.
					open_x[i+1] = 0.
					open_y[i] = 0.
					open_y[i+W] = 0.
					obstacle.append(i)
					continue
				fluid.append(i)
				if PILOT.has_point(p):
					burner.append(i)
		for i in fluid:
			pressure_weight[i] = 1.7/(open_x[i]+open_x[i+1]+open_y[i]+open_y[i+W])

	# Semi-Lagrangian backtraces from the two face centers. Interpolate the
	# perpendicular component from the four surrounding faces of the other grid.
	func _transport_velocity():
		for i in fluid:
			var x := i%W
			var y := i/W
			if open_x[i]:
				var px := clampf(x-u[i],0.,W-1.001)
				var py := clampf(y-.25*(v[i]+v[i-1]+v[i+W]+v[i+W-1]),0.,H-1.001)
				var j := int(px)+int(py)*W
				var dx := px-int(px)
				next_u[i] = lerpf(lerpf(u[j],u[j+1],dx),lerpf(u[j+W],u[j+W+1],dx),py-int(py))
			if open_y[i]:
				var px := clampf(x-.25*(u[i]+u[i+1]+u[i-W]+u[i-W+1]),0.,W-1.001)
				var py := clampf(y-v[i],0.,H-1.001)
				var j := int(px)+int(py)*W
				var dx := px-int(px)
				next_v[i] = lerpf(lerpf(v[j],v[j+1],dx),lerpf(v[j+W],v[j+W+1],dx),py-int(py))
		var tmp := u
		u = next_u
		next_u = tmp
		tmp = v
		v = next_v
		next_v = tmp

	func _forces(gust: bool):
		# Vorticity confinement counters interpolation losses. Eddies come from
		# the current flow, with no prescribed path around either end of the beam.
		for i in fluid:
			curl[i] = .5*(v[i+1]-v[i-1]-u[i+W]+u[i-W])
		var wind_target := .69 if gust else 0.
		var drag := .11 if gust else .045
		for i in fluid:
			var normal := Vector2(absf(curl[i+1])-absf(curl[i-1]),
					absf(curl[i+W])-absf(curl[i-W])).normalized()
			var spin := .28*curl[i]
			var heat := (gas[i].y+gas[i-W].y)*.5
			var soot := (gas[i].z+gas[i-W].z)*.5
			u[i] = open_x[i]*clampf(lerpf(u[i],wind_target,drag)+normal.y*spin,-1.6,1.6)
			v[i] = open_y[i]*clampf(.982*v[i]-.124*heat+.006*soot-normal.x*spin,-1.6,1.6)
		# Supply air at the upwind edge and let rising gas leave at the top.
		for y in range(1,H-1):
			var j := y*W
			u[j+1] = wind_target
			u[j+W-1] = u[j+W-2]
		for x in range(1,W-1):
			v[x+W] = minf(0.,v[x+W*2])
			var bottom := (H-1)*W+x
			v[bottom] = open_y[bottom]*v[bottom-W]

	func _project():
		# Apply each cell's pressure correction directly to its four open faces.
		# Successive over-relaxation drives net outflow toward zero.
		for iteration in 8:
			var residual := 0.
			for i in fluid:
				var divergence := u[i+1]-u[i]+v[i+W]-v[i]
				var correction := divergence*pressure_weight[i]
				u[i] += correction*open_x[i]
				u[i+1] -= correction*open_x[i+1]
				v[i] += correction*open_y[i]
				v[i+W] -= correction*open_y[i+W]
				residual += absf(divergence)
			if iteration==0: divergence_in = residual
			if iteration==7: divergence_out = residual

	func _transport_gas():
		for i in fluid:
			var px := clampf(i%W-.5*(u[i]+u[i+1]),0.,W-1.001)
			var py := clampf(i/W-.5*(v[i]+v[i+W]),0.,H-1.001)
			var j := int(px)+int(py)*W
			var dx := px-int(px)
			var a := gas[j].lerp(gas[j+1],dx)
			var b := gas[j+W].lerp(gas[j+W+1],dx)
			carried[i] = a.lerp(b,py-int(py))
		var tmp := gas
		gas = carried
		carried = tmp

	func _combust(step: int):
		# The pilot injects only fuel and ignition heat. The reaction consumes
		# local fuel and produces all the soot, with an unlimited oxygen supply.
		for i in burner:
			var offset := float(i%W)-35.5
			var pulse := .84+.15*sin(step*.31+offset*.43)+.13*sin(step*.13-offset*.84)
			var feed := pulse*(1.-.011*offset*offset)
			gas[i] = Vector3(maxf(feed,gas[i].x),maxf(.51,gas[i].y),gas[i].z)
		for i in fluid:
			var s := gas[i]
			var burnt := minf(s.x,.043*smoothstep(.18,.52,s.y))
			fuel_consumed += burnt
			gas[i] = Vector3(s.x-burnt, .968*s.y+1.28*burnt, .991*s.z+.93*burnt)

	func advance(step: int, gust: bool):
		_transport_velocity()
		_forces(gust)
		_project()
		_transport_gas()
		_combust(step)

	func image() -> Image:
		# Display cold soot as translucent smoke and hot gas as a flame.
		var pixels := Image.create_empty(W,H,false,Image.FORMAT_RGBA8)
		for i in fluid:
			var s := gas[i]
			if s.y+s.z<.008: continue
			var ember := smoothstep(.32,.58,s.y)
			var smoke := Color(.58,.73,.83).lerp(Color(.88,.95,.98),clampf(s.z,0.,1.))
			var fire := Color("ff4e23").lerp(Color("ffb434"),smoothstep(.64,.95,s.y))
			fire = fire.lerp(Color("ffffbe"),smoothstep(.88,1.18,s.y))
			var color := smoke.lerp(fire,ember)
			color.a = clampf((1.-exp(-2.7*s.z))+.68*ember,0.,1.)
			pixels.set_pixel(i%W,i/W,color)
		return pixels

	func smoke_center() -> float:
		var moment := 0.
		var total := 0.
		for i in fluid:
			moment += (i%W+.5)*gas[i].z
			total += gas[i].z
		return ORIGIN.x+CELL*moment/maxf(total,.0001)

var wind = false
var plume: Plume
var flame_loop: Array[Image] = []
var flame_texture: ImageTexture
var flame_frame: Image
var calm_x := 0.
var gust_x := 0.

func _flow(step:int,pulse:bool):
	wind = pulse
	if enabled or flame_loop.size()<60:
		plume.advance(step,enabled and pulse)
		flame_frame = plume.image()
		if not enabled:
			flame_loop.append(flame_frame)
	else:
		flame_frame = flame_loop[step%60]
	if frame==33: calm_x = plume.smoke_center()
	if frame==64: gust_x = plume.smoke_center()
	if flame_texture:
		flame_texture.update(flame_frame)
	else:
		flame_texture = ImageTexture.create_from_image(flame_frame)

func _draw_brazier():
	for i in range(10):
		draw_line(Vector2(i*64,0),Vector2(i*64,324),Color("162e45"),3)
	draw_texture_rect(flame_texture,Rect2(Plume.ORIGIN,Vector2(Plume.W,Plume.H)*Plume.CELL),false)
	draw_rect(BEAM,Color("5e738e"))
	draw_line(BEAM.position,BEAM.position+Vector2(BEAM.size.x,0),PALE,3)
	draw_line(Vector2(BEAM.position.x,BEAM.end.y),BEAM.end,GOLD,3)
	for i in [250,326]:
		draw_circle(Vector2(i,118),4,INK)
	draw_rect(Rect2(0,302,576,22),Color("203949"))
	draw_colored_polygon(PackedVector2Array([Vector2(221,258),Vector2(355,258),Vector2(331,306),Vector2(245,306)]),Color("3a5163"))
	draw_rect(Rect2(216,259,144,9),GOLD)
	_say(self,Vector2(17,32),"Wind" if wind else "Calm",19,MINT if wind else PALE)
	if editing:
		_say(self,Vector2(17,56),"Hold Space for wind",16,PALE)
	else:
		draw_line(Vector2(18,49),Vector2(156,49),Color("49657c"),5)
		draw_line(Vector2(50,49),Vector2(79,49),MINT,5)
		draw_circle(Vector2(18+clampf(frame/145.,0.,1.)*138.,49),5,Color.WHITE)
	if wind:
		for j in 3:
			var p = Vector2(81.+posmod(frame*3+j*21,46),147+j*30)
			draw_line(p,p+Vector2(64,0),MINT,4,true)
			draw_polyline(PackedVector2Array([p+Vector2(51,-9),p+Vector2(64,0),p+Vector2(51,9)]),MINT,4,true)

# A real Godot command can be checked without trying to vibrate a controller.
# The built-in joypad drivers allocate nonnegative IDs. A and B each read a
# different, disconnected slot in the engine's vibration map during replay.
# Only an explicit action in --play can select a connected device instead.
func _trace_device() -> int:
	return -5241 if enabled else -5240

func _motor_state(device: int) -> Vector3:
	var levels := Input.get_joy_vibration_strength(device)
	return Vector3(levels.x, levels.y, Input.get_joy_vibration_duration(device))

func _set_motor(device: int, age: int):
	match age:
		0: Input.start_joy_vibration(device, .338, .52, 9. / 60.)
		9, 24: Input.stop_joy_vibration(device)
		17: Input.start_joy_vibration(device, .169, .26, 7. / 60.)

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
	if id == 524:
		_stop_motor()
		Input.stop_joy_vibration(_trace_device())

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and id==524:
		_stop_motor()

func _motor_input(f,keys,manual,hit):
	# Only manual play can route commands to a real controller.
	var args := OS.get_cmdline_user_args()
	var live: bool = manual and enabled and DisplayServer.get_name()!="headless" and args.size()==1 and int(args[0])==524
	var was_armed: bool = armed
	if not live or (armed and not Input.get_connected_joypads().has(joy)):
		_stop_motor()
	if manual and not playing:
		playing = true
		elapsed = -1
		pulse_trace.fill(Vector3.ZERO)
	if live:
		if keys.z>0 or Input.is_key_pressed(KEY_DOWN):
			_stop_motor()
		elif keys.z<0 and Input.is_key_pressed(KEY_UP) and not armed:
			for pad in Input.get_connected_joypads():
				if Input.has_joy_vibration(pad):
					joy = pad
					armed = true
					break
	if not manual:
		elapsed = mini(120,f)
	elif hit:
		if motor_active:
			Input.stop_joy_vibration(joy)
			motor_active = false
		physical_drop = live and was_armed and armed and Input.is_key_pressed(KEY_SPACE)
		elapsed=0
		pulse_trace.fill(Vector3.ZERO)
	elif elapsed>=0:
		elapsed+=1
		if elapsed>120: elapsed=-1
	if elapsed < 0: return
	var age := int(elapsed) - STRIKE
	var connected: bool = live and armed and physical_drop
	var device := int(joy) if connected else _trace_device()
	if elapsed == 0:
		Input.stop_joy_vibration(_trace_device())
	if enabled:
		_set_motor(device, age)
	var state := _motor_state(device)
	pulse_trace[elapsed] = state
	motor_active = connected and state.z > 0.

func _draw_channel(channel: int, tint: Color):
	var points := PackedVector2Array()
	for i in range(maxi(0, elapsed) + 1):
		var x := 83. + i * 472. / 120.
		var y := 300. - 101. * pulse_trace[i][channel]
		if i > 0:
			points.append(Vector2(x, points[-1].y))
		points.append(Vector2(x, y))
	if points.size() > 1:
		draw_polyline(points, tint, 3., true)
	draw_circle(points[-1], 4., tint)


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
		var status = "Replay"
		if playing:
			status = "Pad off"
			if armed: status = "Pad on"
			elif not Input.get_connected_joypads().any(Input.has_joy_vibration): status = "No rumble pad"
		_say(self,Vector2(401,32),status,19,MINT if armed else GOLD)
		_say(self,Vector2(401,58),"Up to enable",17)
		_say(self,Vector2(401,82),"Down to stop",17)
	draw_rect(Rect2(0,204,576,120),Color("0c1c2c"))
	_say(self,Vector2(18,230),"Motor commands",18,PALE)
	_say(self,Vector2(319,230),"Heavy motor",17,MINT)
	_say(self,Vector2(448,230),"Light motor",17,GOLD)
	_say(self,Vector2(18,255),"50%",17)
	_say(self,Vector2(18,281),"25%",17)
	_say(self,Vector2(18,307),"Off",17)
	for j in 3:
		draw_line(Vector2(83,300-j*25.25),Vector2(555,300-j*25.25),Color("304b60"),1)
	var impact_x = 83.+STRIKE*472./120.
	draw_line(Vector2(impact_x,234),Vector2(impact_x,302),GOLD,2)
	_say(self,Vector2(impact_x-30,229),"Impact",17,GOLD)
	_draw_channel(0, GOLD)
	_draw_channel(1, MINT)

# These checks inspect the same particle buffers and CPU field that feed the
# view. No draw, controller, or readback from a graphics device is required.
func _verify_emitters() -> bool:
	if sparks.created!=32 or sparks.retired+sparks.particles.size()!=sparks.created:
		return false
	if sparks.event.is_connected(smoke.spawn)!=enabled:
		return false
	if handoffs.size()!=smoke.created or smoke.created!=smoke.particles.size()+smoke.retired:
		return false
	if not enabled:
		if not handoffs.is_empty() or crossed>=0 or sparks.retired==0:
			return false
		for m in sparks.particles:
			if m.alpha>=1. or m.p==Vector2(288,257):
				return false
		return not sparks.particles.is_empty()
	if smoke.particles.is_empty() or crossed<=0 or crossed>=elapsed:
		return false
	for m in sparks.particles:
		if handoffs.has(m.id) or m.v.length()<speed_limit:
			return false
	var moved := false
	var first: int = elapsed
	for m in smoke.particles:
		var source: Dictionary = handoffs[m.id]
		if source.v.length()>=source.threshold or source.p!=m.origin:
			return false
		if m.age!=elapsed-source.tick or m.tick!=source.tick:
			return false
		first = mini(first,source.tick)
		moved = moved or m.p.y<m.origin.y-5.
	return first==crossed and moved

func _verify_flow() -> bool:
	# An isolated, unforced test cell must consume its own fuel, create heat
	# and soot, then travel exactly one cell under unit horizontal velocity.
	var probe := Plume.new(BEAM)
	probe.burner.clear()
	var i := 10*Plume.W+15
	probe.gas[i] = Vector3(1.,1.,0.)
	probe._combust(0)
	var reacted := probe.gas[i]
	if reacted.x>=1. or reacted.y<=1. or reacted.z<=0.:
		return false
	probe.u.fill(1.)
	probe._transport_gas()
	if probe.gas[i+1]!=reacted or probe.gas[i]!=Vector3.ZERO: return false

	# In the replay the pressure solve must reduce outflow, the solid faces
	# must stay closed, and combustion products must reach above the obstacle.
	if plume.fuel_consumed<=0. or plume.divergence_out>=plume.divergence_in:
		return false
	for k in plume.obstacle:
		if plume.gas[k]!=Vector3.ZERO or plume.u[k]!=0. or plume.u[k+1]!=0.:
			return false
		if plume.v[k]!=0. or plume.v[k+Plume.W]!=0.: return false
	var high_smoke := 0.
	var lit_cells := 0
	for k in plume.fluid:
		var s := plume.gas[k]
		if not s.is_finite() or minf(s.x,minf(s.y,s.z))<0.: return false
		if Plume.ORIGIN.y + (k/Plume.W)*Plume.CELL<BEAM.position.y:
			high_smoke += s.z
		var pixel := flame_frame.get_pixel(k%Plume.W,k/Plume.W)
		if pixel.a>.65 and pixel.r>pixel.b+.2: lit_cells+=1
	if high_smoke<1. or lit_cells<8: return false
	if enabled:
		return gust_x>calm_x+24. and flame_loop.is_empty()
	return (flame_loop.size()==60 and flame_frame==flame_loop[frame%60]
		and flame_loop[0].get_data()!=flame_loop[30].get_data())

func verify_implementation() -> bool:
	match id:
		503: return _verify_emitters()
		507: return _verify_flow()
		524:
			if armed or motor_active or physical_drop or joy!=-1 or pulse_trace.size()!=121:
				return false
			if Input.get_connected_joypads().has(_trace_device()): return false
			for t in pulse_trace.size():
				var expected := Vector3.ZERO
				if enabled and t>=40 and t<49: expected=Vector3(.52*.65, .52, .15)
				if enabled and t>=57 and t<64: expected=Vector3(.26*.65, .26, 7./60.)
				if not pulse_trace[t].is_equal_approx(expected): return false
			return _motor_state(_trace_device()) == Vector3.ZERO
		306: return inset.get_width()==320 and lamp.position.is_equal_approx(Vector2(388,192))
		307: return lamp.shadow_enabled==enabled and is_equal_approx(lamp.rotation,.28)
		311:
			for node in get_children():
				if node.material.get_shader_parameter("distance_field")!=enabled: return false
			return get_child_count()==3
		504: return sheet.get_width()==SQUARE*8 and sheet.get_height()==SQUARE and elapsed>=70
		473: return studio.sprite.shaded==enabled and is_equal_approx(studio.sprite.position.x,3.)
		505: return studio.puff.material_override.proximity_fade_enabled==enabled
	return studio!=null and studio.cam.transform.is_finite()
