extends "res://maze_art.gd"
## Independent game endpoints on serialized, in-process links. Positions cross
## the wire as signed hundredths of a pixel. A replay tick is 1/60 second.
const Wire = preload("res://maze_wire.gd")
const Peer = preload("res://maze_peer.gd")
const Kind = Wire.Kind
const DELAY = 14
const ORIGIN = 54.
const PLAYER = 106
const REMOTE = 222
const BARRIER = 248.
const SPEED = 2.74
const SAMPLE_TICKS = 10


class Host:
	var x = ORIGIN
	var axis = 0
	var steps = 0
	var open_tick = -1
	var positions = {}
	var ack = -1
	var fields = PackedInt32Array()


class Client:
	var x = ORIGIN
	var latest = ORIGIN
	var ack = -1
	var ceiling = 522.
	var pending = []
	var door_tick = -1
	var samples = []
	var fields = PackedInt32Array()


var host = Host.new()
var view = Client.new()
var uplink = Wire.new()
var downlink = Wire.new()
var driver = Peer.new()
var partner = Peer.new()

# Keep the public scene readings tied to the actual endpoint states.
var server:
	get: return host.x
var server_steps:
	get: return host.steps
var local_open:
	get: return host.open_tick >= 0
var remote_open:
	get: return view.door_tick >= 0
var received:
	get: return view.samples
var peers:
	get: return [driver.position, partner.position]
var ticks:
	get: return [driver.tick, partner.tick]
var baseline:
	get: return host.fields
var replica:
	get: return view.fields
var total:
	get: return downlink.data_bytes

var request = 0.
var requested_from = 0.
var approved = false
var sample_clock = 0
var landed = false
var fire_x = 0.
var fired = -1
var arrival = -1
var checked = 0.
var checked_tick = -1
var replayed = 0
var payload = 0
var changed = []
var observed = {}


func advance(x, delta):
	return clampf(x + delta, ORIGIN, 522.)


func simulate_net(keys, manual):
	var f = frame
	var axis = keys.x if manual else 1
	if f == 0:
		actor.position = Vector2(ORIGIN, PLAYER)
		ghost.position = Vector2(ORIGIN, REMOTE)
	match id:
		424:
			position_request(f, axis if manual or f <= 45 else 0)
		425:
			fixed_step(f, axis)
		426:
			door_step(f, axis)
		427, 428:
			if not manual:
				if id == 427 and f < 20:
					axis = 0
				if id == 428 and f >= 82 and f < 113:
					axis = -1
			move_step(f, axis)
		429, 430:
			# Pause the playback clock on the error, without stepping either endpoint.
			if id == 430 and not manual:
				if f > 85 and f <= 105:
					return
				if f > 105:
					f -= 20
				if f > 64:
					axis = 0
			sample_step(f, axis)
		431:
			shot_step(f, axis)
		432:
			var turn = keys.z if manual else (1 if f == 45 else (-1 if f == 102 else 0))
			rollback_step(f, Vector2i(axis, turn))
		433:
			command_step(f, axis)
		434:
			if f:
				host.x = advance(host.x, 2.95 * axis)
			if f % SAMPLE_TICKS == 0:
				state_step(f)
	if f in [20, 34, 60, 75, 80, 85, 90]:
		observed[f] = {"player": actor.position, "remote": ghost.position, "authority": server}


func position_request(f, axis):
	var proposed = advance(view.x, 2.9 * axis)
	if f == 45:
		requested_from = view.x
		request = advance(view.x, 226.)
		proposed = request
	uplink.send_numbers(f, Kind.REQUEST, [roundi(100. * proposed)])
	for msg in uplink.receive(f):
		var x = msg.number() / 100.
		var allowed = not enabled or absf(x - host.x) <= 3.
		if allowed:
			host.x = x
		downlink.send_numbers(f, Kind.STATUS, [roundi(host.x * 100.), int(allowed)])
	for reply in downlink.receive(f):
		view.x = reply.number() / 100.
		if reply.tick == 45:
			approved = bool(reply.number(1))
	actor.position.x = view.x


func fixed_step(f, axis):
	# One input stream and one publication interval. Physics runs on its own clock.
	uplink.send_numbers(f, Kind.INPUT, [axis])
	for msg in uplink.receive(f):
		host.axis = msg.number()
	var dt = 3 if enabled else 15
	if f > 0 and f % dt == 0:
		host.x = advance(host.x, SPEED * host.axis * dt)
		host.steps += 1
	if f % 3 == 0:
		downlink.send_numbers(f, Kind.POSITION, [roundi(host.x * 100.)])
	for reply in downlink.receive(f):
		view.latest = reply.number() / 100.
	if f:
		view.x = advance(view.x, SPEED * axis)
	actor.position.x = view.x
	ghost.position.x = view.latest


