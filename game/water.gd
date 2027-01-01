extends "res://base.gd"
## Beacon Bay close-ups. Every comparison owns its camera and a fixed-step replay.

var surface: ShaderMaterial
var floor_mat: ShaderMaterial
var foliage: ShaderMaterial
var float_body: Node3D
var drop: Node3D
var velocity := 0.
var current: Image
var tracers = []
var leaf: Node3D
var lamp: Node3D
var track := PackedVector2Array()
var stands = []

# One-dimensional nonlinear shallow water. The two runs receive the same
# wavemaker. Only B uses the scene's rising sand as its underwater bed.
const GRAVITY := 9.81
const SAND_EDGE := 2.5
const SAND_SLOPE := .32
const OFFSHORE := .95
const SHORE_ORIGIN := -8.
const SHORE_DX := .04
const SHORE_COUNT := 351
const SUBSTEPS := 4
const SHORE_DT := 1. / (60. * SUBSTEPS)
var bed_height := PackedFloat64Array()
var water_depth := PackedFloat64Array()
var discharge := PackedFloat64Array()
var froth := PackedFloat64Array()
var shore_texels := PackedFloat32Array()
var shore_profile: ImageTexture
var wave_time := 0.
var largest_cfl := 0.
var still_water_error := 0.
var longest_runup := -INF
var shortest_runup := INF
var strongest_bore := 0.


func _start_shore():
	bed_height.resize(SHORE_COUNT)
	water_depth.resize(SHORE_COUNT)
	discharge.resize(SHORE_COUNT)
	froth.resize(SHORE_COUNT)
	shore_texels.resize(SHORE_COUNT * 4)
	for i in SHORE_COUNT:
		var x := SHORE_ORIGIN + i * SHORE_DX
		bed_height[i] = maxf(-OFFSHORE, (x-SAND_EDGE)*SAND_SLOPE) if enabled else -OFFSHORE
		water_depth[i] = maxf(0., -bed_height[i])
	# A motionless free surface must remain level over a slope.
	_advance_shore(0.)
	for i in SHORE_COUNT:
		still_water_error = maxf(still_water_error, absf(discharge[i]) + absf(water_depth[i] - maxf(0.,-bed_height[i])))
	# Start both views after the wave train has reached the beach.
	for i in 5 * 60:
		_shore_tick(false)
	surface.set_shader_parameter("profile_origin",SHORE_ORIGIN)
	surface.set_shader_parameter("cell_size",SHORE_DX)


func _advance_shore(displacement: float):
	var left_depth := OFFSHORE + displacement
	var left_velocity := 2. * (sqrt(GRAVITY * left_depth) - sqrt(GRAVITY * OFFSHORE))
	var left_bed := -OFFSHORE
	var inflow := 0.
	var incoming_momentum := 0.
	# Visit each face once. After evaluating the right face of cell i-1,
	# both fluxes are known and that cell can safely be updated in place.
	for i in SHORE_COUNT + 1:
		var right := mini(i,SHORE_COUNT - 1)
		var right_depth := water_depth[right]
		var right_velocity := discharge[right] / right_depth if right_depth > .001 else 0.
		var right_bed := bed_height[right]
		# Hydrostatic reconstruction at the higher side of each bed step.
		var sill := maxf(left_bed,right_bed)
		var hl := maxf(0., left_depth + left_bed - sill)
		var hr := maxf(0., right_depth + right_bed - sill)
		var ql := left_velocity * hl
		var qr := right_velocity * hr
		var speed := maxf(absf(left_velocity)+sqrt(GRAVITY*hl),absf(right_velocity)+sqrt(GRAVITY*hr))
		var ratio := SHORE_DT / SHORE_DX
		largest_cfl = maxf(largest_cfl, speed * ratio)
		# Rusanov flux for depth and horizontal momentum. Supply gravity's
		# bed-slope source as a pressure correction on each side.
		var mass_flux := .5 * (ql + qr - speed * (hr-hl))
		var momentum := .5 * (ql*left_velocity + qr*right_velocity + .5*GRAVITY*(hl*hl+hr*hr) - speed*(qr-ql))
		if i > 0:
			var outgoing := momentum + .5*GRAVITY*(left_depth*left_depth - hl*hl)
			var h := maxf(0., left_depth + ratio*(inflow - mass_flux))
			water_depth[i-1] = h
			discharge[i-1] = left_velocity * left_depth + ratio*(incoming_momentum - outgoing) if h > .001 else 0.
			# Concentrated compression across a wet front creates a bore.
			# Whitewater is a renderer for that front, with a short decay.
			var compression := (left_velocity - right_velocity) / SHORE_DX
			var bore := smoothstep(2.8,5.2,compression) * smoothstep(.015,.09,h)
			froth[i-1] = maxf(bore, froth[i-1] * exp(-SHORE_DT * 5.))
		inflow = mass_flux
		incoming_momentum = momentum + .5*GRAVITY*(right_depth*right_depth - hr*hr)
		left_depth = right_depth
		left_velocity = right_velocity
		left_bed = right_bed


