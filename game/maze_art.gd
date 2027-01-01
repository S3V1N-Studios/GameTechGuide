extends Node2D
## Overhead sprites and common drawing primitives for the navigation and network levels.
const INK = Color("0a192b")
const BASE = Color("122539")
const SLATE = Color("234259")
const LINE = Color("40617a")
const PAPER = Color("f3f8ff")
const MUTED = Color("bad2e1")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const BLUE = Color("60c3ff")
const RED = Color("ff7474")
var id: int
var enabled: bool
var frame: int
var actor = Node2D.new()
var ghost = Node2D.new()
var score = 0


func ink_rect(x, y, w, h, color):
	draw_rect(Rect2(x, y, w, h), color)


func words(s, x, y, color = PAPER, size = 18, width = 550):
	var font = ThemeDB.fallback_font
	var w = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if w > width:
		size = floori(size * width / w)
		w = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at = Vector2(round(x - w * .5), round(y + size * .35))
	draw_string_outline(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, INK)
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func strip(left, right, tint = MINT):
	ink_rect(0, 0, 576, 36, INK)
	ink_rect(0, 34, 576, 2, SLATE)
	words(left, 140, 16, MUTED, 17, 268)
	words(right, 422, 16, tint, 18, 289)


func note(s, tint = PAPER):
	ink_rect(0, 285, 576, 39, INK)
	ink_rect(0, 285, 576, 2, LINE)
	words(s, 288, 303, tint, 20)


func arrow(a, b, c, w = 3., head = 8.):
	var d = (b - a).normalized()
	var n = d.orthogonal() * head * .66
	draw_line(a, b - d * head * .65, c, w, true)
	draw_colored_polygon(PackedVector2Array([b, b - head * d + n, b - head * d - n]), c)


func hoop(p, r, c, w = 3.):
	draw_arc(p, r, 0, TAU, 40, c, w, true)


func prize(p, taken = false):
	hoop(p, 13, INK, 9)
	hoop(p, 13, MINT if taken else GOLD, 5)
	draw_arc(p, 13, PI * 1.1, PI * 1.55, 10, PAPER, 3, true)


func diamond(p, r, c):
	draw_colored_polygon(PackedVector2Array([
		p + Vector2.UP * r, p + Vector2.RIGHT * r, p + Vector2.DOWN * r, p + Vector2.LEFT * r
	]), c)


func block(p, s, c = LINE):
	var a = p - Vector2.ONE * (s / 2.)
	ink_rect(a.x, a.y, s, s, INK)
	ink_rect(a.x + 1, a.y + 1, s - 2, s - 2, c.darkened(.45))
	ink_rect(a.x + 1, a.y + 1, s - 2, s - 7, c)
	ink_rect(a.x + 1, a.y + 1, s - 2, 3, c.lightened(.36))
	ink_rect(a.x + 5, a.y + 7, 3, 3, c.darkened(.4))
	ink_rect(a.x + s - 8, a.y + s - 13, 3, 3, c.darkened(.4))


func bot(p, color, face = Vector2.RIGHT, scale_factor = 1.):
	draw_circle(p + Vector2(0, 5) * scale_factor, 14 * scale_factor, Color(INK, .7))
	var flip = -1 if face.x < 0 else 1
	draw_set_transform(p, 0, Vector2(flip, 1) * scale_factor)
	var step = sin(frame * .32) * 2. if face.length() > .01 else 0.
	for d in [-1, 1]:
		ink_rect(d * 6 - 4 + step * d, 6, 8, 8, INK)
	ink_rect(-15, -6, 8, 14, color.darkened(.43))
	draw_circle(Vector2.ZERO, 13, INK)
	draw_circle(Vector2(0, -1), 11, color)
	ink_rect(-8, 5, 15, 4, color.darkened(.22))
	ink_rect(-6, -6, 17, 9, INK)
	ink_rect(-3, -4, 3, 5, PAPER)
	ink_rect(5, -4, 3, 5, PAPER)
	ink_rect(-6, -11, 8, 2, PAPER)
	draw_set_transform(Vector2.ZERO)
