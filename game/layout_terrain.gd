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
var count := 1
var tex: ImageTexture
var points = PackedVector2Array(CENTERS)
var cells: ShaderMaterial
var brush := Vector2(144, 12)
var ground := PackedFloat32Array()
var carving := PackedFloat32Array()
var surface: Image
var phase := 0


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
		391:
			if manual:
				phase = clampi(phase + keys.x, -4, 4)
				queue_redraw()
		549:
			if not manual and f > 120:
				return
			if manual:
				brush = (brush + Vector2(keys.x, keys.z) * 1.4).clamp(Vector2.ZERO, Vector2(287, 161))
			else:
				brush.y = 31. + 100. * smoothstep(0., 120., f)
			if changed and (not manual or keys.jump):
				stamp()
			queue_redraw()


func prepare_profiles():
	var random = RandomNumberGenerator.new()
	random.seed = 9042
	var preview = Image.create_empty(PLOT, DEPTH * fields.size(), false, Image.FORMAT_RGB8)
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
				preview.set_pixel(x, y + i * DEPTH, Color.WHITE * clampf(.5 + h * .5, 0., 1.))
	surface = preview
	tex = ImageTexture.create_from_image(surface)
	queue_redraw()


func profile(i, y, span):
	var floor_y = y + span - 44.
	var baseline = y + (span - 44.) * .5
	var ridge = PackedVector2Array()
	for x in PLOT:
		var h = surface.get_pixel(x, i * DEPTH + 7).r
		ridge.append(Vector2(18 + x * 4., baseline - (h - .5) * (span - 55.)))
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
	var probe = ridge[cursor]
	draw_line(probe, Vector2(probe.x, floor_y + 18), GOLD, 2.)
	draw_circle(probe, 5., GOLD)
	draw_circle(Vector2(probe.x, floor_y + 18), 4., GOLD)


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
	add_child(floor_map)


func section():
	# An oblique cut through a fixed nine-column height map. The front row faces the viewer.
	var rows = []
	for z in 6:
		var path = PackedVector2Array()
		for x in ROW.size():
			var h = ROW[x] * (1. - .04 * z) if changed else 0.
			path.append(Vector2(37 + 54 * x + z * (8 + phase), 253 - 15 * z - 25 * h))
		rows.append(path)
	var front = rows[0]
	var foot = PackedVector2Array([Vector2(469, 276), Vector2(37, 276)])
	draw_colored_polygon(front + foot, Color("225763"))
	draw_colored_polygon(PackedVector2Array([front[-1], rows[-1][-1], rows[-1][-1] + Vector2(0, 23), foot[0]]), Color("163449"))
	for z in range(5, 0, -1):
		for x in 8:
			var quad = PackedVector2Array([rows[z-1][x], rows[z-1][x+1], rows[z][x+1], rows[z][x]])
			draw_colored_polygon(quad, Color("379e85") if (x+z)%2 else Color("2e8d86"))
			draw_polyline(quad + PackedVector2Array([quad[0]]), Color("78c7ac"), 1.4, true)
	draw_polyline(front, MINT, 3., true)
	for x in ROW.size():
		draw_circle(front[x], 3.3, Color.WHITE)
	for x in [1, 4, 6]:
		var top = front[x]
		draw_line(top, Vector2(top.x, 278), GOLD, 2.)
		draw_circle(top, 6., GOLD)
		caption(top + Vector2(-17, -12), "%d m" % (ROW[x] if changed else 0), GOLD, 20)
		caption(Vector2(top.x - 6, 305), str(x), Color.WHITE)
	caption(Vector2(15, 25), "Column heights")


func stamp():
	for y in range(maxi(0, int(brush.y) - 29), mini(162, int(brush.y) + 30)):
		for x in range(maxi(0, int(brush.x) - 29), mini(288, int(brush.x) + 30)):
			var distance = Vector2(x, y).distance_to(brush)
			var weight = 1. - smoothstep(6., 29., distance)
			var j = y * 288 + x
			carving[j] = minf(carving[j], ground[j] * (1. - .92 * weight))
	paint_ridge(maxi(0, int(brush.x) - 31), mini(288, int(brush.x) + 32))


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
	draw_rect(Rect2(0, 0, 576, 324), INK)
	match entry:
		385, 386:
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			for i in fields.size():
				profile(i, i * 162, 162 if entry == 385 else 324)
		549:
			draw_texture_rect(tex, Rect2(0, 0, 576, 324), false)
			for width in [5., 2.6]:
				draw_arc(brush * 2., 58., 0., TAU, 72, INK if width == 5. else GOLD, width, true)
			draw_circle(brush * 2., 5., GOLD)
			var fixed = Vector2(63, 0)
			for y in 90:
				if ground[y*288+63] >= .48:
					fixed.y = y
					break
			fixed *= 2.
			draw_line(fixed, Vector2(95, 44), Color.WHITE, 2.)
			draw_circle(fixed, 5., Color.WHITE)
			caption(Vector2(18, 35), "Fixed contour")
		391:
			section()