func _shore_tick(upload: bool = true):
	for substep in SUBSTEPS:
		wave_time += SHORE_DT
		_advance_shore(.145 * sin(5.45 * wave_time))
	if not upload:
		return
	var waterline := SHORE_ORIGIN
	for i in SHORE_COUNT:
		var h := water_depth[i]
		# Hide dry samples just beneath the matching ramp geometry.
		shore_texels[4*i] = bed_height[i] + (h if h > .002 else -.032)
		shore_texels[4*i+2] = froth[i]
		if h > .01:
			waterline = SHORE_ORIGIN + SHORE_DX*i
		if SHORE_ORIGIN + i*SHORE_DX > 0.:
			strongest_bore = maxf(strongest_bore,froth[i])
	longest_runup = maxf(longest_runup,waterline)
	shortest_runup = minf(shortest_runup,waterline)
	for i in SHORE_COUNT:
		var lo := maxi(i-1,0)
		var hi := mini(i+1,SHORE_COUNT-1)
		shore_texels[4*i+1] = (shore_texels[4*hi] - shore_texels[4*lo]) / ((hi-lo)*SHORE_DX)
	var data := Image.create_from_data(SHORE_COUNT,1,false,Image.FORMAT_RGBAF,shore_texels.to_byte_array())
	if not shore_profile:
		shore_profile = ImageTexture.create_from_image(data)
		surface.set_shader_parameter("wave_profile",shore_profile)
	else:
		shore_profile.update(data)


# Water caustics. Each source sample carries incident flux through one
# patch of a periodic height field into four neighboring pool-floor texels.
const POOL_DEPTH := 2.15
const WATER_IOR := 1.333
const PERIOD := 4.8
const LIGHT_SIZE := 80
const RAYS := 2 * LIGHT_SIZE
var light_density := PackedFloat32Array()
var initial_density := PackedFloat32Array()
var floor_light: ImageTexture


func _bend_ray(incident: Vector3, normal: Vector3) -> Vector3:
	var cosine := -incident.dot(normal)
	var ratio := 1. / WATER_IOR
	var transmitted := sqrt(1. - ratio * ratio * (1. - cosine * cosine))
	return ratio * incident + (ratio * cosine - transmitted) * normal


func _wave_table(kx: int, kz: int, amplitude: float, phase: float) -> PackedVector3Array:
	# Integral wavelengths close the tile. Each entry stores height and
	# its two spatial derivatives. The phase advances at sqrt(g * |k|).
	var k := Vector2(kx,kz) * (TAU / PERIOD)
	var table := PackedVector3Array()
	for i in RAYS:
		var a := TAU * (i + .5 * (kx+kz)) / RAYS + phase - clock * sqrt(GRAVITY * k.length())
		table.append(Vector3(sin(a), k.x * cos(a), k.y * cos(a)) * amplitude)
	return table


func _pool_light():
	var incoming := -sun.global_basis.z.normalized()
	var w1 := _wave_table(3, 1, .078, 0.)
	var w2 := _wave_table(-2, 4, .052, 1.4)
	var w3 := _wave_table(2, 3, .034, .7)
	var w4 := _wave_table(-4, -2, .031, 2.3)
	light_density.resize(LIGHT_SIZE * LIGHT_SIZE)
	light_density.fill(0.)
	for j in RAYS:
		for i in RAYS:
			var wave := Vector3.ZERO
			if enabled:
				wave = w1[(3*i+j) % RAYS] + w2[posmod(-2*i+4*j,RAYS)] + w3[(2*i+3*j) % RAYS] + w4[posmod(-4*i-2*j,RAYS)]
			var area_normal := Vector3(-wave.y, 1., -wave.z)
			var ray := _bend_ray(incoming, area_normal.normalized())
			var flight := -(POOL_DEPTH + wave.x) / ray.y
			var x := (i+.5)*.5 - .5 + flight * ray.x * LIGHT_SIZE / PERIOD
			var z := (j+.5)*.5 - .5 + flight * ray.z * LIGHT_SIZE / PERIOD
			var ix := posmod(floori(x), LIGHT_SIZE)
			var iz := posmod(floori(z), LIGHT_SIZE)
			var right := (ix + 1) % LIGHT_SIZE
			var down := ((iz + 1) % LIGHT_SIZE) * LIGHT_SIZE
			var fx := x - floorf(x)
			var fz := z - floorf(z)
			# Account for tilted surface area and incidence angle. Four
			# samples per texel give unit irradiance through level water.
			var flux := .25 * maxf(0., incoming.dot(area_normal) / incoming.y)
			light_density[iz*LIGHT_SIZE + ix] += flux * (1.-fx) * (1.-fz)
			light_density[iz*LIGHT_SIZE + right] += flux * fx * (1.-fz)
			light_density[down + ix] += flux * (1.-fx) * fz
			light_density[down + right] += flux * fx * fz
	var data := Image.create_from_data(LIGHT_SIZE,LIGHT_SIZE,false,Image.FORMAT_RF,light_density.to_byte_array())
	if not floor_light:
		initial_density = light_density.duplicate()
		floor_light = ImageTexture.create_from_image(data)
		floor_mat.set_shader_parameter("irradiance",floor_light)
		floor_mat.set_shader_parameter("pool_period",PERIOD)
	else:
		floor_light.update(data)


# Foliage transmission. Precompute Beer-Lambert attenuation as a function
# of path length in mm. Coefficients are artistic material parameters.
const ABSORPTION := Vector3(6.8, 1.65, 9.3)
const OPTICAL_SAMPLES := 513
const MAX_PATH_MM := 3.
const DISK_RADIUS := 1.36
const DISK_SAMPLES := 12
var transmission: Image
var disk_samples := PackedVector3Array()


func _leaf_optics(source: StandardMaterial3D):
	transmission = Image.create_empty(OPTICAL_SAMPLES,1,false,Image.FORMAT_RGBAF)
	for i in OPTICAL_SAMPLES:
		var distance := i * MAX_PATH_MM / (OPTICAL_SAMPLES - 1)
		var exponent := -ABSORPTION * distance
		transmission.set_pixel(i,0,Color(exp(exponent.x),exp(exponent.y),exp(exponent.z)))
	foliage.set_shader_parameter("transmission",ImageTexture.create_from_image(transmission))
	foliage.set_shader_parameter("max_path_mm",MAX_PATH_MM)
	# Equal-area spiral quadrature over the same disk that appears on screen.
	for i in DISK_SAMPLES:
		var radius := DISK_RADIUS * sqrt((i+.5) / DISK_SAMPLES)
		var a := i * PI * (3. - sqrt(5.))
		disk_samples.append(Vector3(radius*cos(a), radius*sin(a), 0.))
	foliage.set_shader_parameter("disk_samples",disk_samples)
	var radiance := source.albedo_color.srgb_to_linear() * (1. + source.emission_energy_multiplier)
	# Lambertian 1/pi cancels pi in the area of the disk.
	foliage.set_shader_parameter("light_weight",Vector3(radiance.r,radiance.g,radiance.b) * (DISK_RADIUS*DISK_RADIUS/DISK_SAMPLES))


