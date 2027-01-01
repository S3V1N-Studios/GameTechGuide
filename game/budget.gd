extends Node2D
## A timing lab. Traces are measured once and replayed on a common clock.
## Display and scheduling examples advance explicit, deliberately slow models.
const CPU = preload("res://budget_samples.gd")
const GPU = preload("res://budget_gpu.gd")
const INK = Color("122539")
const DARK = Color("0b1a2a")
const BLUE = Color("284968")
const GREY = Color("b7d0e6")
const WHITE = Color("f6fbff")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const SKY = Color("69b2ff")
const RED = Color("ff7459")
var id: int
var enabled: bool
var cursor := 0
var active_color: Color
var trace := {}
var tiles := {}
var gaze := Vector2(98,43)
var font = ThemeDB.fallback_font
var sources := []
var pictures := []
var fifo_sprite: Image
var slots := []
var queue := []
var shown_frames := []
var producing := -1
var front := 0
var serial := 0
var elapsed := -1


func build(n, side, _vp):
	id = n
	enabled = side
	active_color = MINT if side else GOLD
	match id:
		225,293: generate_frames()
		227,230,241: trace = GPU.measure(id)
		231: load_sky()
		300: render_stereo()
		320:
			fifo_sprite = drone_sprite()
			fifo_sprite.resize(64,64,Image.INTERPOLATE_BILINEAR)


func tick(f, keys, manual):
	if manual:
		cursor = clampi(cursor + keys.x + int(keys.jump), 0, 120)
		gaze = (gaze + Vector2(keys.x, keys.z)).clamp(Vector2(10,10),Vector2(182,76))
	else:
		cursor = mini(f,120)
		gaze = Vector2(96 + 62*sin(f*TAU/150.), 43 - 15*sin(f*TAU/110.))
	if id==320:
		advance_buffers(cursor/3)
	if id==231 and f>0 and device!=null:
		use_sky()
	queue_redraw()


func verify_implementation() -> bool:
	match id:
		225,293: return check_generation()
		231: return check_pipeline_cache()
		300: return check_stereo()
		320: return check_buffers()
	return true


func word(x, y, s, size=18, color=WHITE, width=0):
	if width:
		while size > 13 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
			size -= 1
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)


func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)


func line(x,y,u,v,c,thick=2.):
	draw_line(Vector2(x,y),Vector2(u,v),c,thick,true)


func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,c,true,-1,true)


func note(s):
	rect(0,277,576,47,DARK)
	word(20,308,s,19,WHITE,540)


func _draw():
	rect(0,0,576,324,INK)
	if id in [227,230,231,241] and trace.is_empty():
		word(20,155,"Local GPU device required",24)
		return
	match id:
		225,293: generation()
		226,316: history()
		227,323: profile()
		229: overlap()
		230,231: prepared()
		232,299: shading()
		241: dust()
		300: stereo()
		315,317: pacing()
		318: scanout()
		319: refresh()
		320: buffers()
		322: scheduling()
		324: debugger_steps()


func total(arr):
	return arr.reduce(func(a,b): return a+b, 0)


func history():
	var budget = id == 226
	var samples = (CPU.GRID if enabled else CPU.HISTORY.slice(0,16)) if budget else CPU.HISTORY
	var peak = samples.max()/1000.
	var mean = total(samples)/float(samples.size())/1000.
	var ordered = samples.duplicate()
	ordered.sort()
	var p99 = ordered[ceili(.99*ordered.size())-1]/1000.
	word(20,30,"CPU time   /   ms",20)
	word(299,30,"Core Ultra 5 245KF    ·    Godot",16,GREY)
	for i in 4:
		var y = 224-i*54
		line(60,y,540,y,BLUE)
		word(22,y+6,str(i*10),16,GREY)
	var step = 480.0/samples.size()
	if not budget and not enabled:
		rect(60,224-mean*5.4,480,mean*5.4,GOLD)
		word(100,142,"%.3f ms   average" % mean,32,GOLD)
	else:
		for j in samples.size():
			var height = samples[j]*.0054
			var c = active_color if budget else (GOLD if samples[j]>=p99*1000 else MINT)
			rect(60+j*step,224-height,step-3 if budget else 1,height,c)
			if not budget and samples[j] > 16666:
				dot(60+j*step,224-height,4,c)
			if budget:
				word(64+j*step,244,str(j+1),14,GREY)
	if budget:
		var target = 1000./60.
		var y = 224-target*5.4
		draw_dashed_line(Vector2(60,y),Vector2(540,y),WHITE,2.,8.)
		rect(241,y-30,145,26,DARK)
		word(247,y-10,"60 fps  /  16.67 ms",16,WHITE,133)
		word(216,267,"Frame number",16,GREY)
		note("Worst   %.2f ms      ·      %.2f ms %s" % [peak,abs(peak-target),"spare" if peak<target else "over budget"])
	else:
		word(59,249,"1",17,GREY)
		word(230,249,"CPU frame",17,GREY)
		word(508,249,"480",17,GREY)
		note("99th percentile  %.2f ms     /     maximum  %.2f ms" % [p99,peak] if enabled else "One value for 480 frames    ·    %.3f ms" % mean)


