extends Node2D
## Working pipeline miniatures. Time is in simulation ticks except for the
## measured spans of the route workers. CPU previews run without a GPU in tests.
const INK = Color("122539")
const DEEP = Color("091929")
const SLATE = Color("25435c")
const WHITE = Color("f4fbff")
const FOG = Color("adc8de")
const GOLD = Color("ffb83e")
const MINT = Color("39dfc6")
const CORAL = Color("ff705c")
const BLUE = Color("67b9ff")
const VIOLET = Color("c1a1ff")
const COLORS = [GOLD, MINT, CORAL, BLUE]
var id: int
var enabled: bool
var f := 0
var phase := 0.
var pos := 0.
var accent: Color
var selected := 0
var positions := PackedVector2Array()
var visible_ids := PackedInt32Array()
var arguments := PackedByteArray()
var instances := 0
var bindings := []
var passes := []
var slots := []
var textures := []
var camera_scene
var lighting := []
var depth_bits := PackedByteArray()
var distance_m := 0.
var front_pixels := 0
var layout := PackedByteArray()
var paths := []
var workers := []
var chosen := 0
var joined := 0
var memory := PackedFloat32Array()
var records := []
var entities := []
var loops := []
var device: RenderingDevice
var kernel: RID
var pipeline: RID
var storage: RID
var uniforms: RID


func build(n, side, vp):
	id = n
	enabled = side
	accent = MINT if enabled else GOLD
	vp.disable_3d = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	match id:
		142:
			if enabled and RenderingServer.get_rendering_device():
				setup_culling()
		143: arguments.resize(16)
		235: setup_costumes()
		236: schedule_passes()
		244: depth_bits.resize(4)
		245, 249: setup_feed()
		250, 251: shade_scene(enabled == (id == 251))
		253: gem_buffer()
		336: plan_routes()
		337:
			memory.resize(8 if enabled else 64)
			for i in 4:
				var start = i * 2 if enabled else [32, 0, 48, 16][i]
				records.append(start)
				memory[start] = 70 + i * 142
				memory[start + 1] = 87
		338:
			entities = [
				{"name":"Pip", "type":"Courier", "p":Vector2(56, 125), "v":Vector2(2, 0)},
				{"name":"Zip", "type":"Drone", "p":Vector2(165, 65), "v":Vector2(2.4, 0)},
				{"name":"Crate", "type":"Cargo", "p":Vector2(335, 126)}
			]


func tick(frame, keys, manual):
	f = frame
	phase = f * TAU / 120.
	pos = clampf(pos + keys.x / 120., 0., 1.) if manual else (1. - cos(phase * .5)) / 2.
	match id:
		142: cull_crowd()
		143:
			positions.clear()
			for i in 13:
				var x = -118 + i * 52 + pos * 270
				if x > 14 and x < 562:
					positions.append(Vector2(x, 88 + 36 * sin(i * .58 + phase)))
			instances = positions.size()
			if enabled:
				# Non-indexed DrawIndirect layout. Each bird has two triangles.
				arguments.encode_u32(0, 6)
				arguments.encode_u32(4, instances)
				arguments.encode_u32(8, 0)
				arguments.encode_u32(12, 0)
				instances = arguments.decode_u32(4)
		235:
			selected = mini(f / 15, 7)
			for i in 8:
				get_child(i).position.y = 99 + sin(phase * 3 + i) * 5
		244:
			distance_m = 1000. + 1.6 * pos
			project_sign()
		245, 249:
			if id == 245 or enabled or f == 0:
				camera_scene.phase = phase
				camera_scene.pos = pos
				camera_scene.queue_redraw()
		337:
			selected = mini(f / 30, 3)
			for address in records:
				memory[address] += keys.x * .45 if manual else .28
				memory[address+1] += keys.z * .45 if manual else 0.
				memory[address] = wrapf(memory[address], 15, 562)
				memory[address+1] = clampf(memory[address+1], 50., 100.)
		338: move_entities(keys.x if manual else 1)
	queue_redraw()


func _draw():
	if id < 0:
		match id:
			-245: portal_scene()
			-246: arch()
			-249: doorway()
		return
	fill(0, 0, 576, 324, INK)
	match id:
		142: crowd()
		143: flock()
		235: costumes()
		236: graph()
		237: samples()
		238: quad()
		244: signs()
		245: portal()
		249: monitor()
		250, 251: light_passes()
		253: gem()
		336: routes()
		337: cache()
		338: systems()


func fill(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), c)


func outline(x, y, w, h, c, thickness = 2):
	draw_rect(Rect2(x, y, w, h), c, false, thickness)


func say(x, y, s, size = 20, c = WHITE, width = -1.):
	var align = HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(ThemeDB.fallback_font, Vector2(x, y), s, align, width, size, c)


func line(x, y, xx, yy, c, w = 2):
	draw_line(Vector2(x, y), Vector2(xx, yy), c, w, true)


