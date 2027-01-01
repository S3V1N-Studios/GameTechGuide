extends Node2D
## The same samples drive the maps, profile cuts and height readouts.
const INK = Color("122539")
const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const PLOT = 136
const DEPTH = 14
const CENTERS = [
	Vector2(48, 45), Vector2(174, 83), Vector2(293, 43), Vector2(409, 58),
	Vector2(520, 76), Vector2(54, 158), Vector2(250, 161), Vector2(366, 156),
	Vector2(465, 199), Vector2(120, 258), Vector2(225, 277), Vector2(343, 269),
	Vector2(540, 280)
]
const TINTS = [
	"418897", "df874f", "247369", "649eca", "d5a043", "6266a8", "52a884",
	"b45a72", "246d83", "3b9080", "4e75af", "d78e44", "9574a5"
]
const ROW = [0, 1, 2, 4, 6, 5, 3, 1, 0]
var entry: int
var changed: bool
var fields = []
var names = []
var cursor := 64
var sample_row := 7
var samples := PackedFloat32Array()
var layers_seen := PackedInt32Array()
var count := 1
var tex: ImageTexture
var points = PackedVector2Array(CENTERS)
var cells: ShaderMaterial
var probe := Vector2(36, 120)
var nearest := -1
var probe_color := Color.WHITE
var probe_log := []
var brush := Vector2(144, 12)
var ground := PackedFloat32Array()
var carving := PackedFloat32Array()
var surface: Image
var phase := 0.0


func caption(at: Vector2, words: String, color = Color.WHITE, size = 17):
	var font = ThemeDB.fallback_font
	draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, INK)
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func setup(n, side):
	entry = n
	changed = side
	match entry:
		385, 386:
			names = ["Perlin", "OpenSimplex2"] if n == 385 else ["Perlin"]
			for i in names.size():
				var noise = FastNoiseLite.new()
				noise.seed = 852
				noise.frequency = .039 if n == 385 else .013
				noise.noise_type = FastNoiseLite.TYPE_PERLIN if i == 0 else FastNoiseLite.TYPE_SIMPLEX
				noise.fractal_type = FastNoiseLite.FRACTAL_NONE
				fields.append(noise)
			prepare_profiles()
		387:
			paint_cells()
		549:
			surface = Image.create_empty(288, 162, false, Image.FORMAT_RGB8)
			for y in 162:
				for x in 288:
					var ridge = 84. + 8. * sin(x * .034)
					var h = exp(-pow((y - ridge) / 35., 2.)) * (.89 + .09 * cos(x * .047))
					ground.append(h)
			carving = ground.duplicate()
			paint_ridge(0, 288)


func step(f, keys, manual):
	match entry:
		385, 386:
			if manual:
				cursor = clampi(cursor + keys.x, 0, PLOT - 1)
				sample_row = clampi(sample_row + keys.z, 0, DEPTH - 1)
			if entry == 386 and changed:
				var next = clampi(1 + int(f / 30.), 1, 5)
				if next != count:
					count = next
					prepare_profiles()
			if manual:
				queue_redraw()
		387:
			if manual and (keys.x or keys.z):
				points[6] = (points[6] + Vector2(keys.x, keys.z) * 3.).clamp(Vector2(15, 15), Vector2(561, 309))
				cells.set_shader_parameter("sites", points)
			var step = smoothstep(0., 150., f)
			probe = Vector2(301, 143) if manual else Vector2(36 + 502 * step, 120 + 90 * step)
			sample_cells()
			if not manual and f <= 150:
				probe_log.append([probe, nearest, probe_color])
			queue_redraw()
		391:
			if manual:
				phase = clampf(phase + keys.x * .18, -5., 4.)
				get_parent().aim(Vector3(5.4 + phase, 13.2, 35.), Vector3(0, 1.86, 0))
				queue_redraw()
		549:
			if not manual and f > 120:
				return
			if manual:
				brush = (brush + Vector2(keys.x, keys.z) * 1.4).clamp(Vector2.ZERO, Vector2(287, 161))
			else:
				brush.y = 31. + 100. * smoothstep(10., 120., f)
			if changed and (keys.jump if manual else f >= 10):
				stamp()
			queue_redraw()


