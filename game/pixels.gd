extends Node2D
## A second, 2D platformer. Original sprite patterns are decoded to textures at startup.
const HERO = [
	"....kkkkkk......",
	"...kgyyyygk.....",
	"..kgyyyygygk....",
	"..kyykkkkkkk....",
	".kgggkkwkkwkk...",
	".kkkkkkkkkkkk...",
	"...kggkkkkk.....",
	".ttkttttttk.....",
	"tt.krrrrrrk.....",
	"..kgrryyrrgk....",
	"..kkrrrrrrkk....",
	"...kggggggk.....",
	"...kkkkkkkk.....",
	"....knk.knk.....",
	"...kkkk.kkkk....",
	"................"
]
const GEM = ["..kkk..", ".kyyyk.", "kywwwyk", "ktgygtk", ".ktttk.", "..kkk.."]
const PALETTE = {
	"k": "172337", "g": "ee8923", "y": "ffdf62", "w": "fffdeb", "n": "2c546e", "t": "28dbbd", "r": "da3946"
}
var id
var enabled
var courier
var layer
var mountains = []
var coins = []
var keys_down = false
var hud
var prompt
var caption
var panel
var icon
var points = 0
var pos = Vector2(56, 201)
var vy = 0.
var camera_x = 0.
var aiming
var action = false
var spr_a
var spr_b
var ground = 251.


func rect(parent, p, s, c):
	var r = ColorRect.new()
	r.position = p
	r.size = s
	r.color = Color(c)
	parent.add_child(r)
	return r


func label(p, text, size, color = "fff7ce"):
	var l = Label.new()
	l.text = text
	l.position = p
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(color))
	l.add_theme_color_override("font_outline_color", Color("172337"))
	l.add_theme_constant_override("outline_size", 5)
	add_child(l)
	return l


func decode(pattern, alt = false):
	var pixels = Image.create_empty(pattern[0].length(), pattern.size(), false, Image.FORMAT_RGBA8)
	for y in pattern.size():
		for x in pattern[y].length():
			var key = pattern[y][x]
			if key in PALETTE:
				var col = PALETTE[key]
				if alt:
					col = {"y": "8df7ff", "g": "398cef", "r": "9a53e6"}.get(key, col)
				pixels.set_pixel(x, y, Color(col))
	return ImageTexture.create_from_image(pixels)


func sprite(parent, texture, p, s):
	var node = Sprite2D.new()
	node.centered = false
	node.position = p
	node.texture = texture
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if (id in [256, 305] and not enabled) or (id == 257 and enabled):
		node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	node.scale = Vector2.ONE * s
	parent.add_child(node)
	return node