func ridge(h):
	fill(0, 0, 576, h, Color("36628c"))
	draw_circle(Vector2(490, h * .33), h * .19, Color("ffe1a1"))
	for layer in 2:
		var points = PackedVector2Array([Vector2(0, h)])
		for i in 20:
			var y = h * (.49 + .18 * layer + .13 * cos(i * 1.1 + layer * 4))
			points.append(Vector2(i * 32, y))
		points.append(Vector2(576, h))
		draw_colored_polygon(points, [Color("376080"), Color("22495e")][layer])
	fill(0, h - 12, 576, 12, DEEP)
	fill(0, h - 12, 576, 4, Color("7397a7"))


func runner(x, y, col, scale_factor = 1., swing = 0.):
	draw_set_transform(Vector2(x, y), 0, Vector2.ONE * scale_factor)
	fill(-17, -30, 11, 17, Color("885035"))
	for j in [-1, 1]:
		var toe = j * (5 + swing * 5)
		line(4 * j, -15, toe, -4, INK, 6)
		fill(toe - 4, -6, 11, 6, DEEP)
	fill(-10, -29, 21, 16, col)
	draw_circle(Vector2(0, -38), 14, col)
	fill(-2, -44, 17, 12, INK)
	fill(4, -41, 8, 5, WHITE)
	fill(-15, -46, 31, 4, WHITE)
	fill(-15, -29, 24, 5, MINT)
	draw_set_transform(Vector2.ZERO)


# 142. The capture device can run this small, ordered compaction on a compute
# queue. A readback lets the 2D inspector show the exact output in ID order.
func setup_culling():
	device = RenderingServer.create_local_rendering_device()
	if not device:
		push_error("Could not create a GPU list producer")
		return
	var shader = RDShaderSource.new()
	shader.source_compute = """
#version 450
layout(local_size_x=1) in;
layout(set=0,binding=0,std430) buffer Crowd {
	vec2 p[24];
	int count;
	int ids[24];
} crowd;
void main() {
	int j=0;
	for(int i=0;i<24;i++) {
		float x=crowd.p[i].x;
		if(x>=122.0 && x<454.0) crowd.ids[j++]=i;
	}
	crowd.count=j;
}
"""
	var spirv = device.shader_compile_spirv_from_source(shader)
	if spirv.compile_error_compute != "":
		push_error(spirv.compile_error_compute)
		return
	kernel = device.shader_create_from_spirv(spirv)
	pipeline = device.compute_pipeline_create(kernel)
	storage = device.storage_buffer_create(292)
	var buffer = RDUniform.new()
	buffer.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
	buffer.binding = 0
	buffer.add_id(storage)
	uniforms = device.uniform_set_create([buffer], kernel, 0)


func _exit_tree():
	if device:
		for rid in [uniforms, pipeline, storage, kernel]:
			if rid.is_valid():
				device.free_rid(rid)
		device.free()


func cull_crowd():
	positions.clear()
	for i in 24:
		positions.append(Vector2(fposmod(i * 72 + (i / 8) * 24 + 86 * pos, 576), 50 + (i / 8) * 48))
	if device and uniforms.is_valid():
		device.buffer_update(storage, 0, 192, positions.to_byte_array())
		var cmd = device.compute_list_begin()
		device.compute_list_bind_compute_pipeline(cmd, pipeline)
		device.compute_list_bind_uniform_set(cmd, uniforms, 0)
		device.compute_list_dispatch(cmd, 1, 1, 1)
		device.compute_list_end()
		device.submit()
		device.sync()
		var result = device.buffer_get_data(storage, 192, 100).to_int32_array()
		visible_ids = result.slice(1, 1 + result[0])
	else:
		visible_ids.clear()
		for i in positions.size():
			if positions[i].x >= 122 and positions[i].x < 454:
				visible_ids.append(i)


func crowd():
	ridge(163)
	for i in positions.size():
		var p = positions[i]
		runner(p.x, p.y, COLORS[i % 4], .79, sin(i + phase * 3))
	fill(0, 0, 122, 163, Color("091929b5"))
	fill(454, 0, 122, 163, Color("091929b5"))
	outline(122, 3, 332, 156, WHITE)
	say(16, 193, "Visible list", 21)
	for i in visible_ids.size():
		var x = 140 + i * 29
		fill(x, 171, 27, 30, SLATE)
		say(x, 193, str(visible_ids[i]), 17, WHITE, 27)
	for row in 2:
		var y = 216 + row * 49
		say(20, y + 26, ["CPU", "GPU"][row], 20, FOG)
		line(82, y + 18, 554, y + 18, SLATE, 4)
	for i in 3:
		var y = 216 + [0, int(enabled), 1][i] * 49
		var x = 82 + i * 161
		fill(x, y, 151, 36, accent if i == 1 else SLATE)
		say(x, y + 25, ["Move", "Build list", "Draw"][i], 20, INK if i == 1 else WHITE, 151)


