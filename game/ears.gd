extends Node2D
## Fixed-step sound lab. Each tick produces one stereo PCM block. The traces,
## WAV files and live monitor all use those same samples. No device timings.
const RATE := 24000
const BLOCK := 400
# Original four-beat loop. Semitones above C3, with three plucks per beat.
const BEAT_TICKS := 30
const BASS := [0, 5, -2, 3]
const PLUCKS := [19, 14, 24, 20, 17, 24, 17, 24, 14, 22, 19, 15]
const LENGTH := {420:240, 421:240, 422:240, 423:210, 567:240, 570:270,
	571:240, 573:240, 579:240, 580:240, 583:300}
const SKY := Color("122539")
const DARK := Color("0c192c")
const BLUE := Color("294964")
const PALE := Color("adcede")
const WHITE := Color("f9faf5")
const GOLD := Color("ffb83e")
const MINT := Color("39dfc6")
const RED := Color("ff735c")
const INK := Color("19293b")
const ICE := Color("91c9ed")
const DECK := Color("88553f")
const TIMBER := Color("c88752")
const BOTH := Vector2.ONE
var id: int
var enabled: bool
var f: int
var finish: int
var accent: Color
var rng := RandomNumberGenerator.new()
var monitor: AudioStreamGeneratorPlayback
var recording := PackedByteArray()
var block := PackedVector2Array()
var peaks := PackedFloat32Array()
var levels := Vector2.ZERO
var travel := 0.
var pace := 0.
var mixed_blocks := 0
var active_mix := false
var low := 0.
var high := 0.
var memory := PackedByteArray()
var samples_left := 0
var fetched := 0
var refilled := 0
var source_capacity := 0
var source_head := 0
var queue := []
var queue_size := 0
var lost := 0
var underruns := 0
var starved := false
var button := -100
var audible := -100
var layers := []
var material_name := ""
var clip_start := -1000
var playing_clip := PackedVector2Array()
var clips := []
var heading := 0.
var danger := false
var tension := false
var danger_edges := []
var switches := []
var score_history := PackedVector3Array()
var held := false


func build(n: int, side: bool, _vp):
	id = n
	enabled = side
	finish = LENGTH[n]
	accent = MINT if side else GOLD
	rng.seed = 731248
	block.resize(BLOCK)
	match id:
		421:
			# 20 seconds of generated mono PCM vs a refillable 600 ms ring.
			source_capacity = 14400 if enabled else RATE * 20
			memory.resize(source_capacity * 2)
			_refill()
		423:
			queue_size = 2 if enabled else 8
			for j in queue_size:
				queue.append([block.duplicate(), false])
		567:
			_ear_clips()
		570:
			_hall_clips()
		583:
			_voice_clips()
	if OS.get_cmdline_user_args().size() < 2 and DisplayServer.get_name() != "headless":
		var player = AudioStreamPlayer.new()
		var stream = AudioStreamGenerator.new()
		stream.mix_rate = RATE
		stream.buffer_length = .12
		player.stream = stream
		add_child(player)
		player.play()
		monitor = player.get_stream_playback()


func tick(frame: int, keys: Dictionary, manual: bool):
	f = frame
	var pressed: bool = keys.get("jump", false)
	var tap := pressed and not held
	held = pressed
	var old := travel
	if manual:
		travel = clampf(travel + .012 * keys.get("x", 0), 0, 1)
	elif id == 420:
		travel = smoothstep(10., 90., f) - smoothstep(132., 212., f)
	elif id == 573:
		travel = clampf(float(f) / 210., 0, 1)
	else:
		travel = smoothstep(12., 197., f)
	pace = absf(old - travel) * 70.
	block.fill(Vector2.ZERO)
	match id:
		420: _engine()
		421: _stream()
		422: _door(tap)
		423: _buffer(tap)
		567:
			if f in [24, 100] or tap:
				_start_clip(0 if f < 100 else 1)
			_read_clip()
		570:
			if f == 18 or f == 150 or tap:
				_start_clip(1 if f >= 150 or tap else 0)
			_read_clip()
		571:
			heading = (travel if manual else smoothstep(60., 165., f)) * PI * .5
			_ambisonic()
		573:
			_transport(manual)
		579: _radio()
		580: _bridge()
		583: _dialogue(tap)
	_commit_block()
	queue_redraw()


func _commit_block():
	var power := Vector2.ZERO
	var peak := 0.
	var capture := monitor == null and f <= finish
	if capture:
		recording.resize((f + 1) * BLOCK * 4)
	for j in BLOCK:
		# A short edge ramp keeps continuous sources from popping at the WAV cut.
		if id != 573 and (f == 0 or f == finish):
			block[j] *= minf(1., (j if f == 0 else BLOCK - 1 - j) / 120.)
		var sample := block[j].clamp(-BOTH, BOTH)
		power += sample * sample
		peak = maxf(peak, maxf(absf(sample.x), absf(sample.y)))
		if capture:
			var index := (f * BLOCK + j) * 4
			recording.encode_s16(index, roundi(32767. * sample.x))
			recording.encode_s16(index + 2, roundi(32767. * sample.y))
	levels = Vector2(sqrt(power.x / BLOCK), sqrt(power.y / BLOCK))
	if f <= finish:
		peaks.append(peak)
	if monitor and monitor.can_push_buffer(BLOCK):
		if enabled != Input.is_key_pressed(KEY_TAB):
			block.fill(Vector2.ZERO)
		monitor.push_buffer(block)


