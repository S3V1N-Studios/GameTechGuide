shader_type spatial;
uniform bool caustics;
uniform float clock;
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
		vec2 q = p * 1.52 + vec2(clock * .32, -.22 * clock);
		q += .17 * sin(q.yx * 2. + clock) + .06 * cos(q * 4. - clock);
		float d1 = 8.;
		float d2 = 8.;
		for(int y = -1; y <= 1; y++) {
			for(int x = -1; x <= 1; x++) {
				vec2 offset = vec2(float(x),float(y));
				vec2 key = floor(q) + offset;
				vec2 phase = vec2(dot(key, vec2(36.,85.)), dot(key, vec2(91.,24.)));
				float d = length(offset + .5 + .38 * sin(phase + clock) - fract(q));
				d2 = min(d2, max(d1, d));
				d1 = min(d1, d);
			}
		}
		// Apply the light web to tile albedo so the rock casts a real shadow.
		ALBEDO += vec3(.95,1.74,1.43) * (1. - smoothstep(.016, .175, d2 - d1));
	}
}