# Archimedes lift and moment about a ballasted float's center of mass.
# Each row describes one sealed frustum in the visible hull, from base to cap.
const HULL := [[-.1325,.49,.33,.465,"b23326"], [.18,.48,.49,.16,"fffbd5"], [.43,.25,.48,.34,"f04b20"]]
const BALLAST_Y := -.27
const MASS := 126.0
const INERTIA := 19.8
const DENSITY := 1000.
const DRAG_COEFFICIENT := 1.21
const ROLL_DAMPING := 74.
var hull_elements := PackedVector4Array()
var roll_rate := 0.
var displacement := 0.
var max_lift := 0.
var max_roll := 0.
var max_immersed := 0.


func _slice_hull():
	# Integrate each horizontal disk in vertical strips. Normalize strip
	# weights to the exact volume of that slice of the tapered cylinder.
	const STRIPS := 17
	for section in HULL:
		var slices := ceili(section[3] / .047)
		var dh: float = section[3] / slices
		for row in slices:
			var lo := lerpf(section[2], section[1], float(row)/slices)
			var hi := lerpf(section[2], section[1], float(row+1)/slices)
			var volume := PI * dh * (lo*lo + lo*hi + hi*hi) / 3.
			var y: float = section[0] - BALLAST_Y + (row + .5) * dh - section[3] * .5
			var area := 0.
			for j in STRIPS:
				var x := 2. * (j+.5)/STRIPS - 1.
				area += sqrt(1. - x*x)
			for j in STRIPS:
				var x := 2. * (j+.5)/STRIPS - 1.
				hull_elements.append(Vector4(x*(lo+hi)*.5, y, volume * sqrt(1. - x*x)/area, dh))


func _gerstner_at(x: float) -> Vector2:
	# Invert the horizontal displacement to sample the wave at the requested x.
	var u := x
	for i in 5:
		var angle := u * 1.55 - 3.55 * clock
		u -= (u + .34 * cos(angle) - x) / (1. - .527 * sin(angle))
	var phase := u * 1.55 - 3.55 * clock
	return Vector2(.43 * sin(phase), -.43 * 3.55 * cos(phase))


func _float_step():
	var position_xy := Vector2(float_body.position.x,float_body.position.y)
	var angle := float_body.rotation.z
	var torque := 0.
	var force := -MASS * GRAVITY
	var total_lift := 0.
	displacement = 0.
	for e in hull_elements:
		var lever := Vector2(e.x,e.y).rotated(angle)
		var sample_pos := position_xy + lever
		var wave := _gerstner_at(sample_pos.x)
		var wet_volume := e.z * clampf(.5 + (wave.x - sample_pos.y) / e.w, 0., 1.)
		if wet_volume == 0.:
			continue
		displacement += wet_volume
		var lift := DENSITY * GRAVITY * wet_volume if enabled else 0.
		# Same quadratic drag in both worlds. Approximate projected area
		# from the wetted volume and a half-metre reference draft.
		var relative := velocity + roll_rate * lever.x - wave.y * exp(-1.55 * maxf(0., wave.x - sample_pos.y))
		var drag := -.5 * DENSITY * DRAG_COEFFICIENT * (wet_volume/.5) * relative * absf(relative)
		force += lift + drag
		total_lift += lift
		torque += (lift + drag) * lever.x
	# Viscous roll damping only acts while the hull is wet.
	torque -= ROLL_DAMPING * roll_rate * minf(1.,displacement * DENSITY / MASS)
	max_immersed = maxf(max_immersed, displacement)
	max_lift = maxf(max_lift,total_lift)
	velocity += force / (60. * MASS)
	roll_rate += torque / (60. * INERTIA)
	float_body.position.y += velocity / 60.
	float_body.rotation.z += roll_rate / 60.
	max_roll = maxf(max_roll,absf(float_body.rotation.z))



func build(n: int, side: bool, vp: SubViewport):
	super.build(n, side, vp)
	sun.rotation_degrees = Vector3(-52, -32, 0)
	sun.directional_shadow_max_distance = 25
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("7ebdcd")
	if id in [187,188,190,191,192,197,201,207,208,209,210,388]:
		sun.light_energy = 1.07
		env.ambient_light_energy = .54
	match id:
		186, 367:
			waves()
		187, 189, 193:
			pool()
		188:
			reef()
		190:
			ocean()
			outcrop()
			aim(Vector3(.5, 3.36, 3.95), Vector3(0, .16, 0))
		191:
			shore()
		192:
			river()
		194:
			reflection()
		196:
			splash()
		117, 203, 204:
			leaf_study()
		197, 198, 201:
			meadow()
		207, 388:
			placements()
		208, 209, 210:
			hillside()


func plane_at(pos, size, m, subdivisions = 0):
	var plane = PlaneMesh.new()
	plane.size = size
	plane.subdivide_width = subdivisions
	return mesh(plane, pos, m)


