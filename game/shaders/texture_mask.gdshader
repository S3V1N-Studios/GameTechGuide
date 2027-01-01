shader_type canvas_item;
render_mode unshaded;
// DEFINE_PACKED
uniform sampler2D first_mask : filter_linear, repeat_disable;
#ifndef PACKED
uniform sampler2D second_mask : filter_linear, repeat_disable;
uniform sampler2D third_mask : filter_linear, repeat_disable;
#endif
uniform int preview;
uniform float angle;

void fragment() {
#ifdef PACKED
	vec3 orm = texture(first_mask,UV).rgb;
#else
	vec3 orm = vec3(texture(first_mask,UV).r, texture(second_mask,UV).r, texture(third_mask,UV).r);
#endif
	if (preview >= 0) {
		COLOR = vec4(vec3(orm[preview]),1.0);
	} else {
		// A small brushed hatch under a moving lamp. Only the three material
		// properties come from textures. The curved face is procedural.
		vec2 p = UV*2.0-1.0;
		vec3 n = normalize(vec3(p.x,-p.y,1.35));
		vec3 l = normalize(vec3(angle,0.45,1.0));
		float highlight = pow(max(0.0,dot(n,normalize(l+vec3(0.0,0.0,1.0)))),mix(160.0,12.0,orm.g));
		vec3 base = mix(vec3(0.075,0.62,0.61),vec3(0.95,0.65,0.31),orm.b);
		vec3 result = base*(0.35+0.63*max(0.0,dot(n,l)))*orm.r;
		result += mix(vec3(1.0),base,orm.b)*highlight*(1.0-0.80*orm.g)*orm.r;
		COLOR = vec4(result,1.0);
	}
}
