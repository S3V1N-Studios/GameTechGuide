shader_type spatial;
render_mode unshaded, cull_disabled;
uniform int lesson;
uniform bool effect;
uniform vec3 light_direction;
uniform sampler2D transmission : repeat_disable, filter_linear;
uniform float max_path_mm = 3.;
uniform vec3 disk_samples[12];
uniform vec3 disk_center;
uniform vec3 light_weight;
varying vec3 leaf_position;

void vertex() {
	leaf_position = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

// A single sheet. The first lesson changes only whether its back face is drawn.
void fragment() {
	if(lesson == 117 && !effect && !FRONT_FACING) {
		discard;
	}
	float across = abs(UV.x * 2. - 1.);
	float tip = UV.y;
	float main_vein = 1. - smoothstep(.012, .039, across);
	float branches = abs(fract(8. * tip - 1.36 * across + .31 * across * across) - .5);
	float veins = max(main_vein, .75 * (1. - smoothstep(.009,.067, branches)));
	float rim = smoothstep(.89,.994,across);
	vec3 normal = normalize((INV_VIEW_MATRIX * vec4(NORMAL,0.)).xyz);
	if(!FRONT_FACING) {
		normal = -normal;
	}
	float face = max(0., dot(normal,light_direction));
	float back = max(0., -dot(normal,light_direction));
	vec3 tint = mix(vec3(.067,.38,.059),vec3(.235,.62,.064),tip);
	tint *= 1. - .22 * across + .31 * veins;
	vec3 color = tint * (.15 + .91 * face);
	if(lesson == 117) {
		// Deal with either renderer normal convention on a two-sided leaf.
		color = tint * (.56 + .46 * abs(dot(normal,light_direction)));
	} else if (lesson == 203 && effect) {
		// Integrate back illumination from a disk. The path through the
		// sheet grows at grazing angles and through the thicker veins.
		float mm = .16 + .065 * across + .72 * veins;
		float width = float(textureSize(transmission, 0).x);
		for (int i = 0; i < 12; i++) {
			vec3 delta = disk_center + disk_samples[i] - leaf_position;
			float square_distance = dot(delta, delta);
			vec3 to_lamp = delta * inversesqrt(square_distance);
			float incidence = max(0., -dot(normal, to_lamp));
			float emission = max(0., -to_lamp.z);
			float path = mm / max(.001, incidence);
			float u = (clamp(path / max_path_mm, 0., 1.) * (width - 1.) + .5) / width;
			vec3 transmittance = textureLod(transmission, vec2(u,.5), 0.).rgb;
			color += light_weight * transmittance * (incidence * emission / square_distance);
		}
	} else if (lesson == 204 && effect) {
		color += back * (vec3(.061,.4,.04) + vec3(.92,1.28,.13) * max(veins,rim));
	}
	ALBEDO = color;
}