func profile():
	var cpu = id == 323
	var names = ["Script","Collisions","Audio mix"] if cpu else ["Sunset","Clouds","Hills"]
	var values = CPU.PARTS if cpu else trace.times
	if cpu:
		word(20,30,"CPU frame 12   /   Core Ultra 5 245KF",20)
		rect(20,44,536,63,DARK)
		for j in 64:
			for k in 64:
				rect(25+j*8.3,49+k*.82,3,.8,BLUE)
		for j in 593:
			dot(25+((j*29+77)%1024)*.518,49+((j*37+33)%1024)*.05,1.4,GOLD)
	else:
		draw_texture_rect(trace.image,Rect2(106,10,364,91),false)
		word(25,122,"512 × 128   /   fixed view   /   "+trace.gpu,16,GREY,531)
	if enabled:
		for j in 3:
			var y = 143+j*42
			var c = GOLD if values[j] == values.max() else SKY
			word(24,y+19,names[j],18,c)
			rect(150,y,253,23,DARK)
			rect(150,y,maxf(2,253.*values[j]/values.max()),23,c)
			word(418,y+19,"%.3f ms" % (values[j]/1000.),18,c)
	else:
		word(24,171,"Total job time",20,GREY)
		rect(25,195,520,24,GOLD)
		word(25,254,"%.3f ms" % (total(values)/1000.),25)
	note("593 shots   /   4,096 targets   /   four voices" if cpu else "GPU passes   ·   includes submission and waits")


func prepared():
	draw_texture(trace.image,Vector2(32,17))
	if id == 230:
		var took = trace.compile[int(enabled)]
		word(32,185,"Saved shader found" if enabled else "No saved shader",24,active_color)
		word(32,232,"%.3f ms" % (took/1000.) if took else "< 0.001 ms",31)
		word(253,231,"lookup" if enabled else "lookup + compile",19,GREY)
		note("Source matched   ·   reused SPIR-V" if enabled else "Source compiled to SPIR-V   ·   stored in memory")
	else:
		var peak = maxi(1,phase_totals.max())
		for i in 2:
			var y = 171+53*i
			var cost = trace.times[i]
			var build_here = int(not trace.ready)==i
			word(26,y+18,["Load","First use"][i],19)
			rect(139,y,255,22,DARK)
			rect(139,y,255.*cost/peak,22,MINT)
			if build_here:
				rect(139,y,255.*trace.pipeline_us/peak,22,GOLD)
			word(407,y+18,"%.3f ms" % (cost/1000.) if cost else "< 0.001 ms",19)
		note("Gold   ·   pipeline creation %.3f ms    /    mint   ·   other work" % (trace.pipeline_us/1000.))


# Use a real local-device pipeline per panel. Both devices receive the same
# SPIR-V. Only the time at which the pipeline enters the cache differs.
class PipelineCache:
	var entries := {}

	func fetch(key, factory: Callable):
		if not entries.has(key):
			entries[key] = factory.call()
		return entries[key]

	func prepare(precache: bool, key, factory: Callable):
		if precache:
			fetch(key,factory)


static var compiled_sky: RDShaderSPIRV
static var phase_totals = [0,0]
static var sky_reference := PackedByteArray()
var device: RenderingDevice
var sky_shader: RID
var sky_buffer: RID
var sky_bindings: RID
var pipeline_cache = PipelineCache.new()
var create_us := 0
var load_us := 0


func build_sky_pipeline() -> RID:
	var start = Time.get_ticks_usec()
	var pipeline = device.compute_pipeline_create(sky_shader)
	create_us = Time.get_ticks_usec()-start
	return pipeline


func load_sky():
	if RenderingServer.get_rendering_device()==null:
		return
	device = RenderingServer.create_local_rendering_device()
	if device==null:
		return
	if compiled_sky==null:
		var source = RDShaderSource.new()
		source.source_compute = GPU.SOURCE
		compiled_sky = device.shader_compile_spirv_from_source(source)
	if not compiled_sky.compile_error_compute.is_empty():
		push_error(compiled_sky.compile_error_compute)
		release_sky()
		return
	sky_shader = device.shader_create_from_spirv(compiled_sky)
	sky_buffer = device.storage_buffer_create(512*128*16)
	var bind := RDUniform.new()
	bind.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
	bind.binding = 0
	bind.add_id(sky_buffer)
	sky_bindings = device.uniform_set_create([bind],sky_shader,0)
	var start = Time.get_ticks_usec()
	pipeline_cache.prepare(enabled,sky_shader,build_sky_pipeline)
	load_us = Time.get_ticks_usec()-start


func use_sky():
	var ready = pipeline_cache.entries.has(sky_shader)
	var start = Time.get_ticks_usec()
	var pipeline = pipeline_cache.fetch(sky_shader,build_sky_pipeline)
	if not device.compute_pipeline_is_valid(pipeline) or ready!=enabled:
		push_error("Sky pipeline was unavailable or prepared at the wrong time")
		release_sky()
		return
	for stage in 3:
		GPU.fire(device,pipeline,sky_bindings,stage)
	var use_us = Time.get_ticks_usec()-start
	var raw = device.buffer_get_data(sky_buffer)
	var img = Image.create_from_data(512,128,false,Image.FORMAT_RGBAF,raw)
	img.convert(Image.FORMAT_RGBA8)
	if not sky_reference.is_empty() and sky_reference!=img.get_data():
		push_error("Sky output differs between cold and prepared pipeline")
	sky_reference = img.get_data()
	trace = {"image":ImageTexture.create_from_image(img),"pipeline_us":create_us,
		"times":[load_us,use_us],"ready":ready}
	phase_totals[int(enabled)] = maxi(load_us,use_us)
	print("BUDGET 231 cached at first use ",ready," load / use us ",trace.times,
		" pipeline creation us ",create_us," on ",device.get_device_name())
	release_sky()


