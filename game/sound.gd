extends Node2D
## Each simulation tick mixes 400 stereo samples. The meters, the optional
## live Tab monitor and the two WAV exports all read this same block.
const Effects = preload("res://sound_fx.gd")
const RATE := Effects.RATE
const BLOCK := RATE / 60
const LAST := 180
const BOOTS := ["boot", "scuff", "heel"]
const SOURCES := ["Wind", "Surf", "Motor", "Alert"]
const PRIORITY := [2, 1, 3, 4]
var id: int
var enabled: bool
var fx
var playing := false
var output: AudioStreamGeneratorPlayback
var pcm := PackedByteArray()
var rng := RandomNumberGenerator.new()
var f := 0
var walker := 68.0
var walking := true
var facing := 1.0
var steps := 0
var step_at := -100
var contact := 0.0
var take := 0
var surface := "boot"
var source := 288.0
var distance_m := 0.0
var side_pan := 0.0
var cone := 1.0
var blocked := false
var tunnel_tap := false
var throttle := 0.0
var hz := 0.0
var phase := 0.0
var detector := 0.0
var duck := 1.0
var low := 0.0
var low2 := 0.0
var cut := 0.0
var wind_lp := 0.0
var wave_lp := 0.0
var sfx_gain := 1.0
var voice_gain := 1.0
var slots := [0,1,2]
var active_alert := false
var peak := 0.0
var rms := 0.0
var reading1 := -1.0
var reading2 := -1.0
var meter1 := 0.0
var meter2 := 0.0
var trace1 := PackedFloat32Array()
var trace2 := PackedFloat32Array()


func build(n, side, _vp):
	id = n
	enabled = side
	fx = Effects.new(id)
	rng.seed = 840186
	if id in [566, 576]:
		walker = 288.0
	if id == 572:
		source = 40.0
	playing = DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() < 2
	if playing:
		var player := AudioStreamPlayer.new()
		var channel := AudioStreamGenerator.new()
		channel.mix_rate = RATE
		channel.buffer_length = 0.18
		player.stream = channel
		add_child(player)
		player.play()
		output = player.get_stream_playback()


func save_audio(path: String) -> Error:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = RATE
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = true
	wav.data = pcm
	return wav.save_to_wav(path)


func tick(frame, keys, manual):
	f = frame
	var t := clampf(f / float(LAST), 0, 1)
	var travel := t
	if id == 577:
		travel = (mini(f, 45) + clampi(f - 135, 0, 45)) / 90.0
	var before := walker
	if manual:
		walker = clampf(walker + keys.x * 3.4, 33.0, 543.0)
	elif id not in [415, 419, 566, 572, 576, 581]:
		walker = lerpf(68.0, 508.0, travel)
	walking = absf(before - walker) > 0.001
	if walking:
		facing = signf(walker - before)
	if id in [418, 575, 577, 578] and walking:
		# Latch the contact position and sample until the next landing.
		if steps % 30 == 4:
			step_at = f
			contact = walker + facing * 9
			take = (steps / 30) % 3 if id == 418 and enabled else 0
			surface = "stone" if id == 575 and enabled and contact >= 288 else BOOTS[take]
		steps += 1
	if id in [566, 576]:
		source = lerpf(52, 524, t)
	elif id == 568:
		source = 485
	elif id == 572:
		throttle = clampf(float(keys.x), 0, 1) if manual else sin(PI * t) ** 2
		source = minf(535, source + 0.75 + 3.95 * throttle)
		hz = 82 + (throttle * 158 if enabled else 0.0)
	if id == 576:
		# Constant source velocity parallel to the pier, 30 m off its edge.
		var x := 90 * (f / 60.0 - 1.5)
		var radial := 90 * x / sqrt(x * x + 900) if f <= LAST else 0.0
		hz = 440.0 * 343.0 / (343.0 + radial) if enabled else 440.0
	distance_m = Vector2((walker - source) / 50.0, 1.0).length()
	side_pan = clampf((source - walker) / 246.0, -0.96, 0.96) if id == 566 and enabled else 0.0
	cone = 0.10 + 0.90 * smoothstep(0.45, 0.80, (walker - source) / 50.0 / distance_m)
	blocked = walker < 264 and source > 264
	if id == 569 and f in [15, 100]:
		tunnel_tap = enabled and walker > 288
	active_alert = f % 180 >= 50 and f % 180 < 125
	if id == 419:
		slots = [0,1,2,3] if active_alert else [0,1,2]
		slots.sort_custom(func(a,b): return PRIORITY[a] > PRIORITY[b])
		if enabled:
			slots.resize(2)
	if id == 415:
		sfx_gain = 1.0 - 0.89 * smoothstep(30, 72, f) * (1.0 - smoothstep(120, 162, f))
		voice_gain = 1.0 if enabled else sfx_gain
	_mix()
	if id in [412,413]:
		if f == 10:
			reading1 = rms
		if f == (90 if id == 412 else 170):
			reading2 = rms
	queue_redraw()