func flock():
	ridge(177)
	for i in instances:
		var p = positions[i]
		var h = 18 * cos(phase * 4 + i)
		for j in [-1, 1]:
			draw_colored_polygon(PackedVector2Array([p + Vector2(-5, 8), p + Vector2(6, 3),
				p + Vector2(j * 22, -h)]), GOLD if j < 0 else WHITE)
	say(0, 211, "Read argument buffer" if enabled else "CPU draw arguments", 23, accent, 576)
	var names = ["Vertices", "Birds", "First vertex", "First bird"]
	for i in 4:
		var x = 16 + 137 * i
		var value = arguments.decode_u32(4 * i) if enabled else [6, instances, 0, 0][i]
		fill(x, 229, 136, 78, SLATE if i != 1 else accent)
		say(x, 254, names[i], 17, INK if i == 1 else FOG, 136)
		say(x, 293, str(value), 32, INK if i == 1 else WHITE, 136)
		if enabled:
			outline(x, 229, 136, 78, MINT, 2)


# 235. A texture array demonstrates shader indexing with real texels. Count
# resource selections in our draw stream, independent of backend batching.
func setup_costumes():
	var images: Array[Image] = []
	for i in 4:
		var img = Image.create_empty(24, 30, false, Image.FORMAT_RGBA8)
		img.fill(COLORS[i])
		for y in 30:
			for x in 24:
				var hit = [y % 10 < 4, (x + y) % 11 < 4, (x / 6 + y / 6) % 2 == 0, x % 10 < 4]
				if hit[i]:
					img.set_pixel(x, y, COLORS[i].darkened(.4))
		images.append(img)
		textures.append(ImageTexture.create_from_image(img))
	var common = ShaderMaterial.new()
	if enabled:
		var atlas = Texture2DArray.new()
		atlas.create_from_images(images)
		common.shader = Shader.new()
		common.shader.code = """
shader_type canvas_item;
uniform sampler2DArray fabrics : filter_nearest;
varying flat float layer;
void vertex() { layer = round(COLOR.r * 3.0); }
void fragment() { COLOR = texture(fabrics,vec3(UV,layer)); }
"""
		common.set_shader_parameter("fabrics", atlas)
	var bound = -1
	for i in 8:
		var idx = [0, 1, 3, 2, 1, 0, 2, 3][i]
		var resource = 0 if enabled else idx
		if resource != bound:
			bindings.append(i)
			bound = resource
		var coat = Sprite2D.new()
		coat.position = Vector2(43 + 70 * i, 99)
		coat.scale = Vector2(1.45, 1.1)
		coat.texture = textures[resource]
		if enabled:
			coat.material = common
			coat.self_modulate = Color(idx / 3., 1, 1)
		add_child(coat)


func costumes():
	ridge(161)
	for i in 8:
		var x = 43 + i * 70
		var y = get_child(i).position.y
		var idx = [0, 1, 3, 2, 1, 0, 2, 3][i]
		runner(x, y + 38, COLORS[idx], 1.72, sin(phase * 3 + i))
		if i == selected:
			outline(x - 30, 28, 60, 119, WHITE, 3)
		draw_texture_rect(textures[idx], Rect2(x-24, 179, 48, 43), false)
		if enabled:
			fill(x-12, 186, 24, 28, INK)
			say(x-12, 207, str(idx), 20, WHITE, 24)
		if i in bindings:
			line(x, 230, x, 242, accent, 4)
			draw_circle(Vector2(x, 245), 6, accent)
		if i == selected:
			outline(x-26, 177, 52, 47, WHITE, 3)
	line(43, 245, 533, 245, accent, 2)
	say(16, 291, "%d bind%s" % [bindings.size(), "" if enabled else "s"], 25, accent)
	say(218, 291, "8 draws", 25)
	if enabled:
		for i in 4:
			draw_texture_rect(textures[i], Rect2(382 + i * 42, 258, 37, 42), false)


# 236. Construct a schedule from dependencies, then execute serially on the
# CPU. The clouds pass reads and overwrites only its own sky pixel.
func schedule_passes():
	var ends = []
	for i in 3:
		var deps = [[], [], [0]][i] if enabled else [[], [0], [1, 0]][i]
		var start = 0
		for dep in deps:
			start = maxi(start, ends[dep])
		ends.append(start + 1)
		passes.append(start)
		var reuse = enabled and i == 2
		var img = slots[0] if reuse else Image.create_empty(192, 38, false, Image.FORMAT_RGBA8)
		slots.append(img)
		for x in 192:
			for y in 38:
				if i == 0:
					img.set_pixel(x, y, Color("466dbb").lerp(Color("ffb27e"), y / 36.))
				elif i == 1:
					if y > 24 + cos(x * .09) * 6 + sin(x * .18) * 2:
						img.set_pixel(x, y, Color("183e56"))
				else:
					var color = slots[0].get_pixel(x, y)
					if Vector2(x, y).distance_to(Vector2(142, 16)) < 9:
						color = Color("ffedaf")
					if abs(y - 6 - 2 * sin(x * .12)) < 2 + 2 * cos(x * .14):
						color = Color("ffe1ce")
					img.set_pixel(x, y, color)
		textures.append(ImageTexture.create_from_image(img.duplicate()))


