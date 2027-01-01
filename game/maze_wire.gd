extends RefCounted
## A single direction of a local datagram link. Delivery dates are metadata.
## Only bytes cross the link. Every message has a type and a 32-bit source tick.
enum Kind { REQUEST, STATUS, INPUT, POSITION, DOOR, SHOT, VERDICT, DRIVE, COMMAND, ACK, FULL, DELTA }
const HEADER = 5
var due = {}
var sent = {}
var delivered = {}
var data_bytes = 0


class Message:
	var kind: int
	var tick: int
	var body: PackedByteArray

	func _init(bytes: PackedByteArray):
		kind = bytes[0]
		tick = bytes.decode_u32(1)
		body = bytes.slice(HEADER)

	func number(field = 0) -> int:
		return body.decode_s32(field * 4)


func send(tick: int, kind: Kind, body: PackedByteArray, delay = 0):
	var bytes = PackedByteArray()
	bytes.resize(HEADER)
	bytes[0] = kind
	bytes.encode_u32(1, tick)
	bytes.append_array(body)
	var delivery = tick + delay
	if not due.has(delivery):
		due[delivery] = []
	due[delivery].append(bytes)
	sent[kind] = sent.get(kind, 0) + 1
	data_bytes += body.size()


func send_numbers(tick: int, kind: Kind, fields: Array, delay = 0):
	var body = PackedByteArray()
	body.resize(fields.size() * 4)
	for i in fields.size():
		body.encode_s32(4 * i, fields[i])
	send(tick, kind, body, delay)


func receive(tick: int) -> Array:
	var messages = []
	for bytes in due.get(tick, []):
		var msg = Message.new(bytes)
		delivered[msg.kind] = delivered.get(msg.kind, 0) + 1
		messages.append(msg)
	due.erase(tick)
	return messages