func prepare_profiles():
	var random = RandomNumberGenerator.new()
	random.seed = 9042
	var preview = Image.create_empty(PLOT, DEPTH * fields.size(), false, Image.FORMAT_RGB8)
	samples.resize(PLOT * DEPTH * fields.size())
	layers_seen.append(count)
	for i in fields.size():
		var field = fields[i]
		for y in DEPTH:
			for x in PLOT:
				var h = 0.
				if entry == 385:
					var amp = 1.25 if i == 0 else .74
					h = field.get_noise_2d(x, 34 + y) * amp if changed else random.randf_range(-.71, .71)
				else:
					# A broad envelope keeps the mountain centered while each octave adds relief.
					var ridge = sin(PI * x / (PLOT - 1.))
					h = -.54 + 1.12 * ridge
					for octave in count:
						var scale = pow(2., octave)
						h += ridge * field.get_noise_2d((x + 13.) * scale, (y + 20.) * scale) * pow(.56, octave) * .72
				var at = x + (y + i * DEPTH) * PLOT
				samples[at] = clampf(.5 + h * .5, 0., 1.)
				preview.set_pixel(x, y + i * DEPTH, Color.WHITE * samples[at])
	surface = preview
	tex = ImageTexture.create_from_image(surface)
	queue_redraw()


func profile(i, y, span):
	var floor_y = y + span - 44.
	var row_start = (i * DEPTH + sample_row) * PLOT
	var ridge = PackedVector2Array()
	for x in PLOT:
		var h = samples[row_start + x]
		ridge.append(Vector2(18 + x * 4., lerpf(floor_y - 3., y + 26., h)))
	var bottom = PackedVector2Array([Vector2(558, floor_y), Vector2(18, floor_y)])
	for j in 3:
		var silhouette = ridge.duplicate()
		for x in PLOT:
			silhouette[x].y = lerpf(ridge[x].y, floor_y, [0., .36, .61][j])
		var tint = [Color("287e77"), Color("225763"), Color("163449")][j]
		draw_colored_polygon(silhouette + bottom, tint)
	draw_polyline(ridge, MINT, 2.5, true)
	if entry == 385:
		caption(Vector2(19, y + 20), names[i] if changed else "Random  %d" % (i + 1))
	else:
		caption(Vector2(18, 27), "%d layer%s" % [count, "s" if count > 1 else ""], Color.WHITE, 21)
	draw_texture_rect_region(tex, Rect2(16, floor_y + 4, 544, 28), Rect2(0, DEPTH * i, PLOT, DEPTH))
	caption(Vector2(439, y + 20), "Height  %.2f" % samples[row_start + cursor], GOLD)
	var at = ridge[cursor]
	var map_sample = Vector2(at.x, floor_y + 5 + 2 * sample_row)
	draw_line(at, map_sample, GOLD, 2.)
	draw_circle(at, 5., GOLD)
	draw_circle(map_sample, 4., GOLD)


func paint_cells():
	# Moving one site changes every pixel's weight. Evaluate those weights together.
	var floor_map = ColorRect.new()
	floor_map.size = Vector2(576, 324)
	cells = ShaderMaterial.new()
	cells.shader = preload("res://shaders/layout_cells.gdshader")
	var palette = PackedVector3Array()
	for tint in TINTS:
		var color = Color(tint)
		palette.append(Vector3(color.r, color.g, color.b))
	cells.set_shader_parameter("palette", palette)
	cells.set_shader_parameter("sites", points)
	cells.set_shader_parameter("nearest_only", changed)
	floor_map.material = cells
	floor_map.show_behind_parent = true
	add_child(floor_map)