func graph():
	draw_texture_rect(textures[2], Rect2(0, 0, 576, 114), false)
	draw_texture_rect(textures[1], Rect2(0, 0, 576, 114), false)
	for i in 3:
		var y = 125 + 47 * i
		var slot = slots.find(slots[i])
		draw_texture_rect(textures[i], Rect2(14, y, 82, 36), false)
		line(104, y + 18, 441, y + 18, SLATE, 3)
		var x = 105 + 112 * passes[i]
		fill(x, y, 107, 36, [BLUE, GOLD, MINT][i])
		say(x, y + 25, ["Sky", "Hills", "Clouds"][i], 20, INK, 107)
		say(454, y + 25, "Image %d" % (slot + 1), 20, MINT if slot == 0 else WHITE)
		if i == 1 and not enabled:
			say(105, y + 25, "wait", 18, GOLD, 107)
	if enabled:
		say(0, 301, "Hills start early    ·    Clouds reuse image 1", 21, MINT, 576)
	else:
		say(0, 301, "Hills wait    ·    Keep all three images", 21, GOLD, 576)


func samples():
	var vertices = PackedVector2Array([Vector2(55, 230), Vector2(185 + 80 * pos, 19), Vector2(525, 212)])
	var chosen_point = Vector2(0, 0)
	for row in 9:
		for col in 19:
			var p = Vector2(36 + 28 * col, 26 + 28 * row)
			var hit = Geometry2D.is_point_in_polygon(p, vertices)
			if hit and row == 4:
				chosen_point = p
			fill(p.x - 13, p.y - 13, 26, 26, MINT if enabled and hit else SLATE)
			draw_circle(p, 2.5, INK if enabled and hit else FOG)
	vertices.append(vertices[0])
	draw_polyline(vertices, WHITE, 3, true)
	outline(chosen_point.x-13, chosen_point.y-13, 26, 26, GOLD, 4)
	draw_circle(chosen_point, 4, GOLD if not enabled else INK)
	say(0, 300, "2   Fill cells with centers inside" if enabled else "1   Project the three edges", 23, accent, 576)


func quad():
	var offset = 40 * pos
	var v = PackedVector2Array([Vector2(95 + offset, 50), Vector2(498, 27 + offset),
		Vector2(418 - offset, 229), Vector2(66, 190 - offset)])
	var faces = [[0, 1, 2], [0, 2, 3]]
	for i in 2:
		var indices = faces[i]
		if enabled:
			var poly = PackedVector2Array([v[indices[0]], v[indices[1]], v[indices[2]]])
			draw_colored_polygon(poly, [Color("187d80"), Color("355d9b")][i])
			poly.append(poly[0])
			draw_polyline(poly, MINT, 3, true)
			var x = 58 + i * 250
			say(x, 300, "Face %d" % (i + 1), 20, WHITE)
			say(x+91, 300, "%d   %d   %d" % indices, 23, GOLD)
	if enabled:
		draw_line(v[0], v[2], GOLD, 5., true)
	else:
		say(0, 300, "4 vertices    ·    No faces yet", 23, GOLD, 576)
	for i in 4:
		draw_circle(v[i], 21, GOLD if enabled and i in [0,2] else WHITE)
		say(v[i].x-20, v[i].y+8, str(i), 23, INK, 40)


# 244. Quantize both projected surfaces to float32 before testing. The rear
# surface is submitted last with an inclusive test, so it wins a depth tie.
func quantize_distance(z):
	depth_bits.encode_float(0, .1/z if enabled else 1. - .1/z)
	return depth_bits.decode_float(0)


func project_sign():
	var plate = Image.create_empty(104, 48, false, Image.FORMAT_RGB8)
	front_pixels = 0
	for x in 104:
		var z = distance_m + (x - 52) * .009
		var near_depth = quantize_distance(z)
		var rear_depth = quantize_distance(z + .30)
		var front = near_depth > rear_depth if enabled else near_depth < rear_depth
		front_pixels += int(front)
		var u = x if front else 103 - x
		for y in 48:
			var dy = abs(y - 23.5)
			var color = Color("087564") if front else Color("bf3935")
			if (u >= 16 and u < 62 and dy < 6) or (u >= 60 and u < 88 and dy < (88-u) * .73):
				color = WHITE
			if u <= 1 or u >= 102 or y <= 1 or y >= 46:
				color = WHITE
			plate.set_pixel(x, y, color)
	if textures.is_empty():
		textures.append(ImageTexture.create_from_image(plate))
	else:
		textures[0].update(plate)


func signs():
	ridge(248)
	for x in [54, 134]:
		fill(x, 93, 8, 155, SLATE)
	draw_texture_rect(textures[0], Rect2(44, 85, 104, 48), false)
	line(149, 85, 219, 47, GOLD)
	line(149, 133, 219, 214, GOLD)
	fill(215, 43, 320, 176, DEEP)
	draw_texture_rect(textures[0], Rect2(219, 59, 312, 144), false)
	say(214, 32, "3× zoom", 20, WHITE)
	say(18, 283, "D32F     Near 0.1 m     Sign %.2f m" % distance_m, 21)
	say(18, 311, "Front sign wins %d of 104 columns" % front_pixels, 19, accent)