func ocean():
	surface = ShaderMaterial.new()
	surface.shader = preload("res://shaders/water_surface.gdshader")
	surface.set_shader_parameter("lesson", id)
	surface.set_shader_parameter("effect", enabled)
	var node: MeshInstance3D
	if id == 191:
		var span := SHORE_DX * (SHORE_COUNT-1)
		node = plane_at(Vector3(SHORE_ORIGIN + span*.5,0,-4),Vector2(span,27),surface,SHORE_COUNT-2)
	else:
		node = plane_at(Vector3(0,0,-4), Vector2(32,27), surface, 512 if id in [186,367] else 0)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 1.


func marker(p):
	float_body = joint(p)
	var hull := float_body
	if id == 367:
		float_body.position.y += BALLAST_Y
		hull = joint(Vector3.UP * -BALLAST_Y,float_body)
		_slice_hull()
	else:
		# The decorative marker used outside the physics trial overlaps its stripe.
		pipe(Vector3(0,-.12,0), .49, .33, .49, "b23326", hull, 24)
	for index in range(0 if id == 367 else 1,HULL.size()):
		var section = HULL[index]
		pipe(Vector3(0,section[0],0), section[1], section[2], section[3], section[4], hull, 24)
	pipe(Vector3(0,.69,0), .087, .15, .18, "253d53", hull)
	ball(Vector3(0,.85,0), .124, material("ffb83e", .51, 0., .9), hull)


func waves():
	ocean()
	marker(Vector3(.76, .76 if id == 367 else 0., 0))
	# A fixed gauge gives a land reference even when the buoy disappears.
	pipe(Vector3(-1.72, 0, -.14), .155, .19, 3.45, "70422f")
	for i in 9:
		pipe(Vector3(-1.72, -1. + .30 * i, -.14), .20, .20, .118, "fff4d4")
	pipe(Vector3(-1.72, 1.68, -.14), .19, .19, .22, "f44924")
	for i in range(-5, 6):
		var h = 2. + sin(i * 3.7) * 1.14
		pipe(Vector3(i * 4., -.24, -14.), .46, 4.2, h, "436c7f", null, 7)
	aim(Vector3(0, .88, 5.2), Vector3(0, .32, 0))


func move_float(f):
	# Match the displaced vertices in water_surface. In 186 a single orbit
	# carries the marker. In 367 the same sea drives heave and roll.
	if id == 186:
		if enabled:
			var angle = 1.55 * .76 - 3.55 * clock
			float_body.position = Vector3(.76 + .34 * cos(angle), .43 * sin(angle), 0.)
		return
	if f > 0:
		_float_step()


func stone(pos, size, c):
	var rock = ball(pos, 1., c, null, 7)
	rock.scale = size
	return rock


func pool():
	if id == 193:
		ocean()
		aim(Vector3(0, 6.7, 4.25), Vector3(0, -.98, 0))
		box(Vector3(0, -3.38, 0), Vector3(30,.1,30), "203d55")
		for i in 3:
			var depth = [.25, 1.2, 2.4][i]
			var x = (i - 1) * 2.66
			box(Vector3(x, -depth - 1.8, 0), Vector3(2.6, 3.6, 5.), "fffdf6")
			var pt = cam.unproject_position(Vector3(x, -depth, 0))
			var tag = label(["0.25 m", "1.2 m", "2.4 m"][i], pt - Vector2(48,16), 21)
			tag.size = Vector2(96, 34)
			tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return
	floor_mat = ShaderMaterial.new()
	floor_mat.shader = preload("res://shaders/water_floor.gdshader")
	floor_mat.set_shader_parameter("caustics", id == 187)
	plane_at(Vector3(0, -POOL_DEPTH, 0), Vector2(46,46), floor_mat)
	if id == 187:
		# Camera and patterned receiver are both under the water.
		stone(Vector3(.81,-1.92,-.38), Vector3(.75,.72,.66), "3f5360")
		stone(Vector3(.32,-2.06,.07), Vector3(.39,.33,.43), "576673")
		stone(Vector3(-2.,-2.08,.81), Vector3(.26,.24,.22), "8a634f")
		aim(Vector3(0, -.12, 2.94), Vector3(0, -2.12, 0))
	else:
		ocean()
		for i in range(-6, 6):
			pipe(Vector3(0, .36 * (i + .5), 0), .315, .315, .36, "fc361f" if i % 2 == 0 else "fffbd5", null, 28)
		pipe(Vector3(0, 2.18, 0), .37, .37, .105, "1b3f4e", null, 28)
		aim(Vector3(0, 4.25, 4.), Vector3(0, .18, 0))


func reef():
	env.background_color = Color("15697a")
	env.ambient_light_color = Color("61d5eb")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = .46
	sun.light_color = Color("bfecec")
	env.fog_enabled = enabled
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("15697a")
	env.fog_depth_begin = 4.
	env.fog_depth_end = 21.
	env.fog_density = 1.
	plane_at(Vector3.ZERO, Vector2(80,80), "528684")
	# Stagger the banks so the center stays open all the way to the rear reef.
	for i in 7:
		var d = 1. if i % 2 else -1.
		var p = Vector3(d * (1.68 + i * .14), .16, -i * 3.)
		var r = 1. + i * .11
		stone(p, Vector3(.82,1.1,.94) * r, "b97850")
		stone(p - Vector3(d * .69,.13,-.27) * r, Vector3(.42,.47,.46) * r, "3c5960")
		for k in 4:
			var b = p + Vector3(-d * .77 + .1 * k, -.16, .56) * r
			beam(b, b + Vector3(.21 * sin(k), .5 + .22 * k, .19), .046 * r, "7ccd68")
	aim(Vector3(0, 1.5, 3.55), Vector3(0, .92, -4.))


func outcrop():
	# A tapered, faceted base meets the water at the one-metre foam contour.
	pipe(Vector3.ZERO, .78, 1.22, .64, "495765", null, 16)
	stone(Vector3(-.13,.29,-.06), Vector3(.94,.76,.87), "727774")
	stone(Vector3(.51,.32,.29), Vector3(.47,.41,.46), "b2825b")
	stone(Vector3(.44,.33,-.51), Vector3(.46,.42,.44), "526073")