func release_sky():
	if device==null:
		return
	for pipeline in pipeline_cache.entries.values():
		if pipeline.is_valid():
			device.free_rid(pipeline)
	pipeline_cache.entries.clear()
	for rid in [sky_bindings,sky_buffer,sky_shader]:
		if rid.is_valid():
			device.free_rid(rid)
	device.free()
	device = null


func _exit_tree():
	release_sky()


func check_pipeline_cache() -> bool:
	# Exercise the same cache with ordinary objects, so headless tests can
	# verify lookup/creation order without manufacturing timing data.
	var cache = PipelineCache.new()
	var factory = func(): return RefCounted.new()
	cache.prepare(enabled,"sky",factory)
	if cache.entries.has("sky")!=enabled:
		return false
	var first = cache.fetch("sky",factory)
	if cache.fetch("sky",factory)!=first or cache.fetch("other",factory)==first:
		return false
	if RenderingServer.get_rendering_device()!=null:
		return not trace.is_empty() and trace.ready==enabled and trace.times[1]>0
	return true


func dust():
	word(20,31,"512 dust motes    /    step %03d of 120" % cursor,20)
	rect(0,47,576,170,DARK)
	for i in 16:
		rect(i*38,178-sin(i)*19,37,57,BLUE)
	var particles = trace.positions if enabled else trace.cpu
	for i in 512:
		var k = (cursor*512+i)*4
		dot(particles[k],particles[k+1]+24,1+(i%3)*.58, GOLD if i%6 else WHITE)
	rect(0,218,576,59,INK)
	for j in (8 if enabled else 1):
		var span = 67 if enabled else 536
		rect(20+j*span,222,span-4,6,active_color)
	word(20,257,"1 dispatch    /    8 groups of 64" if enabled else "1 script loop    /    512 paths",20,active_color)
	var ms = (trace.gpu_us if enabled else trace.cpu_us)/1000.
	note("%.3f ms   ·   all 120 steps%s" % [ms," including submit and wait" if enabled else " on the CPU"])


# Clock markers and a hand-built delivery drone shared by the display models.
func drone(x,y,ang=0.,scale_factor=1.):
	draw_set_transform(Vector2(x,y),ang,Vector2.ONE*scale_factor)
	line(-41,0,41,0,DARK,11)
	for s in [-1,1]:
		line(0,0,s*35,0,GREY,4)
		dot(s*35,0,13,INK)
		dot(s*35,0,8,MINT if s<0 else GOLD)
		dot(s*35,0,3,WHITE)
	dot(0,0,22,DARK)
	dot(0,0,17,GOLD)
	rect(-9,-9,22,15,INK)
	rect(3,-6,7,7,WHITE)
	draw_set_transform(Vector2.ZERO)


func strip(y=48):
	rect(0,y,576,109,DARK)
	for j in 18:
		var height = 20 + 18*cos(j)
		rect(j*34,y+109-height,32,height,BLUE)
	for j in 9:
		rect(j*68+10,y+104,22,3,GREY)


func lane(title,y):
	word(20,y+6,title,17,GREY)
	line(137,y,539,y,BLUE,4)


# Frame generation starts with two rasterized RGBA buffers and a motion field
# for the moving layer. The stationary background has zero motion. Integer
# frames alone use the sprite geometry. Other frames resample those buffers.
func drone_sprite() -> Image:
	var sprite = Image.create(100,100,false,Image.FORMAT_RGBA8)
	for y in 100:
		for x in 100:
			var p = Vector2(x-49.5,y-49.5)
			var r = p.length()
			var arm = Vector2(absf(p.x)-35,p.y).length()
			var c = Color.TRANSPARENT
			if absf(p.x)<35 and absf(p.y)<6:
				c = GREY if absf(p.y)<2 else INK
			if arm<14:
				c = INK
				if arm<9:
					c = MINT if p.x<0 else GOLD
				if arm<4:
					c = WHITE
			if r<22:
				c = GOLD if r<18 else INK
				if absf(p.y+1)<8 and absf(p.x-1)<12:
					c = INK
				if absf(p.y+2)<4 and absf(p.x-6)<4:
					c = WHITE
			sprite.set_pixel(x,y,c)
	return sprite


func source_image(sprite: Image, pose: Transform2D) -> Image:
	var layer = Image.create(576,108,false,Image.FORMAT_RGBA8)
	var inv = pose.affine_inverse()
	for y in 108:
		for x in range(int(pose.origin.x)-51,int(pose.origin.x)+52):
			var p = inv * Vector2(x+.5,y+.5) + Vector2(50,50)
			if p.x>=0 and p.y>=0 and p.x<100 and p.y<100:
				layer.set_pixel(x,y,sprite.get_pixel(int(p.x),int(p.y)))
	return layer