func _sample(a: PackedFloat32Array, index: int) -> float:
	return a[index] if index >= 0 and index < a.size() else 0.0


func _mix():
	var buffer := PackedVector2Array()
	var monitor := playing and enabled == Input.is_key_pressed(KEY_TAB)
	var offset := pcm.size()
	if playing:
		buffer.resize(BLOCK)
	else:
		pcm.resize(offset + BLOCK * 4)
	var a := 0.0
	var b := 0.0
	var energy := 0.0
	var left_gain := sqrt(1.0 - side_pan)
	var right_gain := sqrt(1.0 + side_pan)
	var gain := 1.0
	if enabled:
		match id:
			412: gain = 1.0 / distance_m
			413: gain = cone
			574: gain = 0.065 + 0.935 * smoothstep(1.0, 3.6, distance_m)
	var weather := id in [415, 419, 574, 577, 581]
	peak = 0.0
	for i in BLOCK:
		var index := f * BLOCK + i
		var time := index / float(RATE)
		var wind := 0.0
		var wave := 0.0
		if weather:
			wind_lp += 0.20 * (rng.randf_range(-1.0, 1.0) - wind_lp)
			wave_lp += 0.68 * (rng.randf_range(-1.0, 1.0) - wave_lp)
			wind = wind_lp * (0.48 + 0.065 * sin(5.7 * time))
			wave = wave_lp * (0.14 + 0.105 * cos(4.9 * time))
		var sample := 0.0
		var first := 0.0
		var second := 0.0
		match id:
			412, 413:
				var p := time * TAU * 300.0
				sample = (0.31 * sin(p) + 0.10 * sin(2 * p) + 0.045 * sin(3 * p)) * gain
			414:
				sample = fx.clips["soft" if enabled else "click"][posmod(index - 5 * BLOCK, RATE / 2)]
			415, 581:
				first = 0.66 * _sample(fx.speech, index - 45 * BLOCK)
				if id == 581:
					# The actual voice samples feed the detector, including gaps.
					detector = maxf(absf(first), detector * 0.99936)
					var target := 1.0 - 0.94 * smoothstep(0.015, 0.095, detector)
					duck += (target - duck) * (0.012 if target < duck else 0.00024)
					sfx_gain = duck if enabled else 1.0
				if enabled:
					second = (wind + wave) * sfx_gain
					sample = first + second
				else:
					sample = (first + wind + wave) * voice_gain
					first *= voice_gain
					second = (wind + wave) * voice_gain
			416:
				sample = fx.clips["compressed" if enabled else "dry"][posmod(index - 5 * BLOCK, RATE)]
			417:
				sample = fx.clips["limited" if enabled else "hit"][posmod(index - 5 * BLOCK, 45 * BLOCK)]
			418, 575, 577, 578:
				var since := (f - step_at) * BLOCK + i
				first = _sample(fx.clips[surface], since)
				if enabled and id == 577:
					second = wind + wave
				if enabled and id == 578:
					second = _sample(fx.clips.buckle, since)
				sample = first + second
			419:
				for slot in slots:
					match slot:
						0: sample += wind * 0.75
						1: sample += wave
						2: sample += 0.11 * sin(TAU * 116 * time) + 0.07 * sin(TAU * 232 * time)
						3:
							var edge := mini((f % 180 - 50) * BLOCK + i, (125 - f % 180) * BLOCK - i)
							sample += 0.16 * sin(TAU * 768 * time) * minf(1.0, edge / 96.0)
			566, 568, 574:
				first = fx.clips.bell[posmod(index - 5 * BLOCK, RATE / 2)]
				if id == 568:
					cut += 0.084 * (first - cut)
					if blocked and enabled:
						first = cut
				if id == 574:
					first *= 0.33
					second = wind * gain
				sample = first + second
			569:
				var age := (f - (100 if f >= 100 else 15)) * BLOCK + i
				sample = _sample(fx.clips["tunnel" if tunnel_tap else "tap"], age)
			572, 576:
				phase = fmod(phase + TAU * hz / RATE, TAU)
				sample = 0.23 * sin(phase)
				if id == 572:
					sample += 0.09 * sin(phase * 2) + 0.062 * sin(phase * 4) + 0.04 * rng.randf_range(-1, 1)
			582:
				var age := (f % 60 - 20) * BLOCK + i
				sample = _sample(fx.clips.slam, age)
				if enabled:
					sample += _sample(fx.clips.sub, age)
		if f == 0 or f == LAST:
			sample *= minf(1.0, (i if f == 0 else BLOCK - i) / 96.0)
		var left := roundi(clampf(sample * left_gain, -1, 1) * 32767)
		var right := roundi(clampf(sample * right_gain, -1, 1) * 32767)
		var l := left / 32767.0
		var r := right / 32767.0
		if playing:
			buffer[i] = Vector2(l, r) if monitor else Vector2.ZERO
		else:
			pcm.encode_s16(offset + i * 4, left)
			pcm.encode_s16(offset + i * 4 + 2, right)
		peak = maxf(peak, maxf(absf(l), absf(r)))
		energy += (l * l + r * r) * 0.5
		match id:
			414, 568, 582:
				var coeff := 0.021 if id == 582 else 0.23
				low += coeff * (l - low)
				low2 += coeff * (low - low2)
				first = low if id == 414 else l
				second = low2 if id == 582 else l - low
			566:
				first = l
				second = r
		a += first * first
		b += second * second
	if playing and output and output.can_push_buffer(BLOCK):
		output.push_buffer(buffer)
	rms = sqrt(energy / BLOCK)
	var value1 := sqrt(a / BLOCK)
	var value2 := sqrt(b / BLOCK)
	meter1 = maxf(meter1 * 0.925, value1)
	meter2 = maxf(meter2 * 0.925, value2)
	var point := peak
	var other := 0.0
	match id:
		412, 413:
			point = rms
		415, 574, 581:
			point = value1
			other = value2
		572:
			point = (hz - 55.0) / 205
			other = (throttle * 0.83 + 0.04)
		576:
			point = (hz - 300.0) / 350.0
	trace1.append(point)
	trace2.append(other)
	if trace1.size() > LAST + 1:
		trace1.remove_at(0)
		trace2.remove_at(0)


