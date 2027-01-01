extends Node2D
## Original synthetic rock views. The calibrated camera is orthographic.
## The reconstruction routines see sampled images, never the prop equation.
const Ink = Color("122539")
const Gold = Color("ffb83e")
const Mint = Color("39dfc6")
const White = Color("f9faf0")
const Width = 144
const Height = 100
const Count = 8
const Origin = Vector2(288, 122)
const Scale = 2.18

var photos := []
var depths := []
var cards := []
var silhouettes := []
var splats := []
var gaussian: ImageTexture
var facets := []
var angle := .0
var enabled := false
var id := 0


func build(n, side):
	id = n
	enabled = side
	_sources()
	if id == 394 and enabled: _cloud()
	if id == 476: _reconstruct()


func orbit(progress):
	angle = PI * .5 * progress
	queue_redraw()


func _turn(p: Vector3, yaw: float) -> Vector3:
	return Vector3(p.x * cos(yaw) - p.z * sin(yaw), p.y, p.z * cos(yaw) + p.x * sin(yaw))


func _stone_point(a: float, h: float) -> Vector3:
	var t := h / 45.
	var r := sqrt(maxf(.0, 1 - t * t)) * (1 + .07 * sin(a * 3. + 3. * t) + .055 * cos(a * 6 - t * 4.))
	return Vector3(56 * r * cos(a) - 8. * t, h, 42 * r * sin(a))


func _granite(p: Vector3) -> Color:
	var level := p.y + .31 * p.x + 2.3 * sin(.18 * p.z) + 1.6 * cos(.13 * p.x)
	var vein := absf(sin(level * .145))
	var grain := sin(78.13 * p.x + 1.783 * p.y + p.z * 7.25) * .06
	var tint := Color("694942").lerp(Color("d28352"), clampf(vein + grain, 0, 1))
	if vein < .13: tint = Color("ffe0a5")
	if sin(p.x * 3.64 + p.z * 12.62 + p.y * .61) < -.95: tint = tint.darkened(.25)
	return tint.lerp(Color("ebac67"), .28 * cos(level * 1.6)).lightened(.05 + grain)


func _sources():
	var total := 3 if id == 394 else Count
	for index in total:
		var image := Image.create(Width, Height, false, Image.FORMAT_RGBA8)
		var depth := PackedFloat32Array()
		depth.resize(Width * Height)
		depth.fill(-INF)
		var spans := PackedVector2Array()
		spans.resize(Height)
		var yaw := index * TAU / Count
		# Rasterize horizontal rings into an orthographic colour and depth pair.
		for y in range(5, 96):
			var first := Width
			var last := -1
			for j in 550:
				var a := TAU * j / 550.
				var p := _stone_point(a, y - 50)
				var q := _turn(p, yaw)
				var x := roundi(q.x + Width * .5)
				if x < 0 or x >= Width: continue
				var pix := x + y * Width
				if q.z < depth[pix]: continue
				first = mini(x, first)
				last = maxi(x, last)
				depth[pix] = q.z
				var shade := clampf(.38 + .005 * q.x + .006 * q.y - .005 * q.z, .0, .75)
				image.set_pixel(x, y, _granite(p).darkened(shade))
			spans[y] = Vector2(first - Width * .5, last - Width * .5)
		silhouettes.append(spans)
		photos.append(image)
		depths.append(depth)
		cards.append(ImageTexture.create_from_image(image))


func _cloud():
	# Unproject sampled RGB-D observations. The depth sort and soft alpha
	# composite use the new camera. These isotropic splats have no training step.
	var kernel := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var r2 := Vector2(x - 15.5, y - 15.5).length_squared()
			kernel.set_pixel(x, y, Color(1,1,1,exp(-r2 / 41.)))
	gaussian = ImageTexture.create_from_image(kernel)
	for index in photos.size():
		var yaw := index * TAU / Count
		for y in range(6, 96, 3):
			for x in range(1, Width, 3):
				var z: float = depths[index][x + y * Width]
				if z == -INF: continue
				var p := _turn(Vector3(x - 72, y - 50, z), -yaw)
				splats.append([p, photos[index].get_pixel(x, y)])


