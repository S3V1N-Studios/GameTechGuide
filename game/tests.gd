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


func check_work(level, n, side):
	var count = {144: 28, 200: 540, 228: 24}[n]
	check(level.population == level.expected, n, "same visible population")
	check(level.expected == count, n, "full scene population")
	check(level.target_nodes == (1 if side else count), n, "mesh nodes")
	var parts = level.group.get_children()
	if n == 228:
		check(level.triangles == 12 * count, n, "same fence triangle count")
		check((parts[0].mesh is ArrayMesh) == side, n, "combined fence surface")
	elif side:
		check(parts[0] is MultiMeshInstance3D, n, "instanced group")
		if parts[0] is MultiMeshInstance3D:
			var batch = parts[0].multimesh
			check(batch.instance_count == count, n, "all transforms allocated")
			check(batch.mesh is BoxMesh if n == 144 else batch.mesh is CylinderMesh, n, "instanced shape")
	else:
		for part in parts:
			check(part is MeshInstance3D and part.mesh == parts[0].mesh, n, "shared source mesh")


func check_lighthouse(level, side):
	var roof = false
	var flag = false
	var posts = 0
	for child in level.get_children():
		if not child is Node3D or not child.position.is_equal_approx(Vector3(3.25, .42, -8.95)):
			continue
		for part in child.get_children():
			if not part is MeshInstance3D or not part.visible:
				continue
			if part.mesh is CylinderMesh and part.position.y > 8.:
				roof = roof or level.cam.is_position_in_frustum(part.global_position)
			if part.mesh is BoxMesh and part.position.y > 10.:
				flag = level.cam.is_position_in_frustum(part.global_position)
			if part.mesh is CylinderMesh and is_equal_approx(part.position.y, 7.47):
				posts += 1
	check(roof, 153, "lighthouse roof in view")
	check(flag == side, 153, "flag above roof in view")
	check(posts == (14 if side else 0), 153, "railing posts")


func check_timestep(level, side):
	# Constant horizontal speed lets us recover the step lengths without reading a HUD.
	var path = level.history
	check(path.size() == 13, 343, "two physics steps per 20 ticks")
	for i in range(1, path.size()):
		var dt = (path[i].x - path[i - 1].x) / 208. * 60.
		var expected = 10 if side else (17 if i % 2 else 3)
		check(is_equal_approx(dt, float(expected)), 343, "physics step duration")
	check(is_equal_approx(level.p.x, 470.), 343, "same travel over 120 ticks")
	check((level.p.y < 175.) == side, 343, "different heights after bounce")


func check_maze(level, n, side, f, last):
	match n:
		371:
			if f == last:
				check((level.score == 1) == side, n, "ring reached")
				check(level.settled.has(level.goal) == side, n, "A* explored the goal")
		372:
			if f == last:
				var cost = 0
				for tile in level.route.slice(1):
					cost += level.cost(tile)
				check(level.route.size() - 1 == (18 if side else 14), n, "terrain detour")
				check(cost == (18 if side else 59), n, "sand cost at destination")
		374:
			if f == last:
				check((level.nearest >= 39.) == side, n, "clearance between passing couriers")
				check(level.guards[0].x > level.guards[1].x, n, "both couriers passed")
		376:
			if f == 40:
				check((level.jump_height > 0.) == side, n, "airborne over barrier")
			if f == last:
				check(level.score == 1 and level.effort == (14 if side else 20), n, "shortcut cost")
		381:
			if f == 60:
				check(not level.spotted and level.board.is_empty() != side, n, "lost sight memory")
			if f == last:
				check(level.board.is_empty(), n, "last sighting expired")
		425:
			if f == 150:
				check(level.server_steps == (50 if side else 10), n, "fixed server step count")
				check(is_equal_approx(level.actor.position.x, level.ghost.position.x), n, "equal distance")
		426:
			if f == 55 or f == 70:
				check(level.local_open, n, "switch opens the local door")
				check(level.remote_open == (side and f == 70), n, "delayed door replication")
		427:
			if f == 25 or f == last:
				check((level.actor.position.x > level.ghost.position.x) == side, n, "prediction")
		428:
			if f == 75:
				check(level.actor.position.x > 248., n, "prediction crosses unknown wall")
			if f == 90:
				check((level.actor.position.x < 248.) == side, n, "replayed reversal")
				check(level.replayed == (14 if side else 0), n, "only pending moves replayed")
		430:
			if f == 85:
				check((level.ghost.position.x > level.server) == side, n, "overshoot after stop")
			if f == last:
				check(is_equal_approx(level.ghost.position.x, level.server), n, "stop confirmed")
		431:
			if f == last:
				check(level.landed == side, n, "rewind at shot timestamp")
		432:
			if f == 75 or f == 80:
				var matched = level.actor.position.is_equal_approx(level.ghost.position)
				check(matched == (side and f == 80), n, "late command corrects path")
		433:
			if f == 60 or f == 100:
				check((level.peers[0] == level.peers[1]) == side, n, "peer state agreement")
				check((level.ticks[1] == 40) == (f == 60), n, "wait for command and resume")
		434:
			if f % 10 == 0:
				check(level.baseline == level.replica, n, "decoded state matches sender")
				check(level.payload == (10 if side and f else 32), n, "baseline and update sizes")
				check(level.total == 32 + f / 10 * (10 if side else 32), n, "payload total")
		537:
			if f == 80 or f == last:
				check(level.score == 1 and not level.doors.is_empty(), n, "dungeon exit reached")
				for i in range(1, level.route.size()):
					var step = level.route[i] - level.route[i - 1]
					check(step.length_squared() == 1 and level.valid(level.route[i]), n, "walkable route")


