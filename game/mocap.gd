extends Node2D
## Entry 360. Both views project XYZ in millimetres through the same side
## camera. Only the animation source differs. See mocap_data.gd for credits.
const Take = preload("res://mocap_data.gd")
enum Joint {
	HIPS, SPINE, NECK, HEAD,
	R_HIP, R_KNEE, R_ANKLE, R_TOE,
	L_HIP, L_KNEE, L_ANKLE, L_TOE,
	R_SHOULDER, R_ELBOW, R_WRIST,
	L_SHOULDER, L_ELBOW, L_WRIST,
}
const RATE := 60
const LAST := 150
const LEVELS := [800, 1100, 1400]
const FLOOR_Y := 276.0
const SCALE := 0.136
const INK := Color("122539")
const DEEP := Color("091b2d")
const GRID := Color("233f54")
const STEEL := Color("4e748c")
const COOL := Color("9cc6d8")
const WHITE := Color("f3fbff")
const GOLD := Color("ffb83e")
const MINT := Color("39dfc6")

# Hand-placed start and finish keys, using the exact same right wrist
# endpoints as the take. Elbows and knees are solved between the keys.
const LOW := [
	Vector3(495,-205,850), Vector3(350,-310,1110),
	Vector3(200,-495,1200), Vector3(165,-570,1220),
	Vector3(395,-175,825), Vector3.ZERO, Vector3(195,-250,80), Vector3(100,-330,10),
	Vector3(595,-235,875), Vector3.ZERO, Vector3(645,-405,80), Vector3(650,-530,10),
	Vector3(145,-450,1030), Vector3.ZERO, Vector3(283,-773,580),
	Vector3(380,-505,1265), Vector3.ZERO, Vector3(490,-800,1015),
]
const HIGH := [
	Vector3(140,-500,930), Vector3(140,-420,1250),
	Vector3(80,-430,1495), Vector3(60,-465,1570),
	Vector3(35,-475,930), Vector3.ZERO, Vector3(20,-445,80), Vector3(-50,-545,10),
	Vector3(245,-525,930), Vector3.ZERO, Vector3(335,-530,85), Vector3(335,-650,10),
	Vector3(-80,-430,1420), Vector3.ZERO, Vector3(-206,-960,1456),
	Vector3(240,-510,1490), Vector3.ZERO, Vector3(250,-987,1800),
]
var id: int
var enabled: bool
var tick_index := 0
var rig := PackedVector3Array()
var projected := PackedVector2Array()
var wrist_path := PackedVector2Array()
var crossing_ticks := PackedInt32Array([-1, -1, -1])


func build(n, side, _vp):
	id = n
	enabled = side


func _bend(start: Vector3, end: Vector3, pole: Vector3, a: float, b: float) -> Vector3:
	var d := start.distance_to(end)
	var forward := (end - start) / d
	var along := (d*d + a*a - b*b) / (2.0 * d)
	var out := sqrt(maxf(0.0, a*a - along*along))
	return start + forward * along + pole.slide(forward).normalized() * out


func _keyed_pose(index: int) -> PackedVector3Array:
	var joints := PackedVector3Array()
	var weight := smoothstep(0.0, float(LAST), index)
	for i in Joint.size():
		joints.append(LOW[i].lerp(HIGH[i], weight))
	for i in [Joint.R_HIP, Joint.L_HIP]:
		joints[i+1] = _bend(joints[i], joints[i+2], Vector3(-0.2,-1,0), 435.54, 419.67)
	for i in [Joint.R_SHOULDER, Joint.L_SHOULDER]:
		var pole := Vector3(-0.3,0.65,-1) if i == Joint.R_SHOULDER else Vector3(1,-0.1,-0.2)
		joints[i+1] = _bend(joints[i], joints[i+2], pole, 315.83, 267.12)
	return joints


func _recorded_pose(index: int) -> PackedVector3Array:
	var row: Array = Take.SAMPLES[index]
	var joints := PackedVector3Array()
	for i in range(0, row.size(), 3):
		joints.append(Vector3(row[i], row[i+1], row[i+2]))
	return joints


func _project(point: Vector3) -> Vector2:
	var across := point.x * 0.43 - point.y * 0.90282888
	return Vector2(167 + across * SCALE, FLOOR_Y - point.z * SCALE)


