extends RefCounted
## Independent integer simulations. Peer inputs arrive only through maze_wire.
const Wire = preload("res://maze_wire.gd")
const Kind = Wire.Kind
var outbound = Wire.new()
var turn_state = Vector3i.ZERO
var history = {-1: Vector3i.ZERO}
var inputs = {}
var predicted_ticks = {}
var wrong_path = []
var restored = -1
var corrected_at = -1
var replayed = 0

var own = {}
var remote = {}
var acknowledged = {}
var tick = 0
var position = Vector2i.ZERO
var waited = 0


func drive(previous: Vector3i, cmd: Vector2i) -> Vector3i:
	# A turn is a one-tick impulse. Its effect on heading persists.
	previous.z = clampi(previous.z + cmd.y, 0, 1)
	previous.x = clampi(previous.x + cmd.x * 3, 0, 466)
	previous.y = clampi(previous.y + previous.z * 2, -44, 148)
	return previous


func drive_owner(f, cmd, delay):
	turn_state = drive(turn_state, cmd)
	history[f] = turn_state
	if f > 240:
		history.erase(f - 241)
	outbound.send_numbers(f, Kind.DRIVE, [cmd.x, cmd.y], delay)


func simulate(f):
	# Repeat the previous throttle while waiting, without inventing new turns.
	if not inputs.has(f) or predicted_ticks.has(f):
		inputs[f] = Vector2i(inputs.get(f - 1, Vector2i.ZERO).x, 0)
		predicted_ticks[f] = true
	turn_state = drive(history[f - 1], inputs[f])
	history[f] = turn_state


func drive_replica(f, messages, allow_replay):
	var earliest = f
	for packet in messages:
		var t = packet.tick
		var actual = Vector2i(packet.number(), packet.number(1))
		if predicted_ticks.has(t):
			predicted_ticks.erase(t)
			if actual != inputs[t]:
				earliest = mini(earliest, t)
		inputs[t] = actual
	simulate(f)
	if earliest < f:
		corrected_at = f
		wrong_path.clear()
		for t in range(earliest - 1, f + 1):
			wrong_path.append(history[t])
		if allow_replay:
			restored = earliest - 1
			for t in range(earliest, f + 1):
				simulate(t)
				replayed += 1
	if f > 240:
		history.erase(f - 241)
		inputs.erase(f - 241)
		predicted_ticks.erase(f - 241)


func submit(f, move: Vector2i, delay):
	own[f] = move
	outbound.send_numbers(f, Kind.COMMAND, [move.x, move.y], delay)


func take_commands(f, messages):
	for msg in messages:
		if msg.kind == Kind.COMMAND:
			remote[msg.tick] = Vector2i(msg.number(), msg.number(1))
			outbound.send_numbers(f, Kind.ACK, [msg.tick])
		elif msg.kind == Kind.ACK and msg.number() >= tick:
			acknowledged[msg.number()] = true


func integrate(require_ack):
	# Each machine has both local and remote input logs. A delivery receipt
	# tells it the other side has this tick too, without inspecting that side.
	if not (own.has(tick) and remote.has(tick)) or (require_ack and not acknowledged.has(tick)):
		waited += 1
		return
	position += own[tick] + remote[tick]
	position.x = clampi(position.x, 0, 466)
	own.erase(tick)
	remote.erase(tick)
	acknowledged.erase(tick)
	tick += 1