# 245 and 249 share a second, isolated 2D camera. The security monitor freezes
# its first render on side A. The portal tests a single-channel stencil on B.
func setup_feed():
	var feed = SubViewport.new()
	feed.disable_3d = true
	feed.world_2d = World2D.new()
	feed.size = Vector2i(400, 324) if id == 245 else Vector2i(336, 151)
	feed.render_target_update_mode = SubViewport.UPDATE_ONCE if id == 249 and not enabled else SubViewport.UPDATE_ALWAYS
	add_child(feed)
	camera_scene = get_script().new()
	camera_scene.id = -id
	feed.add_child(camera_scene)
	var eye = Camera2D.new()
	eye.position = Vector2(200, 162) if id == 245 else Vector2(288, 83)
	feed.add_child(eye)
	var display = TextureRect.new()
	display.texture = feed.get_texture()
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.size = feed.size
	display.position = Vector2.ZERO if id == 245 else Vector2(120, 6)
	add_child(display)
	if id == 245:
		var mask = Image.create_empty(400, 324, false, Image.FORMAT_R8)
		for y in 324:
			for x in 400:
				if y < 293 and Vector2(x-200, min(y-144, 0)).length() < 113:
					mask.set_pixel(x, y, WHITE)
		textures.append(ImageTexture.create_from_image(mask))
		# R8 is red-only when displayed directly. Replicate its value to RGB
		# in the inspector while keeping the shader's original R8 stencil.
		var thumbnail = Image.create_from_data(400, 324, false, Image.FORMAT_L8, mask.get_data())
		textures.append(ImageTexture.create_from_image(thumbnail))
		var mat = ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = """
shader_type canvas_item;
uniform sampler2D gate : filter_nearest;
uniform bool test_mask;
void fragment() {
	float m = texture(gate, UV).r;
	if (test_mask && m < 0.5) discard;
}
"""
		mat.set_shader_parameter("gate", textures[0])
		mat.set_shader_parameter("test_mask", enabled)
		display.material = mat
		# Paint stone trim and the mask specimen in front of the portal view.
		var trim = get_script().new()
		trim.id = -246
		trim.enabled = enabled
		trim.accent = accent
		trim.textures = textures
		add_child(trim)


func doorway(offset = 0):
	fill(0, 0, 576, 167, Color("345773"))
	for x in range(0, 576, 48):
		line(x, 0, x, 145, SLATE, 3)
	fill(216, 13, 144, 141, DEEP)
	fill(216, 13, 72, 9, MINT)
	fill(288, 13, 72, 9, CORAL)
	fill(216, 13, 9, 138, MINT)
	fill(351, 13, 9, 138, CORAL)
	say(225, 61, "07", 34, FOG, 126)
	for x in [155, 378]:
		fill(x, 52, 43, 47, SLATE)
		for i in 3:
			fill(x+8, 60+i*12, 27, 4, FOG)
	fill(0, 151, 576, 16, DEEP)
	fill(0, 151, 576, 5, FOG)
	runner(150 + 276 * pos, 148 + offset, GOLD, 1.52, sin(phase * 4))


func monitor():
	fill(112, 0, 352, 165, Color("7894ab"))
	fill(116, 2, 344, 159, DEEP)
	draw_circle(Vector2(55, 65), 7, accent)
	say(0, 101, "LIVE" if enabled else "STILL", 21, accent, 110)
	say(465, 91, "CAM 2", 19, FOG, 111)
	draw_set_transform(Vector2(0, 163))
	doorway(163)


func portal():
	for j in 10:
		for i in 7:
			fill(i * 72 - (j % 2) * 36, j * 34, 69, 31, [SLATE, Color("304b68")][(i + j) % 2])
	fill(0, 293, 401, 31, DEEP)


func portal_scene():
	ridge(268)
	fill(0, 211, 401, 113, Color("276888"))
	for i in 9:
		fill(fposmod(50 * i + pos * 96, 400), 223 + i * 10, 56, 3, Color("75bcb9"))
	var x = 30 + 342 * pos
	draw_colored_polygon(PackedVector2Array([Vector2(x-52, 225), Vector2(x+52, 225),
		Vector2(x+32, 245), Vector2(x-28, 245)]), CORAL)
	line(x, 133, x, 225, INK, 5)
	draw_colored_polygon(PackedVector2Array([Vector2(x-5, 125), Vector2(x-5, 212), Vector2(x-44, 212)]), WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(x+6, 142), Vector2(x+6, 212), Vector2(x+51, 212)]), GOLD)


func arch():
	for w in [22, 7]:
		var c = DEEP if w == 22 else MINT
		draw_arc(Vector2(200, 144), 119, PI, TAU, 56, c, w, true)
		for x in [81, 319]:
			line(x, 144, x, 300, c, w)
	fill(60, 293, 280, 12, DEEP)
	say(402, 75, "Stencil", 22, WHITE, 174)
	fill(411, 91, 155, 125, Color.BLACK)
	draw_texture_rect(textures[1], Rect2(411, 91, 155, 125), false)
	outline(411, 91, 155, 125, SLATE)
	say(402, 252, "White passes" if enabled else "Test off", 19, accent, 174)