func save_audio(path: String) -> Error:
	if recording.is_empty():
		return ERR_UNAVAILABLE
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.stereo = true
	wave.mix_rate = RATE
	wave.data = recording
	return wave.save_to_wav(path)


# Continuous phase from the absolute sample index permits an exact resume
# without evaluating any oscillator during the virtual interval.
func _motor(t: float) -> float:
	var phase := TAU * 81. * t + 19. * sin(t * 4.6)
	return (.64 * sin(phase) + .32 * sin(phase * 2.) + .14 * sin(phase * 5.)) * (
		.68 + .3 * sin(t * 39.))


func _engine():
	var gain := .59 * (1. - smoothstep(0., .61, travel))
	active_mix = gain > 0. or not enabled
	if active_mix:
		mixed_blocks += 1
		for i in BLOCK:
			block[i] = BOTH * _motor((f * BLOCK + i) / float(RATE)) * gain


func _refill():
	# A sequential wind source with a reproducible seed. Only this ring stores
	# decoded source samples. Both the generator and monitor have fixed overhead.
	var add := source_capacity - samples_left
	var pos := (source_head + samples_left) % source_capacity
	for j in add:
		low += .16 * (rng.randf_range(-1., 1.) - low)
		var wind := low * (.5 + .22 * sin((fetched + j) * .000133))
		memory.encode_s16(pos * 2, roundi(32767. * wind))
		pos = (pos + 1) % source_capacity
	fetched += add
	samples_left += add
	refilled = f


func _stream():
	if (enabled and samples_left <= 4800) or samples_left == 0:
		_refill()
	for j in BLOCK:
		block[j] = BOTH * (memory.decode_s16(source_head * 2) / 32767.)
		source_head = (source_head + 1) % source_capacity
	samples_left -= BLOCK


func _post_event(event: String, surface: String):
	if event == "Door.Open":
		layers = ["Latch", "Timber creak" if surface == "Wood" else "Steel ring"]


func _door(tap: bool):
	if f == 24 or f == 135 or tap:
		clip_start = f
		material_name = "Wood" if f < 120 else "Steel"
		if enabled:
			_post_event("Door.Open", material_name)
		else:
			layers = ["Latch"]
	if f - clip_start > 82:
		return
	for i in BLOCK:
		var t := ((f - clip_start) * BLOCK + i) / float(RATE)
		var noise := rng.randf_range(-1., 1.)
		var latch := (.39 * noise + .25 * sin(t * TAU * 380)) * exp(-43. * t)
		if t > .085:
			latch += .28 * noise * exp(-60. * (t - .085))
		var u := maxf(0., t - .105)
		var env := smoothstep(0., .014, u) * exp(-3.6 * u)
		if "Timber creak" in layers:
			var rub := u * 181. + 6. * sin(15. * u)
			latch += env * (.32 * sin(TAU * rub) + .13 * sin(2.98 * TAU * rub) + .12 * noise)
		if "Steel ring" in layers:
			latch += env * (.22 * sin(u * TAU * 822.) + .15 * sin(u * TAU * 1353.)
				+ .11 * sin(u * TAU * 2453.))
		block[i] = BOTH * latch


func _buffer(tap: bool):
	# Drain first, then fill to target depth. A deterministic four-tick stall
	# prevents any refills, so empty reads insert zero blocks into the recording.
	if queue.is_empty():
		if not starved:
			underruns += 1
		starved = true
		lost += 1
	else:
		starved = false
		var packet = queue.pop_front()
		block = packet[0]
		if packet[1]:
			audible = f
	if f in [24, 90, 169] or tap:
		button = f
	if f >= 116 and f < 120:
		return
	while queue.size() < queue_size:
		var packet := PackedVector2Array()
		packet.resize(BLOCK)
		for j in BLOCK:
			low += .22 * (rng.randf_range(-1., 1.) - low)
			var t := ((f - button) * BLOCK + j) / float(RATE)
			var click := .54 * cos(TAU * 1040 * t) * exp(-74 * t)
			packet[j] = BOTH * (.28 * low + click)
		queue.append([packet, f == button])


func _start_clip(index: int):
	clip_start = f
	playing_clip = clips[index]


func _read_clip():
	var pos := (f - clip_start) * BLOCK
	for i in mini(BLOCK, maxi(0, playing_clip.size() - pos)):
		block[i] = playing_clip[pos + i]


func _ear_clips():
	# Matched broadband double knocks. A coarse synthetic ear response uses a
	# short reflection at the near ear and a delayed low-pass at the far ear.
	var source := PackedFloat32Array()
	source.resize(13200)
	for i in source.size():
		var t := float(i % 6600) / RATE
		source[i] = rng.randf_range(-1., 1.) * exp(-18. * t) * smoothstep(0., .004, t)
	for rear in [false, true]:
		var sound := PackedVector2Array()
		sound.resize(source.size())
		var energy := 0.
		var left := 0.
		var right := 0.
		for i in sound.size():
			var pair := Vector2(source[i], .57 * source[i])
			if enabled:
				var reflection := 1 if rear else 2
				var ear := source[i] + (.74 * source[i - reflection] if i >= reflection else 0.)
				left += (.32 if rear else .97) * (ear - left)
				right += .5 * ((sound[i - 11].x if i >= 11 else 0.) - right)
				pair = Vector2(left, .74 * right)
			sound[i] = pair
			energy += pair.length_squared()
		var gain := .042 / sqrt(energy / (2. * sound.size()))
		for i in sound.size():
			sound[i] *= gain
		clips.append(sound)


