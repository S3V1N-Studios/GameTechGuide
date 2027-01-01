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
		143:
			if enabled:
				arguments.resize(16)
		235: setup_costumes()
		236: schedule_passes()
		249: setup_feed()
		250, 251: shade_scene(enabled == (id == 251))
		253: gem_buffer()
		336: plan_routes()
		337: setup_records()
		338:
			entities = [
				{"name":"Pip", "type":"Courier", "p":Vector2(56, 125), "v":Vector2(2, 0)},
				{"name":"Zip", "type":"Drone", "p":Vector2(165, 65), "v":Vector2(2.4, 0)},
				{"name":"Crate", "type":"Cargo", "p":Vector2(335, 126)}
			]

	if id in TARGETS:
		setup_raster()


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
		235:
			selected = mini(f / 15, 7)
			positions.clear()
			for i in COATS.size():
				positions.append(Vector2(43 + 70*i, 99 + sin(phase * 3 + i) * 5))
		244:
			distance_m = 1000. + 1.6 * pos
		249:
			if enabled or f == 0:
				camera_scene.phase = phase
				camera_scene.pos = pos
				camera_scene.queue_redraw()
		337:
			selected = mini(f / 30, 3)
			update_positions(Vector2(keys.x,keys.z) * .45 if manual else Vector2(.28,0))
		338: move_entities(keys.x if manual else 1)
	if id in TARGETS and (OS.get_cmdline_user_args().size() < 2 or f % 5 == 0):
		update_raster()
	queue_redraw()


func _draw():
	if id < 0:
		match id:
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


func runner(x, y, col, scale_factor = 1., swing = 0., visor = WHITE, scarf = MINT):
	draw_set_transform(Vector2(x, y), 0, Vector2.ONE * scale_factor)
	fill(-17, -30, 11, 17, Color("885035"))
	for j in [-1, 1]:
		var toe = j * (5 + swing * 5)
		line(4 * j, -15, toe, -4, INK, 6)
		fill(toe - 4, -6, 11, 6, DEEP)
	fill(-10, -29, 21, 16, col)
	draw_circle(Vector2(0, -38), 14, col)
	fill(-2, -44, 17, 12, INK)
	fill(4, -41, 8, 5, visor)
	fill(-15, -46, 31, 4, WHITE)
	fill(-15, -29, 24, 5, scarf)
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
		raster_rids.reverse()
		for handle in raster_rids:
			if handle.is_valid():
				device.free_rid(handle)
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


# These four examples render to an offscreen framebuffer on the local
# RenderingDevice. Readback is for the in-game inspector and is deliberately
# outside the illustrated pass. Headless tests only check the input contracts.
const COATS = [0, 1, 3, 2, 1, 0, 2, 3]
const TARGETS = {143: Vector2i(576,177), 235: Vector2i(576,161),
	244: Vector2i(104,48), 245: Vector2i(400,324)}
var raster_rids: Array[RID] = []
var target: RID
var framebuffer: RID
var stages := {}
var sets: Array[RID] = []
var args_gpu: RID
var transforms_gpu: RID
var output_image: ImageTexture
var mask_image: ImageTexture
var fabrics: Array[Image] = []
var draws := 0
var raster_size: Vector2i