func tick(frame, keys, manual):
	var next := mini(frame, LAST)
	if manual:
		next = clampi(tick_index + int(keys.x), 0, LAST)
		if keys.get("jump", false):
			next = 0
	# Rebuild the trace on a rewind and preserve the first crossing times.
	if next < tick_index:
		wrist_path.clear()
		crossing_ticks.fill(-1)
	for i in range(wrist_path.size(), next + 1):
		rig = _recorded_pose(i) if enabled else _keyed_pose(i)
		projected.clear()
		for joint in rig:
			projected.append(_project(joint))
		wrist_path.append(projected[Joint.R_WRIST])
		for j in LEVELS.size():
			if crossing_ticks[j] < 0 and rig[Joint.R_WRIST].z >= LEVELS[j]:
				crossing_ticks[j] = i
	tick_index = next
	queue_redraw()


func verify_implementation() -> bool:
	if id != 360 or Take.SAMPLES.size() != LAST + 1 or wrist_path.size() != LAST + 1:
		return false
	# A clip's timing is observable independently of its path and endpoints.
	var expected := [49, 103, 126] if enabled else [50, 85, 127]
	for j in LEVELS.size():
		if crossing_ticks[j] != expected[j]:
			return false
	var first := _project(LOW[Joint.R_WRIST])
	var last := _project(HIGH[Joint.R_WRIST])
	if wrist_path[0] != first or wrist_path[LAST] != last:
		return false
	var excursion := 0.0
	for i in LAST + 1:
		var pose := _recorded_pose(i) if enabled else _keyed_pose(i)
		if pose.size() != Joint.size() or _project(pose[Joint.R_WRIST]) != wrist_path[i]:
			return false
		# Check the limb lengths from the take's BVH hierarchy. Millimetre
		# rounding can move either endpoint by a fraction of a millimetre.
		for j in [Joint.R_SHOULDER,Joint.L_SHOULDER,Joint.R_HIP,Joint.L_HIP]:
			var leg: bool = j == Joint.R_HIP or j == Joint.L_HIP
			if absf(pose[j].distance_to(pose[j+1]) - (435.54 if leg else 315.83)) > 1.8:
				return false
			if absf(pose[j+1].distance_to(pose[j+2]) - (419.67 if leg else 267.12)) > 1.8:
				return false
		var nearest := Geometry2D.get_closest_point_to_segment(wrist_path[i], first, last)
		excursion = maxf(excursion, nearest.distance_to(wrist_path[i]))
	return excursion > 65.0 if enabled else excursion < 0.001


