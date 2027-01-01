extends Node2D
## Original synthetic photographs from calibrated orthographic cameras.
## The stereo solver gets colour images alone. The splat builder gets RGB-D.
const Ink = Color("122539")
const Gold = Color("ffb83e")
const Mint = Color("39dfc6")
const White = Color("f9faf0")
const Width = 144
const Height = 100
const Count = 8
const Origin = Vector2(288, 122)
const Scale = 2.18
const Delta = TAU / Count
const SigmaTangent = 1.86
const SigmaNormal = .47
const Columns = 60
const Rows = 36
var photos := []
var cards := []
var silhouettes := []
var splats := []
var projected := []
var gaussian: ImageTexture
var facets := []
var angle := .0
var enabled := false
var id := 0
var correspondences := []
var stereo_corrections := 0
var stereo_energy := 0.


func build(n, side):
	id = n
	enabled = side
	_sources()
	if id == 476: _reconstruct()


func orbit(progress):
	angle = PI * .5 * progress
	if id == 394 and enabled: _project_splats()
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
		var yaw := index * Delta
		# Rasterize horizontal rings with a z buffer. Keep illumination fixed
		# in the world so a patch remains identifiable in neighbouring views.
		for y in range(5, 96):
			for j in 550:
				var p := _stone_point(TAU * j / 550., y - 50)
				var q := _turn(p, yaw)
				var x := roundi(q.x + Width * .5)
				if x < 0 or x >= Width: continue
				var pix := x + y * Width
				if q.z < depth[pix]: continue
				depth[pix] = q.z
				var shade := clampf(.26 + .002 * p.x + .005 * p.y - .002 * p.z, .0, .66)
				image.set_pixel(x, y, _granite(p).darkened(shade))
		photos.append(image)
		cards.append(ImageTexture.create_from_image(image))
		if id == 394 and enabled: _cloud(image, depth, yaw)
		# Depth is discarded here. No mesh, UV coordinates or depths are
		# retained for the photogrammetry case.


func _cloud(image: Image, depth: PackedFloat32Array, yaw: float):
	if gaussian == null:
		# Unit normal kernel truncated at three standard deviations.
		var kernel := Image.create(48, 48, false, Image.FORMAT_RGBA8)
		for y in 48:
			for x in 48:
				var r2 := Vector2(x - 23.5, y - 23.5).length_squared() / 64.
				kernel.set_pixel(x, y, Color(1, 1, 1, exp(-.5 * r2)))
		gaussian = ImageTexture.create_from_image(kernel)
	for y in range(6, 96, 3):
		for x in range(1, Width - 1, 3):
			var i := x + y * Width
			var z := depth[i]
			if z == -INF: continue
			var point := _turn(Vector3(x - 72, y - 50, z), -yaw)
			# Fit a thin ellipsoid tangent to the measured depth sample.
			# A missing neighbour belongs to the background, so use a
			# one-sided derivative on the visible contour.
			var normal := Vector3(
				_slope(depth[i-1], z, depth[i+1]),
				_slope(depth[i-Width], z, depth[i+Width]), 1.).normalized()
			var tint := image.get_pixel(x, y)
			tint.a = .89
			splats.append([point, _turn(normal, -yaw), tint])


func _slope(a: float, b: float, c: float) -> float:
	if a == -INF: return 0. if c == -INF else b - c
	return a - b if c == -INF else .5 * (a - c)


func _ellipse(normal: Vector3) -> Vector3:
	# A 3D covariance with two equal tangent axes is t I + (n-t) uuᵀ.
	# Orthographic projection selects its upper left block. The eigenvalues
	# give the two image variances, and atan2 gives the major axis.
	var t := SigmaTangent * SigmaTangent
	var extra := SigmaNormal * SigmaNormal - t
	var a := t + extra * normal.x * normal.x
	var b := extra * normal.x * normal.y
	var c := t + extra * normal.y * normal.y
	var separation := sqrt((a - c) * (a - c) + 4 * b * b)
	return Vector3(
		Scale * sqrt(.5 * (a + c + separation)),
		Scale * sqrt(.5 * (a + c - separation)),
		.5 * atan2(2 * b, a - c))


func _project_splats():
	projected.clear()
	for item in splats:
		var q := _turn(item[0], angle)
		var ellipse := _ellipse(_turn(item[1], angle))
		projected.append([q.z, Origin + Scale * Vector2(q.x, q.y), item[2], ellipse])
	# Canvas draws source-over. With +Z towards the camera this is far to near.
	projected.sort_custom(func(a,b): return a[0] < b[0])


func _draw_splats():
	for item in projected:
		var axes: Vector3 = item[3]
		draw_set_transform(item[1], axes.z, Vector2(axes.x, axes.y))
		draw_texture_rect(gaussian, Rect2(-3, -3, 6, 6), false, item[2])
	draw_set_transform(Vector2.ZERO)