func synthesize(a: Image,b: Image,motion: Transform2D,t: float) -> Image:
	# Linear screen-space vectors map each A pixel toward its B position.
	# Inverting that map lets us sample both images without leaving holes.
	var to_mid = Transform2D(Vector2.RIGHT.lerp(motion.x,t),
		Vector2.DOWN.lerp(motion.y,t),motion.origin*t)
	var to_a = to_mid.affine_inverse()
	var to_b = motion * to_a
	var result = Image.create(576,108,false,Image.FORMAT_RGBA8)
	var area = a.get_used_rect()
	var center = to_mid * Vector2(area.get_center())
	for y in 108:
		for x in range(maxi(0,int(center.x)-53),mini(576,int(center.x)+54)):
			var q = Vector2(x+.5,y+.5)
			var u = to_a * q
			var v = to_b * q
			if u.x<0 or u.y<0 or u.x>=576 or u.y>=108 or v.x<0 or v.y<0 or v.x>=576 or v.y>=108:
				continue
			var old = a.get_pixel(int(u.x),int(u.y))
			var fresh = b.get_pixel(int(v.x),int(v.y))
			if old.a + fresh.a > 0:
				# Preserve unassociated RGB along the transparent outline.
				var color = old.lerp(fresh,t*fresh.a/lerpf(old.a,fresh.a,t))
				color.a = lerpf(old.a,fresh.a,t)
				result.set_pixel(x,y,color)
	return result


func generate_frames():
	var sprite = drone_sprite()
	var interval = 2 if id==225 else 4
	var n = 12 / interval
	var previous = Transform2D.IDENTITY
	for j in n+1:
		var pose = Transform2D(0. if id==225 else j*1.87,Vector2(58+460.*j/n,54))
		var pixels = source_image(sprite,pose)
		if j>0 and enabled:
			var motion = pose * previous.affine_inverse()
			for i in range(1,interval):
				pictures.append(synthesize(sources.back(),pixels,motion,float(i)/interval))
		sources.append(pixels)
		pictures.append(pixels)
		previous = pose


func generation():
	var span = sources.size()-1
	var ratio = (pictures.size()-1)/span
	var time = cursor*span/120.
	var added = ratio-1
	word(20,29,"%d generated %s between rendered frames" % [
		added,"image" if added==1 else "images"],20,WHITE,536)
	strip(42)
	show_image("drone",pictures[floori(time*ratio)],Vector2(0,42))
	for row in 2:
		var y = 187+row*53
		lane("Output  %d" % pictures.size() if row else "Source  %d" % sources.size(),y)
		var stride = ratio if row else 1
		for j in range(span*stride+1):
			var x = 137+402.*j/(span*stride)
			var color = MINT if j%stride else GOLD
			dot(x,y,7,color if j<=time*stride else BLUE)
	var x = 137+402.*time/span
	line(x,167,x,261,WHITE,2)
	note("Mint   ·   generated image     /     gold   ·   rendered" if enabled else "Hold each image until the next rendered frame")


func check_generation() -> bool:
	var steps = 2 if id==225 else 4
	if sources.size()!=12/steps+1 or pictures.size()!=(13 if enabled else sources.size()):
		return false
	for j in pictures.size():
		var area = pictures[j].get_used_rect()
		if area.size.y<20 or absi(area.get_center().x-roundi(58+460.*j/(pictures.size()-1)))>2:
			return false
		if enabled and j%steps!=0:
			if pictures[j].get_data()==sources[j/steps].get_data():
				return false
		elif pictures[j] != sources[j/steps if enabled else j]:
			return false
	# The vector blend shortens a turning rotor. Translation preserves its height.
	if enabled:
		var middle = pictures[steps/2].get_used_rect()
		if (maxi(middle.size.x,middle.size.y)<64)!=(id==293):
			return false
	return true


func pacing():
	var limiter = id == 317
	var times = (CPU.LIMIT if enabled else CPU.OPEN) if limiter else (CPU.EVEN if enabled else CPU.BURST)
	var duration = 80000 if limiter else 120000
	var hz = 8000000./total(times)
	var title = "Equal distance" if not limiter else ("Cap 100 fps" if enabled else "Uncapped")
	word(20,30,"%s     /     %.1f CPU frames per second" % [title,hz],20)
	strip(43)
	var previous = 0
	var steps = 0
	var t = 0
	var intervals = PackedStringArray()
	lane("CPU frame",182)
	for delta in times:
		t += delta
		if t <= cursor*duration/120.:
			previous = t
			steps += 1
		dot(137+402.*t/duration,182,6,active_color)
		intervals.append("%.1f" % (delta/1000.))
	var x = 36+63.*steps if limiter else 36+504.*previous/duration
	dot(x,98,22,DARK)
	dot(x,98,17,active_color)
	dot(x-5,93,6,WHITE)
	if limiter:
		lane("60 Hz ref.",231)
		for j in 5:
			dot(137+402.*j*1e6/60/duration,231,6,GREY)
	else:
		word(20,243,"Slow replay    /    8 steps in 120 ms",19,GREY)
	var now = 137+402.*cursor/120
	line(now,161,now,250 if limiter else 205,WHITE)
	note("ms      "+"     ".join(intervals))


func scanout():
	var y = 143+int(40*sin(cursor*.06))
	var x = 45+cursor*3.35
	var bottom = x if enabled else x+65
	word(20,32,"Scanout model     /     top to bottom",20,GREY)
	rect(0,54,576,191,SKY)
	dot(460,122,45,Color("ffe0a0"))
	for j in 15:
		var height = 52 - 24*sin(j)
		rect(40*j,220-height,40,height,BLUE)
	rect(0,220,576,34,DARK)
	for row in [[x,54,y-54],[bottom,y,254-y]]:
		if row[2] > 0:
			rect(row[0]-16,row[1],32,row[2],DARK)
			rect(row[0]-12,row[1],24,row[2],GOLD)
			rect(row[0]-10,row[1],5,row[2],WHITE)
	if not enabled:
		draw_dashed_line(Vector2(0,y),Vector2(576,y),RED,3,9)
		var label_x = 25 if x>240 else 397
		rect(label_x,y-16,152,32,DARK)
		word(label_x+11,y+6,"Swap here",19,WHITE)
	note("Next picture waits for a refresh boundary" if enabled else "Newer pole position appears below the tear")