func door_step(f, axis):
	# The lower world starts with its own closed gate and no access to the switch.
	host.x = advance(host.x, 3. * axis)
	if not local_open and host.x >= 204.:
		host.open_tick = f
		if enabled:
			downlink.send_numbers(f, Kind.DOOR, [1], DELAY)
	for msg in downlink.receive(f):
		if msg.kind == Kind.DOOR:
			view.door_tick = f if msg.number() else -1
	actor.position.x = host.x


func move_step(f, axis):
	var speed = 2.84 if id == 427 else 3.1
	var predictive = id == 428 or enabled
	view.pending.append(Vector2i(f, axis))
	uplink.send_numbers(f, Kind.INPUT, [axis])
	if predictive:
		view.x = minf(view.ceiling, advance(view.x, axis * speed))
	for msg in uplink.receive(f):
		if msg.tick <= host.ack:
			continue
		host.ack = msg.tick
		var next = advance(host.x, msg.number() * speed)
		var blocked = id == 428 and next >= BARRIER
		host.x = BARRIER if blocked else next
		# Report a newly discovered collision plane with the confirmed position.
		downlink.send_numbers(f, Kind.POSITION, [host.ack, roundi(host.x * 100.), int(blocked)], DELAY)
	for reply in downlink.receive(f):
		var ack = reply.number()
		if ack <= view.ack:
			continue
		view.ack = ack
		view.latest = reply.number(1) / 100.
		while view.pending and view.pending.front().x <= view.ack:
			view.pending.pop_front()
		if not predictive:
			view.x = view.latest
		elif id == 428 and enabled:
			if reply.number(2):
				view.ceiling = view.latest
			view.x = view.latest
			replayed = 0
			for cmd in view.pending:
				view.x = minf(view.ceiling, advance(view.x, cmd.y * speed))
				replayed += 1
	ghost.position.x = view.latest
	actor.position.x = view.x


func sample_step(f, axis):
	sample_clock = f
	var interval = 20 if id == 429 else 30
	if f:
		host.x = advance(host.x, axis * (2.75 if id == 429 else 4.3))
	if f % interval == 0:
		downlink.send_numbers(f, Kind.POSITION, [roundi(host.x * 100.)])
	for msg in downlink.receive(f):
		if msg.tick > view.ack:
			view.ack = msg.tick
			received.append([msg.tick, msg.number() / 100.])
			if received.size() > 12:
				received.pop_front()
	var last = received.back()
	view.x = last[1]
	if enabled and received.size() >= 2:
		var old = received[-2]
		var duration = last[0] - old[0]
		var age = f - last[0]
		if id == 429:
			# The playhead is one packet behind the server clock.
			view.x = lerpf(old[1], last[1], clampf(float(age) / duration, 0., 1.))
		else:
			var velocity_x = (last[1] - old[1]) / duration
			view.x = advance(last[1], velocity_x * age)
	actor.position.x = host.x
	ghost.position.x = view.x


func shot_step(f, axis):
	if arrival >= 0:
		return
	host.x = advance(host.x, 5.3 * axis)
	host.positions[f] = host.x
	downlink.send_numbers(f, Kind.POSITION, [roundi(host.x * 100.)])
	for msg in downlink.receive(f):
		view.latest = msg.number() / 100.
		view.ack = msg.tick
	if f == 60:
		fired = f
		fire_x = view.latest
		uplink.send_numbers(f, Kind.SHOT, [view.ack, roundi(fire_x * 100.)], DELAY)
	for shot in uplink.receive(f):
		var when = shot.number() if enabled else f
		if not host.positions.has(when):
			continue
		var position_x = host.positions[when]
		var hit = absf(shot.number(1) / 100. - position_x) < 16.
		downlink.send_numbers(f, Kind.VERDICT, [when, roundi(position_x * 100.), int(hit)])
	for result in downlink.receive(f):
		arrival = result.tick
		checked_tick = result.number()
		checked = result.number(1) / 100.
		landed = bool(result.number(2))


func rollback_step(f, cmd):
	# Only the transport knows about the delayed packet. Correction is driven
	# by differences between predicted and decoded commands, at any input tick.
	driver.drive_owner(f, cmd, 35 if f == 45 else 0)
	partner.drive_replica(f, driver.outbound.receive(f), enabled)
	replayed = partner.replayed
	actor.position = driving_point(partner.turn_state)
	ghost.position = driving_point(driver.turn_state)