const PARAMS = """#version 450
layout(push_constant,std430) uniform Params { vec4 p; };
"""
const QUAD_VERTEX = """
const vec2 corners[] = vec2[](vec2(0,0),vec2(1,0),vec2(0,1),vec2(0,1),vec2(1,0),vec2(1,1));
"""
const BIRD_VERTEX = """
layout(set=0,binding=0,std430) readonly buffer Flock { vec2 centers[]; };
layout(location=0) flat out int wing;
void main(){
	wing = gl_VertexIndex/3;
	float flap = 18.0*cos(p.x*4.0 + float(gl_InstanceIndex));
	vec2 corner = vec2(wing == 0 ? -22 : 22, -flap);
	vec2 verts[3] = vec2[](vec2(-5,8),vec2(6,3),corner);
	vec2 pixel = centers[gl_InstanceIndex] + verts[gl_VertexIndex%3];
	gl_Position = vec4(pixel * 2.0/vec2(576,177) - 1.0,0,1);
}
"""
const BIRD_FRAGMENT = """
layout(location=0) flat in int wing;
layout(location=0) out vec4 color;
void main(){
	color = vec4(wing == 0 ? vec3(255,184,62) : vec3(244,251,255),255.0)/255.0;
}
"""
const COAT_VERTEX = """
layout(location=0) out vec2 uv;
void main(){
	uv = corners[gl_VertexIndex];
	vec2 pixel = p.xy + (uv - 0.5)*vec2(35,34);
	gl_Position = vec4(pixel * 2.0/vec2(576,161)-1.0,0,1);
}
"""
const COAT_FRAGMENT = """
layout(location=0) in vec2 uv;
layout(location=0) out vec4 color;
#ifdef DESCRIPTOR_TABLE
layout(set=0,binding=0) uniform sampler2D fabrics[4];
void main(){ color = texture(fabrics[int(p.z)],uv); }
#else
layout(set=0,binding=0) uniform sampler2D fabric;
void main(){ color = texture(fabric,uv); }
#endif
"""
# Infinite-far perspective projection with a 0.1 m near plane. Each sign
# has the same physical size and tilt. Its center moves 1.6 m in depth.
const SIGN_VERTEX = """
void main(){
	vec2 xy = 2.0*corners[gl_VertexIndex]-1.0;
	float z = p.x + xy.x*0.47;
	float clip_depth = p.y > 0.5 ? 0.1 : z-0.1;
	gl_Position = vec4(xy*1003.0,clip_depth,z);
}
"""
const SIGN_FRAGMENT = """
layout(location=0) out vec4 color;
void main(){
	// Evaluate the projected depth from the interpolated reciprocal
	// distance, avoiding a second rounding of depth at the vertices.
	float reversed = 0.1 * gl_FragCoord.w;
	gl_FragDepth = p.y > 0.5 ? reversed : 1.0 - reversed;
	bool front = p.z == 0.0;
	float u = front ? gl_FragCoord.x : 104.0-gl_FragCoord.x;
	float dy = abs(gl_FragCoord.y-24.0);
	bool arrow = (u >= 16.0 && u < 62.0 && dy < 6.0)
		|| (u >= 60.0 && u < 88.0 && dy < (88.0-u)*0.73);
	bool border = u < 2.0 || u > 102.0 || dy > 22.0;
	color = vec4(front ? vec3(8,117,100) : vec3(191,57,53),255.0)/255.0;
	if (arrow || border) color = vec4(1.0);
}
"""
const FULL_VERTEX = """
void main(){ gl_Position = vec4(2.0*corners[gl_VertexIndex]-1.0,p.w,1); }
"""
const ARCH_FRAGMENT = """
layout(location=0) out vec4 color;
void main(){
	vec2 q = gl_FragCoord.xy - vec2(200,144);
	if (q.y >= 149.0 || length(vec2(q.x,min(q.y,0.0))) >= 113.0) discard;
	color = vec4(0.0);
}
"""
const SEA_FRAGMENT = """
layout(location=0) out vec4 color;
void main(){
	if (p.y>0.5){ color=vec4(1.0); return; }
	vec2 q=gl_FragCoord.xy;
	vec3 c=mix(vec3(52,91,142),vec3(255,176,129),smoothstep(0.,216.,q.y));
	if (length(q-vec2(165,108)) < 31.0) c=vec3(255,233,160);
	float far_ridge=154.+19.*cos(q.x*.032)+7.*sin(q.x*.056);
	float near_ridge=189.+15.*sin(q.x*.045)+8.*cos(q.x*.025);
	if (q.y>far_ridge) c=vec3(83,97,138);
	if (q.y>near_ridge) c=vec3(36,66,92);
	if (q.y>211.0){
		c=mix(vec3(48,140,163),vec3(28,82,128),(q.y-211.)/113.);
		float band=floor(q.y/9.);
		if (mod(q.y,9.)<1.8 && mod(q.x+31.*band-58.*p.x,76.) < 31.) c+=vec3(57,44,24);
	}
	float x=q.x-(30.+342.*p.x);
	if (q.y>225.0 && q.y<245.0 && abs(x)<52.-1.1*(q.y-225.)) c=vec3(255,103,79);
	if (abs(x)<2.5 && q.y>126. && q.y<226.) c=vec3(18,37,57);
	if (q.y<212. && x < -5. && x > -5.-.46*(q.y-125.)) c=vec3(244,251,255);
	if (q.y<212. && x > 6. && x < 6.+.64*(q.y-142.)) c=vec3(255,184,62);
	color=vec4(c/255.,1.);
}
"""


func own(rid: RID) -> RID:
	raster_rids.append(rid)
	return rid


func make_pipeline(label, vertex, fragment, depth: RDPipelineDepthStencilState) -> RID:
	var shader = RDShaderSource.new()
	shader.source_vertex = PARAMS + vertex
	shader.source_fragment = PARAMS + fragment
	var spirv = device.shader_compile_spirv_from_source(shader)
	if spirv.compile_error_vertex != "" or spirv.compile_error_fragment != "":
		push_error(spirv.compile_error_vertex + spirv.compile_error_fragment)
		return RID()
	var handle = own(device.shader_create_from_spirv(spirv))
	var blend = RDPipelineColorBlendState.new()
	blend.attachments = [RDPipelineColorBlendStateAttachment.new()]
	var raster = RDPipelineRasterizationState.new()
	raster.cull_mode = RenderingDevice.POLYGON_CULL_DISABLED
	stages[label] = own(device.render_pipeline_create(handle,
		device.framebuffer_get_format(framebuffer), RenderingDevice.INVALID_FORMAT_ID,
		RenderingDevice.RENDER_PRIMITIVE_TRIANGLES, raster, RDPipelineMultisampleState.new(), depth, blend))
	return handle


func add_set(shader: RID, kind: int, handles: Array):
	var u = RDUniform.new()
	u.uniform_type = kind
	u.binding = 0
	for rid in handles:
		u.add_id(rid)
	sets.append(own(device.uniform_set_create([u], shader, 0)))


func stencil_state(write: bool):
	var state = RDPipelineDepthStencilState.new()
	state.enable_stencil = true
	for face in ["front_op_", "back_op_"]:
		state.set(face+"compare", RenderingDevice.COMPARE_OP_ALWAYS if write else RenderingDevice.COMPARE_OP_EQUAL)
		state.set(face+"reference", 1)
		state.set(face+"compare_mask", 255)
		state.set(face+"write_mask", 255 if write else 0)
		state.set(face+"pass", RenderingDevice.STENCIL_OP_REPLACE if write else RenderingDevice.STENCIL_OP_KEEP)
		state.set(face+"fail", RenderingDevice.STENCIL_OP_KEEP)
		state.set(face+"depth_fail", RenderingDevice.STENCIL_OP_KEEP)
	return state


func sign_depth_state():
	var state = RDPipelineDepthStencilState.new()
	state.enable_depth_test = true
	state.enable_depth_write = true
	state.depth_compare_operator = RenderingDevice.COMPARE_OP_GREATER_OR_EQUAL if enabled else RenderingDevice.COMPARE_OP_LESS_OR_EQUAL
	return state