func refresh():
	var ready = [0,13,32,44,60,79,93,110]
	var scans = ready if enabled else range(0,111,10)
	var last = -1
	var shown = 0
	var repeats = 0
	var time = cursor*110./120
	word(20,31,"Model    /    "+("50–100 Hz window" if enabled else "fixed 100 Hz refresh"),20)
	strip(40)
	lane("Ready",181)
	lane("Refresh",233)
	for ms in ready:
		dot(137+402.*ms/110,181,6,SKY)
	for ms in scans:
		var picture = 0
		for frame in ready:
			if frame <= ms:
				picture = frame
		var x = 137+402.*ms/110
		if picture == last:
			repeats += 1
		dot(x,233,7,GOLD if picture==last else MINT)
		last = picture
		if ms <= time:
			shown = picture
	drone(54+shown*4.2,91)
	var marker = 137+402.*time/110
	line(marker,164,marker,254,WHITE)
	note("0–110 ms    /    %d repeated pictures in gold" % repeats)


# Real image buffers. A producer paints a band of a new image each tick
# and publishes the finished slot. A consumer takes the oldest ready image
# every ten producer ticks. The front buffer is immutable until released.
const BAND = 12
const UPDATE_PERIOD = 10
const SLOT_SIZE = Vector2i(162,72)


func start_buffers():
	slots.clear()
	queue.clear()
	shown_frames.clear()
	producing = -1
	front = 0
	serial = 0
	elapsed = -1
	for j in (3 if enabled else 2):
		var pixels = Image.create(SLOT_SIZE.x,SLOT_SIZE.y,false,Image.FORMAT_RGBA8)
		pixels.fill(DARK)
		slots.append({"state":"Free","frame":-1,"pixels":pixels,"input":0,"row":0})
	slots[0].frame = 0
	slots[0].state = "Display"
	while slots[0].row < SLOT_SIZE.y:
		paint_band(slots[0])


func paint_band(slot: Dictionary):
	var target: Image = slot.pixels
	var row: int = slot.row
	var bounds = Rect2i(0,row,SLOT_SIZE.x,BAND)
	target.fill_rect(bounds,Color("1a405d"))
	for j in 13:
		var height = 15+int(10.*cos(j))
		var building = Rect2i(j*14-(slot.frame*4)%14,72-height,13,height)
		var region = bounds.intersection(building)
		if region.has_area():
			target.fill_rect(region,DARK)
	var from = Vector2i(5+slot.frame*16,5)
	var intersection = bounds.intersection(Rect2i(from,fifo_sprite.get_size()))
	if intersection.has_area():
		target.blend_rect(fifo_sprite,Rect2i(intersection.position-from,intersection.size),intersection.position)
	slot.row += BAND


func advance_buffers(to_tick: int):
	if to_tick<elapsed or slots.is_empty():
		start_buffers()
	while elapsed < to_tick:
		elapsed += 1
		if producing>=0:
			var work = slots[producing]
			paint_band(work)
			if work.row==SLOT_SIZE.y:
				work.state = "Queued"
				queue.push_back(producing)
				producing = -1
		if elapsed%UPDATE_PERIOD==0 and not queue.is_empty():
			slots[front].state = "Free"
			front = queue.pop_front()
			slots[front].state = "Display"
			shown_frames.append(slots[front].frame)
		if producing<0:
			for j in slots.size():
				var slot = slots[j]
				if slot.state!="Free":
					continue
				serial += 1
				producing = j
				slot.state = "Drawing"
				slot.frame = serial
				slot.input = elapsed
				slot.row = 0
				slot.pixels.fill(DARK)
				break


func buffers():
	var current = slots[front]
	show_image("front",current.pixels,Vector2(21,13))
	word(203,33,"Screen    /    picture %d" % current.frame,20,MINT)
	word(203,63,"Input age    %d ticks" % (elapsed-current.input),18)
	for j in slots.size():
		var slot = slots[j]
		var x = 21+j*185
		var color = {"Free":GREY,"Display":MINT,"Drawing":SKY,"Queued":GOLD}[slot.state]
		word(x,114,"Slot %d" % (j+1),17,GREY)
		show_image(j,slot.pixels,Vector2(x,123))
		rect(x,195,162,4,color)
		word(x,222,"%s  %d" % [slot.state,slot.frame],17,color)
	word(21,260,"Tick %d      /      %d ready in queue" % [elapsed,queue.size()],18,GREY)
	note("6 ticks to draw    ·    show oldest ready every 10 ticks")