func driving_point(state):
	return Vector2(ORIGIN + state.x, 100 + state.y)


func command_step(f, axis):
	# Two independent command sources. Each endpoint takes one simulation
	# step at most, after exchanging both the inputs and delivery receipts.
	driver.submit(f, Vector2i(axis * 3, 0), 35 if f == 40 else 0)
	partner.submit(f, Vector2i(0, 1 if f < 60 else -1), 0)
	for phase in 2:
		var at_owner = partner.outbound.receive(f)
		var at_partner = driver.outbound.receive(f)
		driver.take_commands(f, at_owner)
		partner.take_commands(f, at_partner)
	driver.integrate(enabled)
	partner.integrate(enabled)
	actor.position.x = ORIGIN + driver.position.x
	ghost.position.x = ORIGIN + partner.position.x


func state_step(f):
	var state = PackedInt32Array([roundi(host.x), 80 + roundi(18 * sin(f * .078)), 4, 2, 12, 1, 100, 0])
	var full = not enabled or host.fields.is_empty() or host.ack != f - SAMPLE_TICKS
	var bytes = PackedByteArray()
	changed.clear()
	for i in state.size():
		var dirty = host.fields.is_empty() or host.fields[i] != state[i]
		if dirty:
			changed.append(i)
		if full or dirty:
			if not full:
				bytes.append(i)
			bytes.resize(bytes.size() + 4)
			bytes.encode_s32(bytes.size() - 4, state[i])
	host.fields = state
	downlink.send(f, Kind.FULL if full else Kind.DELTA, bytes)
	for msg in downlink.receive(f):
		payload = msg.body.size()
		if msg.kind == Kind.FULL:
			view.fields.resize(8)
			for i in view.fields.size():
				view.fields[i] = msg.number(i)
		elif msg.kind == Kind.DELTA and view.ack == msg.tick - SAMPLE_TICKS:
			for i in range(0, payload, 5):
				view.fields[msg.body[i]] = msg.body.decode_s32(i + 1)
		else:
			continue
		view.ack = msg.tick
		uplink.send_numbers(f, Kind.ACK, [msg.tick])
	for ack in uplink.receive(f):
		host.ack = ack.number()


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
	var title = "Local packets"
	if id == 424:
		strip("Local server", "Limit   3 px per tick" if enabled else "No distance check")
		track(164, "Server position", BLUE)
		if f >= 45:
			var start = requested_from
			draw_dashed_line(Vector2(start, 164), Vector2(request, 164), GOLD, 4, 9)
			hoop(Vector2(start, 164), 13, MUTED)
			hoop(Vector2(request, 164), 26, GOLD, 4)
			arrow(Vector2(request, 72), Vector2(request, 132), GOLD, 3, 12)
			words("Requested", request, 58, GOLD)
			words("%d px jump" % roundi(request - start), (request + start) / 2., 235, GOLD, 20)
		bot(Vector2(server, 164), BLUE, Vector2.RIGHT, 1.55)
		if f < 45:
			note("Walking")
		else:
			note("Tick 45    ·    ACCEPTED" if approved else "Tick 45    ·    REJECTED", MINT if approved else RED)
	elif id == 425:
		strip("Local link    ·    %d updates" % downlink.delivered[Kind.POSITION], "20 sends per second")
		tracks("Continuous input", "Latest server position")
		pair()
		note("%d simulation %s    ·    %d per second" % [server_steps, "step" if server_steps == 1 else "steps", 20 if enabled else 4])
	elif id == 426:
		strip("Local link", "Door update received" if remote_open else "Waiting for door update")
		tracks("Player", "Observer")
		for y in [PLAYER, REMOTE]:
			var opened = local_open if y == PLAYER else remote_open
			ink_rect(186, y + 12, 36, 9, MINT if opened else GOLD)
			gate(y, opened)
		if local_open and enabled and not remote_open:
			arrow(Vector2(123, 143), Vector2(123, 190), MINT)
			var travel = (f - host.open_tick) / float(DELAY)
			diamond(Vector2(123, lerpf(144, 188, travel)), 8, GOLD)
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
		draw_pending()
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
		draw_pending()
		note("%d newer inputs replayed" % replayed if enabled else "Local moves only", MINT if enabled else GOLD)
	elif id in [429, 430]:
		strip("Local link    ·    %d samples" % received.size(), "Sample every %d ticks" % (20 if id == 429 else 30))
		tracks("Actual position", "Remote view")
		pair()
		for s in received:
			draw_circle(Vector2(s[1], REMOTE + 28), 5, INK)
			draw_circle(Vector2(s[1], REMOTE + 28), 4, MINT)
		var latest = received.back()[1]
		draw_dashed_line(Vector2(latest, PLAYER + 31), Vector2(latest, 158), MINT, 2, 6)
		draw_dashed_line(Vector2(latest, 186), Vector2(latest, REMOTE - 29), MINT, 2, 6)
		var x = ghost.position.x
		if absf(latest - x) > 3:
			draw_line(Vector2(latest, 267), Vector2(x, 267), MINT if id == 429 else GOLD, 3)
			draw_line(Vector2(latest, 259), Vector2(latest, 275), MINT, 3)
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
		strip("Local peers", "Same state" if peers[0] == peers[1] else "States differ", MINT if peers[0] == peers[1] else RED)
		tracks("Peer 1    ·    tick %d" % ticks[0], "Peer 2    ·    tick %d" % ticks[1])
		pair()
		if partner.waited == 0:
			note("Commands arriving in order")
		elif partner.own.has(partner.tick) and not partner.remote.has(partner.tick):
			draw_pause(ghost.position)
			if driver.waited:
				draw_pause(actor.position)
			note("Peer 2 missing command %d" % partner.tick, RED)
		else:
			note("Command arrived    ·    %d ticks waited" % partner.waited, MINT)
	elif id == 434:
		draw_packet()