func _silhouettes():
	for photo in photos:
		var spans := PackedVector2Array()
		for y in Height:
			var lo := Width
			var hi := -1
			for x in Width:
				if photo.get_pixel(x, y).a > .5:
					lo = mini(x, lo)
					hi = maxi(x, hi)
			spans.append(Vector2(lo - 72, hi - 72))
		silhouettes.append(spans)


func _triangulate(x0: float, x1: float, y: int, camera: int, step: int) -> Vector3:
	# Both images share an epipolar row. Solve x1 = x0 cos(a) - z0 sin(a)
	# for the missing camera-space coordinate and undo the first rotation.
	var a := step * Delta
	var z0 := (x0 * cos(a) - x1) / sin(a)
	return _turn(Vector3(x0, y - 50, z0), -camera * Delta)


func _cost(left: Image, right: Image, x0: int, x1: int, y: int) -> float:
	# Truncated absolute colour difference over a five by three pixel patch.
	var error := 0.
	for dy in range(-1, 2):
		for dx in range(-2, 3):
			var a := left.get_pixel(x0 + dx, y + dy)
			var b := right.get_pixel(x1 + dx, y + dy)
			var distance := absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)
			error += minf(.50, distance) * (2. if dx == 0 else 1.)
	return error


func _stereo(center: Vector3, ray: Vector3, y: int):
	# The silhouette hull bounds the search. The two most frontal cameras
	# provide a calibrated stereo pair. Search inwards from the hull.
	var radius := INF
	var source := 0
	var best := -INF
	for i in Count:
		var direction := _turn(ray, Delta * i)
		var span: Vector2 = silhouettes[i][y]
		var base := _turn(center, Delta * i)
		if direction.x > .001: radius = minf(radius, (span.y - base.x) / direction.x)
		if direction.x < -.001: radius = minf(radius, (span.x - base.x) / direction.x)
		if direction.z > best:
			best = direction.z
			source = i
	var step := 1 if _turn(ray, source * Delta).x > 0 else -1
	var partner := posmod(source + step, Count)
	var hull := center + ray * radius
	var x0 := roundi(_turn(hull, source * Delta).x)
	var x1 := roundi(_turn(hull, partner * Delta).x)
	var left: Image = photos[source]
	var right: Image = photos[partner]
	var min_error := INF
	var chosen := 0
	var errors := PackedFloat32Array()
	for k in range(-1, 9):
		var test := x1 + step * k
		var error := INF
		if absi(test) < 69 and right.get_pixel(test + 72, y).a > .5:
			error = _cost(left, right, x0 + 72, test + 72, y)
		errors.append(error)
		if error < min_error:
			min_error = error
			chosen = k
	var recovered := radius
	if min_error < 3.2:
		# Refine a well-resolved minimum to a fraction of a pixel.
		var shift := float(chosen)
		if chosen >= 0 and chosen < 8:
			var a := errors[chosen]
			var b := errors[chosen + 2]
			var curvature := a + b - 2 * min_error
			if is_finite(curvature) and curvature > .001:
				shift += clampf(.5 * (a - b) / curvature, -.5, .5)
		var coord := x1 + step * shift
		var point := _triangulate(x0, coord, y, source, step)
		# Reject false correspondences far outside the visual hull.
		var depth := (point - center).dot(ray)
		if depth > maxf(radius - 10., radius * .68) and depth < radius + 1.2:
			recovered = minf(radius, depth)
			correspondences.append([point, source, partner, x0, coord, y])
			stereo_energy += absf(recovered - radius)
			if recovered < radius - .5: stereo_corrections += 1
	return [radius, recovered, source]


func _reconstruct():
	var cols := Columns if enabled else 12
	var rows := Rows if enabled else 8
	if enabled: _silhouettes()
	var prev := []
	for row in rows + 1:
		var y := 6 + roundi(88. * row / rows)
		var ring := []
		var center := Vector3(0, y - 50, 0)
		var matches := []
		if enabled:
			var front: Vector2 = silhouettes[0][y]
			var side: Vector2 = silhouettes[2][y]
			center.x = .5 * (front.x + front.y)
			center.z = -.5 * (side.x + side.y)
			for i in cols:
				var a := TAU * i / cols
				matches.append(_stereo(center, Vector3(cos(a), 0, sin(a)), y))
		for i in cols:
			var a := TAU * i / cols
			if enabled:
				# A narrow spatial filter limits isolated correspondence errors.
				var r: float = matches[i][1] * .50 + matches[i-1][1] * .25 + matches[(i+1)%cols][1] * .25
				var p := center + Vector3(cos(a), 0, sin(a)) * minf(r, matches[i][0])
				var source: int = matches[i][2]
				var x := clampi(roundi(72 + _turn(p, source * Delta).x), 0, Width - 1)
				ring.append([p, photos[source].get_pixel(x, y)])
			else:
				var radius := sqrt(1 - pow((y - 50.) / 45., 2.))
				ring.append([Vector3(56 * cos(a) * radius, y - 50, 42 * sin(a) * radius), Color("bf8158")])
		if row > 0:
			for i in cols:
				var j := (i + 1) % cols
				facets.append([prev[i], ring[i], ring[j]])
				facets.append([prev[i], ring[j], prev[j]])
		prev = ring