func check_buffers() -> bool:
	if slots.size()!=(3 if enabled else 2) or slots[front].state!="Display":
		return false
	if shown_frames.size()!=elapsed/UPDATE_PERIOD or producing==front or front in queue:
		return false
	for j in shown_frames.size():
		if shown_frames[j]!=j+1:
			return false
	var visible = slots[front]
	if visible.frame!=shown_frames.size() or visible.row!=SLOT_SIZE.y:
		return false
	var expected = {"pixels":Image.create(162,72,false,Image.FORMAT_RGBA8),"row":0,"frame":visible.frame}
	while expected.row<72:
		paint_band(expected)
	if visible.pixels.get_data()!=expected.pixels.get_data():
		return false
	if elapsed==38:
		return queue.size()==(2 if enabled else 1) and visible.input==(12 if enabled else 20)
	return true


func scheduling():
	var lead = 1 if enabled else 17
	var click = 14
	var response = 0
	var queued = 0
	var t = cursor*48./120
	word(20,30,"Model    /    click at 14 ms    ·    8 ms per frame",19)
	strip(41)
	lane("Sample",187)
	lane("Display",233)
	for j in range(1,9):
		var start = j*8
		var sample = start-lead
		var show = start+8
		if sample>=click and response==0:
			response = show
		if sample+1<=t and start>t:
			queued += 1
		var c = MINT if sample>=click else GOLD
		if sample>=0 and sample<=48:
			dot(137+sample*8,187,6,c)
		if show<=48:
			dot(137+show*8,233,6,c)
		if show == response:
			line(137+sample*8,187,137+show*8,233,MINT,3)
	drone(117,93)
	if t>=response:
		line(151,94,463,94,MINT,7)
		dot(463,94,23,WHITE)
	dot(463,94,17,MINT if t>=response else GOLD)
	var x = 137+t*8
	line(x,166,x,254,WHITE)
	note("%d queued    /    click to beam   %d ms" % [queued,response-click])


func overlap():
	var start = 0 if enabled else 8
	var join = maxi(8,start+5)
	var t = cursor*15./120.
	word(20,30,"Queue model    /    equal work    ·    time in ticks",20)
	for i in 3:
		var y = 66+i*60
		word(20,y+22,["Graphics","Compute","Combine"][i],18,GREY)
		rect(142,y,390,32,DARK)
		var a = [0,start,join][i]
		var b = [8,start+5,join+2][i]
		var c = [SKY,GOLD,MINT][i]
		rect(142+26*a,y,(b-a)*26,32,c.darkened(.55))
		rect(142+26*a,y,26*clampf(t-a,0,b-a),32,c)
		word(148+26*a,y+23,["Hills","Dust","Mix"][i],16,INK if t>=b else WHITE)
	for i in range(0,16,5):
		word(136+i*26,251,str(i),16,GREY)
	line(142+t*26,52,142+t*26,226,WHITE,2)
	note("Both jobs ready at %d   /   finished at tick %d" % [join,join+2])


# Software shading. Each tile of this pier scene takes one color evaluation.
# Both the visible mask and the expanded color image use the same tile sizes.
func pier(x:int,y:int):
	if y < 43:
		if Vector2(x-148,y-24).length()<12:
			return Color("ffe898")
		return Color("406aac").lerp(Color("ffc288"), y/43.)
	if y < 60 and y > 43+6*sin(x*.065)+3*cos(x*.21):
		return Color("197e85") if (x+2*y)%13<9 else Color("56bfc3")
	if y < 60:
		return Color("426078")
	if y < 65:
		return Color("edb872")
	if x%19<2 or y%7==0:
		return Color("5a352e")
	return Color("c87948") if (x+3*y)%7<4 else Color("e0a85d")


func show_image(key, img, pos):
	if tiles.has(key):
		tiles[key].update(img)
	else:
		tiles[key] = ImageTexture.create_from_image(img)
	draw_texture(tiles[key], pos)


func shading():
	var moving = id == 299
	var factor = 3 if moving else 2
	var img = Image.create(192,84,false,Image.FORMAT_RGB8)
	var mask = Image.create(192,84,false,Image.FORMAT_RGB8)
	var work = 0
	for y in range(0,84,4):
		for x in range(0,192,4):
			var fine = gaze.distance_to(Vector2(x+2,y+2))<31 if moving else abs(x+2-96)<46
			var size = 1 if fine or not enabled else 4
			mask.fill_rect(Rect2i(x,y,4,4),MINT if size==1 else GOLD)
			for v in range(y,y+4,size):
				for u in range(x,x+4,size):
					img.fill_rect(Rect2i(u,v,size,size),pier(u,v))
					work += 1
	img.resize(192*factor,84*factor,Image.INTERPOLATE_NEAREST)
	show_image("scene",img,Vector2(0,10))
	if moving:
		var p = gaze*3+Vector2(0,10)
		draw_arc(p,93,0,TAU,72,DARK,4,true)
		draw_arc(p,93,0,TAU,72,WHITE,2,true)
		dot(p.x,p.y,11,DARK)
		dot(p.x,p.y,7,WHITE)
		note("Simulated gaze   /   %s color evaluations" % str(work))
	else:
		mask.resize(192,84,Image.INTERPOLATE_NEAREST)
		show_image("mask",mask,Vector2(16,186))
		var crop = img.get_region(Rect2i(304,128,72,36))
		crop.resize(176,88,Image.INTERPOLATE_NEAREST)
		show_image("zoom",crop,Vector2(392,89))
		draw_rect(Rect2(304,138,72,36),WHITE,false,2)
		line(376,138,392,89,WHITE)
		line(376,174,392,177,WHITE)
		word(393,71,"Board detail",18)
		word(227,212,"Mint      1 × 1 pixel",18,MINT)
		word(227,249,"Gold     4 × 4 pixels",18,GOLD)
		note("Software rate mask   /   %d color evaluations" % work)


