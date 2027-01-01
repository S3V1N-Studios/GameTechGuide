extends Node2D
## Small deterministic image experiments. Vendor SDK examples stay labeled as
## models. CAS and local exposure process actual image data on the CPU.
const Arm = preload("res://screen_arm.gd")
const NAVY = Color("122539")
const MINT = Color("39dfc6")
const GOLD = Color("ffb83e")
const INK = Color("0a162a")
const PAPER = Color("fffbdf")
const WHITE = Color.WHITE
const SHARPNESS = 1.0
const TILE = 9
const METER_RADIUS = 5
const GLYPHS = {
	"P": ["11110","10001","10001","11110","10000","10000","10000"],
	"I": ["11111","00100","00100","00100","00100","00100","11111"],
	"E": ["11111","10000","10000","11110","10000","10000","11111"],
	"R": ["11110","10001","10001","11110","10100","10010","10001"],
	"7": ["11111","00001","00010","00100","01000","01000","01000"],
}
var id: int
var enabled: bool
var arm
var frame := 0
var travel := 0.
var phase := 0
var source: Image
var picture: ImageTexture
var output_image: Image
var exposure_map: Image
var samples: Array[Image] = []
var history: Array = []
var motion := 0.
var frozen := 0.
var angular_speed := 0.
var frozen_speed := 0.
var cached: Array[ImageTexture] = []
var fresh_strip := []
var trails := {}
var resolved: ImageTexture
var past_particles := {}
var overlay: ImageTexture


func build(n, side, vp):
	id = n
	enabled = side
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if id == 357:
		arm = Arm.new()
		add_child(arm)
		arm.build(n, side, vp)
		return
	vp.disable_3d = true
	match id:
		215, 217, 289, 290, 297:
			prepare_sign()
		269:
			prepare_sky()
		291:
			prepare_cables()
		294:
			prepare_runner()
		298, 446:
			prepare_window()


func tick(f, keys, manual):
	frame = f
	if arm:
		arm.tick(f, keys, manual)
	else:
		if manual:
			travel = clampf(travel + keys.x * .01, 0., 1.)
		else:
			travel = clampf(f / 120., 0., 1.)
		match id:
			215, 217, 291:
				# Jitter in object space. Translation is known exactly, so previous
				# samples land at the same local coordinates after motion compensation.
				phase = f % samples.size()
				history.push_back(phase)
				if history.size() > samples.size():
					history.pop_front()
				picture = cached[phase]
				if enabled and history.size() == samples.size():
					# The four frames repeat exactly in local space. Reuse the
					# result after the first complete cycle of aligned samples.
					if resolved == null:
						resolved = resolve_samples()
					picture = resolved
			288:
				phase = (f / 20) % 2
				update_checker()
			294:
				update_reveal()
			295:
				update_strip()
			296:
				update_sparks()
			453:
				angular_speed = keys.x * .08 if manual else .072
				motion += angular_speed
				if f <= 35:
					frozen = motion
					frozen_speed = angular_speed
	queue_redraw()


func block(x, y, w, h, color):
	draw_rect(Rect2(x, y, w, h), color)


func text_at(x, y, value, size = 18, color = WHITE, width = -1):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), value,
		HORIZONTAL_ALIGNMENT_LEFT, width, size, color)


func line(a, b, color, width = 2.):
	draw_line(a, b, color, width, true)


func disc(x, y, r, color):
	draw_circle(Vector2(x, y), r, color, true, -1, true)


func poly(points, color):
	draw_colored_polygon(PackedVector2Array(points), color)


func _draw():
	if arm:
		draw_map()
		return
	block(0, 0, 576, 324, NAVY)
	match id:
		215, 217, 289, 290, 297:
			draw_sign()
		269:
			draw_sky()
		288:
			draw_checker()
		291:
			draw_cables()
		294:
			draw_reveal()
		295:
			draw_strip()
		296:
			draw_sparks()
		298, 446:
			draw_room()
		453:
			draw_garage()


func draw_map():
	var origin = Vector2(477, 62)
	var unit = Vector2(13, 10)
	var p = origin + Vector2(arm.pivot.x, arm.pivot.z) * unit
	var c = origin + Vector2(arm.cam.position.x, arm.cam.position.z) * unit
	block(394, 10, 171, 142, Color("0b1a2aee"))
	draw_rect(Rect2(origin + Vector2(Arm.WALL.position.x, Arm.WALL.position.z) * unit,
		Vector2(Arm.WALL.size.x, Arm.WALL.size.z) * unit), Color("e88962"))
	line(p, c, WHITE, 2.5)
	draw_circle(p, 6, GOLD)
	draw_rect(Rect2(c - Vector2(7, 7), Vector2(14, 7)), MINT)
	poly([c + Vector2(-5, -7), c + Vector2(5, -7), c + Vector2(0, -12)], MINT)
	text_at(412, 143, "Arm  %.1f m" % arm.pivot.distance_to(arm.cam.position), 17)