func shore():
	ocean()
	_start_shore()
	var dune = plane_at(Vector3(SAND_EDGE,0,0), Vector2(28,28), "d79c56")
	dune.rotation.z = atan(SAND_SLOPE)
	for i in 22:
		var x = rng.randf_range(3.23, 5.)
		var p = Vector3(x, SAND_SLOPE * (x - SAND_EDGE), rng.randf_range(-4., 3.))
		stone(p, Vector3(.11,.088,.13) * rng.randf_range(.6,1.7), "96573f" if i % 3 else "ffedc4")
	aim(Vector3(-2., 4.35, 5.62), Vector3(.7, 0, 0))


func river():
	ocean()
	outcrop()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 5.4
	aim(Vector3(0, 9, .05), Vector3.ZERO)
	# Red and green encode signed x and z velocities, sampled by arrows and particles.
	current = Image.create_empty(96,54,false,Image.FORMAT_RGB8)
	for j in 54:
		for i in 96:
			var p = Vector2(i - 47.5, j - 26.5) * .10
			var v = Vector2.RIGHT
			if enabled:
				var radius2 = maxf(p.length_squared(), 1.36)
				v -= 1.36 * Vector2(p.x * p.x - p.y * p.y, 2. * p.x * p.y) / (radius2 * radius2)
			current.set_pixel(i,j,Color(.5 + v.x * .25, .5 + v.y * .25, 0))
	for x in [-3.6, -1.25, 1.25, 3.6]:
		for z in [-.8,.8]:
			var p = Vector2(x,z)
			var v = sample_flow(p).normalized()
			var d = Vector3(v.x,0,v.y)
			var end = Vector3(x,.12,z) + d * .35
			var paint = material("ffb83e", .8, 0., .45)
			beam(end - d * .68, end, .048, paint)
			for side in [-1.,1.]:
				beam(end, end - d * .21 + d.cross(Vector3.UP) * side * .185, .05, paint)
	for i in 112:
		var p = Vector2(rng.randf_range(-5.,5.), rng.randf_range(-2.65,2.65))
		var line = box(Vector3(p.x,.025,p.y), Vector3(.31,.025,.044), "d8fffa")
		tracers.append(line)


func sample_flow(p):
	var texel = Vector2i((p + Vector2(4.8,2.7)) * 10.)
	texel = texel.clampi(0, 999).min(Vector2i(95,53))
	var rg = current.get_pixelv(texel)
	return (Vector2(rg.r,rg.g) - Vector2.ONE * .5) * 4.


func drift():
	for line in tracers:
		var p = Vector2(line.position.x, line.position.z)
		var v = sample_flow(p)
		p += v * (2.26 / 60.)
		if p.x > 5.1:
			p.x -= 10.2
		p.y = fposmod(p.y + 2.8, 5.6) - 2.8
		line.position = Vector3(p.x, .024, p.y)
		line.rotation.y = -v.angle()
		line.scale.x = clampf(v.length(), .1, 1.7)


func lighthouse():
	var tower = joint(Vector3.ZERO)
	pipe(Vector3(0,.08,0), .73,.82,.16,"26394a",tower,24)
	for i in 5:
		pipe(Vector3(0,.34 + i * .36,0), .44 - .039 * i, .479 - .039 * i, .36,
			"fa3327" if i % 2 == 0 else "fff5d9", tower, 24)
	pipe(Vector3(0,2.01,0), .434,.39,.12,"213348",tower,24)
	pipe(Vector3(0,2.23,0), .242,.242,.32,material("ffb83e",.6,0.,2.),tower,24)
	for side in [-1,1]:
		pipe(Vector3(.225 * side,2.23,.09), .034,.034,.32,"263347",tower)
	pipe(Vector3(0,2.55,0), .018,.408,.32,"f93e22",tower)
	ball(Vector3(0,2.76,0),.074,"ffd44c",tower)
	return tower


func reflection():
	ocean()
	lighthouse()
	# A second, mirrored draw supplies the planar image under the surface.
	if enabled:
		lighthouse().scale.y = -1.
	aim(Vector3(0,.52,6.8), Vector3.ZERO)


func splash():
	ocean()
	marker(Vector3(-2.17, .01, -1.32))
	float_body.scale = Vector3.ONE * .61
	drop = joint(Vector3.ZERO)
	var glass = material("6ce8ff", .2, .2, .91)
	ball(Vector3.ZERO, .12, glass, drop)
	pipe(Vector3(0,.119,0), .005,.112,.212,glass,drop)
	ball(Vector3(-.043,.061,.088),.037,"ffffff",drop)
	aim(Vector3(0,3.93,4.82), Vector3(0,.15,0))


# Thin, pointed sheets with an explicit center vertex on each row. UV.y is
# the distance from the root used for vein placement and wind weights.
func sheet(broad):
	var tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows = 24 if broad else 8
	for i in rows + 1:
		var t = float(i) / rows
		var half_span = .012 + (.98 * pow(sin(PI*t), .73) if broad else .39 * (1. - t * t))
		for j in 3:
			var x = j - 1.
			tool.set_normal(Vector3.BACK)
			tool.set_uv(Vector2(j * .5,t))
			tool.add_vertex(Vector3(x * half_span, (t - .5) * 3.32 if broad else t * 2.68, -.07 * absf(x)))
		if i > 0:
			for j in 2:
				var k = (i - 1) * 3 + j
				for index in [k,k+3,k+1,k+1,k+3,k+4]:
					tool.add_index(index)
	return tool.commit()


