shader_type canvas_item;
render_mode unshaded;

uniform sampler2D harbor : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec3 rgb_gain = vec3(1.0);

// The non-HDR canvas stores display-encoded RGB. Apply the measured
// per-channel multipliers to linear light, then encode for display.
vec3 decode_rgb(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

vec3 encode_rgb(vec3 c) {
	return mix(12.92 * c, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
}

void fragment() {
	vec3 lit = textureLod(harbor, SCREEN_UV, 0.0).rgb;
	COLOR = vec4(encode_rgb(clamp(decode_rgb(lit) * rgb_gain, 0.0, 1.0)), 1.0);
}