# Sample a moving dock sign. Four different 128 x 40 sample phases interleave
# into a 256 x 80 image. Zoom crops always read the actual output texture.
func prepare_sign():
	source = Image.create_empty(256, 80, false, Image.FORMAT_RGB8)
	source.fill(Color("0c394a"))
	for y in 80:
		for x in 256:
			var col = Color("0c394a")
			if x <= 3 or x >= 252 or y <= 3 or y >= 76:
				col = MINT
			elif x == 7 or x == 248 or y == 7 or y == 72:
				col = Color("90e0c8")
			elif x < 30 and x > 12 and (x + (y / 2)) % 5 <= 1:
				col = GOLD
			elif x >= 38 and x < 188 and y >= 22 and y < 57:
				var letter = "PIER7"[(x - 38) / 30]
				var gx = ((x - 38) % 30) / 5
				if gx < 5 and GLYPHS[letter][(y - 22) / 5][gx] == "1":
					col = GOLD if letter == "7" else PAPER
			elif x >= 194 and x < 239:
				var dy = absi(y - 39)
				if (dy < 4 and x <= 231) or (dy < 27 and absi(x - 236 + dy) < 5):
					col = GOLD
				elif dy < 21 and absi(x - 219 + dy) == 0:
					col = MINT
			if y in [15, 64] and x >= 38 and x <= 182 and x % 6 < 4:
				col = MINT
			if id == 297:
				# A soft cloth placard with a black seam outside the weave.
				var tone = .50 + .060 * sin(x * 1.6 + y * .75) + .075 * sin(y * 1.1)
				if col != Color("0c394a"):
					tone += .22
				col = Color(tone * .68, tone, tone * .93)
				if x >= 23 and x < 30:
					col = Color.BLACK
			source.set_pixel(x, y, col)
	if id in [289, 297]:
		var small = source.duplicate()
		if id == 289:
			small.resize(96, 30, Image.INTERPOLATE_BILINEAR)
		else:
			small.resize(205, 64, Image.INTERPOLATE_BILINEAR)
		small.resize(256, 80, Image.INTERPOLATE_BILINEAR)
		if id == 297:
			small.fill_rect(Rect2i(23, 0, 7, 80), Color.BLACK)
			source = small
			output_image = contrast_adaptive_sharpen(source) if enabled else source
			picture = ImageTexture.create_from_image(output_image)
		else:
			output_image = unsharp(small) if enabled else small
			picture = ImageTexture.create_from_image(output_image)
		return
	if id == 290:
		var scaled = source.duplicate()
		scaled.resize(128, 40, Image.INTERPOLATE_BILINEAR)
		scaled.resize(256, 80, Image.INTERPOLATE_LANCZOS if enabled else Image.INTERPOLATE_BILINEAR)
		output_image = scaled
		picture = ImageTexture.create_from_image(output_image)
		return
	for k in [0, 3, 1, 2]:
		var sample = Image.create_empty(128, 40, false, Image.FORMAT_RGB8)
		for y in 40:
			for x in 128:
				var sx = x * 2 + k % 2
				var sy = y * 2 + k / 2
				sample.set_pixel(x, y, source.get_pixel(sx, sy))
		samples.append(sample)
		var current = sample.duplicate()
		current.resize(256, 80, Image.INTERPOLATE_BILINEAR)
		cached.append(ImageTexture.create_from_image(current))


func resolve_samples() -> ImageTexture:
	if id == 291:
		var sum = Image.create_empty(288, 108, false, Image.FORMAT_RGBF)
		sum.fill(Color.BLACK)
		for index in history:
			for x in 288:
				for y in 108:
					sum.set_pixel(x, y, sum.get_pixel(x, y) + samples[index].get_pixel(x, y) * .25)
		sum.convert(Image.FORMAT_RGB8)
		return ImageTexture.create_from_image(sum)
	var assembled = Image.create_empty(256, 80, false, Image.FORMAT_RGB8)
	for index in history:
		var k = [0, 3, 1, 2][index]
		for y in 40:
			for x in 128:
				assembled.set_pixel(x * 2 + k % 2, y * 2 + k / 2, samples[index].get_pixel(x, y))
	return ImageTexture.create_from_image(assembled)


# The single-frame enlargement for #289 deliberately stays a plain unsharp
# filter. Only the woven placard in #297 goes through the CAS operator.
func unsharp(img: Image) -> Image:
	var out = img.duplicate()
	for y in range(1, img.get_height() - 1):
		for x in range(1, img.get_width() - 1):
			var center = img.get_pixel(x, y)
			var sum = Color(0, 0, 0, 0)
			for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				sum += img.get_pixel(x + step.x, y + step.y)
			out.set_pixel(x, y, (center + (center - sum * .25) * 2.).clamp())
	return out


# Independent CPU implementation of the CAS sharpen-only filter, with full
# precision, separate channel weights and the optional diagonal extrema.
# Math reference: https://github.com/GPUOpen-Effects/FidelityFX-CAS/blob/master/ffx-cas/ffx_cas.h
func cas_sample(rgb: PackedVector3Array, i: int, stride: int) -> Vector3:
	var c = rgb[i]
	var north = rgb[i - stride]
	var south = rgb[i + stride]
	var east = rgb[i + 1]
	var west = rgb[i - 1]
	var low = c.min(north).min(south).min(east).min(west)
	var high = c.max(north).max(south).max(east).max(west)
	# Average the extrema on the cross and the enclosing square. The corners
	# influence the contrast estimate but never enter the sharpening stencil.
	var lo = low
	var hi = high
	for offset in [-stride - 1, -stride + 1, stride - 1, stride + 1]:
		lo = lo.min(rgb[i + offset])
		hi = hi.max(rgb[i + offset])
	lo = (low + lo) * .5
	hi = (high + hi) * .5
	var detail = 4. * c - north - south - east - west
	var divisor = lerpf(8., 5., SHARPNESS)
	var result = c
	for channel in 3:
		if hi[channel] <= 0.:
			continue
		var room = minf(lo[channel], 1. - hi[channel])
		var strength = sqrt(clampf(room / hi[channel], 0., 1.))
		# Normalizing the five signed weights gives unity gain on flat colors.
		var gain = strength / (divisor - 4. * strength)
		result[channel] = clampf(c[channel] + gain * detail[channel], 0., 1.)
	return result