func _hall_clips():
	# Direct copy plus sparse time-domain convolution with a seeded, synthetic
	# stereo impulse response. Both mixes play the response alone afterwards.
	var dry := PackedFloat32Array()
	dry.resize(1920)
	for i in dry.size():
		var t := float(i) / RATE
		var burst := exp(-128. * t)
		for offset in [.006, .014, .019, .028]:
			if t >= offset:
				burst += .7 * exp(-131. * (t - offset))
		dry[i] = .43 * rng.randf_range(-1., 1.) * burst
	var impulse := PackedVector2Array()
	impulse.resize(42000)
	impulse[0] = BOTH * .78
	for k in 560:
		var delay := rng.randi_range(810, 41999)
		impulse[delay] += Vector2(rng.randf_range(-1., 1.), rng.randf_range(-1., 1.)) * (
			.26 * exp(-delay / 9950.))
	var sound := PackedVector2Array()
	sound.resize(impulse.size() + dry.size())
	for delay in impulse.size():
		if impulse[delay] == Vector2.ZERO or (not enabled and delay > 0):
			continue
		for j in dry.size():
			sound[j + delay] += impulse[delay] * dry[j]
	clips.append(sound)
	clips.append(impulse)


func _ambisonic():
	# Horizontal first-order field. X is forward and Y is left. Decode to two
	# virtual cardioid microphones after rotating into listener coordinates.
	var c := cos(heading) if enabled else 1.
	var s := sin(heading) if enabled else 0.
	for j in BLOCK:
		var t := (f * BLOCK + j) / float(RATE)
		low += .37 * (rng.randf_range(-1., 1.) - low)
		var x := low * (.75 + .19 * sin(7.1 * t)) # water, north
		var y := -.49 * _motor(t) # motor, east
		var w := x - y
		var front := x * c - y * s
		var left := y * c + x * s
		block[j] = BOTH * (.5 * w + .3 * front) + Vector2(.4, -.4) * left


func _transport(manual: bool):
	# The capture ends exactly on a downbeat. Leave its final display tick
	# silent instead of starting another bar. A player can keep walking.
	if f >= finish and not manual:
		return
	var detected := absf(travel - .45) < .24
	if detected != danger:
		danger = detected
		if f < finish:
			danger_edges.append(f)
	if enabled and f % BEAT_TICKS == 0 and tension != danger:
		tension = danger
		if f < finish:
			switches.append(f)

	# Both instruments follow the same sample clock. Muting the upper part
	# never resets its phase or restarts the bass. Each envelope reaches zero
	# before the next trigger so switching on a beat causes no discontinuity.
	var beat := (f / BEAT_TICKS) % BASS.size()
	var triplet_ticks := BEAT_TICKS / 3
	var note := (f / triplet_ticks) % PLUCKS.size()
	var bass_hz := 130.8128 * pow(2., BASS[beat] / 12.)
	var pluck_hz := 130.8128 * pow(2., PLUCKS[note] / 12.)
	var pan := Vector2(1., .62) if note % 2 == 0 else Vector2(.62, 1.)
	var history := Vector3(float(danger), 0., 0.)
	for i in BLOCK:
		var t := ((f % BEAT_TICKS) * BLOCK + i) / float(RATE)
		var p := TAU * bass_hz * t
		var bass := (.26 * sin(p) + .095 * sin(2. * p) + .046 * sin(3. * p))
		bass *= smoothstep(0., .009, t) * exp(-3.4 * t) * (1. - smoothstep(.43, .5, t))
		var pluck := 0.
		if tension:
			var u := ((f % triplet_ticks) * BLOCK + i) / float(RATE)
			var q := TAU * pluck_hz * u
			pluck = .30 * sin(q) + .085 * sin(2.02 * q) + .057 * sin(4.11 * q)
			pluck *= smoothstep(0., .002, u) * exp(-14. * u) * (1. - smoothstep(.13, .165, u))
		block[i] = BOTH * bass + pan * pluck
		history.y = maxf(history.y, absf(bass))
		history.z = maxf(history.z, absf(pluck))
	if score_history.size() == finish:
		score_history.clear()
	score_history.append(history)


func verify_implementation() -> bool:
	if recording.size() != (finish + 1) * BLOCK * 4 or peaks.size() != finish + 1:
		return false
	if id != 573:
		return Array(peaks).max() > .01
	if danger_edges.size() != 2 or score_history.size() != finish:
		return false
	# Derive the expected interval from the actual beam crossings, then
	# independently check the exported PCM. Only the added plucks are panned.
	var start := ceili(float(danger_edges[0]) / BEAT_TICKS) * BEAT_TICKS
	var end := ceili(float(danger_edges[1]) / BEAT_TICKS) * BEAT_TICKS
	if start <= 0 or start >= end or end >= finish:
		return false
	if switches != ([start, end] if enabled else []):
		return false
	for beat in range(0, finish, BEAT_TICKS):
		var power := 0.
		var side_power := 0.
		for i in range(beat * BLOCK, (beat + BEAT_TICKS) * BLOCK):
			var l := recording.decode_s16(i * 4) / 32767.
			var r := recording.decode_s16(i * 4 + 2) / 32767.
			power += l * l + r * r
			side_power += (l - r) * (l - r)
		if power < .001 * BEAT_TICKS * BLOCK:
			return false
		if enabled and beat >= start and beat < end:
			if side_power < .0001 * BEAT_TICKS * BLOCK:
				return false
		elif side_power > 0.:
			return false
	# The second beat falls outside the added layer in both repetitions.
	var step := BEAT_TICKS * BLOCK * 4
	return recording.slice(step, 2 * step) == recording.slice(5 * step, 6 * step)


