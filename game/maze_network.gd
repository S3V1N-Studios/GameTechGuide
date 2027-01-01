extends "res://maze_art.gd"
## Local fixed-step models. Every transport queue uses simulation ticks.
const DELAY = 14
const ORIGIN = 54.
const PLAYER = 106
const REMOTE = 222
var server = ORIGIN
var inputs = {}
var snapshots = []
var received = []
var request = 0.
var approved = false
var open_tick = -1
var local_open = false
var remote_open = false
var server_steps = 0
var shown = ORIGIN
var pending = []
var limit_known = false
var sample_clock = 0
var history = {}
var landed = false
var fire_x = 0.
var checked = 0.
var replayed = 0
var commands = [{}, {}]
var peers = [Vector2i.ZERO, Vector2i.ZERO]
var ticks = [0, 0]
var baseline = PackedInt32Array()
var replica = PackedInt32Array()
var payload = 0
var total = 0
var changed = []


func advance(x, delta):
	return clampf(x + delta, ORIGIN, 522.)


func simulate_net(keys, manual):
	var f = frame
	var axis = keys.x if manual else 1
	if f == 0:
		actor.position = Vector2(ORIGIN, PLAYER)
		ghost.position = Vector2(ORIGIN, REMOTE)
	if id == 424:
		var move = 2.9 * axis if manual or f <= 45 else 0.
		var proposal = advance(server, move)
		if f == 45:
			request = advance(server, 226.)
			proposal = request
		var accept = not enabled or absf(proposal - server) <= 3.
		if f == 45:
			approved = accept
		if accept:
			server = proposal
		actor.position.x = server
	elif id == 425:
		# Same constant velocity and 20 sends per second. Only the physics step changes.
		var dt = 3 if enabled else 15
		if f and f % dt == 0:
			server = advance(server, 2.74 * axis * dt)
			server_steps += 1
		if f % 3 == 0:
			ghost.position.x = server
		if f:
			actor.position.x = advance(actor.position.x, 2.74 * axis)
	elif id == 426:
		actor.position.x = advance(actor.position.x, 3. * axis)
		if not local_open and actor.position.x >= 204.:
			local_open = true
			open_tick = f
			if enabled:
				snapshots.append([f + DELAY, local_open])
		if snapshots and snapshots.front()[0] <= f:
			remote_open = snapshots.pop_front()[1]
	elif id in [427, 428]:
		if not manual:
			if id == 427 and f < 20:
				axis = 0
			if id == 428 and f in range(82, 113):
				axis = -1
		var delta = axis * (2.84 if id == 427 else 3.1)
		server = advance(server, delta)
		if id == 428:
			server = minf(server, 248.)
		snapshots.append([f + DELAY, f, server, id == 428 and server == 248.])
		pending.append([f, delta])
		shown = advance(shown, delta)
		if snapshots.front()[0] <= f:
			var packet = snapshots.pop_front()
			ghost.position.x = packet[2]
			while pending and pending.front()[0] <= packet[1]:
				pending.pop_front()
			if id == 428 and enabled:
				limit_known = limit_known or packet[3]
				shown = packet[2]
				for move in pending:
					shown = advance(shown, move[1])
					if limit_known:
						shown = minf(248., shown)
				replayed = pending.size()
		actor.position.x = ghost.position.x if id == 427 and not enabled else shown
	elif id in [429, 430]:
		# Pause replay on the extrapolation error before the next sample arrives.
		if id == 430 and not manual:
			if f > 85 and f <= 105:
				return
			if f > 105:
				f -= 20
		sample_clock = f
		var interval = 20 if id == 429 else 30
		if id == 430 and f > 64 and not manual:
			axis = 0
		if f:
			server = advance(server, 2.75 * axis if id == 429 else 4.3 * axis)
		if f % interval == 0:
			received.append([f, server])
			if received.size() > 12:
				received.pop_front()
		var last = received.back()
		var out = last[1]
		if enabled and received.size() >= 2:
			var old = received[-2]
			var t = float(f - last[0]) / (last[0] - old[0])
			if id == 429:
				out = lerpf(old[1], last[1], t)
			else:
				out = advance(last[1], (last[1] - old[1]) * t)
		actor.position.x = server
		ghost.position.x = out
	elif id == 431:
		if f <= 74 or manual:
			server = advance(server, 5.3 * axis)
			history[f] = server
		if f == 60:
			fire_x = server
		if f == 74:
			checked = history[60 if enabled else 74]
			landed = absf(fire_x - checked) < 16.
	elif id == 432:
		rollback_step(f, axis, manual)
	elif id == 433:
		command_step(f, axis)
	elif id == 434:
		if f:
			server = advance(server, 2.95 * axis)
		if f % 10 == 0:
			encode_state(f)