func setup_raster():
	raster_size = TARGETS[id]
	if not RenderingServer.get_rendering_device():
		return
	device = RenderingServer.create_local_rendering_device()
	if not device:
		push_error("Could not create the local Vulkan renderer")
		return
	var fmt = RDTextureFormat.new()
	fmt.width = raster_size.x
	fmt.height = raster_size.y
	fmt.format = RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM
	fmt.usage_bits = RenderingDevice.TEXTURE_USAGE_COLOR_ATTACHMENT_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT
	target = own(device.texture_create(fmt, RDTextureView.new()))
	var attachments: Array[RID] = [target]
	if id in [244,245]:
		fmt.format = RenderingDevice.DATA_FORMAT_D32_SFLOAT if id == 244 else RenderingDevice.DATA_FORMAT_D32_SFLOAT_S8_UINT
		fmt.usage_bits = RenderingDevice.TEXTURE_USAGE_DEPTH_STENCIL_ATTACHMENT_BIT
		if id == 245 and not device.texture_is_format_supported_for_usage(fmt.format, fmt.usage_bits):
			fmt.format = RenderingDevice.DATA_FORMAT_D24_UNORM_S8_UINT
		attachments.append(own(device.texture_create(fmt, RDTextureView.new())))
	framebuffer = own(device.framebuffer_create(attachments))
	var state = RDPipelineDepthStencilState.new()
	match id:
		143:
			var shader = make_pipeline("flock", BIRD_VERTEX, BIRD_FRAGMENT, state)
			transforms_gpu = own(device.storage_buffer_create(13 * 8))
			add_set(shader, RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER, [transforms_gpu])
			if enabled:
				args_gpu = own(device.storage_buffer_create(16, PackedByteArray(), RenderingDevice.STORAGE_BUFFER_USAGE_DISPATCH_INDIRECT))
		235:
			# Four independent images, one combined image/sampler descriptor each.
			var fragment = ("#define DESCRIPTOR_TABLE\n" if enabled else "") + COAT_FRAGMENT
			var shader = make_pipeline("coats", QUAD_VERTEX + COAT_VERTEX, fragment, state)
			var sampler = own(device.sampler_create(RDSamplerState.new()))
			var table = []
			for fabric in fabrics:
				fmt.width = fabric.get_width()
				fmt.height = fabric.get_height()
				fmt.usage_bits = RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT
				var tex = own(device.texture_create(fmt, RDTextureView.new(), [fabric.get_data()]))
				if enabled:
					table.append_array([sampler,tex])
				else:
					add_set(shader, RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, [sampler,tex])
			if enabled:
				add_set(shader, RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE, table)
		244:
			make_pipeline("sign", QUAD_VERTEX + SIGN_VERTEX, SIGN_FRAGMENT, sign_depth_state())
		245:
			make_pipeline("mask", QUAD_VERTEX + FULL_VERTEX, ARCH_FRAGMENT, stencil_state(true))
			make_pipeline("inside", QUAD_VERTEX + FULL_VERTEX, SEA_FRAGMENT, stencil_state(false))
			if not enabled:
				make_pipeline("all", QUAD_VERTEX + FULL_VERTEX, SEA_FRAGMENT, state)
			# A white test draw reads the same stencil, including on the side
			# where the moving boat will ignore it.
			mask_image = ImageTexture.create_from_image(execute_pass(true))


func params(cmd, x = 0., y = 0., z = 0.):
	device.draw_list_set_push_constant(cmd, PackedFloat32Array([x,y,z,0.]).to_byte_array(), 16)


func execute_pass(inspect_stencil = false) -> Image:
	var flags = RenderingDevice.DRAW_CLEAR_COLOR_0
	if id == 244:
		flags |= RenderingDevice.DRAW_CLEAR_DEPTH
	if id == 245:
		flags |= RenderingDevice.DRAW_CLEAR_DEPTH | RenderingDevice.DRAW_CLEAR_STENCIL
	if id == 143:
		device.buffer_update(transforms_gpu, 0, positions.size() * 8, positions.to_byte_array())
		if enabled:
			device.buffer_update(args_gpu, 0, arguments.size(), arguments)
	var cmd = device.draw_list_begin(framebuffer, flags,
		PackedColorArray([Color.TRANSPARENT]), 0. if id == 244 and enabled else 1., 0)
	match id:
		143:
			device.draw_list_bind_render_pipeline(cmd, stages.flock)
			device.draw_list_bind_uniform_set(cmd, sets[0], 0)
			params(cmd, phase)
			if enabled:
				device.draw_list_draw_indirect(cmd, false, args_gpu, 0, 1, 16)
			else:
				device.draw_list_draw(cmd, false, instances, 6)
		235:
			bindings.clear()
			draws = 0
			device.draw_list_bind_render_pipeline(cmd, stages.coats)
			for i in COATS.size():
				var idx = COATS[i]
				if i == 0 or not enabled:
					device.draw_list_bind_uniform_set(cmd, sets[0 if enabled else idx], 0)
					bindings.append(i)
				params(cmd, positions[i].x, positions[i].y, idx)
				device.draw_list_draw(cmd, false, 1, 6)
				draws += 1
		244:
			device.draw_list_bind_render_pipeline(cmd, stages.sign)
			for sign_index in 2:
				params(cmd, distance_m + .30 * sign_index, int(enabled), sign_index)
				device.draw_list_draw(cmd, false, 1, 6)
		245:
			device.draw_list_bind_render_pipeline(cmd, stages.mask)
			params(cmd)
			device.draw_list_draw(cmd, false, 1, 6)
			var test = enabled or inspect_stencil
			device.draw_list_bind_render_pipeline(cmd, stages.inside if test else stages.all)
			params(cmd, pos, int(inspect_stencil))
			device.draw_list_draw(cmd, false, 1, 6)
	device.draw_list_end()
	device.submit()
	device.sync()
	if id == 143 and enabled:
		# Display the actual command consumed by the indirect draw.
		arguments = device.buffer_get_data(args_gpu, 0, 16)
	var pixels = device.texture_get_data(target, 0)
	return Image.create_from_data(raster_size.x, raster_size.y, false, Image.FORMAT_RGBA8, pixels)