func contrast_adaptive_sharpen(img: Image) -> Image:
	var w = img.get_width()
	var h = img.get_height()
	var stride = w + 2
	var linear := PackedVector3Array()
	linear.resize(stride * (h + 2))
	# Clamp at the boundary, linearize before filtering and round only once.
	for y in range(-1, h + 1):
		for x in range(-1, w + 1):
			var c = img.get_pixel(clampi(x, 0, w - 1), clampi(y, 0, h - 1)).srgb_to_linear()
			linear[(y + 1) * stride + x + 1] = Vector3(c.r, c.g, c.b)
	var out = Image.create_empty(w, h, false, Image.FORMAT_RGB8)
	for y in h:
		for x in w:
			var v = cas_sample(linear, (y + 1) * stride + x + 1, stride)
			var color = Color(v.x, v.y, v.z).linear_to_srgb()
			out.set_pixel(x, y, Color.from_rgba8(roundi(color.r * 255.), roundi(color.g * 255.),
				roundi(color.b * 255.)))
	return out


func draw_sign():
	var x = roundi(8 + travel * 48)
	var y = 42
	block(0, 28, 576, 193, Color("325b73"))
	for i in 14:
		block(i * 46, 28, 4, 193, Color("447388"))
	for offset in [75, 423]:
		block(x + offset, 28, 16, 193, INK)
	block(x - 3, y - 3, 518, 168, INK)
	draw_texture_rect(picture, Rect2(x, y, 512, 160), false)
	var region = Rect2(135, 33, 58, 10)
	var note = ("Temporal model" if enabled else "Single frame") + "     128 × 40 to 256 × 80"
	match id:
		215:
			region.position = Vector2(188, 20)
		217:
			region.position = Vector2(118, 44)
		289:
			region.position = Vector2(35, 32)
			note = "Spatial model     96 × 30 to 256 × 80"
		290:
			region.position = Vector2(12, 33)
			note = "Spatial model     128 × 40 to 256 × 80"
		297:
			region.position = Vector2(15, 32)
			note = "CPU CAS     256 × 80     Sharpness 1.0" if enabled else "Soft input     256 × 80"
	text_at(14, 21, note, 17, MINT)
	draw_rect(Rect2(Vector2(x, y) + region.position * 2., region.size * 2.), WHITE, false, 2.)
	block(0, 221, 576, 103, INK)
	draw_texture_rect_region(picture, Rect2(100, 233, 464, 80), region)
	text_at(16, 263, "Detail", 17, WHITE)
	text_at(16, 289, "4×", 20, GOLD)


# Quantize a continuous sky to eight tones. A Bayer threshold scatters the
# transition between adjacent tones before the image reaches the PNG.
func prepare_sky():
	const DITHER = [0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5]
	var sky = Image.create_empty(576, 254, false, Image.FORMAT_RGB8)
	for y in 254:
		for x in 576:
			var value = minf((y + .035 * x) / 163., 1.)
			var threshold = (DITHER[(y % 4) * 4 + x % 4] + .5) / 16. if enabled else .5
			var level = floorf(value * 7. + threshold) / 7.
			var dusk = Color("222450").lerp(Color("bd7097"), level)
			sky.set_pixel(x, y, dusk.lerp(Color("ffb765"), level * level))
	output_image = sky
	picture = ImageTexture.create_from_image(output_image)


func draw_sky():
	draw_texture(picture, Vector2.ZERO)
	disc(432, 171, 36, Color("ffdca4"))
	for j in 3:
		var base = 152 + j * 29
		var ridge = [Vector2(0, 254)]
		for x in range(0, 600, 18):
			ridge.append(Vector2(x, base + sin(x * .03 + j) * 14 + sin(x * .073) * 4))
		ridge.append(Vector2(594, 254))
		poly(ridge, [Color("95527a"), Color("573962"), NAVY][j])
	for x in [34, 74, 86, 214, 262, 272, 345, 489, 535]:
		var top = 146 + (x * 17 % 58)
		block(x, top, 3, 227 - top, NAVY)
		for i in 3:
			var w = 11 + i * 5
			poly([Vector2(x + 1, top - 12 + i * 9), Vector2(x - w, top + 18 + i * 9),
				Vector2(x + w, top + 18 + i * 9)], NAVY)
	var detail = Rect2(96, 71, 92, 12)
	draw_rect(detail.grow(1), WHITE, false, 1.)
	block(0, 244, 576, 80, INK)
	draw_texture_rect_region(picture, Rect2(104, 254, 460, 60), detail)
	text_at(19, 277, "Sky", 17)
	text_at(19, 304, "5×", 20, GOLD)


# Alternate the actually shaded positions, then fill holes from their four
# cardinal neighbours. Keep the same diagonal and phase across both views.
func update_checker():
	var grid = Image.create_empty(50, 22, false, Image.FORMAT_RGB8)
	var shift = roundi(travel * 8.)
	for y in 22:
		for x in 50:
			if enabled and (x + y + phase) % 2 != 0:
				continue
			var col = Color("234467")
			var u = posmod(x + absi(y - 10) - shift, 18)
			if u < 7:
				col = GOLD
			elif u == 11:
				col = PAPER
			grid.set_pixel(x, y, col)
	if enabled:
		for y in range(1, 21):
			for x in range(1, 49):
				if (x + y + phase) % 2 == 1:
					var c = grid.get_pixel(x - 1, y) + grid.get_pixel(x + 1, y)
					c += grid.get_pixel(x, y - 1) + grid.get_pixel(x, y + 1)
					grid.set_pixel(x, y, c * .25)
	output_image = grid
	if picture:
		picture.update(grid)
	else:
		picture = ImageTexture.create_from_image(grid)


