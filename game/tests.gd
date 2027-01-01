extends SceneTree
## Non-rendering checks. Use --headless --disable-render-loop only.
const Registry = preload("res://main.gd")
var failures = 0
var runs = 0


func _initialize():
	if DisplayServer.get_name() != "headless":
		quit(2)
		return
	call_deferred("test")


func check(ok, n, reason):
	if not ok:
		printerr("FAILED #", n, " ", reason)
		failures += 1


func test():
	var file = FileAccess.open("res://cases.tsv", FileAccess.READ)
	file.get_line()
	while not file.eof_reached():
		var row = file.get_line().split("\t")
		if row.size() != 6 or row[1] == "external":
			continue
		var n = int(row[0])
		var length = int(row[3]) + Registry.STRIDE * (int(row[2]) - 1) + 1
		for side in [false, true]:
			var vp = SubViewport.new()
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
			vp.size = Vector2i(Registry.W, Registry.H)
			vp.own_world_3d = true
			vp.world_2d = World2D.new()
			root.add_child(vp)
			var level = Registry.Scenes[row[1]].new()
			vp.add_child(level)
			level.build(n, side, vp)
			for f in length:
				level.tick(f, {}, false)
				if n == 521 and f == 54:
					check((level.actor.position.y > .34) == side, n, "landing jump")
			if n in [520, 521]:
				check(level.jumps == int(side), n, "jump count")
			if n == 520:
				check(
					(level.actor.position.x > 2. and level.actor.position.y == 0.) == side,
					n,
					"ledge result"
				)
			if n in [345, 348, 350]:
				check((level.puck.position.x < 0.) == side, n, "thin barrier")
			if n == 371:
				check((level.score == 1) == side, n, "ring reached")
			if n == 427:
				check((level.actor.position.x > level.ghost.position.x) == side, n, "prediction")
			if n == 14:
				check(level.env.sdfgi_enabled == side, n, "SDFGI toggle")
			if n == 218:
				check((vp.msaa_3d == Viewport.MSAA_4X) == side, n, "MSAA toggle")
			if n == 335:
				check((level.spawned < 20) == side, n, "projectile reuse")
			if n == 431:
				check(level.landed == side, n, "rewind at shot timestamp")
			if n == 530:
				check(level.shield.visible == side, n, "in-world health")
			if n == 308:
				check(level.spr_a.get_width() == 16, n, "sprite size")
			if n == 566:
				check((abs(level.side_pan) > .5) == side, n, "stereo pan")
			if n == 479:
				check((level.hud.text == "RING REACHED") == side, n, "hand solver")
			if n == 547:
				check((level.tree_count > 0) == side, n, "tree layer")
			if n == 534:
				check((level.hp > 0) == side, n, "damage cooldown")
			level.tick(length, {"x": 1, "z": 0, "jump": true}, true)
			if level is Node3D:
				check(level.cam.transform.is_finite(), n, "camera")
			runs += 1
			vp.free()
	print("BEACON tests ", runs, " disabled-view replays, ", failures, " failures")
	quit(1 if failures else 0)