func update_raster():
	if not device:
		return
	var image = execute_pass()
	if id == 244:
		# This row is above the arrow and inside the white border, so the
		# front and rear surfaces can be distinguished in all 100 samples.
		front_pixels = 0
		for x in range(2,102):
			var pixel = image.get_pixel(x, 2)
			front_pixels += int(pixel.g > pixel.r)
	if f == 0 and not validate_framebuffer(image):
		push_error("Unexpected pipeline pixels in replay %d" % id)
	if not output_image:
		output_image = ImageTexture.create_from_image(image)
	else:
		output_image.update(image)


func flock():
	ridge(177)
	draw_texture(output_image, Vector2.ZERO)
	say(0, 211, "GPU reads the command" if enabled else "CPU draw arguments", 23, accent, 576)
	var names = ["Vertices", "Birds", "First vertex", "First bird"]
	for i in 4:
		var x = 16 + 137 * i
		var value = arguments.decode_u32(4 * i) if enabled else [6, instances, 0, 0][i]
		fill(x, 229, 136, 78, SLATE if i != 1 else accent)
		say(x, 254, names[i], 17, INK if i == 1 else FOG, 136)
		say(x, 293, str(value), 32, INK if i == 1 else WHITE, 136)
		if enabled:
			outline(x, 229, 136, 78, MINT, 2)


func setup_costumes():
	for i in 4:
		var img = Image.create_empty(24 + 2*i, 30, false, Image.FORMAT_RGBA8)
		img.fill(COLORS[i])
		for y in img.get_height():
			for x in img.get_width():
				var hit = [y % 10 < 4, (x + y) % 11 < 4, (x / 6 + y / 6) % 2 == 0, x % 10 < 4]
				if hit[i]:
					img.set_pixel(x, y, COLORS[i].darkened(.4))
		fabrics.append(img)
		textures.append(ImageTexture.create_from_image(img))


func costumes():
	ridge(161)
	for i in 8:
		var x = 43 + i * 70
		var y = positions[i].y
		var idx = COATS[i]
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
	draw_texture(output_image, Vector2.ZERO)
	line(43, 245, 533, 245, accent, 2)
	say(16, 291, "%d bind%s" % [bindings.size(), "" if enabled else "s"], 25, accent)
	say(218, 291, "%d draws" % draws, 25)
	if enabled:
		for i in 4:
			draw_texture_rect(textures[i], Rect2(382 + i * 42, 258, 37, 42), false)


# 236. Jobs declare the indices of their input images. Kahn's algorithm
# produces parallel waves even when a consumer is registered first.
const SKY_PASS = 0
const HILLS_PASS = 1
const CLOUDS_PASS = 2
const READS = {CLOUDS_PASS: [SKY_PASS], HILLS_PASS: [], SKY_PASS: []}
var schedule := []
var composite: Image
var composite_view: ImageTexture


class ImagePass:
	extends RefCounted

	# Work on independent images only. Create preview textures on the main
	# thread after joining the workers, before any storage can be reused.
	func render(job: int, img: Image, sky: Image):
		for x in img.get_width():
			for y in img.get_height():
				match job:
					SKY_PASS:
						var color = Color("355faa").lerp(Color("ffb27e"), y / 36.)
						img.set_pixel(x, y, color)
					HILLS_PASS:
						if y > 24 + cos(x * .09) * 6 + sin(x * .18) * 2:
							img.set_pixel(x, y, Color("183e56"))
					CLOUDS_PASS:
						# Only this pixel is read before writing its replacement.
						var color = sky.get_pixel(x, y)
						if Vector2(x,y).distance_to(Vector2(142,16)) < 9:
							color = Color("ffedaf")
						if abs(y - 6 - 2 * sin(x * .12)) < 2 + 2 * cos(x * .14):
							color = Color("ffe1ce")
						img.set_pixel(x, y, color)


func dependency_order(inputs: Dictionary) -> Array:
	var pending = inputs.keys()
	var waves = []
	while not pending.is_empty():
		var ready = []
		for job in pending:
			var blocked = false
			for predecessor in inputs[job]:
				if predecessor in pending or not inputs.has(predecessor):
					blocked = true
			if not blocked:
				ready.append(job)
		if ready.is_empty():
			return [] # Cycle or a missing producer.
		ready.sort()
		waves.append(ready)
		for job in ready:
			pending.erase(job)
	return waves