func draw_checker():
	block(16, 12, 544, 250, INK)
	draw_texture_rect_region(picture, Rect2(24, 27, 528, 220), Rect2(1, 1, 48, 20))
	for y in 20:
		for x in 48:
			var p = Vector2(29 + x * 11, 32 + y * 11)
			if enabled and (x + y + phase) % 2 == 1:
				draw_arc(p, 3, 0, TAU, 12, INK, 1.5, true)
			else:
				draw_circle(p, 1.8, INK)
	disc(39, 293, 5, GOLD)
	text_at(55, 299, "Drawn")
	draw_arc(Vector2(173, 293), 7, 0, TAU, 18, GOLD, 2, true)
	text_at(191, 299, "Filled")
	text_at(405, 299, "Pattern %d" % [phase + 1], 18, MINT)


# Cable coverages at native size. The four differently offset input frames
# share a known camera translation and are averaged in the tram's space.
func prepare_cables():
	for k in 4:
		var wire = Image.create_empty(288, 108, false, Image.FORMAT_RGB8)
		for x in 288:
			for y in 108:
				var sky = Color("80bddc").lerp(Color("ffdfb8"), y / 108.)
				var v = y + (k + .5) / 4. - .185 * x - 8. - 8. * sin(x * .011)
				if absf(v) < .52 or absf(v - 5) < .42 or absf(v + 6) < .34:
					sky = NAVY
				wire.set_pixel(x, y, sky)
		samples.append(wire)
		cached.append(ImageTexture.create_from_image(wire))


func draw_cables():
	text_at(12, 23, "Smoothing model     288 × 108 in and out", 18, MINT)
	var offset = roundi(travel * 36)
	draw_texture_rect(picture, Rect2(-offset, 36, 576, 216), false)
	# The station mast covers the edge of the moving cable sample grid.
	block(538, 36, 38, 216, Color("325167"))
	for y in range(44, 252, 30):
		line(Vector2(541, y), Vector2(574, y + 26), NAVY, 4.)
	var car_x = 288 - offset
	var car_y = 36 + 2 * (8. + 144 * .185 + 8. * sin(144 * .011))
	line(Vector2(car_x, car_y), Vector2(car_x, car_y + 26), NAVY, 7.)
	disc(car_x, car_y, 7, NAVY)
	block(car_x - 42, car_y + 21, 84, 62, Color("d64536"))
	block(car_x - 47, car_y + 18, 94, 7, NAVY)
	for x in [-35, -11, 13]:
		block(car_x + x, car_y + 30, 21, 24, NAVY)
		block(car_x + x + 2, car_y + 32, 16, 5, MINT)
	block(car_x - 42, car_y + 63, 84, 5, GOLD)
	var crop = Rect2(54, 20, 76, 11)
	draw_rect(Rect2(Vector2(-offset, 36) + crop.position * 2., crop.size * 2.), WHITE, false, 2.)
	draw_texture_rect_region(picture, Rect2(105, 252, 456, 66), crop)
	text_at(19, 278, "Wire", 17)
	text_at(19, 303, "3×", 20, GOLD)


func brick_wall():
	block(0, 0, 576, 324, Color("254158"))
	for row in 8:
		for x in range(-100, 620, 98):
			var px = x + (row % 2) * 49
			block(px, 41 * row, 95, 38, Color("40617a"))
			block(px, 41 * row, 95, 3, Color("52728b"))
	block(0, 255, 576, 69, INK)
	block(0, 257, 576, 8, Color("8ea9b4"))
	for x in range(-5, 576, 40):
		line(Vector2(x, 291), Vector2(x + 19, 270), GOLD, 10.)


func prepare_runner():
	const PIXELS = preload("res://pixels.gd")
	source = Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 16:
			var c = PIXELS.HERO[y][x]
			if c in PIXELS.PALETTE:
				source.set_pixel(x, y, Color(PIXELS.PALETTE[c]))


# Sample the old silhouette at the wall's screen position. Only newly revealed
# wall cells have a nonzero mask. The courier itself follows its own motion.
func update_reveal():
	var now = 4 + roundi(travel * 29)
	history.push_back(now)
	if history.size() > 10:
		history.pop_front()
	var old = history.front()
	var image = Image.create_empty(54, 16, false, Image.FORMAT_RGBA8)
	var mask = Image.create_empty(54, 16, false, Image.FORMAT_RGBA8)
	image.blit_rect(source, Rect2i(0, 0, 16, 16), Vector2i(now, 0))
	for y in 16:
		for x in 16:
			var color = source.get_pixel(x, y)
			if color.a > 0. and image.get_pixel(old + x, y).a == 0.:
				mask.set_pixel(old + x, y, GOLD)
				if not enabled:
					color.a = .7
					image.set_pixel(old + x, y, color)
	if picture:
		picture.update(image)
		overlay.update(mask)
	else:
		picture = ImageTexture.create_from_image(image)
		overlay = ImageTexture.create_from_image(mask)


func draw_reveal():
	brick_wall()
	draw_texture_rect(picture, Rect2(18, 106, 540, 160), false)
	block(0, 0, 576, 84, INK)
	text_at(14, 35, "Newly visible", 17, GOLD)
	text_at(14, 57, "wall pixels", 17)
	draw_texture_rect(overlay, Rect2(193, 2, 270, 80), false)
	for i in range(0, 541, 30):
		block(18 + i, 303, 1, 10, Color("7490a5"))