func sample_cells():
	# The shader colors the whole map. Evaluate the moving probe on the CPU
	# as well, so the winning site's identity is available to gameplay.
	var best = INF
	var total = 0.
	var mixed = Color(0, 0, 0, 0)
	for k in points.size():
		var d = probe.distance_squared_to(points[k])
		if d < best:
			best = d
			nearest = k
		var weight = 1. / (1. + d)
		mixed += Color(TINTS[k]) * weight
		total += weight
	probe_color = Color(TINTS[nearest]) if changed else mixed / total


func show_probe():
	if changed:
		var from = points[nearest]
		var delta = (probe - from).normalized()
		if from.distance_to(probe) > 22.:
			draw_line(from + delta * 7., probe, INK, 5., true)
			draw_line(from + delta * 7., probe, GOLD, 2.5, true)
	draw_circle(probe, 17., INK, true, -1., true)
	draw_circle(probe, 14., GOLD, true, -1., true)
	draw_circle(probe, 10., probe_color, true, -1., true)


func section():
	# Measure the actual world-space vertices. Grid lines and readouts
	# stay anchored to the mesh even when the player turns the camera.
	var level = get_parent()
	var rows = []
	for z in level.nz:
		var path = PackedVector2Array()
		for x in level.nx:
			path.append(level.cam.unproject_position(level.vertices[z * level.nx + x]))
		rows.append(path)
	for row in rows:
		draw_polyline(row, Color("78c7ac"), 1.5, true)
	for x in level.nx:
		var band = PackedVector2Array()
		for row in rows:
			band.append(row[x])
		draw_polyline(band, Color("78c7ac"), 1.5, true)
	var front = rows[-1]
	draw_polyline(front, MINT, 3., true)
	for point in front:
		draw_circle(point, 3.3, Color.WHITE)
	for x in [1, 4, 6]:
		var top = front[x]
		var point = level.vertices[(level.nz - 1) * level.nx + x]
		var height = point.y
		point.y = -.92
		var base = level.cam.unproject_position(point)
		draw_line(top, base, GOLD, 2.)
		draw_circle(top, 6., GOLD)
		caption(top + Vector2(-17, -12), "%d m" % height, GOLD, 20)
		caption(base + Vector2(-6, 24), str(x), Color.WHITE)
	caption(Vector2(15, 25), "Column heights")


func stamp():
	for y in range(maxi(0, int(brush.y) - 29), mini(162, int(brush.y) + 30)):
		for x in range(maxi(0, int(brush.x) - 29), mini(288, int(brush.x) + 30)):
			var distance = Vector2(x, y).distance_to(brush)
			var weight = 1. - smoothstep(6., 29., distance)
			var j = y * 288 + x
			carving[j] = minf(carving[j], ground[j] * (1. - .92 * weight))
	var first = maxi(0, int(brush.x) - 31)
	var last = mini(288, int(brush.x) + 32)
	paint_ridge(first, last)
	get_parent().update_landform(first / 2, (last + 1) / 2)


func paint_ridge(first, last):
	for y in 162:
		for x in range(first, last):
			var idx = x + y * 288
			var h = carving[idx]
			var dy = carving[mini(161, y+1)*288+x] - carving[maxi(0, y-1)*288+x]
			var dx = carving[mini(287, x+1)+y*288] - carving[maxi(0, x-1)+y*288]
			var tint = Color("1d5b60").lerp(Color("93bd63"), minf(1., h * 1.6))
			tint = tint.lerp(Color("ffdb92"), smoothstep(.56, .98, h))
			tint *= clampf(1. + dy * 4. + dx * 3., .55, 1.38)
			if h > .08 and fmod(h, .16) < .025:
				tint *= .69
			if absf(h - .48) < .016:
				tint = Color.WHITE
			surface.set_pixel(x, y, tint)
	if tex:
		tex.update(surface)
	else:
		tex = ImageTexture.create_from_image(surface)


