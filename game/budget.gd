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


func build(n, side, _vp):
	id = n
	enabled = side
	active_color = MINT if side else GOLD
	if id in [227,230,231,241]:
		trace = GPU.measure(id)


func tick(f, keys, manual):
	if manual:
		cursor = clampi(cursor + keys.x + int(keys.jump), 0, 120)
		gaze = (gaze + Vector2(keys.x, keys.z)).clamp(Vector2(10,10),Vector2(182,76))
	else:
		cursor = mini(f,120)
		gaze = Vector2(96 + 62*sin(f*TAU/150.), 43 - 15*sin(f*TAU/110.))
	queue_redraw()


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
		var prep = trace.pipeline_us
		var first = total(trace.times)
		var t = prep+first
		for i in 2:
			var y = 171+53*i
			var build_here = int(not enabled) == i
			var cost = int(build_here)*prep + i*first
			word(26,y+18,["Load","First use"][i],19)
			rect(139,y,255,22,DARK)
			if build_here:
				rect(139,y,255.*prep/t,22,GOLD)
			if i:
				rect(394-255.*first/t if build_here else 139,y,255.*first/t,22,MINT)
			word(407,y+18,"%.3f ms" % (cost/1000.),19)
		note("Gold   ·   create pipeline        Mint   ·   run scene passes")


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


func generation():
	var ratio = 2 if id == 225 else 4
	var count = ratio if enabled else 1
	var span = 6 if ratio == 2 else 3
	var tick_time = cursor*span/120.
	var shown = floor(tick_time*count)/count
	var u = shown - floor(shown)
	word(20,29,"Model    /    render 30 fps     ·     display %d fps" % (30*count),20)
	strip(42)
	var angle = 0.
	if ratio == 4:
		angle = shown*1.87
		# A linear blend of the two endpoint axes shortens a rotating arm.
		var axis = Vector2.RIGHT.rotated(floor(shown)*1.87).lerp(Vector2.RIGHT.rotated(ceil(shown)*1.87),u)
		angle = axis.angle()
		drone(58+460*shown/span,94,angle,axis.length())
	else:
		drone(58+460*shown/span,94)
	for row in 2:
		var y = 187+row*53
		lane(["Input","Display"][row],y)
		var stride = count if row else 1
		for j in range(span*stride+1):
			var x = 137+402.*j/(span*stride)
			var color = MINT if j%stride else GOLD
			dot(x,y,7,color if j<=tick_time*stride else BLUE)
	var x = 137+402.*tick_time/span
	line(x,167,x,261,WHITE,2)
	note("Mint   ·   estimated pose     /     gold   ·   rendered" if enabled else "Hold each rendered pose until the next input")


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


func buffers():
	# FIFO. A new frame starts as soon as a free slot exists. Process completed
	# draws before a refresh so a frame finished on that tick can be presented.
	var n = 3 if enabled else 2
	var slots = [{"state":"Display","frame":0,"input":0}]
	for j in range(1,n):
		slots.append({"state":"Free","frame":-1,"input":0})
	var q = []
	var working = -1
	var elapsed = cursor/3
	var front = 0
	var serial = 1
	var latency = 0
	for ms in range(elapsed+1):
		if working >= 0 and slots[working].input+6 == ms:
			slots[working].state = "Queued"
			q.append(working)
			working = -1
		if ms>0 and ms%10==0 and q.size():
			slots[front].state = "Free"
			front = q.pop_front()
			slots[front].state = "Display"
			latency = ms-slots[front].input
		if working<0:
			for j in n:
				if slots[j].state == "Free":
					slots[j] = {"state":"Drawing","frame":serial,"input":ms}
					serial += 1
					working = j
					break
	word(20,31,"FIFO model    /    draw 6 ms    ·    refresh 10 ms",20)
	for j in n:
		var slot = slots[j]
		var x = 24+j*182
		word(x,73,"Slot %d" % (j+1),18,GREY)
		rect(x,86,162,104,DARK)
		var color = {"Free":GREY,"Display":MINT,"Drawing":SKY,"Queued":GOLD}[slot.state]
		if slot.state != "Free":
			drone(x+38+slot.frame*12,124,0,.55)
			word(x+12,178,"Picture %d" % slot.frame,16,color)
		rect(x,190,162,5,color)
		word(x,222,slot.state,20,color)
	word(24,260,"%d ms elapsed    /    %d ready in queue" % [elapsed,q.size()],18,GREY)
	note("Shown frame waited %d ms from input" % latency if elapsed>=10 else "Waiting for the first refresh")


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


func stereo():
	# Build a CPU command list once for both eyes or once per eye. The
	# projections stay distinct even when the object loop is shared.
	var passes = [[-1,1]] if enabled else [[-1],[1]]
	for view in 2:
		var x = 15+view*282
		rect(x,18,264,166,SKY)
		rect(x,112,264,72,BLUE)
		word(x+6,208,"Left eye" if not view else "Right eye",18)
	var meshes = [Vector3(-1.6,0,3),Vector3(1.6,0,3),Vector3(.32,0,2),Vector3(-.24,0,1)]
	var visits = 0
	for eyes in passes:
		for obj in meshes:
			visits += 1
			for eye in eyes:
				var x = (147 if eye<0 else 429) + (obj.x-eye*.16)*120/obj.z
				if obj.z==1:
					drone(x,112,0,.84)
				else:
					var r = 46/obj.z
					rect(x-r,118-r,2*r,2*r,Color("a05336"))
					rect(x-r,118-r,2*r,4,GOLD)
					line(x-r,118+r,x+r,118-r,GOLD,4)
	for j in passes.size():
		var x = 15+j*282
		rect(x,224,546 if enabled else 264,38,active_color)
		word(x+15,250,"Both eyes" if enabled else ["Left pass","Right pass"][j],18,DARK)
	note("CPU model   /   %d scene passes    ·    %d object visits" % [passes.size(),visits])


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