const INK := Color("122539")
const DARK := Color("0b1b2b")
const TRACK := Color("304d60")
const GOLD := Color("ffb83e")
const MINT := Color("39dfc6")
const PALE := Color("badae2")
const WHITE := Color("f8fbff")
const CORAL := Color("ff7249")


func _box(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), c)


func _line(x, y, x2, y2, color, weight = 2.0):
	draw_line(Vector2(x,y), Vector2(x2,y2), color, weight, true)


func _dot(x, y, r, c):
	draw_circle(Vector2(x,y), r, c, true, -1, true)


func _poly(points, c):
	var p := PackedVector2Array()
	for i in range(0, points.size(), 2):
		p.append(Vector2(points[i], points[i+1]))
	draw_colored_polygon(p, c)


func _text(x, y, w, message, color = WHITE, size = 18):
	var font := ThemeDB.fallback_font
	while size > 13 and font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > w:
		size -= 1
	draw_string(font, Vector2(x-w*0.5, y+size*0.35), message, HORIZONTAL_ALIGNMENT_CENTER, w, size, color)


func _badge(x, y, w, message, color = WHITE, bg = INK):
	_box(x-w*0.5+7, y-15, w-14, 30, bg)
	for dx in [-1,1]:
		_box(x+dx*(w*0.5-4)-4, y-8, 8, 16, bg)
		for dy in [-1,1]:
			_dot(x+dx*(w*0.5-7), y+dy*8, 7, bg)
	_text(x,y,w-12,message,color,17)


func _pier():
	_box(0,0,576,210,Color("316887"))
	_box(0,55,576,85,Color("4186a1"))
	# Leave the moving bell, alert lamp and press meter on a clear background.
	if id not in [419, 566]:
		var sun_x := 391 if id in [414,416,417,568,582] else 459
		_dot(sun_x,74,36,Color("ffc573"))
		_dot(sun_x,74,30,Color("ffdc98"))
	for i in 4:
		var y := 42 + i * 18
		var x := (81 + i*169 + f*0.07)
		_line(x-42,y,x+18,y,Color("74acba"),3)
		_line(x-16,y+5,x+51,y+5,Color("74acba"),2)
	for i in 8:
		var x := i*83
		var y := 82 + (i*19) % 32
		_poly([x-64,142,x,y,x+76,142], Color("346580"))
		_poly([x-37,142,x+50,y+15,x+139,142], Color("244d66"))
	if id not in [415,419,566,581]:
		_poly([43,129,50,73,62,73,70,129], Color("bcd6cf"))
		_poly([46,107,48,94,65,94,67,107], Color("d76c45"))
		_box(46,69,20,10,INK)
		_box(50,70,12,7,GOLD)
		_poly([42,69,56,60,70,69], INK)
	_box(0,130,576,60,Color("195971"))
	for i in 24:
		var x := fposmod(i*73.0 - f*(0.3+0.12*(i%3)), 625.0) - 45.0
		var y := 135 + (i*13)%43
		_line(x,y,x+16+i%5*6,y,Color("499da8"),2)
	for i in 12:
		var x := 11 + i * 53
		_box(x,152,7,30,Color("253c50"))
		_box(x,152,7,4,Color("9c7650"))
	_box(0,158,576,4,Color("263f51"))
	for i in 16:
		var x := i*36
		var stone := id == 575 and x >= 288
		_box(x,181,36,27,INK)
		_box(x,181,35,23,Color("697f8c") if stone else Color("87513a"))
		_box(x,181,35,6,Color("b6cad1") if stone else Color("e8a356"))
		if stone:
			_line(x+5,190,x+18,190,Color("98afbb"))
			_line(x+24,198,x+32,198,Color("98afbb"))
		else:
			_dot(x+7,195,2,INK)
			_line(x+15,195,x+30,195,Color("a66744"))