# A single stationary illuminated surface, with a moving stripe of emitted
# color. Clamp the previous RGB to the current three-pixel range before mixing.
func update_strip():
	var stripe := PackedColorArray()
	for x in 128:
		var d = posmod(x - int(travel * 115), 64)
		stripe.append(GOLD if d < 16 else Color("157c91"))
	if history.is_empty():
		history.assign(stripe)
	for x in 128:
		var current = stripe[x]
		var previous = history[x]
		if enabled:
			var a = stripe[maxi(x - 1, 0)]
			var b = stripe[mini(x + 1, 127)]
			for channel in 3:
				var lo = minf(current[channel], minf(a[channel], b[channel]))
				var hi = maxf(current[channel], maxf(a[channel], b[channel]))
				previous[channel] = clampf(previous[channel], lo, hi)
		history[x] = current.lerp(previous, .94)
	fresh_strip.assign(stripe)


func draw_strip():
	brick_wall()
	block(12, 25, 552, 223, INK)
	text_at(32, 55, "Current light", 18)
	text_at(32, 135, "With previous colors mixed in", 18, MINT)
	for x in 128:
		block(32 + x * 4, 67, 4, 35, fresh_strip[x])
		block(32 + x * 4, 148, 4, 81, history[x])
	for x in range(32, 544, 16):
		block(x, 67, 1, 35, Color("14303f66"))
		block(x, 148, 1, 81, Color("14303f66"))


# The spark mask is generated alongside particle coverage. A one-tick union
# also marks vacated pixels. The independent, rigid bracket stays unmarked.
func update_sparks():
	var current := {}
	for i in 19:
		var age = (frame + i * 13) % 66
		var vx = .35 + .69 * sin(i * 3.78)
		var vy = 1.5 + .8 * sin(i * 7.47)
		var p = Vector2i(int(40 + travel * 23 + vx * age), int(65 - vy * age + .026 * age * age))
		for y in range(-1, 2):
			for x in range(-1, 2):
				if absi(x) + absi(y) < 2:
					current[p + Vector2i(x, y)] = true
	var mask = current.duplicate()
	mask.merge(past_particles)
	past_particles = current
	# A sparse buffer holds the actual previous result, including any past
	# rejections. Retire old pixels once their intensity falls below one code.
	for p in current:
		if not trails.has(p):
			trails[p] = 0.
	for p in trails.keys():
		var blend = 1. if enabled and mask.has(p) else .18
		trails[p] = lerpf(trails[p], float(current.has(p)), blend)
		if trails[p] * 3. < 1. / 255.:
			trails.erase(p)
	var glow = Image.create_empty(112, 80, false, Image.FORMAT_RGBA8)
	var flags = Image.create_empty(112, 80, false, Image.FORMAT_RGBA8)
	var bounds = Rect2i(0, 0, 112, 80)
	for p in trails:
		if bounds.has_point(p):
			# Bright emissive particles compress to white at the display limit.
			glow.set_pixelv(p, Color(1., .78, .29, minf(1., trails[p] * 3.)))
	for p in mask:
		if bounds.has_point(p):
			flags.set_pixelv(p, WHITE)
	if picture:
		picture.update(glow)
		overlay.update(flags)
	else:
		picture = ImageTexture.create_from_image(glow)
		overlay = ImageTexture.create_from_image(flags)


func draw_sparks():
	block(0, 0, 576, 324, INK)
	for x in [21, 55, 89, 123, 157, 191, 225, 259, 293]:
		block(x, 12, 3, 232, NAVY)
	var center = Vector2(86, 109)
	draw_arc(center, 47, 0, TAU, 48, Color("295367"), 16, true)
	draw_arc(center, 40, 0, TAU, 48, MINT, 3, true)
	for i in 8:
		var p = center + Vector2.from_angle(i * PI * .25) * 47
		draw_circle(p, 3, PAPER)
	block(8, 245, 326, 14, Color("5a7a8d"))
	block(8, 259, 326, 29, Color("2c4b60"))
	block(8, 245, 326, 3, MINT)
	draw_texture_rect(picture, Rect2(8, 50, 336, 240), false)
	text_at(18, 30, "Result", 18, MINT)
	block(350, 38, 217, 156, Color.BLACK)
	draw_texture_rect(overlay, Rect2(350, 38, 217, 156), false)
	text_at(349, 30, "Spark mask", 18, MINT)
	text_at(350, 222, "White marks sparks", 17)
	text_at(350, 247, "and their last position", 17)


# The window scene contains values above paper white. Both versions finish on
# SDR. One clips, the other maps the upper range into a highlight shoulder.
func prepare_window():
	var sky = Image.create_empty(310, 217, false, Image.FORMAT_RGBF if id == 446 else Image.FORMAT_RGB8)
	for y in 217:
		for x in 310:
			var p = Vector2(x, y)
			var radius = p.distance_to(Vector2(209, 79))
			var light = Color("4cb8eb").lerp(Color("ffbc64"), y / 204.)
			light += Color(1., .81, .50) * (2.8 * exp(-radius * radius / 5700.))
			if radius < 27.:
				light = Color(7., 5., 3.)
			if p.distance_to(Vector2(144, 110)) < 25 or p.distance_to(Vector2(172, 108)) < 18:
				light = Color(1.7, 1.5, 1.35)
			if y > 142. + 16. * sin(x * .053) + 10. * sin(x * .057):
				light = Color("426b86")
			if y > 164:
				light = Color("177186").lerp(Color("2ca4bd"), sin(y * 3.2) * .5 + .5)
				if absf(x - 209. + sin(y * 3.) * 23.) < 21 + (y % 7):
					light = Color(2.2, 1.55, .73)
			if id == 446:
				sky.set_pixel(x, y, light)
				continue
			if enabled:
				for channel in 3:
					var v = light[channel]
					if v > .65:
						light[channel] = .65 + .35 * (1. - exp(-.72 * (v - .65)))
			sky.set_pixel(x, y, light.clamp())
	if id == 446:
		prepare_exposure(sky)
	else:
		output_image = sky
		picture = ImageTexture.create_from_image(output_image)


