shader_type spatial;
render_mode unshaded, cull_disabled;

// Gloss enamel in a small virtual studio. The two light cards are fixed
// in world space. Sampling in the reflection direction exposes normal errors.
uniform int experiment;
uniform float sweep;
void fragment() {
	vec3 n = normalize(mat3(INV_VIEW_MATRIX) * NORMAL);
	vec3 p = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 r = reflect(-normalize(mat3(INV_VIEW_MATRIX) * VIEW), n);
	float angle = (experiment == 152) ? sweep : 1.05;
	vec3 lamp = normalize(vec3(sin(angle), .32, cos(angle)));
	float diffuse = max(dot(n, lamp), 0.);
	float edge = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0., 1.), 3.);
	vec3 coat = mix(vec3(.012,.095,.21),vec3(.026,.48,.58), .5 + .23*p.y);
	vec3 paint = coat * (.37 + .57*diffuse + .19*n.y) + vec3(.17,.37,.48)*edge;
	// Twin vertical light cards, plus a thin reflected horizon for the panel.
	float spot = max(0., dot(normalize(r.xz), lamp.xz/length(lamp.xz)));
	float spec = pow(spot, 42.) * (1.0 - smoothstep(.6,.92,abs(r.y)));
	if (experiment == 151) {
		float h = p.y - .12*p.x + 1.15*(r.y - .62*r.x) - sweep;
		spec = 1.0 - smoothstep(.074, .095, abs(h));
		spec += .35 * (1.0 - smoothstep(.013,.031,abs(h+.19)));
	}
	if (abs(n.y) > .98) {
		paint = vec3(.13,.46,.55);
		spec = 0.;
	}
	ALBEDO = paint + vec3(1.8,1.53,1.07)*spec;
}