func rollback_step(f, axis, _manual):
	# A single steering command arrives late. Later commands are already in the log.
	# State includes the current heading, so the lost turn affects subsequent positions.
	var steer = 1 if f == 45 else (-1 if f == 102 else 0)
	var cmd = Vector2i(axis, steer)
	inputs[f] = Vector2i(axis, 0) if f == 45 else cmd
	if f == 0:
		history[-1] = Vector3i(0, 0, 0)
		peers[0] = Vector3i(0, 0, 0)
	peers[0] = replay_move(peers[0], cmd)
	history[f] = replay_move(history[f - 1], inputs[f])
	if f == 80:
		inputs[45].y = 1
		if enabled:
			for k in range(45, f + 1):
				history[k] = replay_move(history[k - 1], inputs[k])
				replayed += 1
	var state = history[f]
	actor.position = Vector2(ORIGIN + state.x, 100 + state.y)
	ghost.position = Vector2(ORIGIN + peers[0].x, 100 + peers[0].y)
	if f > 240:
		history.erase(f - 241)
		inputs.erase(f - 241)


func replay_move(state, cmd):
	state.z = clampi(state.z + cmd.y, 0, 1)
	state.x = clampi(state.x + cmd.x * 3, 0, 466)
	state.y = clampi(state.y + state.z * 2, -44, 148)
	return state


func command_step(f, axis):
	# Peer two lacks command 40 until frame 75. Both queues keep later commands.
	var move = Vector2i(axis * 3, 1 if f < 60 else -1)
	commands[0][f] = move
	if f == 40:
		snapshots.append([75, f, move])
	else:
		commands[1][f] = move
	if snapshots and snapshots.front()[0] == f:
		var msg = snapshots.pop_front()
		commands[1][msg[1]] = msg[2]
	if enabled and (not commands[0].has(ticks[0]) or not commands[1].has(ticks[1])):
		return
	for i in 2:
		var t = ticks[i]
		if commands[i].has(t):
			peers[i] += commands[i][t]
			peers[i].x = clampi(peers[i].x, 0, 466)
			commands[i].erase(t)
			ticks[i] += 1
	actor.position.x = ORIGIN + peers[0].x
	ghost.position.x = ORIGIN + peers[1].x


func encode_state(f):
	var state = PackedInt32Array([roundi(server), 80 + roundi(18 * sin(f * .078)), 4, 2, 12, 1, 100, 0])
	var full = baseline.is_empty() or not enabled
	var packet = PackedByteArray()
	changed.clear()
	for i in state.size():
		var dirty = baseline.is_empty() or baseline[i] != state[i]
		if dirty:
			changed.append(i)
		if full or dirty:
			if not full:
				packet.append(i)
			packet.append_array(PackedInt32Array([state[i]]).to_byte_array())
	payload = packet.size()
	total += payload
	if full:
		replica = packet.to_int32_array()
	else:
		for i in range(0, payload, 5):
			replica[packet[i]] = packet.decode_s32(i + 1)
	baseline = state


func track(y, name_tag, c):
	ink_rect(19, y - 34, 538, 71, INK)
	ink_rect(21, y - 32, 534, 64, SLATE)
	for x in range(35, 550, 32):
		ink_rect(x, y - 29, 3, 7, LINE)
		ink_rect(x, y + 22, 3, 7, LINE)
		ink_rect(x, y - 1, 14, 2, LINE)
	for x in [531, 540]:
		for k in range(6):
			if k % 2 == int(x == 531):
				ink_rect(x, y - 27 + k * 9, 9, 9, MUTED)
	words(name_tag, 217 if id==426 else 288, y - 50, c, 17)


func tracks(top, bottom):
	track(PLAYER, top, GOLD)
	track(REMOTE, bottom, BLUE)


func pair():
	for who in [actor, ghost]:
		var c = GOLD if who == actor else BLUE
		var p = who.position
		draw_line(Vector2(ORIGIN, p.y), p, Color(c, .56), 5)
		bot(p, c, Vector2.RIGHT, 1.5)