# 250 / 251. Orthographic software renderer. Both paths use exactly the same
# intersection, front-surface test, material and lighting functions.
func illuminate(paint: Color, normal: Vector3, depth: float) -> Color:
	var sun = Vector3(-.45, -.72, .54).normalized()
	var shade = .24 + .75 * maxf(normal.dot(sun), 0.)
	var gloss = pow(maxf(normal.dot((sun + Vector3.BACK).normalized()), 0.), 36.)
	var edge = pow(1. - normal.z, 2.) * .34
	var color = paint * shade + Color(1., .94, .88) * gloss + Color(.32, .86, 1.) * edge
	color = color.lerp(INK, clampf(depth / 500., 0., 1.))
	color.a = 1.
	return color


func shade_scene(deferred):
	var color = Image.create_empty(288, 94, false, Image.FORMAT_RGBA8)
	var albedo = Image.create_empty(288, 94, false, Image.FORMAT_RGBA8)
	var normals = Image.create_empty(288, 94, false, Image.FORMAT_RGBAF)
	var z = Image.create_empty(288, 94, false, Image.FORMAT_RF)
	z.fill(Color(1, 1, 1))
	for i in 3:
		var c = [Vector2(77, 52), Vector2(142, 43), Vector2(211, 56)][i]
		var r = [34, 42, 30][i]
		for x in range(c.x - r, c.x + r):
			for y in range(c.y - r, c.y + r):
				var n = (Vector2(x+.5, y+.5) - c) / r
				if n.length_squared() > 1.:
					continue
				var normal = Vector3(n.x, n.y, sqrt(1. - n.length_squared()))
				var depth = (73. - normal.z * r - 10 * int(i == 1)) / 96.
				if depth >= z.get_pixel(x, y).r:
					continue
				z.set_pixel(x, y, Color(depth, 0, 0))
				if deferred:
					albedo.set_pixel(x, y, COLORS[i])
					normals.set_pixel(x, y, Color(.5 + normal.x * .5, .5 + normal.y * .5, .5 + normal.z * .5))
				else:
					color.set_pixel(x, y, illuminate(COLORS[i], normal, depth * 96.))
		var stage = albedo if deferred else color
		lighting.append(ImageTexture.create_from_image(stage.duplicate()))
	if deferred:
		var depth_view = Image.create_empty(288, 94, false, Image.FORMAT_RGBA8)
		for y in 94:
			for x in 288:
				var d = z.get_pixel(x, y).r
				if d == 1.:
					continue
				var n = normals.get_pixel(x, y)
				var normal = Vector3(n.r, n.g, n.b) * 2. - Vector3.ONE
				color.set_pixel(x, y, illuminate(albedo.get_pixel(x, y), normal, d * 96.))
				depth_view.set_pixel(x, y, Color(1.-d, 1.-d, 1.-d))
		for image in [albedo, normals, depth_view]:
			textures.append(ImageTexture.create_from_image(image))
	lighting.append(ImageTexture.create_from_image(color))


func light_passes():
	var deferred = not textures.is_empty()
	var step = mini(f / 30, 3) if id == 250 else 3
	fill(0, 0, 576, 188, SLATE)
	for i in 3:
		if i <= step:
			draw_set_transform(Vector2([154, 284, 422][i], 171), 0, Vector2(1., .16))
			draw_circle(Vector2.ZERO, 60, INK)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(lighting[step], Rect2(0, 0, 576, 188), false)
	if id == 250:
		for i in 3:
			var x = 14 + 184 * i
			var highlight = step == i
			fill(x, 206, 177, 44, accent if highlight else SLATE)
			var label = ("Store" if deferred else "Light") + " orb %d" % (i + 1)
			say(x, 235, label, 20, INK if highlight else WHITE, 177)
		if step == 3:
			say(0, 296, "Light all visible pixels" if deferred else "Lighting complete", 23, accent, 576)
		else:
			say(0, 296, "Save surface data" if deferred else "Light during the draw", 22, accent, 576)
	else:
		var labels = ["Base color", "Normals", "Depth"] if deferred else ["Draw 1", "Draw 2", "Draw 3"]
		for i in 3:
			var x = 9 + i * 189
			fill(x, 197, 179, 65, DEEP)
			draw_texture_rect(textures[i] if deferred else lighting[i], Rect2(x, 199, 179, 60), false)
			say(x, 286, labels[i], 18, WHITE, 179)
		say(0, 314, "Buffers read together for lighting" if deferred else "Each draw adds a lit orb", 19, accent, 576)


# 253. An opaque faceted gem with nonoverlapping triangles. Both layouts
# contain only the winning surface record. Zero identifies empty pixels.
const RIM = [Vector2(28, 4), Vector2(80, 4), Vector2(102, 31), Vector2(54, 86), Vector2(5, 31)]
const HEART = Vector2(50, 35)
const PICK = Vector2(71, 29)