func _courier(x, y, moving):
	var gait := (steps - 5) * PI / 30 if id in [418,575,577,578] else f * PI / 21
	var leg := cos(gait) if moving else 0.0
	var bob := 3 * absf(sin(gait)) if moving else 0.0
	draw_set_transform(Vector2(x,y),0,Vector2(facing,1))
	_line(-20,0,19,0,Color("122539a0"),5)
	for side in [-1,1]:
		var foot: float = 4*side + 6*leg*side
		var lift := maxf(0,sin(gait)*side*7) if moving else 0.0
		_line(0,-21-bob,foot,-5-lift,INK,8)
		_line(foot-3,-3-lift,foot+7,-3-lift,Color("302a34"),6)
	_box(-19,-40-bob,14,22,Color("754134"))
	_box(-20,-38-bob,10,5,GOLD)
	_poly([-10,-42-bob,9,-42-bob,13,-17-bob,-12,-17-bob],CORAL)
	_box(-12,-23-bob,24,4,Color("733d32"))
	_box(4,-24-bob,6,6,GOLD)
	_line(0,-36-bob,4-10*leg,-25-bob,Color("c4442c"),8)
	_dot(4-10*leg,-24-bob,5,INK)
	_poly([-5,-41-bob,-33,-47-bob+3*sin(f*0.25),-31,-40-bob,-8,-36-bob], MINT)
	_dot(0,-53-bob,17,INK)
	_dot(0,-53-bob,15,GOLD)
	_box(-3,-59-bob,20,14,INK)
	_dot(15,-52-bob,7,INK)
	_box(6,-55-bob,3,6,MINT)
	_box(14,-55-bob,3,6,MINT)
	_line(-15,-61-bob,19,-61-bob,Color("ffe192"),4)
	_line(-9,-40-bob,12,-40-bob,MINT,6)
	draw_set_transform(Vector2.ZERO)


func _waves(x, y, power, color = GOLD):
	for i in 3:
		var radius := i * 9 + 18
		if i * 0.15 < power:
			draw_arc(Vector2(x,y),radius,-0.67,0.67,18,color,3.5,true)


func _horn():
	if id == 413:
		if enabled:
			_poly([300,92,565,49,565,176],Color("ffbe404a"))
			_line(300,92,565,49,GOLD,2)
			_line(300,92,565,176,GOLD,2)
		else:
			for radius in [70,128,186,244]:
				var edge := asin(minf(1., 87. / radius))
				draw_arc(Vector2(288,92),radius,PI-edge,TAU+edge,100,Color("ffce7c99"),2,true)
		_badge(85,26,132,"Rear",GOLD if walker < 288 else PALE)
		_badge(491,26,132,"Front",GOLD if walker >= 288 else PALE)
		_badge(288,26,202,"Angle changes gain" if enabled else "Equal all around")
	else:
		_badge(99,26,165,"Steady horn")
		_badge(487,26,144,"%.1f m" % distance_m,MINT)
		_line(walker,105,288,105,PALE,2)
		_dot(walker,105,4,MINT)
		_dot(288,105,4,GOLD)
	_box(282,92,12,89,INK)
	_box(284,102,4,76,TRACK)
	_box(264,173,48,8,INK)
	_box(253,79,25,26,INK)
	_box(257,83,23,18,Color("ee7b30"))
	_poly([268,82,317,61,317,123,268,102],GOLD)
	_poly([268,96,317,103,317,123,268,102],Color("dc6d26"))
	_line(315,61,315,123,INK,8)
	_line(311,62,311,122,Color("ffe298"),4)
	_waves(308,92,1.0)
	if not enabled or id == 412:
		draw_set_transform(Vector2(259,92),0,Vector2(-1,1))
		_waves(0,0,1.0)
		draw_set_transform(Vector2.ZERO)
	_courier(walker,180,walking)