func gate(y, raised):
	block(Vector2(323, y - 34), 22)
	block(Vector2(323, y + 34), 22)
	if raised:
		ink_rect(314, y - 23, 18, 5, MINT)
		ink_rect(314, y + 18, 18, 5, MINT)
	else:
		ink_rect(314, y - 23, 18, 46, RED)
		for k in 4:
			draw_line(Vector2(316, y - 13 + k * 10), Vector2(330, y - 21 + k * 10), INK, 4)
	words("OPEN" if raised else "SHUT", 403, y - 49, MINT if raised else RED, 17)


func draw_net():
	var f = frame
	var title = "Local simulation"
	if id == 424:
		strip(title, "Move limit   3 px per tick")
		track(164, "Server position", BLUE)
		if f >= 45:
			var start = request - 226
			draw_dashed_line(Vector2(start, 164), Vector2(request, 164), GOLD, 4, 9)
			hoop(Vector2(start, 164), 13, MUTED)
			hoop(Vector2(request, 164), 26, GOLD, 4)
			arrow(Vector2(request, 72), Vector2(request, 132), GOLD, 3, 12)
			words("Requested", request, 58, GOLD)
			words("226 px jump", (request + start) / 2., 235, GOLD, 20)
		bot(Vector2(server, 164), BLUE, Vector2.RIGHT, 1.55)
		if f < 45:
			note("Walking")
		else:
			note("Tick 45    ·    ACCEPTED" if approved else "Tick 45    ·    REJECTED", MINT if approved else RED)
	elif id == 425:
		strip(title, "Both send 20 times per second")
		tracks("Continuous input", "Latest server position")
		pair()
		note("%d simulation %s    ·    %d per second" % [server_steps, "step" if server_steps == 1 else "steps", 20 if enabled else 4])
	elif id == 426:
		strip(title, "Door state")
		tracks("Player", "Observer")
		for y in [PLAYER, REMOTE]:
			ink_rect(186, y + 12, 36, 9, MINT if local_open else GOLD)
			gate(y, local_open if y == PLAYER else remote_open)
		bot(actor.position, GOLD, Vector2.RIGHT, 1.45)
		bot(Vector2(475, REMOTE), BLUE, Vector2.LEFT, 1.45)
		if not local_open:
			note("Step on the switch")
		elif not enabled:
			note("Observer still sees a closed gate", RED)
		else:
			note("Both see an open gate" if remote_open else "Door update in transit", MINT)
	elif id == 427:
		strip(title, "Reply delay    14 ticks")
		tracks("Player view", "Last server reply")
		draw_dashed_line(Vector2(ghost.position.x, 70), Vector2(ghost.position.x, 155), MINT, 3, 5)
		draw_dashed_line(Vector2(ghost.position.x, 187), Vector2(ghost.position.x, 258), MINT, 3, 5)
		if 20 <= f and f < 40:
			hoop(actor.position, 25 + (f - 20) * .55, GOLD, 3)
		pair()
		if f < 20:
			note("Ready")
		elif f < 34:
			note("RIGHT pressed    ·    predicted move" if enabled else "RIGHT pressed    ·    waiting for first move", GOLD)
		else:
			note("Holding RIGHT    ·    replies arriving", MINT)
	elif id == 428:
		strip(title, "Reply delay    14 ticks")
		tracks("Predicted position", "Last server reply")
		for y in [PLAYER, REMOTE]:
			for dy in [-22, 0, 22]:
				block(Vector2(278, y + dy), 22, RED)
		pair()
		note("%d newer inputs replayed" % replayed if enabled else "Local moves only", MINT if enabled else GOLD)
	elif id in [429, 430]:
		strip(title, "Sample every %d ticks" % (20 if id == 429 else 30))
		tracks("Actual position", "Remote view")
		pair()
		for s in received:
			draw_circle(Vector2(s[1], REMOTE + 28), 5, INK)
			draw_circle(Vector2(s[1], REMOTE + 28), 4, MINT)
		var latest = received.back()[1]
		draw_dashed_line(Vector2(latest, PLAYER + 31), Vector2(latest, 158), MINT, 2, 6)
		draw_dashed_line(Vector2(latest, 186), Vector2(latest, REMOTE - 29), MINT, 2, 6)
		var x = ghost.position.x
		arrow(Vector2(x, 283), Vector2(x, 260), PAPER, 3, 10)
		if id == 429:
			note("Playing 20 ticks behind" if enabled else "Holding the newest sample")
		elif sample_clock <= 64:
			note("Moving right")
		elif sample_clock < 90:
			note("Stopped    ·    guess runs ahead" if enabled and x > server else "Stopped between samples", RED)
			draw_line(Vector2(server, 132), Vector2(server, 158), RED, 3)
			draw_line(Vector2(server, 186), Vector2(server, 248), RED, 3)
		else:
			note("New sample    ·    tick 90" if sample_clock < 120 else "Two samples confirm the stop", MINT)
	elif id == 431:
		draw_shot()
	elif id == 432:
		draw_rollback()
	elif id == 433:
		strip(title, "Same state" if peers[0] == peers[1] else "States differ", MINT if peers[0] == peers[1] else RED)
		tracks("Peer 1    ·    tick %d" % ticks[0], "Peer 2    ·    tick %d" % ticks[1])
		pair()
		if f < 40:
			note("Commands arriving in order")
		elif f < 75:
			note("Peer 2 missing command 40", RED)
		else:
			note("Command 40 arrived    ·    both running", MINT)
	elif id == 434:
		draw_packet()