func schedule_passes():
	schedule = dependency_order(READS) if enabled else [[SKY_PASS], [HILLS_PASS], [CLOUDS_PASS]]
	var readers = [0, 0, 0]
	for job in READS:
		for source in READS[job]:
			readers[source] += 1
	passes.resize(READS.size())
	slots.resize(READS.size())
	textures.resize(READS.size())
	var task = ImagePass.new()
	for wave in schedule.size():
		var jobs = schedule[wave]
		var running = []
		for job in jobs:
			passes[job] = wave
			var source = READS[job].front() if not READS[job].is_empty() else -1
			var input = slots[source] if source != -1 else null
			var in_place = enabled and job == CLOUDS_PASS and readers[source] == 1
			slots[job] = input if in_place else Image.create_empty(192, 38, false, Image.FORMAT_RGBA8)
			if jobs.size() > 1:
				var worker = Thread.new()
				if worker.start(task.render.bind(job, slots[job], input)) == OK:
					running.append(worker)
					continue
				push_error("Cannot start an independent image pass")
			task.render(job, slots[job], input)
		for worker in running:
			worker.wait_to_finish()
		for job in jobs:
			for source in READS[job]:
				readers[source] -= 1
			textures[job] = ImageTexture.create_from_image(slots[job].duplicate())
	composite = slots[CLOUDS_PASS].duplicate()
	composite.blend_rect(slots[HILLS_PASS], Rect2i(0,0,192,38), Vector2i.ZERO)
	composite_view = ImageTexture.create_from_image(composite)


func graph():
	draw_texture_rect(composite_view, Rect2(0, 0, 576, 114), false)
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
		say(0, 301, "Sky and hills run together   ·   Reuse image 1", 21, MINT, 576)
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


func signs():
	ridge(248)
	for x in [54, 134]:
		fill(x, 93, 8, 155, SLATE)
	draw_texture_rect(output_image, Rect2(44, 85, 104, 48), false)
	line(149, 85, 219, 47, GOLD)
	line(149, 133, 219, 214, GOLD)
	fill(215, 43, 320, 176, DEEP)
	draw_texture_rect(output_image, Rect2(219, 59, 312, 144), false)
	say(214, 32, "3× zoom", 20, WHITE)
	say(18, 283, "D32F     Near 0.1 m     Sign %.2f m" % distance_m, 21)
	say(18, 311, "Front sign wins %d of 100 samples" % front_pixels, 19, accent)


# 249. The security monitor freezes its first camera image on side A.
func setup_feed():
	var feed = SubViewport.new()
	feed.disable_3d = true
	feed.world_2d = World2D.new()
	feed.size = Vector2i(336, 151)
	feed.render_target_update_mode = SubViewport.UPDATE_ONCE if not enabled else SubViewport.UPDATE_ALWAYS
	add_child(feed)
	camera_scene = get_script().new()
	camera_scene.id = -id
	feed.add_child(camera_scene)
	var eye = Camera2D.new()
	eye.position = Vector2(288, 83)
	feed.add_child(eye)
	var display = TextureRect.new()
	display.texture = feed.get_texture()
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.size = feed.size
	display.position = Vector2(120, 6)
	add_child(display)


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
	draw_texture(output_image, Vector2.ZERO)
	arch()


func arch():
	for w in [22, 7]:
		var c = DEEP if w == 22 else MINT
		draw_arc(Vector2(200, 144), 119, PI, TAU, 56, c, w, true)
		for x in [81, 319]:
			line(x, 144, x, 300, c, w)
	fill(60, 293, 280, 12, DEEP)
	say(402, 75, "Stencil", 22, WHITE, 174)
	fill(411, 91, 155, 125, Color.BLACK)
	draw_texture_rect(mask_image, Rect2(411, 91, 155, 125), false)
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


const ORB_CENTERS = [Vector2(83,52), Vector2(142,43), Vector2(198,56)]
const ORB_RADII = [34, 42, 30]
var orb_result := {}


func render_orbs(deferred: bool):
	var color = Image.create_empty(288,94,false,Image.FORMAT_RGBA8)
	var z = Image.create_empty(288,94,false,Image.FORMAT_RF)
	z.fill(Color(1,1,1))
	var albedo: Image
	var normals: Image
	var depth_view: Image
	if deferred:
		albedo = Image.create_empty(288,94,false,Image.FORMAT_RGBA8)
		normals = Image.create_empty(288,94,false,Image.FORMAT_RGBAF)
	var stages_cpu = []
	var evaluations = []
	var lighting_calls = 0
	var rejected = 0
	# Each sphere emits an orthographic surface fragment for every hit.
	# Some fragments are hidden by a later draw. Others fail the depth test.
	for i in 3:
		var c = ORB_CENTERS[i]
		var r = ORB_RADII[i]
		for x in range(c.x-r, c.x+r):
			for y in range(c.y-r, c.y+r):
				var n = (Vector2(x+.5,y+.5)-c) / r
				if n.length_squared() > 1.:
					continue
				var normal = Vector3(n.x,n.y,sqrt(1.-n.length_squared()))
				var depth = (73. - normal.z*r - 10*int(i==1))/96.
				if depth >= z.get_pixel(x,y).r:
					rejected += 1
					continue
				z.set_pixel(x,y,Color(depth,0,0))
				if deferred:
					albedo.set_pixel(x,y,COLORS[i])
					normals.set_pixel(x,y,Color(.5+normal.x*.5,.5+normal.y*.5,.5+normal.z*.5))
				else:
					color.set_pixel(x,y,illuminate(COLORS[i],normal,depth*96.))
					lighting_calls += 1
		var stage = albedo if deferred else color
		stages_cpu.append(stage.duplicate())
		evaluations.append(lighting_calls)
	if deferred:
		# Read only the G-buffer here. No object or sphere data is needed.
		depth_view = Image.create_empty(288,94,false,Image.FORMAT_RGBA8)
		for y in 94:
			for x in 288:
				var d = z.get_pixel(x,y).r
				if d == 1.:
					continue
				var n = normals.get_pixel(x,y)
				var normal = Vector3(n.r,n.g,n.b)*2. - Vector3.ONE
				color.set_pixel(x,y,illuminate(albedo.get_pixel(x,y),normal,d*96.))
				lighting_calls += 1
				depth_view.set_pixel(x,y,Color(1.-d,1.-d,1.-d))
	evaluations.append(lighting_calls)
	stages_cpu.append(color)
	return {"images":stages_cpu, "g_buffer":[albedo,normals,depth_view] if deferred else [],
		"z":z, "lit":evaluations, "rejected":rejected}