func build(n, side, vp):
	id = n
	enabled = side
	vp.disable_3d = true
	rect(self, Vector2.ZERO, Vector2(576, 324), "7dbadd")
	rect(self, Vector2(0, 82), Vector2(576, 190), "acdae1")
	rect(self, Vector2(414, 22), Vector2(55, 55), "ffe994")
	for j in 3:
		var terrain = Node2D.new()
		add_child(terrain)
		mountains.append(terrain)
		for i in range(-6, 56):
			var height = 60 + abs(sin(i * .68 + j * 1.731)) * 75. - j * 16.
			for w in 4:
				rect(
					terrain,
					Vector2(i * 32 + w * 8, 233 - height + w * 6),
					Vector2(8, 191),
					["75a4bf", "528699", "29646d"][j]
				)
	layer = Node2D.new()
	add_child(layer)
	for i in 50:
		var x = i * 32
		var top = 251
		if id == 303 and i % 8 in [4, 5, 6]:
			top = 228
		if id != 302 or enabled:
			rect(layer, Vector2(x, top), Vector2(32, 110), "754551")
			rect(layer, Vector2(x, top), Vector2(32, 11), "438958")
			if id != 303 or enabled:
				rect(layer, Vector2(x, top), Vector2(32, 5), "cbdf60")
				if i % 8 == 4 and id == 303:
					rect(layer, Vector2(x, top), Vector2(5, 23), "cbdf60")
				if i % 8 == 6 and id == 303:
					rect(layer, Vector2(x + 27, top), Vector2(5, 23), "cbdf60")
			for j in 3:
				rect(
					layer, Vector2(x + ((j * 11 + i * 7) % 20), top + 14 + j * 20), Vector2(10, 7), "955655"
				)
		if i % 6 == 4:
			rect(layer, Vector2(x, 164), Vector2(16, top - 164), "60374a")
			for j in 4:
				rect(
					layer,
					Vector2(x - 36 + j * 9, 149 - j * 14),
					Vector2(88 - j * 18, 20),
					["135663", "166963", "21835d", "8fba4b"][j]
				)
	spr_a = decode(HERO, enabled and id == 308)
	var alt = HERO.duplicate()
	alt[13] = "..knk....knk...."
	alt[14] = ".kkkk....kkkk..."
	spr_b = decode(alt, enabled and id == 308)
	var gem = decode(GEM)
	for i in 8:
		var coin = sprite(layer, gem, Vector2(187 + 104 * i, 203), 4)
		coins.append(coin)
		if id == 405:
			coin.modulate = Color("ff6759") if i % 2 else Color("82fb89")
			if enabled and i % 2:
				coin.rotation = .785
	courier = sprite(layer, spr_a, pos, 3.4 if id in [256, 257, 305] else 3.)
	if id == 301 and not enabled:
		courier.visible = false
		icon = rect(layer, pos, Vector2(43, 45), "d14e44")
	hud = label(Vector2(13, 9), "", 17)
	prompt = label(Vector2(198, 142), "", 18)
	caption = label(Vector2(127, 278), "", 19)
	if id in [404, 312, 396]:
		panel = rect(self, Vector2(85, 55), Vector2(402, 150), "192539")
		if id == 312:
			var nine = NinePatchRect.new()
			var tile = decode(["kyyyyyk", "ygggggy", "ygkkkgy", "ygkkkgy", "ygkkkgy", "ygggggy", "kyyyyyk"])
			nine.texture = tile
			nine.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			nine.scale = Vector2.ONE * 4
			nine.size = Vector2(101, 37)
			if enabled:
				for e in 4:
					nine.set_patch_margin(e, 2)
			panel.add_child(nine)
		var msg = "Bring three gems back to the lighthouse before the tide comes in."
		if id == 396:
			msg = "Jump      " + ("W" if enabled else "Space")
		var l = label(Vector2(111, 81), msg, 23 if enabled and id == 404 else 14)
		l.size = Vector2(340, 112)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if id in [400, 536]:
		aiming = label(Vector2.ZERO, "+", 30, "ffdd55")


func tick(f, keys, manual):
	var move = keys.x if manual else 1.
	var down = keys.jump if manual else (f in [26, 86])
	if id == 396:
		down = (keys.z < 0 if manual else f == 30) if enabled else (keys.jump if manual else false)
	if id == 401:
		if enabled and down and not keys_down:
			action = not action
		if not enabled:
			action = down
		move = 1. if action else 0.
		caption.text = "RUNNING" if action else "STOPPED"
	if down and not keys_down and vy == 0. and id != 401:
		vy = -7.7
	keys_down = down
	pos.x = clamp(pos.x + move * 3.35, 0., 1480.)
	ground = 228 if id == 303 and int((pos.x + 24) / 32) % 8 in [4, 5, 6] else 251
	vy += .38
	pos.y += vy
	var floor_pos = ground - 15 * courier.scale.y
	if pos.y >= floor_pos:
		pos.y = floor_pos
		vy = 0.
	var snap = id == 305 and enabled
	if snap:
		courier.scale = Vector2.ONE * 3.
	courier.position = pos.round() if snap else pos
	courier.flip_h = move < 0
	courier.texture = spr_a if int(f / 8) % 2 == 0 else spr_b
	if icon:
		icon.position = pos
	camera_x = max(0., pos.x - 169.)
	layer.position.x = -round(camera_x) if snap else -camera_x
	for j in mountains.size():
		mountains[j].position.x = -camera_x * ((.12 + j * .23) if id != 304 or enabled else 1.)
	for i in coins.size():
		var coin = coins[i]
		coin.position.y = 205 + sin(f * .07 + i) * 9.
		if coin.visible and (coin.position - pos).length() < 41. and not (id == 405 and i % 2):
			coin.visible = false
			points += 1
	hud.text = "GEMS    %02d / 08" % points
	if id == 402 and enabled and abs(pos.x - 187) < 88:
		prompt.text = "SPACE    Jump"
	elif id == 403:
		prompt.text = "A    Jump" if enabled and f > 39 else "SPACE    Jump"
	elif id == 405:
		caption.text = "Collect green. Avoid red."
	else:
		prompt.text = ""
	if id == 406 and enabled and f > 11 and f < 110:
		caption.text = "[Bell rings]  The ferry is here!"
	if id == 407 and enabled:
		prompt.text = "Ferry bell    >>>"
	if aiming:
		aiming.position = Vector2(364 + sin(f * .065) * 122., 178)
		var aim = coins[3].position + layer.position + Vector2(5, -8)
		if enabled and (id == 536 or aiming.position.distance_to(aim) < 76):
			aiming.position = aim