func draw_shot():
	strip("Local simulation", "14 ticks in transit")
	track(123, "Moving target", BLUE)
	var x = server if frame < 60 else fire_x
	draw_dashed_line(Vector2(x, 242), Vector2(x, 124), GOLD, 3, 6)
	bot(Vector2(x, 248), GOLD, Vector2.UP, 1.4)
	if frame >= 60:
		hoop(Vector2(fire_x, 123), 22, GOLD)
		diamond(Vector2(fire_x, lerpf(222, 123, clampf((frame - 60) / 14., 0, 1))), 8, GOLD)
		words("Shot 60", fire_x - 48, 189, GOLD)
	if frame >= 74:
		draw_rect(Rect2(history[74] - 24, 99, 48, 48), RED, false, 3)
		words("Arrival 74", history[74] + 33, 188, RED)
		arrow(Vector2(checked, 52), Vector2(checked, 93), MINT, 4, 12)
		note("Checked tick 60    ·    HIT" if landed else "Checked tick 74    ·    MISS", MINT if landed else RED)
	else:
		note("Tracking" if frame < 60 else "Shot in transit")
	bot(Vector2(server, 123), BLUE, Vector2.RIGHT, 1.32)


func draw_rollback():
	strip("Local rollback model", "Actual turn    DOWN")
	for x in range(22, 568, 32):
		for y in range(52, 279, 32):
			draw_circle(Vector2(x, y), 2, LINE)
	var turn = Vector2(ORIGIN + 45 * 3, 100)
	draw_line(Vector2(ORIGIN, 100), turn, LINE, 5)
	if frame >= 45:
		draw_dashed_line(turn, Vector2(ORIGIN + 81 * 3, 100), RED, 4, 7)
		words("Guessed straight", 260, 60, RED)
		hoop(turn, 8, MINT)
	var a = Vector2(ORIGIN, 100)
	var first = maxi(0, frame - 240)
	if first>0:
		a = Vector2(ORIGIN + history[first].x, 100 + history[first].y)
	for i in range(first, frame + 1):
		var s = history[i]
		var b = Vector2(ORIGIN + s.x, 100 + s.y)
		if a != b:
			draw_line(a, b, GOLD, 5)
		a = b
	hoop(ghost.position, 24, BLUE, 5)
	bot(actor.position, GOLD, Vector2.RIGHT, 1.3)
	words("Blue ring    ·    actual", 121, 259, BLUE)
	if frame < 45:
		note("Inputs agree")
	elif frame < 80:
		note("Turn on tick 45 still in transit", RED)
	elif replayed:
		note("Restored 44    ·    replayed 45–80", MINT)
	else:
		note("Turn arrived    ·    old guess kept", RED)


func draw_packet():
	strip("Local simulation", "Receiver matches" if baseline == replica else "Mismatch")
	ink_rect(20, 50, 536, 86, SLATE)
	draw_dashed_line(Vector2(26, 95), Vector2(547, 95), LINE, 3, 9)
	bot(Vector2(replica[0], replica[1] + 13), GOLD, Vector2.RIGHT, 1.25)
	var names = ["X", "Y", "HP", "Keys", "Ammo", "Team", "Fuel", "Gems"]
	for i in replica.size():
		var x = 57 + i * 66
		var c = GOLD if i in changed else MUTED
		ink_rect(x - 31, 149, 61, 64, SLATE if not i in changed else Color("604634"))
		words(names[i], x, 164, c, 16)
		words(str(replica[i]), x, 193, PAPER, 21)
		if i in changed or not enabled:
			ink_rect(x - 31, 209, 61, 4, MINT)
	words("Latest update    %d bytes" % payload, 288, 249, MINT, 22)
	note("Total    %d bytes including 32 at start" % total)