# CPU target for the same cabin drawing commands as #298. Keep the room
# materials under dim illumination and the unclipped view outside in one
# linear image. The exposure pass below only receives the finished pixels.
class Cabin:
	var image = Image.create_empty(576, 324, false, Image.FORMAT_RGBF)

	func block(x, y, w, h, color: Color):
		image.fill_rect(Rect2i(x, y, w, h), color.srgb_to_linear() * .025)

	func disc(x, y, radius, color: Color, upper_half = false):
		var paint = color.srgb_to_linear() * .025
		var last = 0 if upper_half else radius
		for row in range(-radius, last + 1):
			if y + row < 0 or y + row >= image.get_height():
				continue
			var span = sqrt(float(radius * radius - row * row))
			var dx = floori(span)
			image.fill_rect(Rect2i(x - dx, y + row, 2 * dx + 1, 1), paint)
			for edge in [x - dx - 1, x + dx + 1]:
				var behind = image.get_pixel(edge, y + row)
				image.set_pixel(edge, y + row, behind.lerp(paint, span - dx))

	func line(a: Vector2, b: Vector2, color: Color, width: float):
		var steps = ceili(a.distance_to(b))
		for n in range(steps + 1):
			var p = a.lerp(b, n / float(steps))
			disc(roundi(p.x), roundi(p.y), int(width / 2.), color)

	func draw_arc(p, radius, start, end, count, color, width, _aa):
		for n in range(count * 2 + 1):
			var point = p + Vector2.from_angle(lerpf(start, end, n / (2. * count))) * radius
			disc(roundi(point.x), roundi(point.y), int(width / 2.), color)

	func draw_texture(sky: Image, corner: Vector2):
		image.blit_rect(sky, Rect2i(Vector2i.ZERO, sky.get_size()), Vector2i(corner))


# Estimate incident brightness from the image itself. A bilateral filter on
# log luminance spreads the exposure across similar neighbors and gives much
# less weight to the bright sky when metering the dark side of the frame.
func local_exposure_map(scene: Image) -> Image:
	var w = ceili(scene.get_width() / float(TILE))
	var h = ceili(scene.get_height() / float(TILE))
	var light = PackedFloat32Array()
	light.resize(w * h)
	for ty in h:
		for tx in w:
			var total = 0.
			var count = 0
			for y in range(ty * TILE, mini((ty + 1) * TILE, scene.get_height())):
				for x in range(tx * TILE, mini((tx + 1) * TILE, scene.get_width())):
					total += scene.get_pixel(x, y).get_luminance()
					count += 1
			light[ty * w + tx] = log(maxf(total / count, .00001))
	var field = Image.create_empty(w, h, false, Image.FORMAT_RF)
	for y in h:
		for x in w:
			var reference = light[y * w + x]
			var log_sum = 0.
			var mass = 0.
			for v in range(maxi(0, y - METER_RADIUS), mini(h, y + METER_RADIUS + 1)):
				for u in range(maxi(0, x - METER_RADIUS), mini(w, x + METER_RADIUS + 1)):
					var value = light[v * w + u]
					var d2 = (u - x) * (u - x) + (v - y) * (v - y)
					var diff = value - reference
					var weight = exp(-d2 / 18. - diff * diff / 4.5)
					log_sum += value * weight
					mass += weight
			# Meter dark neighborhoods toward middle gray with a five-stop cap.
			var gain = clampf(.18 / exp(log_sum / mass), 1., 32.)
			field.set_pixel(x, y, Color(gain, 0., 0.))
	field.resize(scene.get_width(), scene.get_height(), Image.INTERPOLATE_BILINEAR)
	return field


func exposed_pixel(light: Color, gain: float) -> Color:
	# Protect high values where the downsampled map straddles an edge.
	var scale = lerpf(gain, 1., smoothstep(.055, .20, light.get_luminance()))
	var c = light * scale
	# The same highlight curve and display conversion are used in both views.
	return Color(c.r / (1. + c.r), c.g / (1. + c.g), c.b / (1. + c.b)).linear_to_srgb()


func prepare_exposure(sky: Image):
	var cabin = Cabin.new()
	paint_room(cabin, sky)
	source = cabin.image
	if enabled:
		exposure_map = local_exposure_map(source)
	output_image = Image.create_empty(source.get_width(), source.get_height(), false, Image.FORMAT_RGB8)
	for y in source.get_height():
		for x in source.get_width():
			var gain = exposure_map.get_pixel(x, y).r if enabled else 1.
			output_image.set_pixel(x, y, exposed_pixel(source.get_pixel(x, y), gain))
	picture = ImageTexture.create_from_image(output_image)


func indoor(color: Color) -> Color:
	if id == 446:
		return color
	return Color(color.r * .82, color.g * .82, color.b * .82)