func _radio():
	var behind := travel > .51
	var gain := 1. if enabled else (1. - .55 * travel) * (.56 if behind else 1.)
	for i in BLOCK:
		var t := ((f % 38) * BLOCK + i) / float(RATE)
		var pulse := smoothstep(0., .008, t) * (1. - smoothstep(.23, .31, t))
		var voice := (.26 * sin(TAU * t * (860. + 115. * t)) + .34 * rng.randf_range(-1., 1.)) * pulse
		low += .11 * (voice - low)
		block[i] = BOTH * (low if behind and not enabled else voice) * gain


func _bridge():
	var surf_start := 75 if enabled else 120
	for i in BLOCK:
		var t := (f * BLOCK + i) / float(RATE)
		low += .035 * (rng.randf_range(-1., 1.) - low)
		high += .37 * (rng.randf_range(-1., 1.) - high)
		var room := .27 * low * (1. - smoothstep(1.94, 2., t))
		var surf := high * (.61 + .27 * cos(5.1 * (t - 2.)))
		var fade := smoothstep(0., .045, t - surf_start / 60.)
		block[i] = BOTH * (room + surf * fade)


# Formant bursts with changing vocal pitch make game-character babble.
# No speech recordings. The same calls play over both background choices.
func _vowel(phase: float, a: float, b: float) -> float:
	return (.57 * sin(TAU * a * phase) + .34 * sin(TAU * b * phase)
		+ .17 * sin(TAU * 2650 * phase)) * exp(-440. * phase)


func _voice_clips():
	for reply in [false, true]:
		var voice := PackedVector2Array()
		voice.resize(16000)
		var phase := 0.
		for i in voice.size():
			var t := float(i) / RATE
			var pitch := 141. + 35. * t if reply else 222. - 39. * t
			phase = fmod(phase + 1. / RATE, 1. / pitch)
			var u := fmod(t, .31)
			var env := smoothstep(.0, .05, u) * (1. - smoothstep(.17, .30, u))
			var first := t < .31
			var a := (422. if first else 696.) if reply else (752. if first else 417.)
			var b := (914. if first else 1820.) if reply else (1342. if first else 905.)
			voice[i] = BOTH * _vowel(phase, a, b) * env * .69
		clips.append(voice)


func _dialogue(tap: bool):
	if f in [12, 100, 163, 248] or tap:
		_start_clip(1 if f in [100, 248] else 0)
	_read_clip()
	if not enabled:
		return
	for i in BLOCK:
		var t := (f * BLOCK + i) / float(RATE)
		low += .11 * (rng.randf_range(-1., 1.) - low)
		var tone := low * .135 + .021 * sin(TAU * 73. * t)
		var busy := smoothstep(2.42, 2.52, t)
		var crowd := 0.
		if busy > 0.:
			for n in 6:
				var rate := 105.1 + 19.83 * n
				var life := sin(13.4 * t + 1.7 * n + sin(t * n * 3.))
				var phase := fmod(t * rate + life * .36, 1.) / rate
				crowd += _vowel(phase, 423. + 56. * n, 1850. - 128. * n) * (.08 + life * .06)
		block[i] += BOTH * lerpf(tone, crowd, busy)


# The lower strip accumulates peaks from actual completed blocks. Tick marks
# above it share the simulation clock, including any inserted silence.
func _draw():
	_rect(0, 0, 576, 324, SKY)
	match id:
		420: _yard()
		421: _source_buffer()
		422: _doors()
		423: _latency()
		567: _headphones()
		570: _hall()
		571: _compass()
		573: _score()
		579: _rooms()
		580: _cut()
		583: _station()
	if id != 573:
		_trace()


func _rect(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), c)


func _disc(x, y, r, c):
	draw_circle(Vector2(x, y), r, c, true, -1, true)


func _line(x, y, u, v, c, width = 2.):
	draw_line(Vector2(x, y), Vector2(u, v), c, width, true)


func _text(x, y, value, color = WHITE, size = 17):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), str(value), HORIZONTAL_ALIGNMENT_LEFT,
		-1, size, color)


func _trace():
	_rect(0, 254, 576, 70, DARK)
	_text(17, 280, "Output", PALE, 16)
	_text(17, 304, "%.2f s" % (f / 60.), WHITE, 16)
	_line(97, 289, 555, 289, BLUE)
	for t in range(0, finish + 1, 60):
		var marker := 97. + 458. * t / finish
		_line(marker, 261, marker, 316, BLUE, 1.)
	var step := 458. / finish
	for j in peaks.size():
		var half := minf(25., pow(peaks[j], .65) * 32.)
		if half >= .2:
			_rect(97. + j * step, 289 - half, step + .2, half * 2., accent)
	_line(97. + min(f, finish) * step, 262, 97. + min(f, finish) * step, 316, WHITE, 2.)