func facet(i):
	return PackedVector2Array([HEART, RIM[i], RIM[(i+1)%RIM.size()]])


func face_fields(i):
	var offset = ((RIM[i] + RIM[(i+1)%RIM.size()]) * .5 - HEART).normalized()
	return [Color("48e7c7"), Vector3(offset.x * .6, offset.y * .6, .8)]


func gem_buffer():
	var stride = 2 if enabled else 8
	layout.resize(108 * 90 * stride)
	for i in RIM.size():
		var tri = facet(i)
		var fields = face_fields(i)
		for y in 90:
			for x in 108:
				if Geometry2D.is_point_in_polygon(Vector2(x+.5,y+.5), tri):
					var p = (y * 108 + x) * stride
					if enabled:
						layout.encode_u16(p, i + 1)
					else:
						layout.encode_u32(p, fields[0].to_rgba32())
						var n = fields[1] * .5 + Vector3.ONE * .5
						layout.encode_u32(p + 4, Color(n.x,n.y,n.z).to_rgba32())
					if x == PICK.x and y == PICK.y:
						selected = i
	var lit = Image.create_empty(108, 90, false, Image.FORMAT_RGBA8)
	for y in 90:
		for x in 108:
			var p = (y * 108 + x) * stride
			var value = layout.decode_u16(p) if enabled else layout.decode_u32(p)
			if value == 0:
				continue
			var fields
			if enabled:
				fields = face_fields(value - 1)
			else:
				var n = Color.hex(layout.decode_u32(p + 4))
				fields = [Color.hex(value), Vector3(n.r,n.g,n.b)*2.-Vector3.ONE]
			lit.set_pixel(x, y, illuminate(fields[0], fields[1], 0))
	textures.append(ImageTexture.create_from_image(lit))


func gem():
	draw_texture_rect(textures[0], Rect2(8, 23, 324, 270), false)
	draw_set_transform(Vector2(8, 23), 0, Vector2(3, 3))
	for i in RIM.size():
		draw_line(HEART, RIM[i], INK, .7)
	var face = facet(selected)
	face.append(HEART)
	draw_polyline(face, GOLD, 1.4, true)
	draw_set_transform(Vector2.ZERO)
	var point = PICK * 3. + Vector2(9.5,24.5)
	draw_line(point, Vector2(333, 106), WHITE, 2)
	draw_circle(point, 9, INK)
	draw_circle(point, 5, WHITE)
	say(336, 62, "Selected pixel", 21, WHITE)
	var p = (int(PICK.y) * 108 + int(PICK.x)) * (2 if enabled else 8)
	if enabled:
		fill(335, 83, 213, 49, SLATE)
		say(335, 115, "Triangle %d" % layout.decode_u16(p), 22, MINT, 213)
		say(335, 174, "Look up its color", 19)
		say(335, 201, "and normal", 19)
	else:
		for i in 2:
			fill(335, 83 + i * 55, 213, 49, SLATE)
			fill(346, 93 + i * 55, 30, 30, Color.hex(layout.decode_u32(p + 4*i)))
			say(387, 115 + i * 55, ["Color", "Normal"][i], 20)
	say(335, 251, "%d bytes" % (layout.size() / (108 * 90)), 29, accent)
	say(335, 281, "per pixel", 20, FOG)


# 336. Real timed worker threads search for short paths around the same
# reef. A final comparison can begin only when all three costs are ready.
class RouteSearch:
	extends RefCounted
	var started: int
	var finished: int
	var arc := 0.
	var cost := INF

	func search(index):
		started = Time.get_ticks_usec()
		for sample in 1800:
			var bend = [1., -1., 1.][index] * (sample * .02 + [15, 16, 49][index])
			var previous = 0.
			var score = 0.
			for j in range(1, 41):
				var y = bend * sin(j * PI / 40.)
				score += Vector2(12, y-previous).length()
				if Vector2((j-20) * 12, y + 4).length() < 36:
					score += 200.
				previous = y
			if score < cost:
				arc = bend
				cost = score
		finished = Time.get_ticks_usec()


	func search_all(jobs):
		for i in jobs.size():
			jobs[i].search(i)


func plan_routes():
	for i in 3:
		paths.append(RouteSearch.new())
	for i in (3 if enabled else 1):
		var worker = Thread.new()
		workers.append(worker)
		var work = paths[i].search.bind(i) if enabled else paths[0].search_all.bind(paths)
		var err = worker.start(work)
		if err != OK:
			push_error("Route worker unavailable")
			work.call()
	for worker in workers:
		if worker.is_started():
			worker.wait_to_finish()
	joined = Time.get_ticks_usec()
	for i in 3:
		if paths[i].cost < paths[chosen].cost:
			chosen = i