func _draw():
	match entry:
		385, 386:
			draw_rect(Rect2(0, 0, 576, 324), INK)
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			for i in fields.size():
				profile(i, i * 162, 162 if entry == 385 else 324)
		387:
			show_probe()
		549:
			var level = get_parent()
			var rim = PackedVector2Array()
			for i in 73:
				rim.append(level.brush_point(brush + Vector2.RIGHT.rotated(i * TAU / 72.) * 29.))
			draw_polyline(rim, INK, 5., true)
			draw_polyline(rim, GOLD, 2.6, true)
			draw_circle(level.brush_point(brush), 5., GOLD)
			var at = level.brush_point(Vector2(144, 84))
			var height = level.vertices[42 * level.nx + 72].y
			draw_circle(at, 7., INK)
			draw_circle(at, 4., GOLD)
			caption(Vector2(366, 30), "Gold point   %.1f m" % height, GOLD, 18)
			var fixed = Vector2(63, 0)
			for y in 90:
				if ground[y*288+63] >= .48:
					fixed.y = y
					break
			fixed = level.brush_point(fixed)
			draw_line(fixed, Vector2(95, 44), Color.WHITE, 2.)
			draw_circle(fixed, 5., Color.WHITE)
			caption(Vector2(18, 35), "Fixed contour")
		391:
			section()


# Rebuild the sampled fields independently from the fixed seed. The drawing
# reads the floating samples and the image stores an 8-bit preview of each.
func verify_profiles() -> bool:
	var random = RandomNumberGenerator.new()
	random.seed = 9042
	var expected_layers = 5 if changed and entry == 386 else 1
	if layers_seen != PackedInt32Array(range(1, expected_layers + 1)):
		return false
	if samples.size() != PLOT * DEPTH * (2 if entry == 385 else 1):
		return false
	for i in fields.size():
		var ref = FastNoiseLite.new()
		ref.noise_type = FastNoiseLite.TYPE_PERLIN if i == 0 else FastNoiseLite.TYPE_SIMPLEX
		ref.fractal_type = FastNoiseLite.FRACTAL_NONE
		ref.seed = 852
		ref.frequency = .039 if entry == 385 else .013
		var variation = 0.
		for y in DEPTH:
			for x in PLOT:
				var v: float
				if entry == 385:
					if changed:
						v = ref.get_noise_2d(x, y + 34) * (1.25 if i == 0 else .74)
					else:
						v = random.randf_range(-.71, .71)
				else:
					var p = Vector2(x + 13, y + 20)
					var amplitude = .72
					var sum = 0.
					for octave in expected_layers:
						sum += ref.get_noise_2dv(p) * amplitude
						amplitude *= .56
						p *= 2.
					v = -.54 + sin(PI * x / (PLOT - 1)) * (1.12 + sum)
				var row = i * DEPTH + y
				var j = row * PLOT + x
				var expected = clampf((v + 1.) * .5, 0., 1.)
				if absf(expected - samples[j]) > .00001:
					return false
				if absf(surface.get_pixel(x, row).r - expected) > 1. / 255. + .00001:
					return false
				if x > 0:
					variation += absf(samples[j] - samples[j - 1])
		if entry == 385:
			var mean_step = variation / (DEPTH * (PLOT - 1))
			if (mean_step < .08) != changed or mean_step < .001:
				return false
	return true


func verify_cells() -> bool:
	# Check the actual shader inputs and the gameplay query along the full path.
	if cells.get_shader_parameter("nearest_only") != changed:
		return false
	if cells.get_shader_parameter("sites") != points or probe_log.size() < 151:
		return false
	var palette = cells.get_shader_parameter("palette")
	if palette.size() != points.size():
		return false
	var winners = {}
	for record in probe_log:
		var p: Vector2 = record[0]
		var winner: int = record[1]
		var sample: Color = record[2]
		var closest = p.distance_to(points[winner])
		var sum = Vector3.ZERO
		var weights = 0.
		for i in points.size():
			var distance = p.distance_to(points[i])
			if distance < closest:
				return false
			var w = 1. / (1. + distance * distance)
			sum += palette[i] * w
			weights += w
		var expected = palette[winner] if changed else sum / weights
		if Vector3(sample.r, sample.g, sample.b).distance_to(expected) > .00001:
			return false
		winners[winner] = true
	return winners.size() >= 4