func _courier(x: float, ground: float, coat = RED, facing = 1., moving = true):
	var leg := 10. * sin(f * .30) * minf(pace, 1.) if moving else 0.
	_rect(x - 26, ground - 3, 52, 6, DARK)
	for side in [-1, 1]:
		_line(x + side * 6, ground - 22, x + (leg + 6) * side, ground - 4, INK, 8)
		_rect(x + (leg + 6) * side - 6, ground - 7, 14, 7, DARK)
	_rect(x - facing * 17 - 7, ground - 47, 15, 23, TIMBER)
	_rect(x - 14, ground - 50, 28, 31, coat)
	_rect(x - 15, ground - 28, 30, 5, DECK)
	_line(x - facing * 8, ground - 44, x - facing * 6 - leg, ground - 29, coat, 10)
	_disc(x - facing * 6 - leg, ground - 29, 5, DARK)
	_rect(x - 17, ground - 53, 34, 8, MINT)
	_disc(x, ground - 68, 20, GOLD)
	_disc(x + 7 * facing, ground - 67, 14, DARK)
	_disc(x + 11 * facing, ground - 68, 4, MINT)
	_rect(x - 21, ground - 81, 42, 5, Color("ffdb80"))


func _deck(y):
	_rect(0, y, 576, 254 - y, INK)
	_rect(0, y, 576, 7, TIMBER)
	for j in 13:
		_line(j * 48, y, j * 48 - 4, y + 7, DECK)


func _signal(x, y, strength):
	for j in 3:
		if strength > .007 * (j + 1):
			draw_arc(Vector2(x, y), 10. + 9. * j, -.65, .65, 14, accent, 3., true)


func _yard():
	_rect(0, 0, 576, 173, BLUE)
	for x in range(0, 576, 52):
		_rect(x, 76, 50, 97, SKY)
		_rect(x + 5, 81, 40, 34, Color("40647d"))
		_line(x + 25, 81, x + 25, 115, BLUE, 3)
	_rect(0, 127, 576, 46, Color("35556a"))
	_deck(171)
	# Engine bed, cylinder head and belt drive.
	_rect(26, 148, 97, 19, DARK)
	_rect(36, 108, 77, 44, Color("547b91"))
	_rect(44, 99, 58, 13, RED)
	_rect(26, 77, 9, 56, INK)
	_rect(17, 75, 18, 9, PALE)
	_disc(77, 133, 28, DARK)
	_disc(77, 133, 21, PALE)
	for j in 3:
		var angle := f * .17 + TAU * j / 3.
		_disc(77 + 12 * cos(angle), 133 + 12 * sin(angle), 6, SKY)
	_disc(77, 133, 6, GOLD)
	_signal(110, 117, levels.x)
	_courier(172 + 320 * travel, 170)
	_line(367, 63, 367, 171, GOLD, 2.)
	_text(381, 68, "Out of range", GOLD, 16)
	_text(19, 32, "Engine clock    %.2f s" % (f / 60.), WHITE, 21)
	_text(348, 32, "Mixing    %d voice%s" % [int(active_mix), "" if active_mix else "s"], accent, 20)
	_text(18, 206, "Blocks mixed    %d" % mixed_blocks, accent, 19)
	_text(18, 237, "Clock only" if not active_mix else (
		"Mixing at zero gain" if travel >= .61 else "Engine in range"), WHITE, 18)
	_rect(254, 205, 294, 15, DARK)
	_rect(254, 205, 294 * minf(1., float(mixed_blocks) / (finish + 1)), 15, accent)


func _sea(y = 0, height = 139):
	_rect(0, y, 576, height, Color("568fab"))
	_disc(411, y + height * .31, height * .154, Color("ffe2a3"))
	_rect(0, y + height * .51, 576, height * .49, Color("17617c"))
	for row in 4:
		var points := PackedVector2Array()
		for j in range(-8, 590, 9):
			points.append(Vector2(j, y + height * (.57 + .10 * row) + 2.8 * sin(
				j * .044 + row * 2.7 + f * .096)))
		draw_polyline(points, Color("70dbd4") if row % 2 else Color("43baba"), 3., true)
	_rect(0, y + height * .63, 163, height * .37, Color("24405b"))
	_rect(0, y + height * .73, 194, height * .27, Color("24405b"))
	var h: float = height * .32
	var base: float = y + height * .63
	_rect(92, base - h, 26, h, WHITE)
	_rect(92, base - h * .59, 26, h * .31, RED)
	_rect(88, base - h - 9, 34, 10, INK)
	_rect(94, base - h - 20, 22, 11, GOLD)
	_rect(89, base - h - 25, 32, 6, RED)


func _source_buffer():
	_sea(34, 82)
	_rect(0, 0, 576, 34, SKY)
	_text(18, 25, "Coastal wind    20 s", WHITE, 18)
	_text(355, 25, "Mono    24 kHz", PALE, 17)
	_text(18, 143, "Peak source PCM    %s kB" % String.num(memory.size() / 1000., 1), accent, 20)
	_text(385, 143, "Refills    %d" % (maxi(0, fetched - source_capacity) / 9600), WHITE, 17)
	_rect(18, 157, 540, 30, DARK)
	_rect(18, 157, 540. * samples_left / source_capacity, 30, accent)
	for i in 11:
		_rect(18 + i * 45, 157, 2, 30, SKY)
	if enabled:
		_line(198, 150, 198, 193, WHITE, 3)
	_text(18, 217, "Ready    %.2f s" % (samples_left / float(RATE)), WHITE, 18)
	_text(256, 217, "Refill at white line" if enabled else "Whole source loaded",
		WHITE, 17)
	_text(18, 241, ("Added 400 ms" if enabled and refilled > 0 else "Initial fill")
		if f - refilled < 10 else "Reading 400 samples per tick", PALE, 15)


