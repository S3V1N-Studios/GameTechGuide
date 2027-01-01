extends Node2D
## Deterministic field, surface and reconstruction labs for Beacon Run.
const Ink = Color("122539")
const Gold = Color("ffb83e")
const Mint = Color("39dfc6")
const White = Color("f9faf0")
const Water = Color("14618a")
const Azure = Color("9be0ee")
const Stone = preload("res://land_stone.gd")
var id: int
var enabled: bool
var rng := RandomNumberGenerator.new()
var frame := 0
var clock := 0.0
var progress := 0.0
var move := Vector2.ZERO
var post := Vector2(266, 157)
var cloud: ShaderMaterial
var specimen: Node2D


func build(n, side, _vp):
	id = n
	enabled = side
	rng.seed = 1086
	match id:
		175:
			cloud = ShaderMaterial.new()
			cloud.shader = preload("res://shaders/land_cloud.gdshader")
			cloud.set_shader_parameter("volume", enabled)
			var sky := ColorRect.new()
			sky.size = Vector2(576, 324)
			sky.material = cloud
			sky.show_behind_parent = true
			add_child(sky)
		185: _wave_seed()
		199: _pivot_data()
		202: _plant()
		368: _pool()
		389: _roads()
		390: _hill()
		392: _cave()
		393: _wall()
		394, 476:
			specimen = Stone.new()
			add_child(specimen)
			specimen.build(n, enabled)
		506: _tracers()


func tick(f, keys, manual):
	frame = f
	clock = f / 60.0
	if manual:
		move = Vector2(keys.x, keys.z)
		progress = clampf(progress + (keys.x - keys.z) * .009, 0, 1)
	else:
		progress = minf(f / 150., 1.)
	match id:
		175: cloud.set_shader_parameter("flight", progress)
		185: _ocean_step(clock)
		202: _forest_step()
		368:
			if manual and keys.jump and f % 20 == 0:
				_splash()
			_wave_step()
		389:
			if f == 10:
				_choose(22)
			if (f >= 40 and f % 2 == 0) or (manual and keys.jump):
				_collapse()
		390:
			if enabled and f > 4 and (f < 142 or (manual and keys.jump)):
				for drop in 9:
					_erode()
		394, 476: specimen.orbit(progress)
		506:
			if manual:
				post = (post + 3 * move).clamp(Vector2(120, 89), Vector2(456, 235))
			else:
				post = Vector2(260, 127 + 72 * smoothstep(65, 92, f))
			_advect()
	queue_redraw()


func _draw():
	if id == 175:
		_glider()
		return
	draw_rect(Rect2(0, 0, 576, 324), Ink)
	match id:
		185: _sea()
		199: _branch()
		202: _forest()
		368: _height_grid()
		389: _board()
		390: _terrain()
		392: _cutaway()
		393: _masonry()
		395: _rings()
		506: _trough()


func _caption(pos: Vector2, word: String, color := White, size := 18):
	draw_string(ThemeDB.fallback_font, pos, word, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _tag(pos: Vector2, word: String, color := White):
	var size: Vector2 = ThemeDB.fallback_font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 17)
	draw_rect(Rect2(pos, size + Vector2(20, 8)), Color(Ink, .93))
	_caption(pos + Vector2(10, 21), word, color, 17)


func _poly(points: PackedVector2Array, tint: Color):
	# An edge-on triangle can have less area than the triangulator's tolerance.
	if points.size() == 3 and absf((points[1] - points[0]).cross(points[2] - points[0])) < .05:
		return
	draw_colored_polygon(points, tint)


func _backdrop(horizon: float):
	draw_rect(Rect2(0, 0, 576, horizon), Azure)
	draw_circle(Vector2(452, 44), 28, Color("fff6cb"))
	for row in 2:
		var path := PackedVector2Array([Vector2(-5, horizon + 1)])
		for x in range(-5, 600, 18):
			var h := 30 + 15 * sin(x * .035 + 5 * row) + 10 * cos(.069 * x)
			path.append(Vector2(x, horizon - h * (1.0 - .42 * row)))
		path.append(Vector2(590, horizon + 1))
		_poly(path, Color("6996ae") if row == 0 else Color("467489"))


func _glider():
	# A fixed chase-camera reference against the moving volume.
	draw_set_transform(Vector2(288, 246), sin(progress * TAU) * .11)
	_poly([Vector2(-94, 2), Vector2(0, -9), Vector2(94, 2), Vector2(0, 10)], Ink)
	for sign_x in [-1, 1]:
		_poly([Vector2(sign_x * 89, 1), Vector2(0, -7), Vector2(sign_x * 22, 5)], Gold)
		_poly([Vector2(0, 9), Vector2(sign_x * 29, 15), Vector2(0, 17)], Ink)
	draw_circle(Vector2.ZERO, 11, Ink)
	draw_circle(Vector2(0, -2), 7, Mint)
	_poly([Vector2(-3, 12), Vector2(0, -18), Vector2(4, 12)], Gold)
	draw_set_transform(Vector2.ZERO)
	_tag(Vector2(12, 12), "Climbing   %d%%" % int(100 * progress))


