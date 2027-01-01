shader_type spatial;
uniform bool caustics;
uniform sampler2D irradiance : repeat_enable, filter_linear;
uniform float pool_period = 1.;
varying vec2 floor_position;

void vertex() {
	floor_position = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz;
}

void fragment() {
	vec2 p = floor_position;
	vec2 tile = abs(fract(p * 1.22) - .5);
	float seam = smoothstep(.467,.49,max(tile.x,tile.y));
	float tint = .5 + .5 * sin(dot(floor(p * 1.22), vec2(13.,87.)));
	ALBEDO = mix(vec3(.047,.29,.36), vec3(.126,.46,.45), tint) * (1. - .7 * seam);
	ROUGHNESS = .88;
	if (caustics) {
		// The red channel stores incident energy per unit area on the bed.
		float gain = texture(irradiance, p / pool_period).r;
		ALBEDO *= gain;
	}
}