func draw_room():
	if id == 446:
		draw_texture(picture, Vector2.ZERO)
	else:
		paint_room(self, picture)
		block(245, 289, 306, 31, INK)
		text_at(300, 311, "SDR simulation", 18, GOLD)


func paint_room(canvas, sky):
	for x in range(0, 576, 6):
		canvas.block(x, 0, 6, 324, indoor(Color("435268")))
		if x % 30 == 0:
			canvas.block(x, 0, 3, 324, indoor(Color("344257")))
	canvas.block(214, 23, 350, 258, indoor(Color("8b5542")))
	canvas.block(223, 32, 332, 239, INK)
	canvas.draw_texture(sky, Vector2(234, 43))
	canvas.block(303, 37, 9, 230, NAVY)
	canvas.block(230, 177, 321, 9, NAVY)
	canvas.block(197, 267, 379, 15, Color("805448"))
	canvas.block(197, 266, 379, 4, Color("cf9060"))
	# Helmet and skin remain the same material on both sides.
	canvas.disc(113, 265, 84, indoor(Color("db4d27")))
	canvas.block(29, 261, 168, 63, indoor(Color("db4d27")))
	canvas.block(60, 254, 106, 70, indoor(Color("852f2d")))
	for x in [54, 156]:
		canvas.block(x, 246, 13, 78, indoor(Color("f6aa41")))
	canvas.disc(112, 138, 81, indoor(Color("542f30")))
	canvas.disc(134, 152, 65, indoor(Color("dd8356")))
	canvas.disc(144, 149, 54, indoor(Color("f7ba7b")))
	canvas.disc(87, 152, 16, indoor(Color("d88051")))
	canvas.disc(142, 147, 9, indoor(INK))
	canvas.disc(180, 147, 8, indoor(INK))
	canvas.disc(144, 144, 3, indoor(WHITE))
	canvas.disc(182, 144, 3, indoor(WHITE))
	canvas.draw_arc(Vector2(157, 168), 17, .3, 2.7, 16, indoor(Color("732a2f")), 4., true)
	canvas.line(Vector2(126, 128), Vector2(150, 124), indoor(Color("47283a")), 5.)
	canvas.line(Vector2(173, 124), Vector2(185, 128), indoor(Color("47283a")), 5.)
	if id == 446:
		canvas.disc(112, 97, 70, GOLD, true)
	else:
		var cap = []
		for i in range(21):
			cap.append(Vector2(112, 97) + Vector2.from_angle(PI + i * PI / 20.) * 70)
		poly(cap, indoor(GOLD))
	canvas.block(39, 93, 172, 19, indoor(Color("ffdd6c")))
	canvas.block(104, 28, 15, 65, indoor(Color("ffdf6d")))
	canvas.block(64, 209, 116, 24, indoor(MINT))
	canvas.block(70, 233, 33, 50, indoor(Color("18a29f")))


# Integrate a periodic spoke pattern over the angle swept during the shutter
# interval. The primitive makes the edge coverage exact for any shutter width.
func spoke_integral(x: float, period: float, width: float) -> float:
	return floorf(x / period) * width + minf(fposmod(x, period), width)


func wheel(center: Vector2, r: float, angle: float, speed: float, crop = false):
	var start_angle = PI if crop else 0.
	draw_arc(center, r * .5, start_angle, TAU, 64, Color("0b1423"), r, true)
	draw_arc(center, r * .9, start_angle, TAU, 64, Color("263447"), r * .053, true)
	draw_arc(center, r * .73, start_angle, TAU, 64, Color("d2e2dc"), r * .055, true)
	const PERIOD = TAU / 7.
	const WIDTH = PERIOD * .185
	var shutter = 5. * speed if enabled else .0
	var outer = r * .7
	for i in range(140 if crop else 0, 280):
		var a = i * TAU / 280.
		var t = a - angle
		var value = 1. if fposmod(t, PERIOD) < WIDTH else 0.
		if shutter != 0.:
			value = (spoke_integral(t + shutter, PERIOD, WIDTH)
				- spoke_integral(t, PERIOD, WIDTH)) / shutter
		if value <= 0.:
			continue
		var c = Color("0b1423").lerp(PAPER, value)
		poly([center, center + Vector2.from_angle(a) * outer,
			center + Vector2.from_angle(a + TAU / 280.) * outer], c)
	draw_arc(center, r * .11, start_angle, TAU, 36, Color("d26331"), r * .22, true)
	draw_arc(center, r * .06, start_angle, TAU, 36, GOLD, r * .12, true)


func draw_garage():
	brick_wall()
	block(0, 257, 576, 67, NAVY)
	block(0, 299, 576, 6, Color("a9bcd1"))
	# Car on stands. The nose, paintwork and front wheel are fixed.
	poly([Vector2(-14, 135), Vector2(49, 122), Vector2(106, 63),
		Vector2(276, 63), Vector2(334, 130), Vector2(465, 151), Vector2(497, 211),
		Vector2(463, 239), Vector2(-14, 239)], Color("e64a32"))
	poly([Vector2(69, 126), Vector2(115, 74), Vector2(176, 74),
		Vector2(176, 126)], INK)
	poly([Vector2(189, 126), Vector2(189, 74), Vector2(271, 74),
		Vector2(316, 126)], INK)
	block(0, 134, 358, 5, Color("ff9761"))
	block(0, 158, 457, 18, GOLD)
	block(198, 145, 36, 6, INK)
	block(192, 231, 153, 8, INK)
	block(462, 176, 14, 17, PAPER)
	block(1, 143, 18, 18, Color("b52f34"))
	for x in [49, 251]:
		poly([Vector2(x, 237), Vector2(x - 26, 295), Vector2(x + 26, 295)], MINT)
		block(x - 18, 237, 36, 9, Color("2a7c77"))
	wheel(Vector2(118, 217), 64, motion, angular_speed)
	# Only the driven rear wheel changes between exposures.
	wheel(Vector2(409, 217), 64, 0., 0.)
	block(367, 3, 206, 146, INK)
	text_at(387, 27, "Frozen detail", 17, MINT)
	wheel(Vector2(470, 144), 99, frozen, frozen_speed, true)
	draw_rect(Rect2(367, 3, 206, 146), MINT, false, 2.)