# 32 × 32 separable inverse FFT. Pair conjugate coefficients to obtain a real field.
const N = 32
var waves := []
var spectrum := PackedFloat32Array()
var sea := PackedVector2Array()


func _wave_seed():
	spectrum.resize(N * N)
	sea.resize(N * N)
	for y in range(-12, 13):
		for x in range(1, 13):
			var k := Vector2(x, y).length()
			var primary := x == 1 and y == 2
			if not primary and (not enabled or k < 2.5 or rng.randf() > .34):
				continue
			var amp := .7 if primary else 1.35 / pow(k, 1.6)
			var a := x + posmod(y, N) * N
			var b := N - x + posmod(-y, N) * N
			waves.append([a, b, amp, sqrt(9.81 * k), .0 if primary else rng.randf() * TAU])
			spectrum[a] = amp
			spectrum[b] = amp


func _ifft(offset: int, stride: int):
	var j := 0
	for i in range(1, N):
		var bit := N >> 1
		while j & bit:
			j ^= bit
			bit >>= 1
		j ^= bit
		if i < j:
			var temp := sea[offset + stride * i]
			sea[offset + stride * i] = sea[offset + stride * j]
			sea[offset + stride * j] = temp
	var span := 2
	while span <= N:
		var halfspan := span >> 1
		for k in halfspan:
			var angle := TAU * k / span
			var factor := Vector2(cos(angle), sin(angle))
			for i in range(k, N, span):
				var a := offset + stride * i
				var b := a + stride * halfspan
				var term := Vector2(sea[b].x * factor.x - sea[b].y * factor.y, sea[b].dot(Vector2(factor.y, factor.x)))
				sea[b] = sea[a] - term
				sea[a] += term
		span *= 2


func _ocean_step(t):
	sea.fill(Vector2.ZERO)
	for wave in waves:
		var angle = wave[3] * t + wave[4]
		var z := Vector2(cos(angle), sin(angle)) * float(wave[2]) * .5
		sea[wave[0]] = z
		sea[wave[1]] = Vector2(z.x, -z.y)
	for i in N:
		_ifft(i * N, 1)
	for i in N:
		_ifft(i, N)


func _shade_triangle(a: Vector2, b: Vector2, c: Vector2, ca: Color, cb: Color, cc: Color):
	if absf((b - a).cross(c - a)) >= .05:
		draw_polygon(PackedVector2Array([a, b, c]), PackedColorArray([ca, cb, cc]))


func _sea():
	# Use centred slope estimates shared by neighbouring patches. Interpolate
	# colour across triangles so the spectrum controls the visible ridges.
	var colors := PackedColorArray()
	for i in sea.size():
		var slope := sea[posmod(i - N, sea.size())].x - sea[(i + N) % sea.size()].x
		var light := clampf(.47 + .46 * slope + .12 * sea[i].x, .0, 1.)
		var tint := Color("09385b").lerp(Color("2ad0ce"), light)
		colors.append(tint.lerp(White, .83 * smoothstep(.80, 1.23, .42 + .53 * slope + .22 * sea[i].x)))
	_backdrop(85)
	draw_rect(Rect2(0, 85, 576, 240), Water)
	for y in range(0, 43):
		var a := float(y * (y + 12)) * .111
		var b := float((y + 1) * (y + 13)) * .111
		var s := 8. + .5 * y
		for x in range(-38, 38):
			if absf(x * s) > 332: continue
			var i := (y % N) * N
			var j := ((y + 1) % N) * N
			var u := posmod(x, N)
			var v := posmod(x + 1, N)
			var h := sea[i + u].x
			var p := Vector2(288 + x * s, 86 + a - h * s * .54)
			var q := Vector2(p.x + s, 86 + a - sea[i + v].x * s * .54)
			var r := Vector2(288 + (x + 1) * (s + .5), 86 + b - sea[j + v].x * (s + .5) * .54)
			var w: Vector2 = Vector2(r.x - s - .5, 86 + b - sea[j + u].x * (s + .5) * .54)
			# Choppy projected patches can fold. Split them into triangles.
			_shade_triangle(p, q, w, colors[i + u], colors[i + v], colors[j + u])
			_shade_triangle(w, q, r, colors[j + u], colors[i + v], colors[j + v])
	draw_rect(Rect2(12, 12, 119, 140), Ink)
	_caption(Vector2(26, 35), "Spectrum", White, 17)
	for i in spectrum.size():
		if spectrum[i] > 0:
			var pt := Vector2(71 + 3.4 * ((i % N + 16) % N - 16), 94 + 3.4 * ((int(i / N) + 16) % N - 16))
			draw_circle(pt, clampf(2 + log(spectrum[i] * 38), 1.45, 4), Gold if spectrum[i] > .3 else Mint)
	_tag(Vector2(12, 279), "32 × 32   inverse FFT")


# A compact floating-point image stores local hinge positions and parent indices.
var pivots: Image
var starts := PackedVector2Array()
var tips := PackedVector2Array()


func _pivot_data():
	pivots = Image.create(6, 1, false, Image.FORMAT_RGBAF)
	for i in 6:
		var local = [Vector2.ZERO, Vector2(0, -86), Vector2(0, -58), Vector2(0, -111), Vector2(0, -57), Vector2(0, -140)][i]
		pivots.set_pixel(i, 0, Color(local.x, local.y, [-1, 0, 1, 0, 3, 0][i], [145, 92, 71, 93, 66, 68][i]))


