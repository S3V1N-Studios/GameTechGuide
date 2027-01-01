extends RefCounted
## Each connected component is one swept tube. A groom places many tubes on a
## scalp. A lock can use one broad tube or many independently lit narrow ones.
const SCALP = Vector3(1.30, .85, .83)
const ORIGIN = Vector3(0, .11, 0)
const LOCKS = 5
const GROUP_WIDTH = .222
const DENSITY = 34
const CUTS = 24
const FIBERS = 252
const LENGTHWISE = 52
const SIDES = 5
var points = PackedVector3Array()
var normals = PackedVector3Array()
var tangents = PackedFloat32Array()
var colors = PackedColorArray()
var faces = PackedInt32Array()
var guides = []
var shape: ArrayMesh
var random = RandomNumberGenerator.new()


func generate(groom: bool, enabled: bool) -> ArrayMesh:
	random.seed = 8843
	if groom:
		for side in [-1., 1.]:
			for layer in 2:
				grow_layer(side, layer, enabled)
	else:
		sweep_lock(enabled)
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = faces
	shape = ArrayMesh.new()
	shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return shape


# Bind the root to the top of the ellipsoid, then keep the growing shaft
# outside the scalp. Below the widest point the hair hangs freely.
func root(x: float, z: float) -> Vector3:
	var uv = Vector2(x / SCALP.x, z / SCALP.z)
	return ORIGIN + Vector3(x, SCALP.y * sqrt(1. - uv.length_squared()), z)


func comb(side, layer, group, styled):
	var path = PackedVector3Array()
	var p = root(side * (.035 + GROUP_WIDTH * group), .086 + .187 * layer)
	var tip = -.99 + .12 * layer + .028 * group
	if styled:
		tip = -.975 + .045 * group + .10 * layer + .066 * sin(group * 3.)
	for k in CUTS + 1:
		var t = float(k) / CUTS
		var q = p
		if styled:
			q.x += side * ((.09 + group * .016) * sin(t * TAU - .3 * sin(PI * t)) + .105 * t)
		q.y = lerp(p.y, tip, pow(t, 1.56))
		var uv = Vector2(q.x / SCALP.x, maxf(q.y - ORIGIN.y, 0.) / SCALP.y)
		var skin = SCALP.z * sqrt(maxf(0., 1. - uv.length_squared()))
		q.z = maxf(skin, p.z) + (.055 + .083 * layer) * smoothstep(0., .38, t)
		if styled:
			q.z += (.04 + .033 * sin(t * TAU + group)) * t
		path.append(q)
	return path


func grow_layer(side, layer, styled):
	# Interpolate between sparse boundary guides, then gather each bundle
	# toward its central guide. Both styles use identical root addresses.
	var left = comb(side, layer, 0, styled)
	for group in LOCKS:
		var right = comb(side, layer, group + 1, styled)
		var center = comb(side, layer, group + .5, styled)
		if layer == 1:
			guides.append(center)
		for j in DENSITY:
			var weight = (j + .5) / DENSITY
			var p = root(side * (.035 + GROUP_WIDTH * (group + weight)), left[0].z)
			var offset = p - left[0].lerp(right[0], weight)
			var phase = random.randf_range(0., TAU)
			var trim = random.randf_range(-.018, .018)
			var path = PackedVector3Array()
			for k in CUTS + 1:
				var t = float(k) / CUTS
				var q = left[k].lerp(right[k], weight) + offset * (1. - t)
				if styled:
					var gather = (.48 if layer == 0 else .93) * smoothstep(.05, 1., t)
					q = q.lerp(center[k], gather)
					q.x += .009 * sin(phase + 8. * t) * t
				q.y += trim * t
				q.z += .009 * sin(phase + 4. * t) * t
				var uv = Vector2(q.x / SCALP.x, (q.y - ORIGIN.y) / SCALP.y)
				q.z = maxf(q.z, SCALP.z * sqrt(maxf(0., 1. - uv.length_squared())))
				path.append(q)
			var tint = Color("73311c").lerp(Color("dc7434"), random.randf_range(.07, .86))
			tube(path, SIDES, Vector2(.0064, .0064), tint, .77)
		left = right