func _doors():
	_rect(0, 0, 576, 167, BLUE)
	for j in range(0, 168, 26):
		_line(0, j, 576, j, SKY)
		for k in 5:
			var x := k * 125 + 65 * ((j / 26) % 2)
			_line(x, j, x, j + 26, SKY)
	_deck(166)
	for j in 2:
		var x := 99. + j * 281.
		var t: float = (f - (135 if j else 24)) / 60.
		var open := smoothstep(0., .62, t) * (1. - smoothstep(1.19, 1.66, t))
		_rect(x - 7, 37, 108, 129, INK)
		_rect(x, 43, 94, 123, DARK)
		_rect(x + 8, 64, 78, 102, Color("265865"))
		var width := 94. - 77. * open
		_rect(x, 43, width, 123, Color("7f9bae") if j else TIMBER)
		if j:
			for k in 4:
				_rect(x + width * .2, 57 + k * 8, width * .6, 4, DARK)
			for k in 3:
				_disc(x + 6, 58 + k * 44, 3, WHITE)
		else:
			for k in 4:
				_line(x + width * k / 4, 43, x + width * k / 4, 166, DECK)
			_rect(x, 57, width, 9, DECK)
			_rect(x, 138, width, 9, DECK)
		_disc(x + width * .83, 106, 6, GOLD)
		_text(x + 20, 27, "STEEL" if j else "WOOD", WHITE, 17)
		if (f >= 120) == bool(j):
			_courier(x - 38, 166, RED, 1., false)
			_signal(x + 98, 80, levels.x)
	var selected := "Wood" if f < 120 else "Steel"
	_text(19, 204, "Door.Open   /   Material = " + selected if enabled else "Game calls   /   Play latch", WHITE, 19)
	var mix := "   +   ".join(layers)
	if f < 24 or (f >= 120 and material_name == "Wood"):
		mix = "Waiting for door"
	elif f - clip_start >= 82:
		mix = "Last mix    " + mix
	_text(19, 236, mix, accent, 20)


func _latency():
	_text(18, 31, "24 kHz   /   %d samples" % (queue_size * BLOCK), WHITE, 20)
	_text(389, 31, "Queue    %d ms" % roundi(1000. * queue_size / 60.), accent, 18)
	_text(18, 64, "Next out", PALE, 16)
	for j in queue_size:
		var c := BLUE
		if j < queue.size():
			c = WHITE if queue[j][1] else accent
		_rect(18 + j * 68, 75, 61, 32, c)
		_text(31 + j * 68, 97, "400", SKY if j < queue.size() else PALE, 16)
	_text(18, 143, "Button", GOLD, 17)
	_text(18, 176, "Click", MINT, 17)
	for j in range(0, 13):
		var x := 127 + j * 34
		_disc(x, 137, 5, BLUE)
		_disc(x, 170, 5, BLUE)
	if button >= 0:
		_disc(127, 137, 8, GOLD)
		_line(127, 137, 127 + 34 * mini(12, f - button), 137, GOLD)
		if audible >= button:
			var x := 127 + 34 * (audible - button)
			_line(127, 170, x, 170, MINT, 4.)
			_disc(x, 170, 8, MINT)
			_rect(x + 12, 156, 72, 26, SKY)
			_text(x + 15, 177, "%d ms" % roundi(1000. * (audible - button) / 60.), WHITE, 17)
	_text(18, 211, "4-tick refill stall" if f >= 116 else "Refill stall at 1.93 s", PALE, 17)
	_text(18, 239, "Underruns   %d" % underruns, RED if underruns else WHITE, 18)
	_text(265, 239, "%d missing samples" % (lost * BLOCK), WHITE, 18)
	if f >= 116 and f < 139:
		_text(264, 211, "Queue ran dry" if lost else "Buffered audio left", RED if lost else MINT, 17)


func _listener(angle: float):
	_disc(143, 127, 93, DARK)
	draw_arc(Vector2(143, 127), 93, 0, TAU, 80, BLUE, 3., true)
	for j in 24:
		var a := j * PI / 12.
		var p := Vector2(cos(a), sin(a))
		draw_line(Vector2(143, 127) + p * 84, Vector2(143, 127) + p * 91, BLUE, 2.)
	draw_set_transform(Vector2(143, 127), angle)
	draw_colored_polygon(PackedVector2Array([
		Vector2.ZERO, Vector2(-34, -73), Vector2(0, -81), Vector2(34, -73)]), Color("235062"))
	_disc(0, 0, 28, GOLD)
	_disc(0, -16, 16, INK)
	_disc(-7, -18, 4, MINT)
	_disc(7, -18, 4, MINT)
	_line(-30, 0, 30, 0, SKY, 7)
	for side in [-1, 1]:
		_rect(side * 28 - 5, -10, 10, 24, PALE)
	draw_set_transform(Vector2.ZERO, 0.)


func _stereo_bars(x, y):
	for j in 2:
		_text(x, y + 32 * j, "L" if j == 0 else "R", WHITE, 17)
		_rect(x + 26, y + 32 * j - 14, 202, 15, DARK)
		_rect(x + 26, y + 32 * j - 14, 202 * minf(1., levels[j] * 3.), 15, accent)