func draw_pending():
	words("Pending", 91, 272, MUTED, 16)
	for i in view.pending.size():
		var x = 157 + 20 * i
		var axis = view.pending[i].y
		if axis:
			arrow(Vector2(x - 7 * axis, 272), Vector2(x + 7 * axis, 272), GOLD if axis > 0 else MINT, 2, 7)
		else:
			draw_circle(Vector2(x, 272), 3, LINE)
	words("Newest", 482, 272, MUTED, 16)


func draw_pause(p):
	for offset in [30, 41]:
		ink_rect(p.x + offset, p.y - 12, 6, 24, RED)


func draw_shot():
	strip("Local server", "%d ticks in transit" % DELAY)
	track(123, "Moving target", BLUE)
	var x = view.latest if fired < 0 else fire_x
	draw_dashed_line(Vector2(x, 242), Vector2(x, 124), GOLD, 3, 6)
	bot(Vector2(x, 248), GOLD, Vector2.UP, 1.4)
	if fired >= 0:
		hoop(Vector2(fire_x, 123), 22, GOLD)
		var progress = clampf(float(frame - fired) / DELAY, 0., 1.)
		diamond(Vector2(fire_x, lerpf(222, 123, progress)), 8, GOLD)
		words("Shot %d" % fired, fire_x - 48, 189, GOLD)
	if arrival >= 0:
		var at = host.positions[arrival]
		draw_rect(Rect2(at - 24, 99, 48, 48), RED, false, 3)
		words("Arrival %d" % arrival, at + 33, 188, RED)
		arrow(Vector2(checked, 52), Vector2(checked, 93), MINT, 4, 12)
		note("Checked tick %d    ·    %s" % [checked_tick, "HIT" if landed else "MISS"], MINT if landed else RED)
	else:
		note("Tracking" if fired < 0 else "Shot in transit")
	bot(Vector2(server, 123), BLUE, Vector2.RIGHT, 1.32)


func draw_rollback():
	strip("Local peers", "Actual turn    DOWN" if driver.turn_state.z else "Heading right")
	for x in range(22, 568, 32):
		for y in range(52, 279, 32):
			draw_circle(Vector2(x, y), 2, LINE)
	var first = maxi(0, frame - 239)
	for peer in [driver, partner]:
		var trace = PackedVector2Array()
		for i in range(first - 1, frame + 1):
			trace.append(driving_point(peer.history[i]))
		draw_polyline(trace, BLUE if peer == driver else GOLD, 9 if peer == driver else 4, true)
	var late = not partner.predicted_ticks.is_empty()
	if late or partner.wrong_path:
		var start = partner.predicted_ticks.keys()[0] - 1 if late else -1
		var turn = driving_point(partner.history[start] if late else partner.wrong_path[0])
		var end = actor.position if late else driving_point(partner.wrong_path.back())
		if turn != end:
			draw_dashed_line(turn, end, RED, 4, 7)
		words("Guessed straight", 260, 60, RED)
		hoop(turn, 8, MINT)
	hoop(ghost.position, 24, BLUE, 5)
	bot(actor.position, GOLD, Vector2.RIGHT, 1.3)
	words("Blue ring    ·    actual", 121, 259, BLUE)
	if late:
		note("Turn on tick %d still in transit" % partner.predicted_ticks.keys()[0], RED)
	elif replayed:
		note("Restored %d    ·    replayed %d–%d" % [partner.restored, partner.restored + 1, partner.corrected_at], MINT)
	elif partner.corrected_at >= 0:
		note("Turn arrived    ·    old guess kept", RED)
	else:
		note("Inputs agree")