func _bell(x,y):
	_box(x-3,42,6,y-42,INK)
	_dot(x,y-12,6,GOLD)
	_dot(x,y+13,5,INK)
	_poly([x-19,y+11,x-12,y+1,x-10,y-13,x+10,y-13,x+12,y+1,x+19,y+11],GOLD)
	_box(x-18,y+7,36,5,Color("ee803a"))
	_box(x-8,y-9,4,12,Color("fff0bb"))
	_waves(x+9,y,1.0 - posmod(f-5,30)/29.0)


func _breeze():
	for i in 4:
		var x := fposmod(i*161-f*2.1,680.0) - 45.0
		var y := 60+i*25
		_line(x,y,x+49,y,PALE,2)
		draw_arc(Vector2(x,y-6),6,PI/2,PI*2,14,PALE,2,true)


func _signal():
	if id == 574:
		_breeze()
		_badge(109,25,189,"Wind and signal")
		_badge(484,25,146,"%.1f m" % distance_m,MINT)
	elif id == 568:
		_badge(140,25,243,"Path blocked" if blocked else "Path clear",GOLD if blocked else MINT)
		_box(248,72,32,109,INK)
		_box(252,76,24,105,Color("a25c38"))
		for j in 6:
			_box(252,78+j*17,24,3,Color("f2bb69"))
		var color := GOLD if blocked else MINT
		_line(walker,127,source,76,color,4)
		if blocked:
			var y := lerpf(127,76,(264-walker)/(source-walker))
			_dot(264,y,10,INK)
			_line(259,y-5,269,y+5,GOLD,3)
			_line(259,y+5,269,y-5,GOLD,3)
	else:
		_badge(70,23,104,"Left",MINT)
		_badge(506,23,104,"Right",GOLD)
		_badge(288,23,202,"Headphone test")
		_line(0,48,576,48,INK,3)
		_box(source-13,42,26,12,INK)
		_dot(source-7,48,4,GOLD)
		_dot(source+7,48,4,GOLD)
		_line(walker,127,source,76,PALE,2)
	if id != 566:
		_box(source-42,46,7,135,INK)
		_box(source-42,42,52,7,INK)
	_bell(source,76)
	_courier(walker,180,walking)


func _tunnel():
	_box(288,30,288,151,Color("173044"))
	for i in 8:
		var x := 288+i*36
		_box(x,30,35,23,Color("4e697b"))
		_box(x,30,35,4,Color("90adbb"))
		_box(x,163,35,18,Color("345369"))
	for i in 4:
		var x := 288+i*81
		_box(x,52,12,129,TRACK)
		_poly([x+11,53,x+33,53,x+11,76],TRACK)
		_box(x+20,53,32,4,GOLD)
		_poly([x+20,57,x+52,57,x+75,174,x,174],Color("ffe5980f"))
	_line(288,41,288,182,GOLD,4)
	_badge(141,26,147,"Open air")
	_badge(424,26,176,"Tunnel",GOLD)
	var age := f - (100 if f >= 100 else 15)
	if age >= 0 and age < 72:
		var x := 312 if f >= 100 else 105
		if peak > 0.0003:
			for i in 3:
				draw_arc(Vector2(x,168),fposmod(age*1.2+i*21,65)+12,-PI,0,28,MINT,2,true)
		_badge(x,85,104,"Tap 2" if f >= 100 else "Tap 1", MINT)
	_courier(walker,180,walking)


func _vehicle(x, y):
	draw_set_transform(Vector2(x,y))
	_poly([-42,-10,-42,-31,-22,-34,-12,-50,9,-50,24,-32,42,-27,46,-10],INK)
	_poly([-39,-14,-39,-28,22,-29,39,-24,42,-14],CORAL)
	_poly([-18,-32,-10,-46,7,-46,19,-32],Color("87dee1"))
	_line(0,-47,0,-32,INK,4)
	_box(-39,-23,40,4,GOLD)
	_box(35,-24,6,5,WHITE)
	_box(-39,-28,6,7,Color("c93737"))
	for dx in [-25,25]:
		_dot(dx,-10,11,DARK)
		_dot(dx,-10,6,PALE)
		_dot(dx+3*cos(x/9),-10+3*sin(x/9),2,INK)
	_box(-8,-56,16,6,INK)
	_box(-5,-61,10,6,GOLD if (f/8)%2 else CORAL)
	draw_set_transform(Vector2.ZERO)