func _vertex(a: float, y: int):
	var ray := Vector3(cos(a), 0, sin(a))
	# Intersect the ray with every calibrated silhouette strip. A concavity
	# hidden from these viewpoints cannot be recovered by this method.
	var radius := INF
	var source := 0
	var best := -INF
	for i in Count:
		var direction := _turn(ray, TAU * i / Count)
		var span: Vector2 = silhouettes[i][y]
		if direction.x > .001: radius = minf(radius, span.y / direction.x)
		if direction.x < -.001: radius = minf(radius, span.x / direction.x)
		if direction.z > best:
			best = direction.z
			source = i
	var p := ray * maxf(.0, radius)
	p.y = y - 50.
	var x := clampi(roundi(72 + _turn(p, TAU * source / Count).x), 0, Width - 1)
	return [p, photos[source].get_pixel(x, y)]


func _reconstruct():
	var cols := 44 if enabled else 12
	var rows := 30 if enabled else 8
	var prev := []
	for row in rows + 1:
		var y := 6 + roundi(88. * row / rows)
		var ring := []
		for i in cols:
			var a := TAU * i / cols
			if enabled:
				ring.append(_vertex(a, y))
			else:
				var radius := sqrt(1 - pow((y - 50.) / 45., 2.))
				ring.append([Vector3(56 * cos(a) * radius, y - 50, 42 * sin(a) * radius), Color("bf8158")])
		if row > 0:
			for i in cols:
				var j := (i + 1) % cols
				facets.append([prev[i], ring[i], ring[j]])
				facets.append([prev[i], ring[j], prev[j]])
		prev = ring


func _text(p: Vector2, value: String, tint := White):
	draw_string(ThemeDB.fallback_font, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, tint)


func _draw_splats():
	var ordered := []
	for item in splats:
		var q := _turn(item[0], angle)
		ordered.append([q.z, Origin + Scale * Vector2(q.x, q.y), item[1]])
	ordered.sort_custom(func(a,b): return a[0] < b[0])
	for item in ordered:
		draw_texture_rect(gaussian, Rect2(item[1] - Vector2(12, 12), Vector2(24, 24)), false, item[2])


func _draw_facets():
	var wire := Vector2(493, 128)
	draw_rect(Rect2(422, 43, 142, 165), Ink)
	_text(Vector2(449, 70), "Wireframe", Mint)
	for facet in facets:
		var a := _turn(facet[0][0], angle)
		var b := _turn(facet[1][0], angle)
		var c := _turn(facet[2][0], angle)
		var n := (c - a).cross(b - a)
		if absf(n.z) < .005: continue
		# The camera looks toward -Z. Cull the back faces.
		if n.z > 0: continue
		var poly := PackedVector2Array([Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y)])
		var face := PackedVector2Array()
		var outline := PackedVector2Array()
		for pt in poly:
			face.append(Origin + Scale * pt)
			outline.append(wire + pt * 1.02)
		var tint: Color = (facet[0][1] + facet[1][1] + facet[2][1]) / 3.
		var lighting := clampf(.58 + n.normalized().dot(Vector3(.37, .53, -.38)), .37, 1.)
		draw_colored_polygon(face, tint.darkened((1. - lighting) * (.58 if enabled else 1.)))
		outline.append(outline[0])
		draw_polyline(outline, Color(Mint, .68), .8)
	_text(Vector2(437, 196), "%d triangles" % facets.size())


func _draw():
	draw_rect(Rect2(0,0,576,228), Color("27465a"))
	draw_rect(Rect2(0,174,576,58), Color("5a7e82"))
	draw_set_transform(Vector2(282, 212), 0, Vector2(151, 15))
	draw_circle(Vector2.ZERO, 1., Color("214051"))
	draw_set_transform(Vector2.ZERO)
	var nearest := roundi(angle * Count / TAU)
	if id == 394:
		if enabled:
			_draw_splats()
		else:
			var size := Vector2(Width, Height) * Scale
			draw_texture_rect(cards[nearest], Rect2(Origin - size * .5, size), false)
	else:
		_draw_facets()
	_text(Vector2(12, 27), "%d°" % roundi(rad_to_deg(angle if enabled or id == 476 else nearest * TAU / Count)), Gold)
	_text(Vector2(14, 264), "Synthetic", Mint)
	_text(Vector2(14, 286), "source views")
	for i in 3:
		var rect := Rect2(142 + i * 138, 241, 108, 75)
		draw_rect(rect, Color("2c4e61"))
		draw_texture_rect(cards[i], rect, false)
		draw_rect(rect, Gold if i == nearest else Color("557684"), false, 2.)
		_text(rect.position + Vector2(4, 18), "%d°" % (i * 45))