func verify_implementation() -> bool:
	if id == 394:
		if not enabled: return photos.size() == 3 and projected.is_empty() and splats.is_empty()
		if projected.size() != splats.size() or projected.size() < 1000: return false
		var last := -INF
		var stretched := 0
		for item in projected:
			if item[0] < last or not item[1].is_finite(): return false
			last = item[0]
			var axes: Vector3 = item[3]
			if not axes.is_finite() or axes.y <= 0. or axes.x < axes.y: return false
			if axes.x > axes.y * 1.4: stretched += 1
		var edge := _ellipse(Vector3.RIGHT)
		var head := _ellipse(Vector3.BACK)
		return stretched > 100 and is_equal_approx(edge.y, Scale * SigmaNormal) and is_equal_approx(head.y, Scale * SigmaTangent)
	if not enabled: return facets.size() == 192 and correspondences.is_empty()
	if facets.size() != Rows * Columns * 2 or correspondences.size() < 500: return false
	if stereo_corrections < 80 or stereo_energy < 50.: return false
	# Reproject the measured 3D points into both source images.
	for pair in correspondences:
		var p: Vector3 = pair[0]
		if not p.is_finite() or absf(p.y + 50 - pair[5]) > .001: return false
		if absf(_turn(p, pair[1] * Delta).x - pair[3]) > .001: return false
		if absf(_turn(p, pair[2] * Delta).x - pair[4]) > .001: return false
	return true


func _text(p: Vector2, value: String, tint := White):
	draw_string(ThemeDB.fallback_font, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, tint)


func _draw_facets():
	var wire := Vector2(493, 128)
	draw_rect(Rect2(422, 43, 142, 165), Ink)
	_text(Vector2(449, 70), "Wireframe", Mint)
	var visible_faces := []
	for facet in facets:
		var a := _turn(facet[0][0], angle)
		var b := _turn(facet[1][0], angle)
		var c := _turn(facet[2][0], angle)
		var n := (c - a).cross(b - a)
		if absf(n.z) < .018: continue
		# The camera looks toward -Z. Cull the back faces.
		if n.z > 0: continue
		var poly := PackedVector2Array([Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(c.x, c.y)])
		var face := PackedVector2Array()
		var outline := PackedVector2Array()
		for pt in poly:
			face.append(Origin + Scale * pt)
			outline.append(wire + pt * 1.02)
		var lighting := clampf(.58 + n.normalized().dot(Vector3(.37, .53, -.38)), .37, 1.)
		var colors := PackedColorArray()
		for vertex in facet:
			colors.append(vertex[1].darkened((1. - lighting) * (.43 if enabled else 1.)))
		visible_faces.append([a.z + b.z + c.z, face, colors])
		outline.append(outline[0])
		draw_polyline(outline, Color(Mint, .68), .8)
	visible_faces.sort_custom(func(a,b): return a[0] < b[0])
	for item in visible_faces: draw_polygon(item[1], item[2])
	_text(Vector2(437, 196), "%d triangles" % facets.size())


func _draw():
	draw_rect(Rect2(0,0,576,228), Color("27465a"))
	draw_rect(Rect2(0,174,576,58), Color("5a7e82"))
	draw_set_transform(Vector2(282, 212), 0, Vector2(151, 15))
	draw_circle(Vector2.ZERO, 1., Color("214051"))
	draw_set_transform(Vector2.ZERO)
	var nearest := roundi(angle / Delta)
	if id == 394:
		if enabled:
			_draw_splats()
		else:
			var size := Vector2(Width, Height) * Scale
			draw_texture_rect(cards[nearest], Rect2(Origin - size * .5, size), false)
	else:
		_draw_facets()
	_text(Vector2(12, 27), "%d°" % roundi(rad_to_deg(angle if enabled or id == 476 else nearest * Delta)), Gold)
	_text(Vector2(14, 264), "Synthetic", Mint)
	_text(Vector2(14, 286), "source views")
	for i in 3:
		var rect := Rect2(142 + i * 138, 241, 108, 75)
		draw_rect(rect, Color("2c4e61"))
		draw_texture_rect(cards[i], rect, false)
		draw_rect(rect, Gold if i == nearest else Color("557684"), false, 2.)
		_text(rect.position + Vector2(4, 18), "%d°" % (i * 45))