func _drive():
	if id == 576:
		_box(0,117,576,11,INK)
		_box(0,117,576,3,PALE)
		_line(288,46,288,180,GOLD,2)
		_badge(111,25,195,"Approaching" if f < 90 else ("Closest" if f == 90 else "Receding"))
		_badge(466,25,183,"%.0f Hz" % hz,MINT)
		_vehicle(source,117)
		_courier(walker,180,walking)
	else:
		_badge(105,27,176,"Throttle   %d%%" % roundi(throttle*100),GOLD)
		_box(201,18,210,18,INK)
		_box(205,22,202*throttle,10,GOLD)
		_badge(488,27,136,"%.0f Hz" % hz,MINT)
		for i in 4:
			_dot(source-48-i*10,161-i*3,2+throttle*(3+i),Color("aacdd3a0"))
		_vehicle(source,180)


func _gate():
	_breeze()
	_box(346,60,198,121,INK)
	for j in 7:
		_box(359,70+15*j,172,12,TRACK)
		_box(359,70+15*j,172,2,Color("5b7686"))
	_box(340,46,210,15,DARK)
	for j in 9:
		var x := 348+j*22
		_poly([x,48,x+11,48,x+3,59,x-8,59],GOLD)
	_box(412,98,66,50,INK)
	_poly([445,103,469,141,421,141],GOLD)
	_box(443,115,4,13,INK)
	_dot(445,134,2,INK)
	_courier(91,180,false)
	_box(142,144,30,37,INK)
	_dot(157,164,10,TRACK)
	_dot(157,164,5,MINT)
	_line(148,144,155,119,INK,4)
	_badge(446,25,167,"Harbor gate")
	var speaking := f >= 45 and f <= 113
	_box(23,32,268,59,INK)
	_poly([126,90,147,112,165,90],INK)
	_text(157,61,245,"“Watch the gate!”",MINT if speaking else PALE,24)
	for i in 9:
		var h := 2 + minf(22, meter1*165) * (0.6+0.39*cos(i*1.81+f/4.0))
		_line(188+i*12,131-h,188+i*12,131+h,MINT,5)


func _machine():
	var interval := 30 if id in [414,416] else (45 if id == 417 else 60)
	var age := posmod(f-(20 if id == 582 else 5),interval)
	var strength := 0.3 if id == 416 and posmod(f-5,60)<30 else 1.0
	var drop := clampf(minf(age*0.08,(interval-age)*0.15),0.0,1.0)
	var y := 148 - (45 + 22 * strength) * drop
	_box(212,0,152,46,INK)
	_box(262,39,52,y-50,Color("738c97"))
	_box(269,39,12,y-50,PALE)
	_box(235,y-35,106,35,INK)
	_box(238,y-32,100,24,Color("bd552f"))
	for j in 5:
		var x := 248+j*18
		_poly([x,y-29,x+10,y-29,x+2,y-12,x-8,y-12],GOLD)
	_box(202,148,172,33,INK)
	_box(202,148,172,7,PALE)
	_box(212,160,152,14,TRACK)
	if age < 12:
		for side in [-1,1]:
			for k in 4:
				var x: float = 288+side*(35+(age+1)*(3+k)*strength)
				var z := 147 - (age+1)*k*strength
				_line(x,z,x+side*8,z-k*2,GOLD,3)
	if id == 582:
		_badge(101,26,173,"Impact press")
		_badge(478,26,155,"48 Hz layer" if enabled else "Crack only",GOLD)
		if enabled and age < 29:
			for j in 3:
				draw_arc(Vector2(288,149),72+age*1.3+j*11,-2.95,-1.97,22,Color("39dfc6bb"),3,true)
				draw_arc(Vector2(288,149),72+age*1.3+j*11,-1.17,-0.19,22,Color("39dfc6bb"),3,true)
	elif id == 414:
		_badge(104,26,185,"Click and pulse")
		_badge(475,26,161,"Filtered" if enabled else "Unfiltered",MINT)
		_waves(356,122,meter2*4)
	elif id == 416:
		_badge(102,26,164,"Soft strike" if strength < 1 else "Loud strike",GOLD)
		_badge(471,26,174,"4 to 1" if enabled else "Original mix",MINT)
	else:
		_badge(100,26,168,"Peak test")
		_badge(473,26,176,"Limiter on" if enabled else "Limiter off",MINT)
	# Keep a short echo of the peak so a 12 fps replay shows every hit.
	var recent := 0.0
	for j in range(maxi(0,trace1.size()-13),trace1.size()):
		recent = maxf(recent,trace1[j])
	for j in 8:
		var color := MINT if recent > j*0.11 else TRACK
		if id == 417 and recent > Effects.CEILING and j >= 3:
			color = CORAL if recent > j*0.11 else TRACK
		_box(442,164-j*12,58,8,color)
	_box(60,93,87,88,INK)
	_box(65,98,77,77,Color("965537"))
	_line(68,101,137,171,GOLD,6)
	_line(137,101,68,171,GOLD,6)