func _text(at: Vector2, message: String, size: int, color := WHITE):
	var font := ThemeDB.fallback_font
	var half := font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	draw_string(font, at + Vector2(-half, size * 0.35), message, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _disc(p: Vector2, r: float, color: Color):
	draw_circle(p, r, color, true, -1, true)


func _ring(p: Vector2, r: float, color: Color, width := 2.0):
	draw_arc(p, r, 0, TAU, 36, color, width, true)


func _tube(a: Vector2, b: Vector2, diameter: float, color: Color):
	draw_line(a, b, color, diameter, true)
	_disc(a, diameter * 0.5, color)
	_disc(b, diameter * 0.5, color)


func _stage():
	draw_rect(Rect2(0,0,576,324), INK)
	# A common metric backdrop makes the instant of each crossing visible.
	for i in 10:
		var x := 97 + 27.2 * i
		draw_line(Vector2(x,0), Vector2(x,FLOOR_Y), GRID, 1.0)
	for i in 21:
		var y := FLOOR_Y - 13.6 * i
		draw_line(Vector2(153,y), Vector2(358,y), GRID, 1.0)
	draw_rect(Rect2(0,FLOOR_Y,576,48), DEEP)
	draw_line(Vector2(0,FLOOR_Y), Vector2(576,FLOOR_Y), STEEL, 3)
	for i in 14:
		draw_line(Vector2(27*i,279), Vector2(27*i-7,287), GRID, 3)
	# This attribution travels with the animation, including a saved GIF.
	_text(Vector2(288,305), "HOLD adaptation   •   RAI Institute & Boston Dynamics   •   CC BY 4.0", 15, COOL)
	_text(Vector2(80,27), "Right wrist", 20, GOLD)
	_text(Vector2(43,55), "Height", 17, COOL)
	_text(Vector2(117,55), "Time", 17, COOL)
	for i in LEVELS.size():
		var y: float = FLOOR_Y - LEVELS[i] * SCALE
		var hit := crossing_ticks[i] >= 0
		var pulse := hit and tick_index - crossing_ticks[i] < 12
		var color := MINT if hit else STEEL
		draw_rect(Rect2(9,y-16,143,32), DEEP)
		draw_rect(Rect2(9,y-16,4,32), color)
		_text(Vector2(46,y), "%.1f m" % (LEVELS[i]*0.001), 16)
		var stamp := "%.2f s" % (crossing_ticks[i]/float(RATE)) if hit else "—"
		_text(Vector2(116,y), stamp, 17, color)
		for j in 15:
			var x := 154+j*13
			draw_line(Vector2(x,y),Vector2(x+7,y),color,3 if pulse else 1.25,true)
		if pulse:
			_ring(wrist_path[crossing_ticks[i]], 14 + (tick_index-crossing_ticks[i]), MINT)
	_text(Vector2(83,226), "%.2f s" % (tick_index/float(RATE)), 25)
	_text(Vector2(82,254), "Elapsed", 16, COOL)


func _limb(start: int, leg: bool, color: Color, thickness: float):
	var links := 3 if leg else 2
	for i in links:
		var a := projected[start+i]
		var b := projected[start+i+1]
		_tube(a,b,thickness+4.0,DEEP)
		_tube(a,b,thickness,color)
	_disc(projected[start+1], thickness*0.65, DEEP)
	_disc(projected[start+1], thickness*0.37, WHITE)
	if leg:
		var ankle := projected[start+2]
		var toe := projected[start+3]
		_tube(Vector2(ankle.x-2,toe.y), toe + Vector2(4,0), 9, color)
	else:
		_disc(projected[start+2], 7.0, color)


func _figure():
	var p := projected
	var centre := p[Joint.HIPS]
	var shoulder := (p[Joint.L_SHOULDER]+p[Joint.R_SHOULDER])*0.5
	var head := p[Joint.HEAD] + (p[Joint.HEAD] - p[Joint.NECK]).normalized()*5
	_tube(Vector2(centre.x-42,FLOOR_Y+1),Vector2(centre.x+40,FLOOR_Y+1),6,DEEP)
	_limb(Joint.L_HIP,true,STEEL,10)
	_limb(Joint.L_SHOULDER,false,COOL,9)
	_tube(p[Joint.L_HIP],p[Joint.R_HIP],17,COOL)
	_tube(centre,p[Joint.SPINE],20,COOL)
	_tube(p[Joint.SPINE],shoulder,25,WHITE)
	_tube(shoulder,p[Joint.NECK],13,COOL)
	_tube(p[Joint.NECK],head,12,COOL)
	_tube(p[Joint.L_SHOULDER],p[Joint.R_SHOULDER],13,WHITE)
	_limb(Joint.R_HIP,true,WHITE,12)
	_disc(head,18,DEEP)
	_disc(head,15,WHITE)
	_tube(head+Vector2(2,0), head+Vector2(12,0),12,INK)
	_tube(head+Vector2(9,0),head+Vector2(13,0),4,MINT)
	_disc(head-Vector2(9,0),4,STEEL)
	_limb(Joint.R_SHOULDER,false,GOLD,11)
	var wrist := p[Joint.R_WRIST]
	_disc(wrist,10,DEEP)
	_disc(wrist,7,GOLD)
	_disc(wrist,3,WHITE)
	_ring(wrist,13,GOLD)


func _inset(p: Vector2) -> Vector2:
	# Identical scale on both axes, preserving the measured path's geometry.
	return Vector2(458,238) + (p - Vector2(237.72,197.12)) * 1.45


func _trace():
	draw_rect(Rect2(356,10,210,259), DEEP)
	draw_rect(Rect2(356,10,210,259), GRID, false, 2)
	_text(Vector2(461,31), "Right wrist trail", 18, WHITE)
	for i in 7:
		var x := 378 + 27*i
		draw_line(Vector2(x,50),Vector2(x,255),INK,1)
	for i in 8:
		var y := 55 + 27*i
		draw_line(Vector2(371,y),Vector2(551,y),INK,1)
	var path := PackedVector2Array()
	for p in wrist_path:
		path.append(_inset(p))
	var target := _inset(_project(HIGH[Joint.R_WRIST]))
	_ring(target,11,COOL,2.5)
	_text(target + Vector2(-48,-6), "End", 16, COOL)
	_text(path[0] + Vector2(-5,18), "Start", 15, COOL)
	_disc(path[0],5,WHITE)
	if path.size() > 1:
		draw_polyline(path,MINT,4.5,true)
	for i in range(0,path.size(),15):
		_disc(path[i],3.6,WHITE)
	_disc(path[-1],10,DEEP)
	_disc(path[-1],7,GOLD)
	_disc(path[-1],3,WHITE)


func _draw():
	if projected.is_empty():
		return
	_stage()
	_figure()
	_trace()