func _branch():
	_backdrop(257)
	draw_rect(Rect2(0, 251, 576, 73), Color("76a84e"))
	_poly([Vector2(0, 291), Vector2(258, 263), Vector2(576, 282), Vector2(576, 324), Vector2(0, 324)], Color("527749"))
	var gust := sin(clock * 3.7)
	var angles := []
	starts.clear()
	tips.clear()
	for i in 6:
		var data := pivots.get_pixel(i, 0)
		var parent := int(data.b)
		var p := Vector2(253, 284)
		var rot := .074 * gust
		if parent >= 0:
			p = starts[parent] + Vector2(data.r, data.g).rotated(angles[parent])
			rot = angles[parent] + [-.1, -.92, .62, 1.04, -.55, .12][i]
			if enabled:
				rot += sin(clock * 3.7 - .52 * (1 + parent)) * (.26 if parent == 0 else .48)
		angles.append(rot)
		starts.append(p)
		tips.append(p + Vector2(0, -data.a).rotated(rot))
		draw_line(p, tips[i], Color("543630"), 17 if i == 0 else 10, true)
		draw_line(p - Vector2(3, 0), tips[i], Color("ad7042"), 6 if i == 0 else 3, true)
	for i in range(1, 6):
		for j in 8:
			var pt := tips[i] + Vector2.from_angle(TAU * j / 8.0) * Vector2(24, 19)
			draw_circle(pt, 19, Color("196353") if j < 4 else Color("3d934e"))
		draw_circle(tips[i], 26, Color("80b74e"))
		draw_circle(tips[i] - Vector2(4, 14), 16, Color("abc959"))
	for i in [0, 1, 2]:
		draw_circle(starts[i], 12, Ink)
		draw_circle(starts[i], 10, Gold if i == 0 or enabled else White)
		_caption(starts[i] + Vector2(-5, 6), str(i), Ink, 16)
	draw_rect(Rect2(407, 13, 157, 127), Ink)
	_caption(Vector2(419, 38), "Hinge data", White)
	for i in 3:
		var d := pivots.get_pixel(i, 0)
		_caption(Vector2(419, 65 + i * 29), "%d    %s" % [i, "root" if i == 0 else "%d above %d" % [-d.g, int(d.b)]], Gold if i == 0 or enabled else White, 16)
	for i in 10:
		var x := fmod(79 * i + 155 * clock, 670) - 70
		var y := 28 + (i * 43 % 197)
		if x < 350 or y > 150:
			draw_line(Vector2(x, y), Vector2(x + 34, y - 2), Color(White, .65), 2)


# A mesh tree uses three rings of triangular faces. A distant card uses one
# texture with the same profile, generated once and reused for every instance.
var trees := []
var fir_card: ImageTexture
var mesh_count := 0
var card_count := 0
var forest_view := []


