extends RefCounted
## Original, repeatable one-shots. Each clip is made once and retriggered from
## sample zero. That also keeps the two sides' source material identical.
const RATE := 24000
const CEILING := 0.35
var clips := {}
var rng := RandomNumberGenerator.new()
var speech := PackedFloat32Array()


func _init(id: int):
	rng.seed = 32587
	match id:
		414:
			add("click", 0.5)
			# Two cascaded low-pass sections with a pole near 650 Hz.
			var filtered: PackedFloat32Array = clips.click.duplicate()
			var one := 0.0
			var two := 0.0
			for i in filtered.size():
				one += 0.156 * (filtered[i] - one)
				two += 0.156 * (one - two)
				filtered[i] = two
			clips.soft = match_power(filtered, clips.click)
		416:
			add("hit", 0.5)
			# One quiet hit and one loud hit make up the complete test cycle.
			var dry: PackedFloat32Array = clips.hit.duplicate()
			for i in dry.size():
				dry[i] *= 0.09
			dry.append_array(clips.hit)
			var wet := dry.duplicate()
			var envelope := 0.0
			for i in dry.size():
				var level := absf(dry[i])
				envelope += (level - envelope) * (0.60 if level > envelope else 0.001)
				# Above the threshold, four input dB produce one output dB.
				if envelope > 0.077:
					wet[i] *= pow(0.077 / envelope, 0.75)
			clips.dry = dry
			clips.compressed = match_power(wet, dry)
		417:
			add("hit", 0.75)
			clips.limited = limit(clips.hit)
		418, 575, 577, 578:
			add("boot", 0.3)
			if id == 418:
				add("scuff", 0.3)
				add("heel", 0.3)
			if id == 575:
				add("stone", 0.3)
			if id == 578:
				add("buckle", 0.3)
		566, 568, 574:
			add("bell", 0.5)
		569:
			add("tap", 1.3)
			clips.tunnel = reverb(clips.tap)
		582:
			add("slam", 0.9)
			add("sub", 0.9)
		415, 581:
			var bytes := Marshalls.base64_to_raw(preload("res://sound_voice.gd").PCM)
			# Linear upsampling from the local 12 kHz speech take.
			for i in range(0, bytes.size(), 2):
				var a := bytes.decode_s16(i) / 32768.0
				var b := bytes.decode_s16(mini(i + 2, bytes.size() - 2)) / 32768.0
				speech.append(a)
				speech.append((a + b) * 0.5)


func add(kind: String, seconds: float):
	var a := PackedFloat32Array()
	a.resize(roundi(seconds * RATE))
	var lp := 0.0
	for i in a.size():
		var t := i / float(RATE)
		var p := t * TAU
		var noise := rng.randf_range(-1.0, 1.0)
		lp += 0.24 * (noise - lp)
		var value := 0.0
		match kind:
			"hit":
				value = (0.78 * sin(p * (142.0 - 68.0 * t)) + 0.16 * noise) * exp(-17.0 * t)
			"click":
				value = (0.29 * sin(173.0 * p) + 0.28 * sin(3610.0 * p) + 0.18 * noise) * exp(-8.0 * t)
			"boot":
				value = (0.35 * sin(p * 135) + 0.45 * lp) * exp(-26.0 * t)
				if t > 0.045:
					value += 0.25 * lp * exp(-45.0 * (t - 0.045))
			"scuff":
				value = 0.46 * lp * exp(-18.0 * t)
				if t > 0.036:
					value += 0.29 * sin((t - 0.036) * TAU * 210) * exp(-24.0 * (t - 0.036))
			"heel":
				value = (0.21 * noise + 0.24 * sin(p * 474)) * exp(-65.0 * t)
				if t > 0.019:
					value += 0.39 * sin((t - 0.019) * TAU * 98) * exp(-19.0 * (t - 0.019))
			"stone":
				value = (0.42 * sin(p * 1240) + 0.2 * sin(p * 1833) + 0.24 * noise) * exp(-42.0 * t)
			"buckle":
				for j in 3:
					var u: float = t - [0.014, 0.043, 0.105][j]
					if u >= 0.0:
						var phase: float = TAU * u * [2540, 3443, 2035][j]
						value += (0.15 * sin(phase) + 0.08 * sin(1.47 * phase)) * exp(-36 * u)
			"bell":
				value = 0.28 * sin(p * 562) * exp(-3.8 * t)
				value += (0.19 * sin(p * 2173) + 0.12 * sin(p * 3410)) * exp(-5.8 * t)
			"tap":
				value = (0.53 * sin(p * 622) + 0.34 * noise) * exp(-45.0 * t)
			"slam":
				value = (0.35 * sin(p * 782) + 0.25 * (noise - lp)) * exp(-30.0 * t)
			"sub":
				value = 0.47 * sin(p * 48) * exp(-6.0 * t)
		a[i] = value * minf(1.0, i / 12.0) * minf(1.0, (a.size() - i) / 192.0)
	clips[kind] = a


func match_power(wet: PackedFloat32Array, dry: PackedFloat32Array) -> PackedFloat32Array:
	var a := 0.0
	var b := 0.0
	for i in wet.size():
		a += dry[i] * dry[i]
		b += wet[i] * wet[i]
	var gain := sqrt(a / b)
	for i in wet.size():
		wet[i] *= gain
	return wet


func limit(dry: PackedFloat32Array) -> PackedFloat32Array:
	# Compute a gain envelope for each prerecorded hit. Traverse backwards
	# for a 4 ms lookahead attack, forwards for a 90 ms release.
	var wet := dry.duplicate()
	var gain := 1.0
	for i in range(dry.size() - 1, -1, -1):
		gain = minf(1.0, minf(gain + 1.0 / 96.0, CEILING / maxf(0.00001, absf(dry[i]))))
		wet[i] = gain
	gain = 1.0
	for i in dry.size():
		gain = minf(wet[i], gain + (1.0 - gain) / 2160.0)
		wet[i] = dry[i] * gain
	return wet


func reverb(dry: PackedFloat32Array) -> PackedFloat32Array:
	# Six parallel combs with different path lengths make a diffuse tail.
	var wet := dry.duplicate()
	for delay in [697, 827, 983, 1163, 1327, 1481]:
		var line := dry.duplicate()
		for i in range(delay, dry.size()):
			line[i] += 0.79 * line[i - delay]
			wet[i] += 0.22 * line[i - delay]
	return wet