func shade_scene(deferred: bool):
	orb_result = render_orbs(deferred)
	for image in orb_result.images:
		lighting.append(ImageTexture.create_from_image(image))
	for image in orb_result.g_buffer:
		textures.append(ImageTexture.create_from_image(image))


func light_passes():
	var deferred = not textures.is_empty()
	var step = mini(f / 30, 3) if id == 250 else 3
	fill(0, 0, 576, 188, SLATE)
	for i in 3:
		if i <= step:
			draw_set_transform(Vector2(ORB_CENTERS[i].x*2., 172), 0, Vector2(1., .16))
			draw_circle(Vector2.ZERO, ORB_RADII[i]*1.75, INK)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(lighting[step], Rect2(0, 0, 576, 188), false)
	if id == 250:
		for i in 3:
			var x = 14 + 184 * i
			var highlight = step == i
			fill(x, 199, 177, 42, accent if highlight else SLATE)
			var label = ("Store" if deferred else "Light") + " orb %d" % (i + 1)
			say(x, 227, label, 20, INK if highlight else WHITE, 177)
		if step == 3:
			say(0, 273, "Light all visible pixels" if deferred else "Lighting complete", 22, accent, 576)
		else:
			say(0, 273, "Save surface data" if deferred else "Light during the draw", 22, accent, 576)
		say(0, 304, "%d lighting calculations so far" % orb_result.lit[step], 19, WHITE, 576)
	else:
		var labels = ["Base color", "Normals", "Depth"] if deferred else ["Draw 1", "Draw 2", "Draw 3"]
		for i in 3:
			var x = 9 + i * 189
			fill(x, 197, 179, 65, DEEP)
			draw_texture_rect(textures[i] if deferred else lighting[i], Rect2(x, 199, 179, 60), false)
			say(x, 286, labels[i], 18, WHITE, 179)
		say(0, 314, "Buffers read together for lighting" if deferred else "Each draw adds a lit orb", 19, accent, 576)


# 253. Ten projected facets cover the same pixels in front/back pairs.
# Both paths share the depth attachment, mesh and lighting function. Only
# the representation of a surviving fragment changes.
const RIM = [Vector2(28, 4), Vector2(80, 4), Vector2(102, 31), Vector2(54, 86), Vector2(5, 31)]
const HEART = Vector2(50, 35)
const PICK = Vector2(71, 29)
var gem_result := {}


func facet(i: int):
	var middle = HEART if i < RIM.size() else Vector2(59,45)
	return PackedVector2Array([middle, RIM[i%RIM.size()], RIM[(i+1)%RIM.size()]])


func weights(tri, p):
	var ab = tri[1]-tri[0]
	var ac = tri[2]-tri[0]
	var ap = p-tri[0]
	var area = ab.cross(ac)
	var b = ap.cross(ac)/area
	var c = ab.cross(ap)/area
	return Vector3(1.-b-c,b,c)


func surface(i: int, bary: Vector3):
	var tri = facet(i)
	var apex = 34. if i < RIM.size() else -34.
	var a = Vector3(tri[0].x,tri[0].y,apex)
	var b = Vector3(tri[1].x,tri[1].y,0)
	var c = Vector3(tri[2].x,tri[2].y,0)
	var normal = (b-a).cross(c-a).normalized()
	if apex < 0.:
		normal = -normal
	# Interpolate vertex color at the visible sample. Use the same packed
	# precision for the final lighting on both sides.
	var base = Color("58f5ca")*bary.x + Color("38bec8")*bary.y + Color("50f1c8")*bary.z
	var n = normal*.5 + Vector3.ONE*.5
	return [base.to_rgba32(), Color(n.x,n.y,n.z).to_rgba32()]


func raster_gem(ids_only: bool):
	var stride = 2 if ids_only else 8
	var data = PackedByteArray()
	data.resize(108 * 90 * stride)
	var z = PackedFloat32Array()
	z.resize(108*90)
	z.fill(INF)
	var hits = 0
	var pick_face = -1
	var evaluations = 0
	# Interleave faces. The selected pixel sees a rear face after the front
	# one, so skipping the depth test would return the wrong triangle ID.
	for i in [5, 0, 1, 6, 2, 7, 8, 3, 4, 9]:
		var tri = facet(i)
		for y in 90:
			for x in 108:
				var bary = weights(tri, Vector2(x+.5,y+.5))
				if bary.x < 0. or bary.y < 0. or bary.z < 0.:
					continue
				var index = y*108+x
				var d = 44. - bary.x * (34. if i < RIM.size() else -34.)
				if x == PICK.x and y == PICK.y:
					hits += 1
				if d >= z[index]:
					continue
				z[index] = d
				if x == PICK.x and y == PICK.y:
					pick_face = i
				var offset = index * stride
				if ids_only:
					data.encode_u16(offset, i+1)
				else:
					var fields = surface(i, bary)
					evaluations += 1
					data.encode_u32(offset, fields[0])
					data.encode_u32(offset+4, fields[1])
	var lit = Image.create_empty(108,90,false,Image.FORMAT_RGBA8)
	for y in 90:
		for x in 108:
			var index = y*108+x
			if is_inf(z[index]):
				continue
			var offset = index*stride
			var fields
			if ids_only:
				var winner = data.decode_u16(offset) - 1
				fields = surface(winner, weights(facet(winner),Vector2(x+.5,y+.5)))
				evaluations += 1
			else:
				fields = [data.decode_u32(offset),data.decode_u32(offset+4)]
			var n = Color.hex(fields[1])
			lit.set_pixel(x,y,illuminate(Color.hex(fields[0]),Vector3(n.r,n.g,n.b)*2.-Vector3.ONE,z[index]))
	return {"image":lit, "record":data, "face":pick_face, "hits":hits,
		"evaluations":evaluations, "depth":z}


