extends RefCounted
## Both panels read one local-device run. All times are host elapsed times,
## including submit and sync for dispatches. Nothing is sent to the audio bus.
const SOURCE = """#version 450
layout(local_size_x=64) in;
layout(set=0,binding=0,std430) buffer Frame { vec4 pixel[]; };
layout(push_constant,std430) uniform Params { uint stage; } job;

float hash(vec2 p) {
	return fract(sin(dot(p,vec2(84.452,56.123))) * 3125.837);
}
void main(){
	uint i = gl_GlobalInvocationID.x;
	if(job.stage == 3) {
		// One invocation owns one mote. Integrate 121 fixed steps.
		vec4 p = pixel[i];
		for (uint j=1; j<=120; j++) {
			p.xy += p.zw;
			p.w += 0.014;
			pixel[j*512+i] = p;
		}
		return;
	}
	vec2 uv = vec2(i%512, i/512) / vec2(512,128);
	vec2 center = (uv-vec2(.72,.44))*vec2(4.,1.);
	if(job.stage == 0) {
		vec3 c = mix(vec3(.08,.11,.24),vec3(.97,.34,.16),uv.y);
		c += .54 * exp(-length(center)*3.);
		pixel[i] = vec4(length(center)<.23 ? vec3(1.,.85,.47) : c,1.);
	}
	if(job.stage == 1) {
		// March a strip of noisy, low clouds.
		float density = 0.;
		for(int s=1; s<=72; ++s){
			float u = float(s)*.019;
			vec2 q = uv*vec2(6.,11.)+u;
			float d = uv.y-.51+.14*sin(q.x*3.+u)+.1*cos(q.x*5.+u);
			density += max(.0,.24-abs(d))*hash(floor(q*11.));
		}
		pixel[i].rgb = mix(pixel[i].rgb,vec3(.98,.70,.57),min(.8,density*.34));
	}
	if(job.stage == 2) {
		float y = .76+.07*sin(uv.x*19.)+.03*cos(uv.x*55.);
		if(uv.y>y) pixel[i].rgb = vec3(.13,.26,.36);
		if(uv.y>.90+.05*cos(uv.x*13.)) pixel[i].rgb = vec3(.07,.14,.21);
	}
}
"""
static var results := {}


static func fire(rd: RenderingDevice, pipeline, uniforms, stage: int) -> int:
	var begin = Time.get_ticks_usec()
	var list = rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(list, pipeline)
	rd.compute_list_bind_uniform_set(list, uniforms, 0)
	rd.compute_list_set_push_constant(list, PackedInt32Array([stage]).to_byte_array(), 4)
	rd.compute_list_dispatch(list, 8 if stage == 3 else 1024, 1, 1)
	rd.compute_list_end()
	rd.submit()
	rd.sync()
	return Time.get_ticks_usec()-begin


static func make_particles() -> PackedFloat32Array:
	var p := PackedFloat32Array()
	p.resize(512*121*4)
	var rand := RandomNumberGenerator.new()
	rand.seed = 27103
	for j in 512:
		p[j*4] = rand.randf_range(59,168)
		p[j*4+1] = rand.randf_range(121,165)
		p[j*4+2] = rand.randf_range(1.1,3.)
		p[j*4+3] = rand.randf_range(-1.7,-.36)
	return p


static func animate(p: PackedFloat32Array):
	for i in 512:
		var x: float = p[i*4]
		var y: float = p[i*4+1]
		var dx: float = p[i*4+2]
		var dy: float = p[i*4+3]
		for j in range(1,121):
			x += dx
			y += dy
			dy += .014
			var offset = (512*j+i)*4
			p[offset] = x
			p[offset+1] = y
			p[offset+2] = dx
			p[offset+3] = dy


static func measure(id: int) -> Dictionary:
	if results.has(id):
		return results[id]
	if RenderingServer.get_rendering_device() == null:
		return {}
	var rd = RenderingServer.create_local_rendering_device()
	if rd == null:
		return {}
	var data := {"gpu":rd.get_device_name()}
	var source := RDShaderSource.new()
	source.source_compute = SOURCE
	var cache := {}
	var spirv: RDShaderSPIRV
	var costs = []
	for j in 2:
		var start = Time.get_ticks_usec()
		if not cache.has(SOURCE):
			cache[SOURCE] = rd.shader_compile_spirv_from_source(source, false)
		spirv = cache[SOURCE]
		costs.append(Time.get_ticks_usec()-start)
	if not spirv.compile_error_compute.is_empty():
		push_error(spirv.compile_error_compute)
		rd.free()
		return {}
	data.compile = costs
	var shader = rd.shader_create_from_spirv(spirv)
	var bytes := PackedByteArray()
	if id == 241:
		var cpu = make_particles()
		bytes = cpu.to_byte_array()
		var start = Time.get_ticks_usec()
		animate(cpu)
		data.cpu_us = Time.get_ticks_usec()-start
		data.cpu = cpu
	else:
		bytes.resize(512*128*16)
	var buffer = rd.storage_buffer_create(bytes.size(), bytes)
	var bind := RDUniform.new()
	bind.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
	bind.binding = 0
	bind.add_id(buffer)
	var uniforms = rd.uniform_set_create([bind], shader, 0)
	# Time creating a single actual pipeline. #231 replays the same measured
	# calls at different points, so the driver cannot favor the second panel.
	var begin = Time.get_ticks_usec()
	var pipeline = rd.compute_pipeline_create(shader)
	data.pipeline_us = Time.get_ticks_usec()-begin
	if id == 241:
		data.gpu_us = fire(rd, pipeline, uniforms, 3)
		data.positions = rd.buffer_get_data(buffer).to_float32_array()
		var diff = 0.0
		for j in data.positions.size():
			diff = maxf(diff, absf(data.positions[j] - data.cpu[j]))
		data.error = diff
	else:
		if id == 227:
			# Warm the same pipeline once before profiling the three stages.
			fire(rd, pipeline, uniforms, 0)
		var times = []
		for j in 3:
			times.append(fire(rd, pipeline, uniforms, j))
		data.times = times
		var img = Image.create_from_data(512,128,false,Image.FORMAT_RGBAF,rd.buffer_get_data(buffer))
		img.convert(Image.FORMAT_RGBA8)
		data.image = ImageTexture.create_from_image(img)
	for handle in [pipeline, uniforms, buffer, shader]:
		rd.free_rid(handle)
	rd.free()
	print("BUDGET ",id, " GPU ", data.gpu, " compile+reuse us ",costs, " pipeline us ", data.pipeline_us,
		" passes us ", data.get("times", []), " CPU/GPU dust us ", data.get("cpu_us",0),"/",data.get("gpu_us",0),
		" max component error ",data.get("error",0.0))
	results[id] = data
	return data