# Both paths use the same projected quads. A two-view framebuffer routes the
# results to separate array layers using the Vulkan view index. No headset,
# display timings or speed claims are involved.
const EYE_SIZE = Vector2i(264,166)
const STEREO_VERTEX = """#version 450
#extension GL_EXT_multiview : require
layout(push_constant,std430) uniform Camera { vec4 eyes; vec4 prop[4]; } camera;
layout(location=0) out vec2 point;
layout(location=1) flat out int kind;
void main() {
	const vec2 corners[6] = vec2[6](vec2(-1,-1),vec2(1,-1),vec2(1,1),
		vec2(-1,-1),vec2(1,1),vec2(-1,1));
	point = corners[gl_VertexIndex%6];
	kind = gl_VertexIndex/6;
	vec2 coord = point;
	if (kind!=0) {
		vec4 object = camera.prop[kind-1];
		// Eye position changes the projection most for the nearest object.
		float eye = camera.eyes[gl_ViewIndex];
		vec2 xy = object.xy + point*object.w - vec2(eye,0.);
		coord = xy*(camera.eyes.z/object.z)/vec2(132.,83.);
	}
	gl_Position = vec4(coord,0.5,1.);
}
"""
const STEREO_FRAGMENT = """#version 450
layout(location=0) in vec2 point;
layout(location=1) flat in int kind;
layout(location=0) out vec4 result;
void main() {
	vec2 p = point;
	vec2 a = abs(p);
	vec3 dark = vec3(.06,.12,.21);
	vec3 honey = vec3(1.,.72,.21);
	vec3 mint = vec3(.22,.89,.79);
	vec3 c = dark;
	if (kind==0) {
		float h = p.y;
		c = mix(vec3(.26,.51,.84),vec3(1.,.78,.54),clamp(.85+h*.7,0.,1.));
		if(length((p-vec2(.55,-.52))*vec2(1.6,1.)) < .24) c = vec3(1.,.94,.72);
		if (h>.06+.12*sin(p.x*7.)+.05*cos(p.x*17.)) c = vec3(.24,.4,.53);
		if (h>.22) {
			c = vec3(.1,.46,.52);
			if (sin(62.*h+2.*sin(13.*p.x))>.85) c += vec3(.04,.15,.16);
		}
		if (h>.61) {
			c = vec3(.24,.19,.18);
			if (mod((p.x+1.)*8.,1.)<.03 || h<.66) c+=vec3(.44,.28,.12);
		}
	} else if(kind<4) {
		float edge = max(a.x,a.y);
		c = vec3(.53,.26,.13);
		if(mod(p.x+.13,.47)<.042) c*=.6;
		if(abs(a.x-a.y)<.13 || edge>.78) c = vec3(.96,.59,.28);
		if(edge>.94 || length(a-.84)<.067) c=dark;
		if (p.y<-.84 && a.x<.74) c=vec3(1.,.8,.46);
	} else {
		float rotor = length(vec2(a.x-.7,p.y));
		float body = length(p);
		if (body>.49 && rotor>.27 && (a.y>.09 || a.x>.7)) discard;
		if (a.x<.69 && a.y<.05) c = vec3(.78,.9,.93);
		if (rotor<.17) c = p.x<0.?mint:honey;
		if (rotor<.07) c = vec3(1.);
		if (body<.49) c = dark;
		if (body<.41) c = honey;
		if (a.x<.28 && abs(p.y+.02)<.17) c = dark;
		if(abs(a.x-.16)<.046 && abs(p.y+.03)<.08) c=mint;
	}
	result = vec4(c,1.);
}
"""
const PROP_DATA = [
	-1.65,.84,3.2,.53,
	1.65,.84,3.2,.53,
	.36,.68,2.1,.46,
	-.16,-.12,1.1,.37
]
const EYE_X = [-.12,.12]
const FOCAL = 144.
static var eye_results = []


func stereo_constants(first_eye: int) -> PackedFloat32Array:
	var params = PackedFloat32Array([EYE_X[first_eye],EYE_X[1],FOCAL,0.])
	params.append_array(PackedFloat32Array(PROP_DATA))
	return params


func draw_eyes(rd: RenderingDevice, shader: RID, views: int) -> Dictionary:
	var pair = {"images":[],"draws":0}
	var fmt = RDTextureFormat.new()
	fmt.texture_type = RenderingDevice.TEXTURE_TYPE_2D_ARRAY if views==2 else RenderingDevice.TEXTURE_TYPE_2D
	fmt.format = RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	fmt.width = EYE_SIZE.x
	fmt.height = EYE_SIZE.y
	fmt.array_layers = views
	fmt.usage_bits = RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT
	var color = rd.texture_create(fmt,RDTextureView.new())
	var fb = rd.framebuffer_create([color],RenderingDevice.INVALID_FORMAT_ID,views)
	if not fb.is_valid():
		rd.free_rid(color)
		push_error("Could not create a %d-view framebuffer" % views)
		return {}
	var blend = RDPipelineColorBlendState.new()
	blend.attachments = [RDPipelineColorBlendStateAttachment.new()]
	var raster = RDPipelineRasterizationState.new()
	raster.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	var pipeline = rd.render_pipeline_create(shader,rd.framebuffer_get_format(fb),
		RenderingDevice.INVALID_FORMAT_ID,RenderingDevice.RENDER_PRIMITIVE_TRIANGLES,raster,
		RDPipelineMultisampleState.new(),RDPipelineDepthStencilState.new(),blend)
	if not pipeline.is_valid():
		rd.free_rid(fb)
		rd.free_rid(color)
		push_error("Could not create stereo graphics pipeline")
		return {}
	for first in range(0,2,views):
		var constants = stereo_constants(first).to_byte_array()
		var list = rd.draw_list_begin(fb,RenderingDevice.DRAW_CLEAR_COLOR_0,[INK])
		rd.draw_list_bind_render_pipeline(list,pipeline)
		rd.draw_list_set_push_constant(list,constants,constants.size())
		rd.draw_list_draw(list,false,1,30)
		rd.draw_list_end()
		pair.draws += 1
		rd.submit()
		rd.sync()
		for layer in views:
			var bytes = rd.texture_get_data(color,layer)
			pair.images.append(Image.create_from_data(264,166,false,Image.FORMAT_RGBA8,bytes))
	for resource in [pipeline,fb,color]:
		rd.free_rid(resource)
	return pair