# Validate the actual CPU pixels uploaded to the sign, including the edge of
# the seam. A synthetic RGB neighborhood separately checks the CAS equation.
func verify_cas() -> bool:
	var patch := PackedVector3Array()
	patch.resize(9)
	patch.fill(Vector3(.125, .17, .35))
	patch[4] = Vector3(.5, 1., .35)
	# With red extrema 1/8 and 1/2, the normalized response is exactly 3/4.
	# The green channel has no headroom and blue is flat.
	if not cas_sample(patch, 4, 3).is_equal_approx(Vector3(.75, 1., .35)):
		return false
	patch[0] = Vector3(0., .17, .35)
	if absf(cas_sample(patch, 4, 3).x - .647898) > .00001:
		return false
	if not enabled:
		return output_image.get_data() == source.get_data()
	var before = 0.
	var after = 0.
	for y in range(32, 42):
		for x in range(22, 31):
			if output_image.get_pixel(x, y) != source.get_pixel(x, y):
				return false
		for x in range(31, 73):
			before += absf(source.get_pixel(x, y).g - source.get_pixel(x, y + 1).g)
			after += absf(output_image.get_pixel(x, y).g - output_image.get_pixel(x, y + 1).g)
	return before > 0. and after > before * 1.2


func verify_exposure() -> bool:
	if source.get_pixel(443, 122).r <= 1.:
		return false
	# Both the sun and the sea must match the unchanged global exposure.
	for point in [Vector2i(443, 122), Vector2i(410, 239)]:
		var expected = exposed_pixel(source.get_pixelv(point), 1.)
		var shown = output_image.get_pixelv(point)
		for component in 3:
			if absf(shown[component] - expected[component]) > 1. / 255.:
				return false
	var cheek = output_image.get_pixel(158, 157).g
	var pupil = output_image.get_pixel(141, 147).g
	if not enabled:
		return exposure_map == null and cheek < .15 and cheek > pupil
	if exposure_map == null or cheek - pupil < .3:
		return false
	if exposure_map.get_pixel(158, 157).r < 5. or exposure_map.get_pixel(443, 122).r != 1.:
		return false
	# Equal test pixels get different gains from their surroundings. Mirroring
	# the input must also mirror the gain, ruling out a fixed room mask.
	var test = Image.create_empty(108, 45, false, Image.FORMAT_RGBF)
	test.fill(Color(.003, .003, .003))
	test.fill_rect(Rect2i(54, 0, 54, 45), Color(.5, .5, .5))
	for x in [31, 76]:
		test.set_pixel(x, 22, Color(.04, .04, .04))
	var first = local_exposure_map(test)
	test.flip_x()
	var second = local_exposure_map(test)
	var dark = first.get_pixel(31, 22).r
	var bright = first.get_pixel(76, 22).r
	return (dark > 5. * bright and is_equal_approx(dark, second.get_pixel(76, 22).r)
		and is_equal_approx(bright, second.get_pixel(31, 22).r))


func verify_implementation() -> bool:
	match id:
		297:
			return verify_cas()
		446:
			return verify_exposure()
		# Sanity checks for the other replays in this scene. Vendor examples
		# verify only their illustrative sample grids and SDR pipeline.
		215, 217, 291:
			return history.size() == 4 and (picture == resolved) == enabled
		269:
			var changes = 0
			for x in range(96, 188):
				if output_image.get_pixel(x, 77) != output_image.get_pixel(x - 1, 77):
					changes += 1
			return (changes > 3) == enabled
		288:
			var interpolated = false
			for x in range(1, 49):
				var c = output_image.get_pixel(x, 10)
				if c != GOLD and c != PAPER and c != Color("234467"):
					interpolated = true
			return interpolated == enabled
		289, 290:
			var reference = source.duplicate()
			var size = Vector2i(96, 30) if id == 289 else Vector2i(128, 40)
			reference.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
			reference.resize(256, 80, Image.INTERPOLATE_BILINEAR)
			return (output_image.get_data() != reference.get_data()) == enabled
		294:
			return overlay != null and history.size() == 10 and history.back() > history.front()
		295:
			var stale = false
			for x in range(1, 127):
				if fresh_strip[x - 1] == fresh_strip[x] and fresh_strip[x + 1] == fresh_strip[x]:
					stale = stale or not history[x].is_equal_approx(fresh_strip[x])
			return stale != enabled
		296:
			return (trails.size() == past_particles.size()) == enabled
		298:
			var sun = output_image.get_pixel(209, 79)
			var cloud = output_image.get_pixel(144, 110)
			return output_image.get_format() == Image.FORMAT_RGB8 and (sun != cloud) == enabled
		357:
			var reach = arm.cam.position.distance_to(arm.pivot)
			return arm.cam.transform.is_finite() and reach <= Arm.ARM.length() + .001
		453:
			var area = spoke_integral(.5, .8, .2) - spoke_integral(.1, .8, .2)
			return motion > frozen and is_equal_approx(area, .1)
	return false