func _steps():
	var age := f-step_at
	if id == 577:
		_breeze()
		_badge(111,26,188,"Walking" if walking else "Standing still")
		_badge(451,26,211,"Wind and surf" if enabled else "Quiet pier",GOLD)
	elif id == 575:
		_box(286,126,4,80,GOLD)
		_badge(90,26,144,"Wood",GOLD)
		_badge(486,26,144,"Stone",PALE)
		_badge(288,83,198,"Stone click" if surface == "stone" else "Wood thud",MINT)
	elif id == 578:
		_badge(121,26,202,"Gear rattle" if enabled else "Boots only")
		_box(315,10,245,80,INK)
		var shake := sin(age*1.8)*7*exp(-age*0.13) if enabled else 0.0
		draw_set_transform(Vector2(358+shake,50),shake*0.045)
		_box(-20,-30,40,60,Color("895839"))
		_box(-27,-20,54,40,GOLD)
		_box(-21,-14,42,28,DARK)
		_line(0,-20,0,4,GOLD,6)
		draw_set_transform(Vector2.ZERO)
		_text(470,35,149,"Buckle",WHITE,18)
		_text(470,63,149,"3 metal strikes" if enabled else "Layer muted",GOLD,17)
	else:
		_badge(101,26,169,"Step %d" % (1+maxi(0,steps-5)/30))
		_badge(452,26,212,["A   Tap","B   Scuff","C   Heel"][take],MINT)
	if age >= 0 and age < 15:
		_line(contact-15,181,contact+15,181,MINT,5)
		_poly([contact-7,195,contact,186,contact+7,195],MINT)
	_courier(walker,180,walking)


func _voices():
	_badge(118,25,206,"Two slots" if enabled else "No cap",MINT)
	_badge(450,25,217,"Warning active" if active_alert else "No warning",GOLD)
	for i in 4:
		var x := 78+i*140
		var on := slots.has(i)
		var color := (GOLD if i == 3 else MINT) if on else TRACK
		_box(x-56,143,112,38,INK)
		_text(x,162,106,SOURCES[i],color if on else PALE,18)
		match i:
			0:
				_line(x,88,x,143,INK,6)
				draw_set_transform(Vector2(x,89),f*0.10)
				for j in 3:
					draw_set_transform(Vector2(x,89),f*0.10+TAU*j/3.0)
					_poly([-4,0,-5,-32,6,-37,4,0],color)
				draw_set_transform(Vector2.ZERO)
				_dot(x,89,7,INK)
			1:
				for j in 4:
					for k in 4:
						var u := x-39+k*24
						var y := 80+j*15+sin(f*0.1)*4
						_line(u-6,y,u+5,y-6,color,4)
						_line(u+5,y-6,u+17,y,color,4)
			2:
				_vehicle(x,137)
				_waves(x+20,81,1.0,color)
			3:
				_dot(x,100,26,color)
				_box(x-26,100,52,24,color)
				_box(x-32,124,64,13,INK)
				if active_alert:
					_waves(x+17,91,0.60 if f%12 < 7 else 0.12,GOLD)
		_box(x-54,179,108,5,color)
	var names := PackedStringArray()
	for i in slots:
		names.append(SOURCES[i])
	_text(288,233,536,"Playing in priority order",PALE,18)
	_text(288,279,541,"   •   ".join(names),MINT,23)


func _db(level: float) -> String:
	if level < 0.0:
		return "..."
	if level < 0.00032:
		return "quiet"
	return "%.1f dB" % linear_to_db(level)


func _bar(y, name, value, color, gain = -1.0):
	_text(85,y,148,name,WHITE,17)
	_box(168,y-9,296,18,TRACK)
	_box(168,y-9,296 * clampf(value / 0.24,0,1),18,color)
	if gain < 0.0:
		_text(518,y,101,_db(value),color,16)
	else:
		var position_x: float = 168+288*gain
		_box(position_x-3,y-16,14,32,INK)
		_box(position_x,y-13,8,26,WHITE)
		_text(518,y,98,"%d%%" % roundi(gain*100),color,18)


func _meters(title, first, second):
	_text(288,226,541,title,PALE,17)
	_bar(260,first,meter1,MINT)
	_bar(298,second,meter2,GOLD)