func render_stereo():
	if RenderingServer.get_rendering_device()==null or eye_results.size()==2:
		return
	var rd = RenderingServer.create_local_rendering_device()
	if rd==null:
		return
	var program = RDShaderSource.new()
	program.source_vertex = STEREO_VERTEX
	program.source_fragment = STEREO_FRAGMENT
	var code = rd.shader_compile_spirv_from_source(program)
	var error = code.compile_error_vertex+code.compile_error_fragment
	if not error.is_empty():
		push_error(error)
		rd.free()
		return
	var shader = rd.shader_create_from_spirv(code)
	var separate = draw_eyes(rd,shader,1)
	var shared = draw_eyes(rd,shader,2)
	rd.free_rid(shader)
	rd.free()
	if separate.is_empty() or shared.is_empty():
		return
	var left = shared.images[0].get_data()
	var right = shared.images[1].get_data()
	if left==right or left!=separate.images[0].get_data() or right!=separate.images[1].get_data():
		push_error("Stereo check failed. Expected distinct eyes and identical A/B pixels for each eye.")
		return
	print("BUDGET 300 left and right differ, matched both multiview layers to separate draws. Draws ",
		separate.draws," / ",shared.draws)
	eye_results = [separate,shared]


func stereo():
	if eye_results.size()!=2:
		word(20,155,"Multiview GPU required",24)
		return
	var pair = eye_results[int(enabled)]
	for view in 2:
		var x = 15+view*282
		show_image(view,pair.images[view],Vector2(x,18))
		word(x+6,208,"Left eye" if not view else "Right eye",18)
	for j in pair.draws:
		var x = 15+j*282
		rect(x,224,546 if enabled else 264,38,active_color)
		word(x+15,250,"Both eyes in one draw" if enabled else ["Left draw","Right draw"][j],18,DARK)
	note("Two eye images    /    %d GPU draw%s" % [pair.draws,"s" if pair.draws>1 else ""])


func check_stereo() -> bool:
	# Validate actual push constants on CPU. render_stereo also compares
	# the two pairs of GPU readbacks, including both array layers.
	var left = stereo_constants(0)
	var right = stereo_constants(1)
	if left.size()!=20 or right.size()!=20 or left[1]!=right[0] or left[0]>=right[0]:
		return false
	var near_shift = (right[0]-left[0])*left[2]/left[18]
	var far_shift = (right[0]-left[0])*left[2]/left[6]
	if near_shift<30.0 or far_shift>11.0 or far_shift<=0.0:
		return false
	if RenderingServer.get_rendering_device()!=null:
		return eye_results.size()==2 and eye_results[0].draws==2 and eye_results[1].draws==1
	return true


func debugger_steps():
	# Replay an ordered list of draw records with one wrong material binding.
	var commands = [[0,0,0],[1,0,0],[2,0,0],[0,1,0],[1,1,1],[2,1,0]]
	var step = 6
	if enabled:
		step = 4 if cursor<45 else 5
	word(20,33,"Draw replay   /   command %d of 6" % step,20)
	rect(19,52,313,205,DARK)
	for j in step:
		var cmd = commands[j]
		tile(27+cmd[0]*101,59+cmd[1]*97,cmd[2])
	if enabled:
		draw_rect(Rect2(124,152,101,97),WHITE,false,3)
		word(357,84,"Bound texture",18)
		tile(361,101,commands[step-1][2])
		word(359,227,"Checker" if step==5 else "Wood",20,GOLD)
	else:
		word(356,126,"Final image",20,GREY)
		word(356,159,"6 draws",20,GREY)
	note(("Draw 5 binds the checker" if step==5 else "Pause before the center board") if enabled else "One panel has the wrong texture")


func tile(x,y,pattern):
	if pattern:
		for v in 6:
			for u in 6:
				rect(x+16*u,y+15*v,16,15,Color("ed4890") if (u+v)%2 else INK)
	else:
		rect(x,y,96,90,Color("b66b3b"))
		for i in 4:
			rect(x+1+24*i,y+1,19,87,Color("884432"))
		line(x+8,y+78,x+86,y+11,GOLD,8)
		line(x+8,y+11,x+86,y+78,GOLD,8)
		for i in [6,80]:
			rect(x,y+i,96,5,Color("ffd58a"))