func _plant():
	for row in range(13, 0, -1):
		for col in range(-5, 6):
			if col == 0: continue
			trees.append(Vector3(col * 2.1 + rng.randf_range(-.4, .4), rng.randf_range(.84, 1.21), row * 2.4 + rng.randf_range(-.5, .5)))
	var pic := Image.create(64, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 64:
			var u := absf(x - 31.5) / 64.
			var h := (128. - y) / 128.
			if u < .05 and h < .32:
				pic.set_pixel(x, y, Color("745346"))
			for tier in 3:
				var down := .66 + .17 * tier - h
				if down >= 0 and down < .46 and u < down * (1. - .16 * tier):
					var v:= clampf((x - 31.5) / (down * 64. + .1), -1., 1.)
					pic.set_pixel(x, y, Color("165c51").lerp(Color("7ecf63"), clampf(.5 - v * .65 + .09 * tier, 0, 1)))
	pic.generate_mipmaps()
	fir_card = ImageTexture.create_from_image(pic)


func _forest_step():
	mesh_count = 0
	card_count = 0
	forest_view.clear()
	for tree in trees:
		var z: float = tree.z + 5.5 - progress * 7.5
		var x: float = tree.x - .8 * sin(progress * PI)
		var h: float = tree.y * 3.65 * 350. / z
		var pt := Vector2(288 + x * 350 / z, 78 + 740 / z)
		if pt.x < -.25 * h or pt.x > 576 + .25 * h or pt.y - h > 324: continue
		var card := enabled and z > 12.
		mesh_count += int(not card)
		card_count += int(card)
		forest_view.append([pt, h, card, atan2(x, z)])


func _forest():
	_backdrop(90)
	draw_rect(Rect2(0, 78, 576, 246), Color("79a957"))
	_poly([Vector2(282, 78), Vector2(294, 78), Vector2(444, 324), Vector2(116, 324)], Color("e4b474"))
	for tree in forest_view:
		var pt: Vector2 = tree[0]
		var h: float = tree[1]
		draw_set_transform(pt, 0., Vector2(h * .31, h * .048))
		draw_circle(Vector2.ZERO, 1, Color("415e43"))
		draw_set_transform(Vector2.ZERO)
		if tree[2]:
			draw_texture_rect(fir_card, Rect2(pt - Vector2(h * .25, h), Vector2(h * .5, h)), false)
			continue
		draw_line(pt, pt - Vector2(0, h * .32), Color("745346"), h * .05)
		for tier in 3:
			var apex := pt - Vector2(0, h * (.66 + tier * .17))
			var ring := []
			for j in 9:
				var a: float = TAU * j / 8 + tree[3]
				ring.append(Vector3(cos(a) * .23, .46 - .047 * sin(a), sin(a)))
			for k in 8:
				var normal: Vector3 = (ring[k] + ring[k + 1]) * .5
				if normal.z < 0: continue
				var p: Vector3 = ring[k]
				var q: Vector3 = ring[k + 1]
				var tint := Color("165c51").lerp(Color("7ecf63"), clampf(.42 - 2.6 * normal.x + .09 * tier, .0, 1.))
				_poly([apex, apex + Vector2(p.x * (1 - .16 * tier), p.y) * h, apex + Vector2(q.x * (1 - .16 * tier), q.y) * h], tint)
	_tag(Vector2(12, 12), "%d tree meshes    %d pictures" % [mesh_count, card_count], Mint if enabled else Gold)


# Linear shallow water. Heights sit at cell centres, fluxes on the
# right/bottom edges. Impermeable edges carry zero normal velocity.
const SX = 84
const SY = 44
var water := PackedFloat32Array()
var flow := PackedVector2Array()
var solid := PackedByteArray()


func _pool():
	water.resize(SX * SY)
	flow.resize(SX * SY)
	solid.resize(SX * SY)
	for i in water.size():
		var p := Vector2(i % SX, int(i / SX))
		solid[i] = int(p.distance_to(Vector2(42, 22)) < 6.3)
	_splash()


func _splash():
	for i in water.size():
		var d := Vector2(i % SX - 22, int(i / SX) - 22)
		water[i] = 1.6 * exp(-d.length_squared() / 14.)


func _wave_step():
	if not enabled:
		for i in water.size(): water[i] *= .993
		return
	for i in water.size():
		if solid[i]: continue
		var v: Vector2 = flow[i] * .997
		if i % SX < SX - 1 and not solid[i + 1]: v.x += .365 * (water[i] - water[i + 1])
		if i < SX * (SY - 1) and not solid[i + SX]: v.y += .365 * (water[i] - water[i + SX])
		flow[i] = v
	for i in water.size():
		if solid[i]: continue
		var delta := -flow[i].x - flow[i].y
		if i >= SX: delta += flow[i - SX].y
		if i % SX > 0: delta += flow[i - 1].x
		water[i] += .365 * delta


func _height_grid():
	for i in water.size():
		var xy := Vector2(36 + i % SX * 6, 16 + int(i / SX) * 6)
		var tint := Water.lerp(Color("8cfff0") if water[i] > 0 else Color("05162c"), clampf(absf(water[i]) * 7, 0, 1))
		draw_rect(Rect2(xy, Vector2(5, 5)), tint)
	draw_circle(Vector2(291, 151), 39, Ink)
	draw_circle(Vector2(291, 143), 37, Color("d38036"))
	draw_circle(Vector2(291, 139), 34, Gold)
	draw_circle(Vector2(291, 139), 19, Color("ffe294"), false, 3)
	_caption(Vector2(38, 308), "Low")
	for i in 40:
		var c := Water.lerp(Color("05162c") if i < 20 else Color("8cfff0"), absf(i - 20) * .05)
		draw_rect(Rect2(85 + i * 5, 294, 5, 14), c)
	_caption(Vector2(293, 308), "High")
	_caption(Vector2(411, 308), "Water height", Mint)


# Four road bits give every tile a north/east/south/west socket pattern.
# Each domain is a set of allowed tiles. Propagate socket support until stable.
const Cols = 9
const Rows = 5
const Step = [-Cols, 1, Cols, -1]
var domains := []
var choice := -1
var mismatches := 0


func _roads():
	for cell in Cols * Rows:
		var options := []
		for tile in 16:
			if (cell % Cols == 0 and tile & 8) or (cell % Cols == Cols - 1 and tile & 2): continue
			if (cell < Cols and tile & 1) or (cell >= Cols * (Rows - 1) and tile & 4): continue
			options.append(tile)
		domains.append(options)


func _adjacent(cell, d):
	if (cell % Cols == 0 and d == 3) or (cell % Cols == Cols - 1 and d == 1): return -1
	var neighbor = cell + Step[d]
	return neighbor if neighbor >= 0 and neighbor < domains.size() else -1


func _choose(cell: int):
	choice = cell
	var options: Array = domains[cell]
	domains[cell] = [11 if cell == 22 else options[rng.randi() % options.size()]]
	if not enabled: return
	var todo := [cell]
	while not todo.is_empty():
		var i = todo.pop_back()
		for d in 4:
			var other := int(_adjacent(i, d))
			if other < 0: continue
			var support := 0
			for tile in domains[i]: support |= 1 << ((tile >> d) & 1)
			var allowed := []
			for tile in domains[other]:
				if support & (1 << ((tile >> ((d + 2) % 4)) & 1)):
					allowed.append(tile)
			if allowed.size() < domains[other].size():
				domains[other] = allowed
				todo.append(other)


func _collapse():
	var cell := -1
	var smallest := 17
	for i in domains.size():
		var count: int = domains[i].size()
		if count > 1 and count < smallest:
			smallest = count
			cell = i
	if cell >= 0:
		_choose(cell)


func _board():
	var ends := []
	var solved := 0
	for i in domains.size():
		var p := Vector2(72 + (i % Cols) * 54, 36 + int(i / Cols) * 54)
		var count: int = domains[i].size()
		draw_rect(Rect2(p - Vector2(26, 26), Vector2(52, 52)), Color("368c70") if count == 1 else Color("20445b"))
		if count > 1:
			var neighbor: bool = abs(i - 22) in [1, Cols]
			_caption(p + Vector2(-6 if count < 10 else -12, 7), str(count), Gold if neighbor else Azure, 20)
			continue
		solved += 1
		var tile: int = domains[i][0]
		if tile == 0:
			draw_circle(p + Vector2(3, 4), 14, Color("226047"))
			draw_circle(p, 13, Color("91c24f"))
		else:
			draw_circle(p, 10, Ink)
		for d in 4:
			if not tile & (1 << d): continue
			var v: Vector2 = Vector2.UP.rotated(PI * d * .5)
			draw_line(p, p + 27 * v, Ink, 19)
			draw_line(p + 11 * v, p + 24 * v, White, 2)
			var j = _adjacent(i, d)
			if j >= 0 and domains[j].size() == 1 and not domains[j][0] & (1 << ((d + 2) % 4)):
				ends.append(p + 27 * v)
		if choice == i and solved < 45:
			draw_rect(Rect2(p - Vector2(25, 25), Vector2(50, 50)), Gold, false, 3)
	for pt in ends:
		draw_circle(pt, 6, Color("ff765b"))
		draw_line(pt - Vector2(3, 3), pt + Vector2(3, 3), Ink, 2)
	mismatches = ends.size()
	if solved < 45:
		_caption(Vector2(51, 307), "Choices per tile", White)
		_caption(Vector2(325, 307), "%d of 45 placed" % solved, Gold)
	else:
		_caption(Vector2(51, 307), "%d unmatched road ends" % mismatches, Mint if not mismatches else Gold)


# Water packets choose a steep downhill neighbour, pick up loose soil and
# settle excess sediment when the grade levels out.
const HillW = 70
const HillH = 40
var height := PackedFloat32Array()
var before := PackedFloat32Array()
var tracks := PackedFloat32Array()
var deepest := 0


func _hill():
	height.resize(HillW * HillH)
	tracks.resize(height.size())
	for y in HillH:
		for x in HillW:
			var slope := clampf((33. - y) / 33., 0., 1.)
			var ridge := sin(.21 * x + sin(y * .18)) + .3 * sin(.61 * x + y * .2)
			var h := 12 * pow(slope, 1.48) + 2.8 * slope * ridge
			height[x + y * HillW] = h + .03 * sin(x * y * .87)
	before = height.duplicate()
	deepest = 6 * HillW + 30


func _erode():
	var i := rng.randi_range(3, HillW - 4) + HillW * rng.randi_range(0, 8)
	var load_soil := .0
	for step in 56:
		if i >= height.size() - HillW or i % HillW in [0, HillW - 1]:
			height[i] += load_soil
			return
		var best := i
		var grade := .0
		for dir in [-1, 1, HillW, HillW - 1, HillW + 1]:
			var drop := (height[i] - height[i + dir]) * (.707 if dir > HillW or dir == HillW - 1 else 1.)
			if drop > grade:
				grade = drop
				best = i + dir
		if best == i or step == 55:
			height[i] += load_soil
			return
		var amount := (minf(.22, .40 * grade) - load_soil) * .32
		height[i] -= amount
		load_soil += amount
		tracks[i] += 1.
		i = best


func _hill_point(i) -> Vector2:
	return Vector2(14 + i % HillW * 7.8, 151 + int(i / HillW) * 3.55 - 8. * height[i])


func _terrain():
	_backdrop(140)
	draw_rect(Rect2(0, 133, 576, 191), Color("426b50"))
	var colors := PackedColorArray()
	for i in height.size():
		var east := i + 1 if i % HillW < HillW - 1 else i
		var west := i - 1 if i % HillW else i
		var shade := clampf(.48 + (height[west] - height[east]) * .45 + height[i] * .016, .0, 1.)
		var tint := Color("604832").lerp(Color("eec683"), shade)
		var delta := before[i] - height[i]
		if delta > .035:
			tint = tint.lerp(Color("173f50"), minf(1., delta * 1.4))
		if delta < -.035:
			tint = tint.lerp(Color("ffe69c"), minf(1., -delta * 2.))
		if tracks[i] > 30 and frame < 130:
			tint = tint.lerp(Mint, .54)
		colors.append(tint)
		if delta > before[deepest] - height[deepest]: deepest = i
	for y in HillH - 1:
		for x in HillW - 1:
			var i := x + y * HillW
			var a := _hill_point(i)
			var b := _hill_point(i + 1)
			var c := _hill_point(i + 1 + HillW)
			var d := _hill_point(i + HillW)
			_shade_triangle(a, b, c, colors[i], colors[i + 1], colors[i + 1 + HillW])
			_shade_triangle(a, d, c, colors[i], colors[i + HillW], colors[i + 1 + HillW])
	if frame < 127:
		for i in 79:
			var p := Vector2(32 + (113 * i % 507), fmod(7.1 * i + clock * 230, 173))
			draw_line(p, p + Vector2(-3, 9), Color(White, .8), 2)
	if enabled and frame > 80:
		var p := _hill_point(deepest)
		var label_x := clampf(p.x - 59, 24, 423)
		draw_circle(p, 10, Gold, false, 3)
		draw_line(p + Vector2.DOWN * 10, Vector2(label_x + 59, 276), Gold, 2)
		_tag(Vector2(label_x, 274), "Deepest cut", Gold)
	else:
		_tag(Vector2(38, 274), "Rainfall" if frame < 127 else "Soil stays in place")


# Marching cubes with face connectivity assembled from edge signs. Traversing
# each contour produces the cell triangles without a fixed 256-case lookup.
const Corners = [
	Vector3(0,0,0), Vector3(1,0,0), Vector3(1,1,0), Vector3(0,1,0),
	Vector3(0,0,1), Vector3(1,0,1), Vector3(1,1,1), Vector3(0,1,1)
]
const Edges = [[0,1], [1,2], [2,3], [3,0], [4,5], [5,6], [6,7], [7,4], [0,4], [1,5], [2,6], [3,7]]
const Faces = [[0,1,2,3], [4,5,6,7], [0,9,4,8], [2,10,6,11], [1,10,5,9], [3,11,7,8]]
var triangles := []
var samples := PackedVector3Array()
var highlight := Vector3.ZERO
var detail := []


func _density(p: Vector3):
	var rock := 1. - ((p - Vector3(8, .7, 5)) / Vector3(8.4, 10.3, 8)).length()
	var tunnel := Vector2(p.x - 8. + .5 * sin(p.z), p.y - 1.5).length() * .166 - .63
	return minf(rock, tunnel)


func _cell(base: Vector3) -> Array:
	var field := []
	for v in Corners: field.append(_density(base + v))
	var points := {}
	var neighbors := {}
	for i in Edges.size():
		var a = Edges[i][0]
		var b = Edges[i][1]
		if (field[a] > 0) == (field[b] > 0): continue
		var t = field[a] / (field[a] - field[b])
		points[i] = Corners[a].lerp(Corners[b], t)
		neighbors[i] = []
	for face in Faces:
		var cross := []
		for edge in face:
			if points.has(edge): cross.append(edge)
		for k in range(0, cross.size(), 2):
			neighbors[cross[k]].append(cross[k + 1])
			neighbors[cross[k + 1]].append(cross[k])
	var result := []
	while not neighbors.is_empty():
		var edge = neighbors.keys()[0]
		var ring := []
		while neighbors.has(edge):
			ring.append(points[edge])
			var options = neighbors[edge]
			neighbors.erase(edge)
			edge = options[0] if neighbors.has(options[0]) else options[1]
		for k in range(1, ring.size() - 1):
			result.append([ring[0], ring[k], ring[k+1]])
	return result


func _cave():
	var score := INF
	for z in range(10, -1, -1):
		for y in 12:
			for x in 17:
				var p := Vector3(x, y, z)
				if _density(p) > 0: samples.append(p)
				if x == 16 or y == 11 or z == 10: continue
				var tris := _cell(p)
				for tri in tris:
					var a: Vector3 = p + tri[0]
					var b: Vector3 = p + tri[1]
					var c: Vector3 = p + tri[2]
					var n := (b - a).cross(c - a).normalized()
					var light := absf(n.dot(Vector3(-.5, .8, -.3)))
					triangles.append([a, b, c, light, (a + b + c).dot(Vector3(.3, -.25, 1.))])
				if z == 0 and tris.size() == 2:
					var dist := p.distance_to(Vector3(10, 5, 0))
					if dist < score:
						score = dist
						detail = tris
						highlight = p
	triangles.sort_custom(func(a,b): return a[4] > b[4])


func _project(p: Vector3) -> Vector2:
	return Vector2(p.x - .34 * p.z, -p.y - .32 * p.z)


func _facet(points: PackedVector2Array, tint: Color, line: Color, width: float):
	if absf((points[1] - points[0]).cross(points[2] - points[0])) < .025: return
	_poly(points, tint)
	points.append(points[0])
	draw_polyline(points, line, width, true)


func _cut_face(base: Vector2):
	# Cap the section with the same interpolated edge crossings. Otherwise the
	# near and far openings can read as disconnected layers of rock.
	for x in 16:
		for y in 11:
			var origin := Vector3(x, y, 0)
			var loop := PackedVector2Array()
			for i in 4:
				var p: Vector3 = origin + Corners[i]
				var q: Vector3 = origin + Corners[(i + 1) % 4]
				var a: float = _density(p)
				var b: float = _density(q)
				if a > 0.: loop.append(base + _project(p) * 18)
				if (a > 0.) != (b > 0.):
					loop.append(base + _project(p.lerp(q, a / (a - b))) * 18)
			if loop.size() > 2:
				_poly(loop, Color("176377"))
				loop.append(loop[0])
				draw_polyline(loop, Color(Ink, .28), 1.)


func _cutaway():
	var base := Vector2(88, 278)
	var zoom := Vector2(455, 188)
	draw_rect(Rect2(403, 42, 164, 205), Color("1d3a52"))
	_caption(Vector2(429, 70), "One cube", Gold)
	if enabled:
		for tri in triangles:
			var shade := Color("16465c").lerp(Color("4ce3bd"), tri[3])
			_facet([base + _project(tri[0]) * 18, base + _project(tri[1]) * 18, base + _project(tri[2]) * 18], shade, Color(Ink, .36), .8)
		_cut_face(base)
	else:
		for p in samples:
			draw_circle(base + _project(p) * 18, 2.5, Color("186178").lerp(Mint, 1. - p.z / 10.))
	var focus := base + _project(highlight + Vector3.ONE * .5) * 18
	draw_circle(focus, 21, Gold, false, 3)
	draw_line(focus + Vector2(18, -11), Vector2(403, 104), Gold, 2)
	for pair in Edges:
		draw_line(zoom + _project(Corners[pair[0]]) * 74, zoom + _project(Corners[pair[1]]) * 74, Azure, 2, true)
	if enabled:
		for tri in detail:
			_facet([zoom + _project(tri[0]) * 74, zoom + _project(tri[1]) * 74, zoom + _project(tri[2]) * 74], Mint, Gold, 2)
	for v in Corners:
		draw_circle(zoom + _project(v) * 74, 5, White if _density(highlight + v) > 0 else Ink)
	_caption(Vector2(422, 229), "%d triangles" % detail.size() if enabled else "8 samples", White, 17)
	_caption(Vector2(24, 310), "Interpolated surface" if enabled else "Solid samples", Mint)


# Horizontal runs can grow vertically only if every face is still available
# and shares the material. Count exactly the front-facing quads drawn.
const WallW = 15
const WallH = 8
var quads := []


func _wall():
	var mask := PackedInt32Array()
	for y in WallH:
		for x in WallW:
			var opening := y >= 4 and x >= 6 and x < 9
			mask.append(0 if opening else (2 if y == 2 else 1))
	for y in WallH:
		for x in WallW:
			var i := x + y * WallW
			var tile := mask[i]
			if not tile: continue
			var w:= 1
			var h := 1
			if enabled:
				while x + w < WallW and mask[i + w] == tile: w += 1
				while y + h < WallH:
					var match_row := true
					for j in w:
						if mask[i + h * WallW + j] != tile: match_row = false
					if not match_row: break
					h += 1
			for u in w:
				for v in h: mask[i + u + v * WallW] = 0
			quads.append([x, y, w, h, tile])


func _masonry():
	_backdrop(165)
	draw_rect(Rect2(0, 165, 576, 159), Color("608b55"))
	var p := Vector2(46, 85)
	var dx := Vector2(30, -2.)
	var dy := Vector2(0, 28)
	var dz := Vector2(28, -16)
	_poly([p, p + dz, p + 15 * dx + dz, p + 15 * dx], Color("c8ece5"))
	for x in [6, 15]:
		var corner: Vector2 = p + dx * x + dy * (4 if x == 6 else 0)
		var end: Vector2 = p + dx * x + dy * 8
		_poly([corner, corner + dz, end + dz, end], Color("184b62"))
	for quad in quads:
		var a: Vector2 = p + dx * quad[0] + dy * quad[1]
		var b: Vector2 = a + dx * quad[2]
		var c: Vector2 = b + dy * quad[3]
		var d: Vector2 = a + dy * quad[3]
		_poly([a, b, c, d], Gold if quad[4] == 2 else Color("5fc5bc"))
		draw_polyline([a, b, c, d, a], Ink, 2.5, true)
		draw_line(a, c, Color(Ink, .43), 1.6, true)
	_tag(Vector2(13, 11), "Front face    %d quads" % quads.size())


# Nested, snapped height grids. Rendering order goes from far to near.
# The overview uses the same cells as the main projection.
var cells := []


func _elevation(p: Vector2) -> float:
	return 4.2 * sin(.19 * p.x + .04 * p.y) + 1.4 * cos(.53 * p.y + .07 * p.x) + sin(.77 * p.x + .9 * p.y)


func _ground_point(p: Vector2, focus: Vector2, center: Vector2, step: int) -> Vector2:
	var rel := p - focus
	var distance := (p - center).abs()
	var height_here := _elevation(p)
	# Midpoints on a finer grid meet the straight edge of the coarser tile.
	if enabled and step < 4:
		if distance.x == step * 8 and int(distance.y) % (2 * step):
			height_here = .5 * (_elevation(p + Vector2.UP * step) + _elevation(p + Vector2.DOWN * step))
		if distance.y == step * 8 and int(distance.x) % (2 * step):
			height_here = .5 * (_elevation(p + Vector2.LEFT * step) + _elevation(p + Vector2.RIGHT * step))
	return Vector2(288 + 12 * rel.x, 184 + 7.5 * rel.y - 3.15 * height_here)


func _rings():
	var focus := Vector2(-11 + progress * 23, 4 - 13. * progress)
	var center := focus.snapped(Vector2(4, 4))
	cells.clear()
	for step in [4, 2, 1]:
		if not enabled and step != 4: continue
		var radius: int = step * 8
		for y in range(-radius, radius, step):
			for x in range(-radius, radius, step):
				if enabled and step > 1 and maxi(absi(x * 2 + step), absi(y * 2 + step)) < radius: continue
				cells.append([center + Vector2(x,y), step])
	cells.sort_custom(func(a,b): return a[0].y < b[0].y)
	for cell in cells:
		var p: Vector2 = cell[0]
		var v: Vector2 = Vector2.RIGHT * cell[1]
		var w: Vector2 = Vector2.DOWN * cell[1]
		var a := _ground_point(p, focus, center, cell[1])
		var b := _ground_point(p + v, focus, center, cell[1])
		var c := _ground_point(p + v + w, focus, center, cell[1])
		var d := _ground_point(p + w, focus, center, cell[1])
		var value := clampf(.48 + _elevation(p) * .055 + (a.y - b.y) * .027, .0, 1.)
		var tint := Color("174c58").lerp(Color("c4cf66"), value)
		_poly([a, b, c], tint)
		_poly([a, d, c], tint)
		draw_polyline([b, a, d], Color(Ink, .46), 1.)
		draw_line(a, c, Color(Ink, .22), 1.)
	var eye := _ground_point(focus, focus, center, 1)
	draw_circle(eye, 14, Ink)
	_poly([eye + Vector2(10, -10), eye + Vector2(-10, -2), eye + Vector2(1, 10)], Gold)
	# Show the moving sampling footprint relative to fixed survey marks.
	var mid := Vector2(485, 91)
	draw_rect(Rect2(mid - Vector2(82, 82), Vector2(164, 164)), Ink)
	for cell in cells:
		var top: Vector2 = mid + (cell[0] - focus) * 2.36
		var size: Vector2 = Vector2.ONE * cell[1] * 2.36
		draw_rect(Rect2(top, size), [Ink, Mint, Azure, Ink, Color("5e8190")][cell[1]], false, .8)
	for i in range(-1, 2):
		var point := mid + (Vector2(i * 12, i * 4) - focus) * 2.36
		draw_circle(point, 4, Ink)
		draw_circle(point, 2.5, White)
	draw_circle(mid, 5, Gold)
	_tag(Vector2(10, 12), "Grid around camera")


# Inviscid potential flow around a cylinder. Ink particles integrate the
# analytic velocity at their current position with a midpoint step.
var tracers := PackedVector2Array()
var tails := []
const Radius = 41.


func _tracers():
	for i in 400:
		var p := Vector2(rng.randf_range(-30., 566.), rng.randf_range(60., 261.))
		tracers.append(p)
		tails.append(PackedVector2Array([p]))


func _velocity(p: Vector2) -> Vector2:
	if not enabled: return Vector2(4.7, 0.)
	var delta := p - post
	var rr := maxf(Radius * Radius, delta.length_squared())
	return 4.7 * (Vector2.RIGHT - Radius * Radius / (rr * rr) * Vector2(delta.x * delta.x - delta.y * delta.y, 2 * delta.x * delta.y))


func _advect():
	# Feed the very same sequence on both sides, even if exit times differ.
	for inlet in 4:
		var source := Vector2(-2, rng.randf_range(60., 261.))
		tracers.append(source)
		tails.append(PackedVector2Array([source]))
	for i in range(tracers.size() - 1, -1, -1):
		var p := tracers[i]
		if enabled and p.distance_to(post) < Radius + 1.:
			var normal := (p - post).normalized()
			if normal == Vector2.ZERO: normal = Vector2.DOWN
			p = post + normal * (Radius + 1.)
			tails[i].clear()
		p += _velocity(p + .5 * _velocity(p))
		if p.x > 610 or p.y > 277 or p.y < 44:
			tracers.remove_at(i)
			tails.remove_at(i)
			continue
		tracers[i] = p
		tails[i].append(p)
		if tails[i].size() > 8: tails[i].remove_at(0)


func _trough():
	draw_rect(Rect2(0, 38, 576, 248), Color("7e9eac"))
	draw_rect(Rect2(0, 46, 576, 232), Color("134c6b"))
	for i in 10:
		draw_line(Vector2(i * 64, 46), Vector2(i * 64, 278), Color("195b79"), 2)
	draw_circle(post, Radius, Color("874a2d"))
	draw_circle(post, Radius - 5, Color("cf873f"))
	for i in tracers.size():
		if tails[i].size() > 1:
			draw_polyline(tails[i], Color("269cae"), 2., true)
		draw_circle(tracers[i], 2.65, White if i % 4 == 1 else Mint)
	draw_circle(post, Radius, Gold, false, 4)
	draw_circle(post, Radius - 11, Gold, false, 2)
	_caption(Vector2(16, 26), "Inflow    →", Mint)
	_caption(Vector2(404, 26), "→    Outflow", White)
	_caption(Vector2(16, 312), "Move the post with the arrow keys", Azure, 17)