func _samples():
	for j in 3:
		var color := MINT if j == take else PALE
		var x := 16+j*185
		var samples: PackedFloat32Array = fx.clips[BOOTS[j]]
		_box(x,216,174,98,TRACK if j == take else DARK)
		_text(x+87,236,165,["A   Tap","B   Scuff","C   Heel"][j],color,18)
		_line(x+11,281,x+162,281,color,1)
		for k in 76:
			var v := 0.0
			var start := samples.size()*k/76
			for i in range(start,start+samples.size()/76):
				v = maxf(v,absf(samples[i]))
			_line(x+11+k*2,281-v*51,x+11+k*2,281+v*51,color,2)
		if j == take and f-step_at < 18:
			var pos := x+11+(f-step_at)*151/18.0
			_line(pos,253,pos,308,GOLD,3)


func _curve(points: PackedFloat32Array, color: Color, width: int, floor_db: float):
	var coords := PackedVector2Array()
	var start := maxi(0,points.size()-width-1)
	for i in range(start,points.size()):
		var y := points[i]
		if floor_db < 0.0:
			y = 1.0 - linear_to_db(maxf(y,0.00001)) / floor_db
		var x := 22.0 + (i-start)*532.0/width
		coords.append(Vector2(x,307-clampf(y,0.0,1.0)*58))
	if coords.size() > 1:
		draw_polyline(coords,color,3,true)
	if coords.size():
		_dot(coords[-1].x,coords[-1].y,4,color)


func _graph():
	var width := 120 if id == 416 else 180
	var db := -48.0
	var both := false
	var left := ""
	var right := ""
	match id:
		412, 413:
			left = ("Far   " if id == 412 else "Rear   ") + _db(reading1)
			right = ("Near   " if id == 412 else "Front   ") + _db(reading2)
			db = -40
		416:
			left = "Output peaks"
			right = "2 seconds    •    0 to −48 dB"
		417:
			left = "Output peak"
			right = "Ceiling   %.1f dB" % linear_to_db(Effects.CEILING)
			db = 0
		569:
			left = "Tap 1    •    open air"
			right = "Tap 2    •    tunnel"
			db = -72
		572:
			left = "Pitch    %.0f Hz" % hz
			right = "Throttle    %.0f%%" % (throttle*100)
			db = 0
			both = true
		574:
			left = "Bell"
			right = "Wind"
			both = true
			db = -45.0
		576:
			left = "Pitch    %.0f Hz" % hz
			right = "Closest at 1.5 s"
			db = 0
		581:
			left = "Speech"
			right = "Background"
			both = true
	_text(149,226,263,left,MINT,18)
	_text(422,226,264,right,GOLD,18)
	_box(22,245,532,65,DARK)
	for y in [249,278,307]:
		_line(22,y,554,y,TRACK,1)
	if id == 417:
		var y := 307-58*Effects.CEILING
		_line(22,y,554,y,GOLD,3)
	if id in [576,569]:
		_line(288,241,288,311,GOLD,2)
	if id in [412,413,569]:
		var ticks := [15,100] if id == 569 else [10,90 if id == 412 else 170]
		for mark in ticks:
			var x: float = 22 + 532.0 * mark/180
			_line(x,247,x,308,GOLD if mark == ticks[1] else MINT,2)
	if both:
		_curve(trace2,GOLD,width,db)
	_curve(trace1,MINT,width,db)


func _draw():
	_pier()
	_box(0,206,576,118,INK)
	match id:
		412, 413:
			_horn()
			_graph()
		414:
			_machine()
			_meters("Frequency bands","Low","High")
		415:
			_gate()
			_text(288,226,540,"Voice held steady" if enabled else "Voice and effects linked",PALE,17)
			_bar(261,"Voice",meter1,MINT,voice_gain)
			_bar(298,"Wind + surf",meter2,GOLD,sfx_gain)
		416, 417:
			_machine()
			_graph()
		418:
			_steps()
			_samples()
		419:
			_voices()
		566:
			_signal()
			_meters("Stereo channels","Left","Right")
		568:
			_signal()
			_meters("Bell level","Full signal","High band")
		569:
			_tunnel()
			_graph()
		572, 576:
			_drive()
			_graph()
		574:
			_signal()
			_graph()
		575:
			_steps()
			_text(288,228,520,"Footstep selected at landing",PALE,17)
			_bar(261,"Wood thud",meter1 if surface == "boot" else 0.0,MINT)
			_bar(298,"Stone click",meter1 if surface == "stone" else 0.0,GOLD)
		577:
			_steps()
			_meters("Pier sound layers","Boots","Wind + surf")
		578:
			_steps()
			_meters("Landing layers","Boots","Buckle")
		581:
			_gate()
			_graph()
		582:
			_machine()
			_meters("Stereo impact","Full signal","Low band")