func _headphones():
	_listener(0.)
	_text(119, 23, "Front", PALE, 17)
	_text(122, 243, "Rear", PALE, 17)
	var reveal := f >= 166
	for j in 2:
		var y := 70 + 114 * j
		_disc(78, y, 19, accent if reveal else BLUE)
		_text(72, y + 7, str(j + 1) if reveal else "?", SKY if reveal else WHITE, 19)
	_text(287, 43, "Headphone test", WHITE, 22)
	if reveal:
		_text(287, 88, "1    Front left", accent, 20)
		_text(287, 121, "2    Rear left", accent, 20)
	else:
		_text(287, 88, "Which is behind you?", WHITE, 19)
		_text(287, 121, ("Knock 2" if f >= 100 else "Knock 1") if f >= 24 else "Ready", accent, 20)
	_stereo_bars(287, 166)
	_text(287, 236, "Synthetic ear filters" if enabled else "Fixed stereo pan", PALE, 16)


func _hall():
	# A perspective room drawn around the tap sequence. The bar graph beneath
	# the room shows the actual kernel, including silence between reflections.
	_rect(0, 0, 576, 137, BLUE)
	_rect(191, 42, 194, 72, SKY)
	for side in 2:
		var sign_x := 1 - 2 * side
		for j in range(0, 5):
			var k := sqrt(j / 4.)
			var x := 576 * side + sign_x * 190 * k
			_rect(x - 11, 42 * k, 22, 137 - 65 * k, Color("476783"))
			_line(x, 43 * k, x, 137 - 24 * k, PALE, 3)
		_line(side * 576, 137, side * 576 + sign_x * 191, 114, PALE)
		_line(side * 576, 0, side * 576 + sign_x * 191, 42, PALE)
	_courier(278, 130, RED, 1., false)
	if f >= clip_start and levels.x > .0001:
		for j in 3:
			draw_arc(Vector2(298, 91), 22. + j * 26. + fmod(f * 3., 26), -.64, .64,
				22, accent, 3., true)
	_rect(0, 0, 576, 33, Color("102133eb"))
	_text(18, 24, "2    Response alone" if f >= 150 else (
		"1    Clap in simulated hall" if enabled else "1    Clap alone"), WHITE, 18)
	_text(16, 164, "Synthetic hall response", PALE, 16)
	_text(460, 164, "1.75 s", PALE, 16)
	_rect(18, 178, 540, 57, DARK)
	for k in 270:
		var peak := 0.
		for j in range(k * 155, (k + 1) * 155):
			peak = maxf(peak, clips[1][j].length())
		var height := 49. * sqrt(peak)
		_rect(18 + k * 2, 231 - height, 1.75, height, accent if enabled or f >= 150 else BLUE)
	_line(18, 232, 558, 232, PALE)
	var pos := 18. + 540. * clampf((f - clip_start) / 105., 0., 1.)
	_line(pos, 177, pos, 232, WHITE, 2)


func _compass():
	_listener(heading)
	_text(112, 23, "Water", ICE, 17)
	_disc(143, 37, 9, ICE)
	_text(232, 162, "Motor", GOLD, 16)
	_disc(237, 127, 9, GOLD)
	_text(133, 244, "S", PALE, 17)
	_text(23, 133, "W", PALE, 17)
	_text(254, 133, "E", PALE, 17)
	_text(292, 34, "Turn    %d° east" % roundi(rad_to_deg(heading)), WHITE, 21)
	_text(292, 71, "Stereo position", PALE, 16)
	# Marker positions use the same left/right projections as the decoder.
	var a := heading if enabled else 0.
	for j in 2:
		var y := 95 + 30 * j
		_line(312, y, 530, y, BLUE, 5)
		_line(421, y - 8, 421, y + 8, PALE)
		_disc(421 + 109 * (cos(a) if j else -sin(a)), y, 8, GOLD if j else ICE)
	_text(304, 158, "L", PALE, 15)
	_text(525, 158, "R", PALE, 15)
	_stereo_bars(292, 193)


func _score():
	_rect(0, 0, 576, 154, BLUE)
	_rect(0, 87, 576, 67, Color("355972"))
	# Camera beam footprint is also the actual detection interval.
	var left := 44. + 488. * .21
	var right := 44. + 488. * .69
	var centre := (left + right) / 2.
	var beam := RED if danger else GOLD
	draw_colored_polygon(PackedVector2Array([
		Vector2(centre, 32), Vector2(left, 149), Vector2(right, 149)]), Color(beam, .28))
	_line(left, 149, right, 149, beam, 5.)
	_rect(centre - 6, 0, 12, 24, DARK)
	_rect(centre - 22, 20, 44, 22, DARK)
	_disc(centre, 31, 8, beam)
	_courier(44 + 488 * travel, 146)
	_text(18, 29, "Danger" if danger else "Clear", beam, 20)
	var cursor := maxi(0, score_history.size() - 1)
	_disc(445, 22, 5. + 4. * exp(-.2 * (cursor % BEAT_TICKS)), ICE)
	_text(462, 29, "120 BPM", WHITE, 18)
	_text(17, 181, "Beat  %d" % (1 + cursor / BEAT_TICKS), WHITE, 18)
	var status := "Bass and plucks" if tension else "Bass only"
	if enabled and danger != tension:
		status = "Plucks enter next beat" if danger else "Plucks leave next beat"
	_text(112, 181, status, accent, 18)
	var step := 440. / finish
	for j in 3:
		var y := 195 + 38 * j
		_text(18, y + 19, ["Danger", "Bass", "Plucks"][j], WHITE, 17)
		_rect(112, y, 440, 26, DARK)
		if j > 0:
			_line(112, y + 13, 552, y + 13, BLUE, 1)
	for tick_no in range(0, finish + 1, BEAT_TICKS):
		var x := 112. + tick_no * step
		_line(x, 190, x, 304, BLUE)
	# Waveforms show per-instrument block peaks before summing and panning.
	for tick_no in score_history.size():
		var x := 112. + tick_no * step
		var sample := score_history[tick_no]
		if sample.x > 0.:
			_rect(x, 198, step + .1, 20, RED)
		for j in [1, 2]:
			var half := minf(12., sample[j] * 34.)
			if half > .1:
				_rect(x, 208 + 38 * j - half, step + .1, 2 * half, ICE if j == 1 else MINT)
	var head := 112. + score_history.size() * step
	_line(head, 190, head, 304, WHITE, 3)