func gem_buffer():
	gem_result = raster_gem(enabled)
	layout = gem_result.record
	selected = gem_result.face
	textures.append(ImageTexture.create_from_image(gem_result.image))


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
	say(336, 42, "Selected pixel", 21, WHITE)
	say(336, 70, "%d faces overlap" % gem_result.hits, 18, FOG)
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


# 337. One actor has 16 float32 fields. The movement loop only uses x and y.
# A interleaves those fields with appearance data in one record. B walks a
# packed position array and leaves the appearance array untouched until draw.
var appearance := PackedFloat32Array()
var read_offsets := PackedInt32Array()
var span_bytes := 0
var rows_used := {}


func setup_records():
	memory.resize(8 if enabled else 64)
	if enabled:
		appearance.resize(56)
	for i in 4:
		var address = i * 2 if enabled else [32, 0, 48, 16][i]
		records.append(address)
		memory[address] = 70 + i * 142
		memory[address+1] = 87
		var fields = PackedFloat32Array([.92, float(i)])
		for c in [COLORS[i], WHITE, MINT]:
			fields.append_array(PackedFloat32Array([c.r, c.g, c.b, c.a]))
		for j in fields.size():
			if enabled:
				appearance[i*14+j] = fields[j]
			else:
				memory[address+2+j] = fields[j]


func advance_record(address: int, delta: Vector2):
	read_offsets.append(address * 4)
	read_offsets.append((address + 1) * 4)
	memory[address] = wrapf(memory[address] + delta.x, 15., 562.)
	memory[address+1] = clampf(memory[address+1] + delta.y, 50., 100.)


func update_positions(delta: Vector2):
	read_offsets.clear()
	if enabled:
		for address in range(0, memory.size(), 2):
			advance_record(address, delta)
	else:
		for address in records:
			advance_record(address, delta)
	# These numbers describe byte offsets in the actual packed array.
	# No assumption is made about where the allocator placed it in a cache.
	rows_used.clear()
	var first = read_offsets[0]
	var last = read_offsets[0]
	for offset in read_offsets:
		first = mini(first, offset)
		last = maxi(last, offset)
		rows_used[offset / 64] = true
	span_bytes = last - first + 4


func runner_fields(i: int) -> PackedFloat32Array:
	var base = records[i] + 2
	if enabled:
		return appearance.slice(i*14, i*14 + 14)
	return memory.slice(base, base+14)


func read_color(fields: PackedFloat32Array, j: int):
	return Color(fields[j], fields[j+1], fields[j+2], fields[j+3])


func cache():
	ridge(113)
	for i in 4:
		var p = records[i]
		var x = memory[p]
		var y = memory[p+1]
		var fields = runner_fields(i)
		runner(x, y, read_color(fields, 2), fields[0], sin(phase * 3 + fields[1]),
			read_color(fields, 6), read_color(fields, 10))
		if i == selected:
			outline(x-23, y-56, 46, 60, WHITE)
	say(14, 140, "Position reads", 20, WHITE)
	say(237, 140, "64 bytes per row   ·   %d %s" % [rows_used.size(), "row" if enabled else "rows"], 18, FOG)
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
	say(237, 306, "Reads span %d bytes" % span_bytes, 20, accent)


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


# The GPU paths use actual framebuffer samples as a second check during
# capture. Headless tests below validate their input layouts and render states.
func validate_framebuffer(image: Image) -> bool:
	match id:
		143:
			if enabled and arguments.to_int32_array() != PackedInt32Array([6, instances, 0, 0]):
				return false
			return image.get_used_rect().size.x > 200
		235:
			if draws != COATS.size() or bindings.size() != (1 if enabled else COATS.size()):
				return false
			for i in COATS.size():
				var pixel = image.get_pixel(int(positions[i].x), int(positions[i].y))
				# Each coat contains dark and light versions of one dye.
				if pixel.a < .99 or absf(pixel.h - COLORS[COATS[i]].h) > .01:
					return false
			return true
		244:
			return front_pixels == 100 if enabled else front_pixels < 100
		245:
			return image.get_pixel(200,120).a == 1. and image.get_pixel(20,20).a == (0. if enabled else 1.)
	return false


func verify_graph() -> bool:
	if dependency_order({0:[1],1:[0]}).size() != 0 or dependency_order({1:[3]}).size() != 0:
		return false
	if dependency_order({1:[2],0:[1],2:[]}) != [[2],[1],[0]]:
		return false
	if passes[2] <= passes[0] or (passes[1] == passes[0]) != enabled:
		return false
	if (slots[0] == slots[2]) != enabled or slots[1] == slots[2]:
		return false
	# Independently run a serial, non-aliased reference and require every
	# output pixel to survive both topological sorting and in-place reuse.
	var reference = []
	var task = ImagePass.new()
	for job in 3:
		var result = Image.create_empty(192,38,false,Image.FORMAT_RGBA8)
		task.render(job, result, reference[0] if job == CLOUDS_PASS else null)
		reference.append(result)
	reference[2].blend_rect(reference[1], Rect2i(0,0,192,38), Vector2i.ZERO)
	return reference[2].get_data() == composite.get_data()


