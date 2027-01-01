extends "res://base.gd"
## In-game meters tap the same PCM blocks sent to the audio device in play mode.
## These are short, non-musical synthesized impacts and wind noise.
const SAMPLE_RATE = 24000
const BLOCK = 400
const SIZE = 56
var emitter
var voice
var output
var bars = []
var delay_history = PackedFloat32Array()
var cursor = 0
var filtered = 0.
var playing = false
var info
var sound_label
var distance_m = 0.
var side_pan = 0.
var position_last = 0.
var phase = 0.
var duck = 1.
var wall


func build(n, side, vp):
	super.build(n, side, vp)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 6.84
	aim(Vector3(0, 2.68, 11.), Vector3(0, 1.11, 0))
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("417a95")
	sun.rotation_degrees = Vector3(-41, 26, 0)
	for k in range(-8, 9):
		box(Vector3(k, -.2, 0), Vector3(.99, .4, 3.1), "b67b48" if k < 0 else "857d80")
		box(Vector3(k, -1.9, 0), Vector3(1., 3., 3.), "334460")
		pipe(Vector3(k, -.3, -2), .1, .14, 2.7, "6e4741")
	for k in 3:
		beam(Vector3(-8., .24 + k * .37, -2), Vector3(8., .24 + k * .37, -2), .039, "bf8951")
	if id in [568, 569]:
		wall = box(Vector3(-1.78, 1.24, 0), Vector3(.28, 2.5, 1.3), "e4ab72")
	crate(Vector3(-4.25, 0, -1.), .9)
	crate(Vector3(4.55, 0, -1.), 1.2)
	courier(Vector3(-4., 0, .5))
	emitter = joint(Vector3(0, 0, -.5))
	pipe(Vector3(0, 1, 0), .12, .16, 2., "3a3346", emitter)
	pipe(Vector3(.26, 2.09, 0), .49, .17, .75, "ed9d30", emitter).rotation.z = -PI / 2
	pipe(Vector3(.638, 2.09, 0), .44, .44, .03, "27253b", emitter).rotation.z = -PI / 2
	label("L", Vector2(14, 242), 16)
	label("R", Vector2(14, 267), 16)
	for k in 2:
		var back = ColorRect.new()
		back.color = Color("17263a")
		back.position = Vector2(40., 245. + k * 25.)
		back.size = Vector2(514., 19.)
		add_child(back)
		var bar = ColorRect.new()
		bar.color = Color("61e4c3") if k == 0 else Color("ffb760")
		bar.size = Vector2(0, 19)
		back.add_child(bar)
		bars.append(bar)
	info = label("", Vector2(38, 292), 15)
	sound_label = label("", Vector2(12, 10), 15)
	delay_history.resize(SAMPLE_RATE)
	playing = DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() < 2
	if playing:
		voice = AudioStreamPlayer.new()
		var channel = AudioStreamGenerator.new()
		channel.mix_rate = SAMPLE_RATE
		channel.buffer_length = .18
		voice.stream = channel
		add_child(voice)
		voice.play()
		output = voice.get_stream_playback()


func tick(f, keys, manual):
	update_player(f, keys, manual, Vector3(-4.76, 0, .5), Vector3(9.52, 0, 0), 180.)
	var off = emitter.position - actor.position
	distance_m = off.length()
	side_pan = clamp(off.x / distance_m, -.98, .98) if active([566]) else 0.
	var gain = .8
	if active([412]):
		gain /= max(1., distance_m)
	if active([413]):
		gain *= smoothstep(-.17, .72, -off.x / distance_m) * .94 + .06
	if active([568]) and actor.position.x < -1.78:
		gain *= .23
	var event_period = 25 if id not in [575, 576] else 16
	var stamp = f % event_period
	var burst = float(stamp) / 60.
	var strength = 1. if int(f / event_period) % 2 else .16
	var step = int(f / event_period) % 3
	var hz = 260.
	if active([418]):
		hz = [280., 410., 207.][step]
	if active([575]):
		hz = 175. if actor.position.x < 0. else 821.
	if active([576]):
		hz *= 343. / (343. + clamp((distance_m - position_last) * 600., -90., 90.))
	position_last = distance_m
	var left = 0.
	var right = 0.
	var buffer = PackedVector2Array()
	var instant = 0.
	for i in BLOCK:
		var t = burst + i / float(SAMPLE_RATE)
		var sample_envelope = exp(-t * 8.1)
		var noise = rng.randf_range(-1., 1.)
		phase = fmod(phase + hz * TAU / SAMPLE_RATE, TAU)
		var hit = (.61 * sin(phase) + .39 * noise) * sample_envelope
		var wind = noise * .23
		var value = hit
		match id:
			415:
				value = hit + wind * (.08 if enabled else 1.)
			416:
				value *= strength
				if enabled:
					value = sign(value) * pow(abs(value), .54) * .81
			417:
				value *= 2.65
				if enabled:
					value = clamp(value, -.52, .52)
			419:
				value = hit + (0. if enabled else wind * 2.43)
			572:
				if not enabled:
					value = 0.
			574:
				value += wind * (smoothstep(1., 3., distance_m) if enabled else 1.)
			576:
				value = sin(phase) * .69
			577:
				if enabled:
					value += wind * .75
			578:
				if not enabled:
					value = 0.
			581:
				duck = lerp(duck, .12 if t < .21 else 1., .003)
				value = hit * .66 + wind * (duck if enabled else 1.)
			582:
				if enabled:
					value += sin(2 * PI * 48 * t) * sample_envelope
		if active([414]) or (active([568]) and actor.position.x < -1.78):
			filtered += (value - filtered) * .087
			value = filtered
		if active([569]) and actor.position.x > -1.78:
			value += (
				.49 * delay_history[(cursor + SAMPLE_RATE - 2689) % SAMPLE_RATE]
				+ .28 * delay_history[(cursor + SAMPLE_RATE - 3741) % SAMPLE_RATE]
			)
		delay_history[cursor] = value
		cursor = (cursor + 1) % SAMPLE_RATE
		var out = Vector2(1. - side_pan, 1. + side_pan) * value * gain * .5
		left += out.x * out.x
		right += out.y * out.y
		instant = max(instant, max(abs(out.x), abs(out.y)))
		if playing:
			buffer.append(out if enabled == Input.is_key_pressed(KEY_TAB) else Vector2.ZERO)
	if playing and output and output.can_push_buffer(buffer.size()):
		output.push_buffer(buffer)
	bars[0].size.x = 514 * clamp(sqrt(left / BLOCK) * 3., 0., 1.)
	bars[1].size.x = 514 * clamp(sqrt(right / BLOCK) * 3., 0., 1.)
	var reading = "PEAK   %+.1f dBFS" % linear_to_db(max(.00001, instant))
	info.text = "OUTPUT     %s       •       %.1f m" % [reading, distance_m]
	sound_label.text = "Left and right channel levels"
	if id == 575:
		sound_label.text = ("WOOD" if actor.position.x < 0 else "STONE") if enabled else "ONE FOOTSTEP"
	if id in [418, 576]:
		sound_label.text = "Source frequency    %d Hz" % int(hz)
	if id == 419:
		sound_label.text = "ACTIVE VOICES    %d" % (1 if enabled else 2)
