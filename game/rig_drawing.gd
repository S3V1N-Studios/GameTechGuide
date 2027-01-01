extends Node2D
## Controls and bone overlays use the projected joints of the live skeleton.
const INK = Color("091827")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const CREAM = Color("ffefd2")
var pose = []
var progress = 0.
var elbow = false



func _draw():
	var demo = get_parent()
	match demo.id:
		359:
			timeline()
		477:
			for k in 2:
				bone(pose[k], pose[k + 1], GOLD if k == 0 else MINT)
			for p in pose:
				draw_circle(p, 8., INK, true, -1., true)
				draw_circle(p, 5., CREAM, true, -1., true)
		478:
			if demo.enabled:
				hand_handle(pose[2])
			else:
				for k in 2:
					turn_handle(pose[k], pose[k + 1], k == int(elbow))
		493:
			for guide in demo.hair.guides:
				var path = PackedVector2Array()
				for point in guide:
					path.append(demo.cam.unproject_position(demo.actor.to_global(point)))
				draw_polyline(path, INK, 3.5, true)
				draw_polyline(path, MINT, 1.65, true)
				draw_circle(path[0], 5., INK, true, -1., true)
				draw_circle(path[0], 3.6, GOLD, true, -1., true)


func timeline():
	draw_rect(Rect2(56, 262, 464, 45), INK)
	var x = 96 + progress * 384.
	draw_line(Vector2(96, 285), Vector2(480, 285), Color("546373"), 5.)
	draw_line(Vector2(96, 285), Vector2(x, 285), MINT, 5.)
	for i in 3:
		var center = Vector2(96 + 192 * i, 285)
		var diamond = PackedVector2Array()
		for j in 4:
			diamond.append(center + 11. * Vector2.from_angle(j * PI / 2.))
		draw_colored_polygon(diamond, GOLD if get_parent().enabled else Color("8c99a5"))
	draw_line(Vector2(x, 268), Vector2(x, 302), INK, 7.)
	draw_line(Vector2(x, 268), Vector2(x, 302), Color.WHITE, 3.)
	draw_colored_polygon([Vector2(x - 7, 267), Vector2(x + 7, 267), Vector2(x, 274)], Color.WHITE)


func bone(a, b, c):
	var side = (b - a).normalized().orthogonal()
	var root = a.lerp(b, .25)
	for width in [11, 7]:
		draw_colored_polygon([a, root + side * width, b, root - side * width], INK if width == 11 else c)


func hand_handle(p):
	for w in [8., 4.]:
		var color = INK if w == 8. else MINT
		draw_rect(Rect2(p - Vector2.ONE * 24, Vector2.ONE * 48), color, false, w)
		for k in 4:
			var axis = Vector2.from_angle(PI * k / 2.)
			var tip = p + axis * 45.
			draw_line(p + axis * 24., tip, color, w, true)
			for s in [-1., 1.]:
				draw_line(tip, tip - axis * 8. + axis.orthogonal() * s * 7., color, w, true)


func turn_handle(p, next, highlighted):
	var angle = (next - p).angle()
	var c = GOLD if highlighted else Color("e1e9eb")
	draw_arc(p, 31, angle + .37, angle + TAU - .37, 60, INK, 9., true)
	draw_arc(p, 31, angle + .37, angle + TAU - .37, 60, c, 4., true)
	for s in [-1., 1.]:
		var axis = Vector2.from_angle(angle + s * .44)
		var root = p + axis * 31.
		draw_colored_polygon([root - 8. * axis, root + 8. * axis, root + axis.orthogonal() * s * 13.], c)
	draw_circle(p, 5., c, true, -1., true)