func sweep_lock(strands):
	# A cross-section of a single lock follows a cubic guide. Sample its
	# interior with a uniform disc distribution plus sparser flyaway hairs.
	var guide = PackedVector3Array()
	for k in LENGTHWISE + 1:
		guide.append(Vector3(-2.42, .13, -.12).bezier_interpolate(
			Vector3(-.47, 1.34, .22), Vector3(.29, -1.67, -.27), Vector3(1.62, .04, .13), float(k) / LENGTHWISE))
	var radii = Vector2(.46, .26)
	if not strands:
		tube(guide, 48, radii, Color("b85727"), .97)
		return
	var frames = transport(guide)
	for i in FIBERS:
		var axis = Vector2.from_angle(random.randf_range(0., TAU))
		var flyaway = i >= FIBERS - 32
		var sample = axis * sqrt(random.randf())
		if flyaway:
			sample = Vector2(1. if i % 2 else -1., random.randf_range(-.3, .3))
		var phase = random.randf_range(0., TAU)
		var trim = random.randf_range(-.115, .115)
		var path = PackedVector3Array()
		for k in LENGTHWISE + 1:
			var t = float(k) / LENGTHWISE
			var uv = sample * radii * (1. - .97 * pow(t, 2.45))
			uv += Vector2(.036 * sin(phase + t * 9.), .021 * cos(phase - t * 8.))
			if flyaway:
				uv.x += sample.x * (.106 + .088 * sin(t * 11. + phase))
				uv.y += .12 * sin(phase + t * 6.)
			path.append(guide[k] + frames[k] * Vector3(uv.x, uv.y, trim * t * t))
		var tint = Color("7c2e17").lerp(Color("f29447"), random.randf_range(.06, .86))
		tube(path, SIDES, Vector2.ONE * (.0055 if flyaway else .0073), tint, .78)


# Parallel transport avoids a sudden roll where the guide bends. Sampling
# the same frames on both sides gives a shared three-dimensional envelope.
func transport(path: PackedVector3Array) -> Array[Basis]:
	var frames: Array[Basis] = []
	var axis = Vector3.BACK
	for j in path.size():
		var direction = (path[mini(j + 1, path.size() - 1)] - path[maxi(j - 1, 0)]).normalized()
		var cross_axis = axis.cross(direction).normalized()
		axis = direction.cross(cross_axis).normalized()
		frames.append(Basis(cross_axis, axis, direction))
	return frames


func tube(path: PackedVector3Array, sides: int, radii: Vector2, tint: Color, taper: float):
	var color = tint.srgb_to_linear()
	var frames = transport(path)
	for j in path.size():
		var t = float(j) / (path.size() - 1)
		var cross_axis = frames[j].x
		var axis = frames[j].y
		var direction = frames[j].z
		var scale = 1. - taper * pow(t, 2.45)
		var first = points.size()
		for k in sides:
			var uv = Vector2.from_angle(TAU * k / sides)
			var offset = cross_axis * uv.x * radii.x + axis * uv.y * radii.y
			points.append(path[j] + offset * scale)
			normals.append((cross_axis * uv.x / radii.x + axis * uv.y / radii.y).normalized())
			tangents.append_array([direction.x, direction.y, direction.z, 1.])
			colors.append(color)
			if j:
				var a = first + k
				var b = first + (k + 1) % sides
				faces.append_array([a - sides, a, b, a - sides, b, b - sides])


func ring_center(start: int, sides: int) -> Vector3:
	var center = Vector3.ZERO
	for i in sides:
		center += points[start + i]
	return center / sides


func verify(groom: bool, enabled: bool) -> bool:
	var sides = SIDES if groom or enabled else 48
	var sections = CUTS + 1 if groom else LENGTHWISE + 1
	var count = 4 * LOCKS * DENSITY if groom else (FIBERS if enabled else 1)
	var stride = sections * sides
	if shape.surface_get_array_len(0) != count * stride:
		return false
	if shape.surface_get_array_index_len(0) != count * (sections - 1) * sides * 6:
		return false
	# The index buffer must never stitch adjacent hairs to each other.
	for i in faces.size():
		if faces[i] / stride != i / ((sections - 1) * sides * 6):
			return false
	var tip_min = INF
	var tip_max = -INF
	for i in count:
		var start = i * stride
		var end = start + stride - sides
		var p = ring_center(start, sides)
		var q = ring_center(end, sides)
		if not p.is_finite() or not q.is_finite() or points[end].distance_to(q) >= points[start].distance_to(p) * .25:
			return false
		if groom:
			if absf(((p - ORIGIN) / SCALP).length() - 1.) > .0001:
				return false
			if i % DENSITY == 0:
				var far = end + stride * (DENSITY - 1)
				var span = absf(q.x - ring_center(far, sides).x)
				if (span < GROUP_WIDTH * .65) != enabled:
					return false
		else:
			tip_min = minf(tip_min, q.y)
			tip_max = maxf(tip_max, q.y)
	return guides.size() == 2 * LOCKS if groom else (tip_max - tip_min > .15) == enabled