func check_audio_switch():
	# Send the two rockfall recordings to separate ears so a bus tap can tell
	# which clip is actually audible, independently of the on-screen highlight.
	if AudioServer.get_driver_name() != "Dummy":
		check(false, 674, "audio switch test requires the headless dummy driver")
		return
	var monitor = preload("res://acoustics.gd").Monitor.new()
	root.add_child(monitor)
	var path := ProjectSettings.globalize_path("res://").get_base_dir().get_base_dir()
	var clips := []
	for side in 2:
		var filename := "comparisons/audio/674-%s.wav" % ("b" if side else "a")
		var pcm := FileAccess.get_file_as_bytes(path.path_join(filename)).slice(-192000 * 4)
		for i in 192000:
			pcm.encode_s16(i * 4 + 2 * (1 - side), 0)
		clips.append(pcm)
	var tap := AudioEffectCapture.new()
	tap.buffer_length = 1.0
	var index := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, tap)
	monitor.start(clips[0], clips[1])
	for side in [0, 1, 0]:
		var key := InputEventKey.new()
		key.keycode = KEY_TAB
		key.pressed = side == 1
		Input.parse_input_event(key)
		await process_frame
		monitor.position()
		tap.clear_buffer()
		var deadline := Time.get_ticks_msec() + 4000
		while tap.get_frames_available() < 12288 and Time.get_ticks_msec() < deadline:
			await process_frame
		var samples := tap.get_buffer(tap.get_frames_available())
		check(samples.size() >= 12288, 674, "live audio blocks")
		var level := Vector2.ZERO
		for frame in samples.slice(-4096):
			level += frame.abs()
		check(level[side] > 1 and level[1 - side] < 0.01, 674, "live Tab switch")
		AudioServer.lock()
		var a: float = monitor.voices[0].get_playback_position()
		var b: float = monitor.voices[1].get_playback_position()
		AudioServer.unlock()
		check(a > 0 and a == b, 674, "synchronized playback clocks")
	AudioServer.remove_bus_effect(0, index)
	monitor.free()
	auto_accept_quit = true


func test():
	await check_audio_switch()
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
			var level = Registry.scene_for(row[1]).new()
			vp.add_child(level)
			level.build(n, side, vp)
			var boot_angle = 0.
			var runner_x = 0.
			for f in length:
				level.tick(f, {}, false)
				if n in [327, 328, 545]:
					if f == 0:
						check(level.dynamic_texture != null, n, "first terrain strip ready for warm-up")
					# Headless ticks can outrun the file worker under CPU load.
					# Allow it to finish before the last nine 5-tick placements.
					if f == length - 1 - 9 * 5 and level.inflight >= 0:
						var deadline := Time.get_ticks_msec() + 2000
						while not WorkerThreadPool.is_task_completed(level.inflight) and Time.get_ticks_msec() < deadline:
							OS.delay_msec(1)
						check(WorkerThreadPool.is_task_completed(level.inflight), n, "room worker finished within two seconds")
				if row[1] == "maze":
					check_maze(level, n, side, f, length - 1)
				if n == 357 and f == 75:
					check((level.arm.cam.position.distance_to(level.arm.pivot) < 3.) == side, n, "camera clears wall")
				if n == 470 and f % Registry.STRIDE == 0:
					var angle = level.legs[1].rotation.z
					if f > 0:
						var held = side and f % (2 * Registry.STRIDE) != 0
						check(is_equal_approx(angle, boot_angle) == held, n, "boot pose cadence")
						check(level.actor.position.x > runner_x, n, "motion continues between poses")
					boot_angle = angle
					runner_x = level.actor.position.x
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
			if n == 321:
				check(level.command == 15, n, "same input tick")
				check(level.response == (15 if side else 27), n, "first movement tick")
			if n == 343:
				check_timestep(level, side)
			if n == 153:
				check_lighthouse(level, side)
			if n == 438:
				var mode = Environment.TONE_MAPPER_REINHARDT if side else Environment.TONE_MAPPER_LINEAR
				check(level.env.tonemap_mode == mode, n, "highlight curve")
				check(level.env.tonemap_exposure == 1. and level.env.tonemap_white == 4., n, "fixed exposure and white")
			if n == 14:
				check(level.env.sdfgi_enabled, n, "Keep GI on for both wall hues")
			if n in [144, 200, 228]:
				check_work(level, n, side)
			if n in [312, 404]:
				var text = level.panel.get_node("Instruction")
				check(text.position.x + text.size.x <= level.panel.size.x, n, "bounded width")
				check(text.size.y >= text.get_minimum_size().y, n, "text height")
				if n == 404:
					check(text.text.ends_with("comes in."), n, "complete delivery instruction")
					check(text.get_line_count() == (2 if side else 1), n, "larger letters reflow")
					check(text.get_visible_line_count() == text.get_line_count(), n, "no clipped lines")
			if n == 218:
				check((vp.msaa_3d == Viewport.MSAA_4X) == side, n, "MSAA toggle")
			if n == 335:
				check((level.spawned < 20) == side, n, "projectile reuse")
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
			if n == 524 and side:
				var previous := Vector3.ZERO
				for t in level.pulse_trace.size():
					var command: Vector3 = level.pulse_trace[t]
					if command != previous:
						print("BEACON motors %d %.6f %.6f %d" % [t, command.x, command.y, roundi(command.z * 1000.)])
						previous = command
			if level.has_method("verify_implementation"):
				check(level.verify_implementation(), n, "technique invariant")
			level.tick(length, {"x": 1, "z": 0, "jump": true}, true)
			if level is Node3D:
				check(level.cam.transform.is_finite(), n, "camera")
			runs += 1
			vp.free()
	print("BEACON tests ", runs, " disabled-view replays, ", failures, " failures")
	quit(1 if failures else 0)