func _rooms():
	_rect(0, 0, 576, 184, BLUE)
	_rect(301, 0, 275, 184, Color("233f57"))
	for x in [34, 144, 356, 466]:
		_rect(x, 54, 79, 62, INK)
		_rect(x + 5, 59, 69, 50, Color("4c7893"))
		_line(x + 39, 54, x + 39, 116, SKY, 5.)
	_deck(184)
	_rect(292, 0, 16, 181, TIMBER)
	_rect(289, 0, 23, 55, DECK)
	_disc(297, 126, 5, GOLD)
	_rect(19, 143, 95, 41, DECK)
	_rect(21, 147, 91, 7, TIMBER)
	if enabled:
		_rect(18, 11, 185, 35, DARK)
		_text(33, 35, "Player alert", accent, 19)
		_signal(157, 28, levels.x)
	else:
		_text(19, 35, "Room radio", accent, 19)
		_rect(34, 99, 66, 44, GOLD)
		_disc(55, 121, 16, DARK)
		_disc(55, 121, 11, BLUE)
		_disc(85, 112, 5, WHITE)
		_line(41, 99, 59, 74, PALE)
		_signal(100, 119, levels.x)
	_text(332, 35, "Next room", PALE, 18)
	_courier(117 + travel * 368, 182)
	_text(18, 229, "Direct to player" if enabled else (
		"Behind door    /    Muffled" if travel > .51 else "Open air    /    Distance fade"), WHITE, 19)


func _cut():
	_sea(0, 167)
	if f < 120:
		var opening := 47. + 67. * smoothstep(0., 120., f)
		for side in 2:
			var edge := 288. + (2 * side - 1) * opening
			_rect(0 if side == 0 else edge, 0, 288. - opening, 167, BLUE)
			_rect(edge - 11, 20, 22, 147, TIMBER)
			for j in 4:
				_line(0 if side == 0 else edge + 11, 49 + j * 33, edge - 11 if side == 0 else 576,
					49 + j * 33, INK)
		_rect(0, 0, 576, 31, SKY)
		_rect(265 - opening, 25, 46 + 2 * opening, 15, DECK)
		_rect(0, 151, 576, 16, TIMBER)
		_courier(254, 151)
	else:
		_rect(0, 146, 576, 21, Color("e4b978"))
		_courier(254 + (f - 120) * .76, 156)
	_rect(0, 0, 86 if f >= 120 else 160, 32, SKY)
	_text(18, 24, "Beach" if f >= 120 else "Doorway", WHITE, 18)
	var start := 75 if enabled else 120
	var lead := 110. + 440. * start / finish
	_text(18, 196, "Picture", WHITE, 16)
	_text(18, 231, "Surf", WHITE, 16)
	_rect(110, 181, 220, 17, BLUE)
	_rect(330, 181, 220, 17, ICE)
	_rect(110, 216, 440, 17, DARK)
	_rect(lead, 216, 550 - lead, 17, accent)
	_line(330, 168, 330, 249, WHITE)
	_text(347, 246, "Cut at 2.00 s", PALE, 14)
	if enabled:
		_line(lead, 207, 330, 207, MINT, 2)
		_line(lead, 202, lead, 214, MINT)
		_text(lead - 65, 212, "0.75 s", MINT, 15)
	var pos := 110. + 440. * mini(f, finish) / finish
	_line(pos, 170, pos, 243, RED, 3.)


func _station():
	_rect(0, 0, 576, 164, BLUE)
	_rect(0, 58, 576, 106, Color("395f76"))
	_rect(191, 39, 194, 105, INK)
	_rect(197, 45, 182, 98, Color("4a8799"))
	if f >= 150:
		for j in 7:
			var x := 211 + 25 * j
			var y := 92. + 6 * sin(f * .11 + j * 4.)
			_disc(x, y, 11, SKY)
			_rect(x - 11, y + 10, 22, 40, SKY)
	_rect(0, 132, 576, 32, SKY)
	_deck(164)
	_courier(103, 164, RED, 1., false)
	_courier(473, 164, ICE, -1., false)
	var speaking := f - clip_start < 37
	var reply := clip_start in [100, 248]
	if speaking:
		_signal(125 if not reply else 399, 94, levels.x)
		_text(344 if reply else 51, 52, "Reply" if reply else "Call", WHITE, 19)
	_text(18, 204, "Station lobby" if f < 150 else "Rush hour", PALE, 19)
	var background := "Room hum" if f < 150 else "Crowd murmur"
	if not enabled:
		background = "Silence"
	_text(18, 236, ("Character voice" if speaking else "Gap    /    " + background), accent, 20)
