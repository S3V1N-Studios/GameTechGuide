extends "res://base.gd"
## A courtyard corner. The overhead view and the camera use the same wall bounds.
const WALL = AABB(Vector3(-1.2, 0, 2.5), Vector3(4.6, 4.5, .5))
const ARM = Vector3(0, 1.65, 6.8)
var pivot := Vector3.ZERO


func build(n, side, vp):
	super.build(n, side, vp)
	cam.fov = 55
	box(Vector3(0, -.2, -.2), Vector3(24, .4, 22), "7e99a1")
	for i in range(-6, 7):
		box(Vector3(i * 1.65, .001, -1), Vector3(.025, .01, 18), "526a74")
		box(Vector3(0, .002, i * 1.65), Vector3(21, .01, .025), "526a74")
		box(Vector3(i * 1.65, .01, -.5), Vector3(.85, .01, .13), "fff0a4")
	for i in range(-4, 5):
		box(Vector3(i * 2.6, 1.65, -7), Vector3(2.55, 3.3, 1.2), "2a646d")
		box(Vector3(i * 2.6, 1.85, -6.38), Vector3(1.8, 1.35, .1), "193450")
		box(Vector3(i * 2.6, 3.25, -7), Vector3(2.65, .3, 1.55), "ffc153")
		crate(Vector3(i * 2.9, 0, -5), 1.25)
	for p in [Vector3(-2.25, .87, -.5), Vector3(1.7, .87, -2)]:
		ring(p)
	box(WALL.get_center(), WALL.size, "60464c")
	for y in 9:
		for x in 4:
			box(Vector3(-.625 + x * 1.15, .25 + y * .5, 2.995),
				Vector3(1.12, .46, .05), "be6a4b" if (x + y) % 3 else "d78459")
	for x in [-1.1, 3.3]:
		box(Vector3(x, 2.25, 3.05), Vector3(.18, 4.5, .12), "245062")
	box(Vector3(1.1, 1.65, 3.04), Vector3(4.6, .14, .1), "ffc156")
	courier(Vector3(-4, 0, -.5))


func tick(f, keys, manual):
	clock = f / 60.
	var before = actor.position
	if manual:
		actor.position += Vector3(keys.x, 0, keys.z).normalized() * .075
		actor.position.x = clampf(actor.position.x, -5., 5.)
		actor.position.z = clampf(actor.position.z, -2.7, .4)
	else:
		actor.position.x = minf(-4. + f * .06, 1.7)
		actor.position.z = maxf(-.5 - maxf(f - 95, 0) * .036, -2.7)
	var move = actor.position - before
	if move.length() > 0:
		actor.rotation.y = atan2(-move.z, move.x)
	stride(clock * 12., 1. if move.length() else 0.)
	collect()
	pivot = actor.position + Vector3.UP * .95
	var end = pivot + ARM
	# Sweep a point against a padded wall to keep the near plane clear.
	if enabled:
		var hit = WALL.grow(.16).intersects_segment(pivot, end)
		if hit != null:
			end = hit
	aim(end, pivot)