func leaf_study():
	env.background_color = Color("12374c")
	foliage = ShaderMaterial.new()
	foliage.shader = preload("res://shaders/water_leaf.gdshader")
	foliage.set_shader_parameter("lesson", id)
	foliage.set_shader_parameter("effect", enabled)
	leaf = mesh(sheet(true),Vector3.ZERO,foliage)
	leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam(Vector3(0,-1.43,0), Vector3(0,-3.1,0), .048, "81b44b",leaf)
	if id != 117:
		lamp = joint(Vector3.ZERO)
		var disk = material("ffdb68", .6, 0., 1.9)
		disk.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if id == 203:
			_leaf_optics(disk)
		ball(Vector3.ZERO,DISK_RADIUS,disk,lamp,56).scale.z = .04
		for i in 4:
			var glow = material("ffb83e")
			glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			glow.albedo_color.a = .095
			var halo = ball(Vector3(0,0,-.08 - i * .07),1.49 + .18 * i,glow,lamp,56)
			halo.scale.z = .02
	if id == 204:
		hud = label("",Vector2(16,274),21,Color("ffe09c"))
	aim(Vector3(0,0,4.24),Vector3.ZERO)


func turn_leaf():
	var angle = PI * smoothstep(.28, 2.04, clock)
	leaf.basis = Basis(Vector3.BACK, -.66) * Basis(Vector3.UP, angle if id == 117 else 0.)
	if id == 117:
		foliage.set_shader_parameter("light_direction", Vector3(.27,.31,.92).normalized())
	else:
		if id == 203:
			angle = PI
		# The same orbit provides the visible source and its lighting direction.
		var p = Vector3(.61 + 3.3 * sin(angle), .42, 1.38 * cos(angle))
		lamp.position = p
		lamp.visible = p.z < 0.
		foliage.set_shader_parameter("light_direction", p.normalized())
		if id == 203:
			foliage.set_shader_parameter("disk_center", lamp.global_position)
		if id == 204:
			hud.text = "Light from front" if p.z > .65 else ("Light from behind" if p.z < -.65 else "Light from side")


func blades():
	var tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in 7:
		var angle = blade * TAU / 7.
		var axis = Vector3(sin(angle),0.,cos(angle))
		var spread = axis.cross(Vector3.UP)
		var h = .29 + .036 * (blade % 4)
		var w = .062
		for j in 3:
			var t = j * .5
			var center = axis * (.072 + .17 * t * t) + Vector3.UP * h * t
			for side in 2:
				tool.set_normal((Vector3.UP + axis).normalized())
				tool.set_uv(Vector2(side,t))
				tool.add_vertex(center + spread * ((2. * side - 1.) * w * (1. - .91 * t)))
			if j > 0:
				var idx = 6 * blade + 2 * (j - 1)
				for k in [idx,idx+2,idx+1,idx+1,idx+2,idx+3]:
					tool.add_index(k)
	return tool.commit()


func batches(positions, m):
	if positions.is_empty():
		return
	var clump = blades()
	clump.surface_set_material(0, m)
	var multi = MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = clump
	multi.instance_count = positions.size()
	for i in positions.size():
		var p = positions[i]
		var s = .77 + .25 * absf(sin(p.x * 35. + p.z * 7.))
		if id == 197:
			s += .29
		elif id == 201:
			s *= .88
		var basis = Basis(Vector3.UP, .91 * i).scaled(Vector3.ONE * s)
		multi.set_instance_transform(i,Transform3D(basis,p))
	var patch = MultiMeshInstance3D.new()
	patch.multimesh = multi
	patch.extra_cull_margin = .82
	add_child(patch)


func grass_material():
	foliage = ShaderMaterial.new()
	foliage.shader = preload("res://shaders/water_grass.gdshader")
	foliage.set_shader_parameter("lesson",id)
	foliage.set_shader_parameter("effect",enabled)
	foliage.set_shader_parameter("paint",Color("a9d83d" if id == 198 else "79b83f"))


var dots = []


func meadow():
	grass_material()
	if id == 198:
		env.background_color = Color("122539")
		mesh(sheet(false),Vector3.ZERO,foliage).extra_cull_margin = 1.2
		for weight in [0.,.5,1.]:
			var dot_mat = foliage.duplicate()
			dot_mat.set_shader_parameter("marker_weight",weight)
			ball(Vector3(0,2.68 * weight,.04),.098,dot_mat).extra_cull_margin = 1.2
			dots.append(dot_mat)
		pipe(Vector3(0,-.12,0), .57,.72,.24,"a4744a")
		pipe(Vector3(0,-.236,0), .73,.76,.055,"ffba39")
		aim(Vector3(0,1.50,3.82), Vector3(0,1.28,0))
		return
	plane_at(Vector3.ZERO, Vector2(32,25), "426439")
	var positions = []
	for z in range(-9, 8):
		for x in range(-23, 24):
			if id == 197 and (posmod(x, 6) < 2 or posmod(z, 4) == 0):
				continue
			var p = Vector3(x * .326 + rng.randf_range(-.09,.09),0.,z * .316 + rng.randf_range(-.08,.08))
			positions.append(p)
	batches(positions, foliage)
	courier(Vector3(-3.25,0,0))
	if id == 197:
		aim(Vector3(0,2.7,5.72),Vector3(0,.51,0))
	track.resize(16)
	track.fill(Vector2(-3.25,0.))


func across_grass(f,keys,manual):
	var step = 6.5 if id == 197 else 9.9
	update_player(f, keys, manual, Vector3(-3.25,0,0), Vector3(step,0,0), 144. if id == 197 else 119.)
	if id == 201:
		if f % 3 == 0:
			for i in range(track.size() - 1,0,-1):
				track[i] = track[i-1]
		track[0] = Vector2(actor.position.x,actor.position.z)
		foliage.set_shader_parameter("trail", track)
		var center = actor.position if manual else Vector3(actor.position.x * .27,0.,0.)
		aim(center + Vector3(0,4.3,2.5), center)
	elif manual:
		aim(actor.position + Vector3(0,2.7,5.72),actor.position + Vector3.UP * .51)