func routes():
	fill(0, 0, 576, 147, Color("184561"))
	draw_circle(Vector2(288, 69), 36, Color("9d8271"))
	draw_circle(Vector2(286, 66), 30, Color("64895e"))
	draw_circle(Vector2(281, 58), 18, Color("81b375"))
	for i in 3:
		var pts = PackedVector2Array()
		for j in 41:
			pts.append(Vector2(48+12*j, 73 + paths[i].arc * sin(j*PI/40.)))
		draw_polyline(pts, COLORS[i], 6 if chosen == i else 2, true)
		var p = pts[10+10*i]
		draw_circle(p, 12, COLORS[i])
		say(p.x-12, p.y+6, str(i + 1), 16, INK, 24)
	draw_circle(Vector2(48+480*pos, 73 + paths[chosen].arc * sin(pos*PI)), 9, WHITE)
	draw_circle(Vector2(528, 73), 14, WHITE, false, 3)
	say(17, 173, "Worker time", 18, FOG)
	say(349, 173, "Pick route %d" % (chosen+1), 19, WHITE)
	var first = mini(paths[0].started, mini(paths[1].started, paths[2].started))
	var factor = 388. / maxi(joined - first, 1)
	for i in 3:
		var y = 186 + (i * 30 if enabled else 30)
		if enabled or i == 0:
			say(16, y + 20, "T%d" % (i + 1), 18, FOG)
			line(53, y+12, 441, y+12, SLATE, 3)
		var start = 53 + (paths[i].started-first) * factor
		var length = (paths[i].finished - paths[i].started) * factor
		fill(start, y, length, 25, COLORS[i])
		if length > 20:
			say(start, y+19, str(i+1), 18, INK, length)
	line(442, 180, 442, 274, WHITE, 3)
	say(455, 236, "Pick", 21, WHITE)
	say(16, 305, "The final choice needs all three routes", 20, accent)


func cache():
	ridge(113)
	for i in 4:
		var p = records[i]
		var x = memory[p]
		var y = memory[p+1]
		runner(x, y, COLORS[i], .92, sin(phase * 3 + i))
		if i == selected:
			outline(x-23, y-56, 46, 60, WHITE)
	say(14, 140, "Position reads", 20, WHITE)
	say(258, 140, "One row = 64 bytes", 18, FOG)
	for row in 4:
		var y = 153 + 31 * row
		for col in 16:
			var index = row * 16 + col
			var who = records.find(index - index%2)
			var x = 18 + 34 * col
			fill(x, y, 32, 26, COLORS[who] if who >= 0 else (DEEP if enabled else SLATE))
			if who >= 0:
				say(x, y+19, "xy"[index%2], 19, INK, 32)
		if row == records[selected] / 16:
			outline(15, y-2, 548, 30, WHITE)
	outline(18 + (records[selected]%16)*34, 153 + 31*(records[selected]/16), 66, 26, WHITE, 3)
	say(14, 306, "Read x and y", 20, COLORS[selected])
	say(258, 306, "1 row touched" if enabled else "4 rows touched", 20, accent)


func move_one(entity, amount):
	entity.p += entity.v * amount
	entity.p.x = wrapf(entity.p.x, 19., 557.)


func move_entities(amount):
	loops.clear()
	if enabled:
		loops.append("Move")
		for entity in entities:
			if entity.has("p") and entity.has("v"):
				move_one(entity, amount)
	else:
		for kind in ["Courier", "Drone"]:
			loops.append(kind)
			for entity in entities:
				if entity.type == kind:
					move_one(entity, amount)


func systems():
	ridge(139)
	var point = entities[2].p
	fill(point.x-21, point.y-40, 42, 40, Color("b77240"))
	outline(point.x-21, point.y-40, 42, 40, GOLD, 4)
	line(point.x-20, point.y-39, point.x+20, point.y, GOLD, 4)
	point = entities[1].p
	line(point.x-27, point.y-8, point.x+27, point.y-8, INK, 5)
	for j in [-1,1]:
		var w = 10 + sin(phase * 11) * 5
		fill(point.x + 23*j - w, point.y-14, 2*w, 5, WHITE)
	draw_circle(point, 15, MINT)
	draw_circle(point, 9, INK)
	draw_circle(point, 4, WHITE)
	runner(entities[0].p.x, entities[0].p.y, GOLD, 1.13, sin(phase*4))
	var left = [17, 227]
	for i in loops.size():
		var x = left[i]
		var w = 406 if enabled else 195
		fill(x, 151, w, 39, accent)
		var msg = "Move all matches" if enabled else loops[i] + " loop"
		say(x, 178, msg, 20, INK, w)
	say(430, 178, "1 loop" if enabled else "2 loops", 19, accent, 146)
	for i in 3:
		var y = 201 + i * 38
		var moving = entities[i].has("v")
		say(17, y+22, entities[i].name, 20, [GOLD, MINT, FOG][i])
		fill(103, y, 126, 31, SLATE)
		say(103, y+22, "Position", 18, WHITE, 126)
		if moving:
			fill(240, y, 126, 31, SLATE)
			say(240, y+22, "Velocity", 18, WHITE, 126)
		say(390, y+22, "Moves" if moving else "Skip", 19, WHITE if moving else FOG)
