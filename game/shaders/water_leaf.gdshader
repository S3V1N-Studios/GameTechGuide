shader_type spatial;
render_mode unshaded, cull_disabled;
uniform int lesson;
uniform bool effect;
uniform vec3 light_direction;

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
		color += vec3(.6,1.37,.084) * back * (1. - .79 * veins) * (.85 + tip * .25);
	} else if (lesson == 204 && effect) {
		color += back * (vec3(.061,.4,.04) + vec3(.92,1.28,.13) * max(veins,rim));
	}
	ALBEDO = color;
}