func draw_packet():
	strip("Local link    ·    %d updates" % uplink.delivered.get(Kind.ACK, 0), "Receiver matches" if baseline == replica else "Mismatch")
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
	words("Latest payload    %d bytes" % payload, 288, 249, MINT, 22)
	note("Total    %d bytes including 32 at start" % total)


# Validate the state read by the drawing code, before any live input changes it.
# Counts here concern the datagrams actually decoded, including tick zero.
func verify_network() -> bool:
	var samples = downlink.delivered.get(Kind.POSITION, 0)
	match id:
		424:
			var expected = requested_from if enabled else request
			return (
				uplink.delivered.get(Kind.REQUEST, 0) == frame + 1
				and downlink.delivered.get(Kind.STATUS, 0) == frame + 1
				and is_equal_approx(request - requested_from, 226.)
				and approved != enabled and server == expected and view.x == server
			)
		425:
			return (
				samples == frame / 3 + 1 and host.steps == frame / (3 if enabled else 15)
				and is_equal_approx(ghost.position.x, ORIGIN + frame * SPEED)
				and is_equal_approx(actor.position.x, ghost.position.x)
			)
		426:
			return (
				local_open and downlink.delivered.get(Kind.DOOR, 0) == int(enabled)
				and view.door_tick == (host.open_tick + DELAY if enabled else -1)
			)
		427:
			return (
				view.ack == frame - DELAY and view.pending.size() == DELAY
				and observed[20].remote.x == ORIGIN and (observed[20].player.x > ORIGIN) == enabled
				and observed[34].remote.x > ORIGIN
				and is_equal_approx(actor.position.x - ghost.position.x, 2.84 * DELAY if enabled else 0.)
			)
		428:
			return (
				observed[75].player.x > BARRIER and observed[75].authority == BARRIER
				and (observed[90].player.x < BARRIER) == enabled
				and (is_equal_approx(observed[90].player.x, observed[90].authority) == enabled)
				and replayed == (DELAY if enabled else 0)
				and view.pending.front().x == view.ack + 1 and view.pending.back().x == frame
			)
		429:
			if samples < 2 or samples != frame / 20 + 1:
				return false
			var newest = received[-1]
			var older = received[-2]
			var blend = float(frame - newest[0]) / (newest[0] - older[0])
			var expected = lerpf(older[1], newest[1], blend) if enabled else newest[1]
			return (
				newest[0] - older[0] == 20 and is_equal_approx(ghost.position.x, expected)
				and (ghost.position.x < newest[1]) == enabled
			)
		430:
			return (
				samples == sample_clock / 30 + 1
				and (observed[85].remote.x > observed[85].authority) == enabled
				and is_equal_approx(ghost.position.x, server)
			)
		431:
			return (
				uplink.delivered.get(Kind.SHOT, 0) == 1 and downlink.delivered.get(Kind.VERDICT, 0) == 1
				and arrival - fired == DELAY and checked_tick == (fired if enabled else arrival)
				and is_equal_approx(checked, host.positions[checked_tick]) and landed == enabled
			)
		432:
			return (
				driver.outbound.delivered.get(Kind.DRIVE, 0) == frame + 1
				and partner.predicted_ticks.is_empty() and partner.wrong_path.size() == 37
				and observed[75].player != observed[75].remote
				and (observed[80].player == observed[80].remote) == enabled
				and partner.restored == (44 if enabled else -1) and replayed == (36 if enabled else 0)
				and (driver.history == partner.history) == enabled
			)
		433:
			return (
				driver.outbound.delivered.get(Kind.COMMAND, 0) == frame + 1
				and partner.outbound.delivered.get(Kind.ACK, 0) == frame + 1
				and partner.waited == 35 and driver.waited == (35 if enabled else 0)
				and partner.tick == frame + 1 - partner.waited
				and (driver.position == partner.position) == enabled
			)
		434:
			var updates = frame / SAMPLE_TICKS
			return (
				baseline.size() == 8 and baseline == replica and host.ack == view.ack
				and uplink.delivered.get(Kind.ACK, 0) == updates + 1
				and downlink.delivered.get(Kind.DELTA, 0) == (updates if enabled else 0)
				and total == 32 + updates * (10 if enabled else 32)
			)
	return false