func pine(p, group):
	pipe(p + Vector3.UP * .16, .09,.11,.35,"7d4d2c",group,7)
	pipe(p + Vector3.UP * .42, .04,.33,.56,"0d5742",group,8)
	pipe(p + Vector3.UP * .67, .005,.234,.48,"35ad73",group,8)
	ball(p + Vector3.UP * .88, .088, material("ffb83e",.62,0.,.53),group,8)


func path_x(z):
	return .75 * sin(z * .96)


func placements():
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 6.66
	var center = Vector3(0,0,-.35)
	aim(center + Vector3(0,9,2.96 if id == 207 else .015),center)
	plane_at(Vector3(0,-.02,0),Vector2(16,15),"476941")
	if id == 388:
		disks()
		return
	for i in range(-26,27):
		var z = .15 * i
		box(Vector3(path_x(z),-.011,z), Vector3(1.39,.05,.19),"c09159")
	const HAND = [
		[-4.,-2.],[-2.,-2.],[1.,-2.],[3.,-2.],
		[-4.,-.7],[-2.,-.7],[1.,-.7],[3.,-.7],
		[-3.,.7],[-1.,.7],[2.,.7],[4.,.7],
		[-3.,2.],[-1.,2.],[2.,2.],[4.,2.],
	]
	for generation in (3 if enabled else 1):
		var group = joint(Vector3.ZERO)
		stands.append(group)
		if not enabled:
			for pos in HAND:
				pine(Vector3(pos[0],0,pos[1]),group)
			continue
		rng.seed = 23 + generation
		var points = []
		while points.size() < HAND.size():
			var p = Vector3(rng.randf_range(-4.8,4.8),0,rng.randf_range(-2.09,2.5))
			if absf(p.x - path_x(p.z)) < 1.07:
				continue
			# Prefer denser planting near the outer edges, with room for the crown.
			if rng.randf() > .33 + absf(p.x) * .14:
				continue
			if points.any(func(other): return p.distance_squared_to(other) < .6):
				continue
			points.append(p)
			pine(p,group)
	hud = label("",Vector2(12,8),19)


func disks():
	var points = []
	const GAP = .78
	rng.seed = 204
	for candidate in 4000:
		var p = Vector3(rng.randf_range(-4.97,4.97),0,rng.randf_range(-2.48,2.48))
		if enabled and points.any(func(other): return p.distance_to(other) < GAP):
			continue
		points.append(p)
		if points.size() == 48:
			break
	var highlights = []
	for target in [Vector3(-2.,0,0),Vector3(2.2,0,.68)]:
		var nearest = points[0]
		for p in points:
			if p.distance_to(target) < nearest.distance_to(target):
				nearest = p
		highlights.append(nearest)
	var band = TorusMesh.new()
	band.inner_radius = GAP - .039
	band.outer_radius = GAP + .039
	band.rings = 48
	var gold = material("ffad22")
	gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for p in points:
		var marked = p in highlights
		pipe(p + Vector3.UP * .10,.265,.277,.15,"113e37",null,9)
		pipe(p + Vector3.UP * .25,.08,.25,.26,"38b27b",null,9)
		ball(p + Vector3.UP * .38,.09,gold if marked else "c6f790",null,8)
		if marked:
			mesh(band,p + Vector3.UP * .53,gold)
	label("48 centers     •     ring radius 0.78 m",Vector2(13,7),19)


func hillside():
	if id == 208:
		var rise = .98
		for bounds in [[-12.,-1.],[-1.,1.],[1.,12.]]:
			var x = .5 * (bounds[0] + bounds[1])
			var pitch = atan(rise) if x == 0. else 0.
			var width = (bounds[1] - bounds[0]) / cos(pitch)
			var y = clampf(x + 1.,0.,2.) * rise
			var bank = plane_at(Vector3(x,y,0),Vector2(width,65),"856450" if x == 0. else "617a44")
			bank.rotation.z = pitch
		grass_material()
		var positions = []
		for i in 850:
			var x = rng.randf_range(-7.,7.)
			var z = rng.randf_range(-4.8,3.8)
			var slope = atan(rise) if absf(x) < 1. else 0.
			if enabled and slope > deg_to_rad(30.):
				continue
			positions.append(Vector3(x,clampf(x+1.,0.,2.) * rise,z))
		batches(positions,foliage)
		aim(Vector3(-2.60,4.94,5.24),Vector3(0,1.12,0))
	elif id == 209:
		plane_at(Vector3.ZERO, Vector2(24,24), "668745")
		courier(Vector3(-.74,0,0))
		aim(Vector3(1.43,2.05,2.86), Vector3(0,.45,0))
		if enabled:
			ground_cover()
	else:
		cliff()


func ground_cover():
	for i in 128:
		var p = Vector3(rng.randf_range(-3.,3.),0.,rng.randf_range(-2.,2.))
		if i % 4 == 0:
			var d = Vector3(sin(i),0,cos(i))
			beam(p,p + d * .36,.024,"71432d")
			beam(p + .19 * d,p + .27 * d + Vector3(-d.z,.07,d.x) * .14,.016,"965237")
		elif i % 4 == 1:
			var leaf_litter = stone(p + Vector3.UP * .018,Vector3(.072,.017,.143),"ed9c34")
			leaf_litter.rotation.y = i * .64
		else:
			for k in 5:
				var d = Vector3(sin(k*1.257),0,cos(k*1.257))
				var weed = stone(p + d * .071 + Vector3.UP * .057,Vector3(.042,.11,.031),"93bf47")
				weed.quaternion = Quaternion(Vector3.UP,(d + Vector3.UP * .86).normalized())


