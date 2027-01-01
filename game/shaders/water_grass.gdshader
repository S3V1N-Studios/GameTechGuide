shader_type spatial;
render_mode cull_disabled;
uniform int lesson;
uniform bool effect;
uniform float clock;
uniform vec2 trail[16];
uniform float marker_weight = -1.;
uniform vec3 paint : source_color = vec3(.43,.79,.23);

void vertex() {
	float weight = marker_weight >= 0. ? marker_weight : UV.y;
	vec3 base = MODEL_MATRIX[3].xyz;
	vec2 bend = vec2(0.);
	if (lesson == 197 && effect) {
		float wave = base.x + .42 * base.z + 5.8 - 5.1 * mod(clock, 3.0);
		bend.x = .54 * weight * weight * exp(-.31 * wave * wave) * cos(wave * .85);
		VERTEX.y -= abs(bend.x) * .44;
	}
	if(lesson == 198 && effect) {
		bend.x = .98 * weight * weight * sin(clock * 3.62);
		VERTEX.y -= .14 * bend.x * bend.x;
	}
	if (lesson == 201 && effect) {
		float influence = 0.;
		vec2 push = vec2(0.);
		for(int i = 0; i < 16; i++) {
			vec2 delta = base.xz - trail[i];
			float strength = (1. - smoothstep(.23,.79,length(delta))) * (1. - float(i) / 16.);
			if(strength > influence) {
				influence = strength;
				push = normalize(delta + vec2(.001));
			}
		}
		bend = push * influence * weight * .42;
		VERTEX.y *= 1. - .72 * influence;
	}
	// Displacements are world-space, even on individually rotated clumps.
	VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(bend.x,0.,bend.y);
}

void fragment() {
	ALBEDO = paint * (.43 + .78 * UV.y);
	if (marker_weight >= 0.) {
		ALBEDO = vec3(.99,.48,.04);
		EMISSION = vec3(.66,.25,.02);
	} else {
		BACKLIGHT = paint * .55;
	}
	ROUGHNESS = .84;
}
