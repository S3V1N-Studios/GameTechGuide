extends SceneTree
## Replay source for the CPU traces in budget.gd. To collect a new sample, run
## godot --headless --disable-render-loop --path game --script res://budget_probe.gd
## The printed times are microseconds. A replay uses one saved run on both sides.

var targets := PackedVector2Array()
var buckets := {}
var shots := PackedVector2Array()
var mixed := PackedFloat32Array()
var hits := 0


func _initialize():
	for j in 4096:
		var p = Vector2((j % 64) * 16 + 8, (j / 64) * 16 + 8)
		targets.append(p)
		var key = Vector2i(p / 64.0)
		if not buckets.has(key):
			buckets[key] = []
		buckets[key].append(p)
	mixed.resize(800)
	for j in 3:
		frame(j, false)
	print("# ", OS.get_processor_name(), ", Godot ", Engine.get_version_info().string)
	hits = 0
	var check := 0
	var history := []
	var profile := []
	for j in 480:
		var parts := frame(j, false)
		if j == 15:
			check = hits
		if j == 11:
			profile = parts
		history.append(parts.reduce(func(a,b): return a+b))
	print("const HISTORY = ", history)
	print("const PARTS = ", profile)
	hits = 0
	var accelerated := []
	for j in 16:
		accelerated.append(frame(j, true).reduce(func(a,b): return a+b))
	print("const GRID = ", accelerated)
	assert(check == hits)
	print("const HITS = ", hits)
	for variant in ["BURST", "EVEN", "OPEN", "LIMIT"]:
		print("const ", variant, " = ", pace(variant))
	quit()


func frame(f: int, grid: bool) -> Array:
	var start = Time.get_ticks_usec()
	var n = 450 + (f*13)%210 if f % 37 == 11 or f == 5 else 42
	shots.resize(n)
	for j in n:
		shots[j] = Vector2((j*29+f*7)%1024, (j*37+f*3)%1024)
	var script_end = Time.get_ticks_usec()
	for shot in shots:
		if grid:
			var center = Vector2i(shot / 64.0)
			for y in range(center.y-1,center.y+2):
				for x in range(center.x-1,center.x+2):
					for p: Vector2 in buckets.get(Vector2i(x,y), []):
						if p.distance_squared_to(shot) < 36:
							hits += 1
		else:
			for p in targets:
				if p.distance_squared_to(shot) < 36:
					hits += 1
	var physics_end = Time.get_ticks_usec()
	# Mix four synthetic test oscillators into memory. No audio output.
	for j in mixed.size():
		var sample = (j + f*800) * TAU / 48000.0
		mixed[j] = .2*(sin(200*sample)+sin(350*sample)+sin(512*sample)+sin(600*sample))
	var end = Time.get_ticks_usec()
	return [script_end-start, physics_end-script_end, end-physics_end]


func pace(variant: String) -> Array:
	var times := []
	var start = Time.get_ticks_usec()
	var last = start
	for j in 8:
		frame(j+20, false)
		var due = start
		match variant:
			"BURST": due += 15000*(j+1) - (10000 if j % 2 == 0 else 0)
			"EVEN": due += 15000*(j+1)
			"LIMIT": due = last + 10000
		if due > Time.get_ticks_usec()+500:
			OS.delay_usec(due-Time.get_ticks_usec()-500)
		while Time.get_ticks_usec() < due:
			pass
		var end = Time.get_ticks_usec()
		times.append(end-last)
		last = end
	return times