func verify_lighting() -> bool:
	var deferred = enabled == (id == 251)
	var other = render_orbs(not deferred)
	var early = other if deferred else orb_result
	var late = orb_result if deferred else other
	if not early.g_buffer.is_empty() or late.g_buffer.size() != 3 or early.rejected == 0:
		return false
	if early.lit[0] <= 0 or early.lit[0] >= early.lit[1] or early.lit[1] >= early.lit[2]:
		return false
	if early.lit[2] != early.lit[3] or late.lit.slice(0,3) != [0,0,0] or late.lit[3] >= early.lit[3]:
		return false
	if early.z.get_data() != late.z.get_data():
		return false
	var visible = 0
	for y in 94:
		for x in 288:
			var z = late.z.get_pixel(x,y).r
			if z < 1.:
				visible += 1
				if absf(late.g_buffer[2].get_pixel(x,y).r - (1.-z)) > .005:
					return false
	if visible != late.lit[3] or visible < 8000:
		return false
	# G-buffer storage rounds normals once. Allow a single code value.
	var a = early.images[3].get_data()
	var b = late.images[3].get_data()
	for i in a.size():
		if absi(a[i]-b[i]) > 1:
			return false
	return true


func verify_visibility() -> bool:
	var other = raster_gem(not enabled)
	var visible = gem_result if enabled else other
	var full = other if enabled else gem_result
	if visible.hits != 2 or visible.face != full.face or visible.face != 1:
		return false
	var pixel = int(PICK.y)*108 + int(PICK.x)
	if visible.record.decode_u16(pixel*2) != visible.face+1 or visible.depth[pixel] >= 44.:
		return false
	if visible.record.size() != 108*90*2 or full.record.size() != 108*90*8:
		return false
	return (visible.evaluations < full.evaluations and visible.depth == full.depth
		and visible.image.get_data() == full.image.get_data())


func verify_positions() -> bool:
	if (memory.size() + appearance.size()) != 64 or read_offsets.size() != 8:
		return false
	if rows_used.size() != (1 if enabled else 4) or span_bytes != (32 if enabled else 200):
		return false
	for i in 4:
		var fields = runner_fields(i)
		if fields.size() != 14 or not read_color(fields,2).is_equal_approx(COLORS[i]):
			return false
		if read_offsets[2*i] != records[i]*4 or read_offsets[2*i+1] != records[i]*4+4:
			return false
		if enabled and read_offsets[2*i] != 8*i:
			return false
		var expected = wrapf(70. + 142*i + (f+1)*.28,15.,562.)
		if absf(memory[records[i]] - expected) > .01 or memory[records[i]+1] != 87:
			return false
	return true


func verify_implementation() -> bool:
	match id:
		143:
			if positions.size() != instances or instances == 0 or instances > 13:
				return false
			for point in positions:
				if point.x <= 14 or point.x >= 562:
					return false
			if enabled:
				return arguments.to_int32_array() == PackedInt32Array([6, instances, 0, 0])
			return arguments == PackedByteArray()
		235:
			if positions.size() != COATS.size() or fabrics.size() != 4:
				return false
			for i in fabrics.size():
				var fabric = fabrics[i]
				if fabric.get_width() != 24 + 2*i or fabric.get_height() != 30:
					return false
				if fabric.get_pixel(0,0).r >= COLORS[i].r:
					return false
			return COATS.count(0) == 2 and COATS.count(1) == 2 and COATS.count(2) == 2 and COATS.count(3) == 2
		236: return verify_graph()
		244:
			var state = sign_depth_state()
			var compare = RenderingDevice.COMPARE_OP_GREATER_OR_EQUAL if enabled else RenderingDevice.COMPARE_OP_LESS_OR_EQUAL
			if not state.enable_depth_test or not state.enable_depth_write or state.depth_compare_operator != compare:
				return false
			# Quantize projected depths to the same precision as the attachment.
			var ties = 0
			for x in 100:
				var z = distance_m + (x-50)*.009
				var front = .1/z
				var rear = .1/(z+.30)
				var depth = PackedFloat32Array([front, rear, 1.-front, 1.-rear])
				if depth[0] <= depth[1]:
					return false
				ties += int(depth[2] == depth[3])
			return ties > 0 and ties < 100
		245:
			var write = stencil_state(true)
			var read = stencil_state(false)
			return (write.enable_stencil and write.front_op_pass == RenderingDevice.STENCIL_OP_REPLACE
				and read.front_op_compare == RenderingDevice.COMPARE_OP_EQUAL
				and write.front_op_reference == read.front_op_reference and read.front_op_reference == 1
				and write.back_op_write_mask == 255 and read.back_op_write_mask == 0
				and read.back_op_compare_mask == 255)
		250,251: return verify_lighting()
		253: return verify_visibility()
		337: return verify_positions()
		142:
			for i in positions.size():
				if (i in visible_ids) != (positions[i].x >= 122 and positions[i].x < 454):
					return false
			return positions.size() == 24 and not visible_ids.is_empty()
		249: return camera_scene.pos == (pos if enabled else 0.)
		336:
			for search in paths:
				if search.finished > joined or search.started > search.finished or search.cost < paths[chosen].cost:
					return false
			return paths.size() == 3 and workers.size() == (3 if enabled else 1)
		338: return entities[2].p == Vector2(335,126) and loops.size() == (1 if enabled else 2)
	# The two drawing-only grid examples have no render state before _draw.
	return id in [237,238] and is_equal_approx(pos, (1.-cos(f*PI/120.))/2.)