func cliff():
	plane_at(Vector3.ZERO,Vector2(30,24),"d5a866")
	for i in range(-6,7):
		var x = i * 1.31
		var h = 3.6 + .73 * cos(2. * x)
		var p = Vector3(x,h * .5 - .12,-1.74 + .27 * sin(3. * x))
		pipe(p,1.05,1.12,h,["915639","b76439","c38459"][i % 3],null,7)
		pipe(p + Vector3.UP * (h * .5), 1.11,1.04,.22,"f2b86f",null,7)
	if enabled:
		for x in [-3.9,-2.35,-.5,1.04,3.15]:
			for i in 30:
				var s = rng.randf_range(.22,.52) if i < 4 else rng.randf_range(.044,.174)
				var p = Vector3(x + rng.randfn(0,.46),rng.randf_range(-.2,.23)*s,-.28 + absf(rng.randfn(0,.74)))
				var c = ["774b37","c3734f","a85635","df9156"][rng.randi_range(0,3)]
				var boulder = stone(p,Vector3(s,s * rng.randf_range(.56,1.1),s * .86),c)
				boulder.rotation.y = rng.randf_range(0,TAU)
	aim(Vector3(1.3,2.34,5.16),Vector3(0,.77,0))


func tick(f,keys,manual):
	clock = f / 60.
	if surface:
		surface.set_shader_parameter("clock",clock)
	if id == 187 and (enabled or not floor_light):
		_pool_light()
	if foliage and id in [197,198,201]:
		foliage.set_shader_parameter("clock",clock)
		for dot_mat in dots:
			dot_mat.set_shader_parameter("clock",clock)
	match id:
		117,203,204:
			turn_leaf()
		186,367:
			move_float(f)
		191:
			_shore_tick()
		192:
			drift()
		196:
			drop.position.y = 1.54 * (1. - 4. * clock * clock)
			drop.visible = clock < .5
		197,201:
			across_grass(f,keys,manual)
		207:
			var generation = int(f / 60.) % stands.size()
			for i in stands.size():
				stands[i].visible = i == generation
			hud.text = "16 pines    •    Seed %d" % (23 + generation) if enabled else "16 pines    •    Hand placed"
		209:
			if manual:
				update_player(f,keys,true,Vector3.ZERO,Vector3.ZERO)
				aim(actor.position + Vector3(1.63,2.05,2.86),actor.position + Vector3.UP * .45)


# CPU invariants use the same state and material inputs as the displayed frame.
func verify_implementation() -> bool:
	match id:
		187:
			if not floor_light or floor_mat.get_shader_parameter("irradiance") != floor_light:
				return false
			var incoming := -sun.global_basis.z.normalized()
			var transmitted := _bend_ray(incoming,Vector3.UP)
			var snell := incoming.cross(Vector3.UP).length() - WATER_IOR * transmitted.cross(Vector3.UP).length()
			if absf(snell) > .00001 or transmitted.y >= 0.:
				return false
			var total := 0.
			var variation := 0.
			var peak := 0.
			for i in light_density.size():
				total += light_density[i]
				peak = maxf(peak,light_density[i])
				variation += absf(initial_density[i] - light_density[i])
			# Periodic boundary splats conserve total incident energy.
			if absf(total / light_density.size() - 1.) > .0001:
				return false
			return (peak > 2. and variation > 1.) if enabled else absf(peak-1.) < .0001
		191:
			if not shore_profile or surface.get_shader_parameter("wave_profile") != shore_profile:
				return false
			if still_water_error > 1.e-8 or largest_cfl >= 1. or largest_cfl <= 0.:
				return false
			for i in SHORE_COUNT:
				var h := water_depth[i]
				if not is_finite(h) or h < 0. or not is_finite(discharge[i]):
					return false
				if h > .002 and absf(shore_texels[4*i] - (bed_height[i]+h)) > .00001:
					return false
			if enabled:
				return shortest_runup < SAND_EDGE and longest_runup > SAND_EDGE and strongest_bore > .5
			return water_depth[-1] > .5 and longest_runup == shortest_runup and strongest_bore < .01
		203:
			if foliage.get_shader_parameter("effect") != enabled or not foliage.get_shader_parameter("transmission"):
				return false
			if foliage.get_shader_parameter("disk_center") != lamp.global_position or lamp.position.z >= 0.:
				return false
			var samples: PackedVector3Array = foliage.get_shader_parameter("disk_samples")
			if samples.size() != DISK_SAMPLES or transmission.get_pixel(0,0) != Color.WHITE:
				return false
			for p in samples:
				if p.length() >= DISK_RADIUS or p.z != 0.:
					return false
			# Twice the thickness multiplies the transmission by itself.
			var thin := transmission.get_pixel(32,0)
			var twice := transmission.get_pixel(64,0)
			return twice.is_equal_approx(thin*thin) and thin.g > thin.r and thin.r > thin.b and thin.g > twice.g
		367:
			var exact := 0.
			for s in HULL:
				exact += PI*s[3]*(s[1]*s[1]+s[1]*s[2]+s[2]*s[2])/3.
			var integrated := 0.
			for e in hull_elements:
				integrated += e.z
			if absf(exact-integrated) > .000001 or max_immersed > exact+.000001:
				return false
			if enabled:
				return (
					absf(max_lift - DENSITY*GRAVITY*max_immersed) < .001
					and max_lift > MASS*GRAVITY and max_roll > .05 and max_roll < PI*.5
					and absf(float_body.position.y) < 1.
				)
			return max_lift == 0. and absf(max_immersed-exact) < .000001 and float_body.position.y < -2.
	return true
