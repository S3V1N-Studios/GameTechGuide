shader_type canvas_item;
render_mode unshaded;

uniform float lamp;
uniform bool shine;

// Magnified courier lens. Both sides have the same iris pigment and diffuse
// response. A convex clear-coat highlight is the single shading switch.
void fragment() {
	vec2 p = (UV - vec2(.5, .51)) * vec2(576., 324.) / 122.;
	float r = length(p);
	vec3 light_dir = normalize(vec3(lamp * 1.6, -.87, 1.2));
	vec3 n = vec3(p, sqrt(max(0., 1. - dot(p,p))));
	float diffuse = max(0., dot(n, light_dir));
	vec3 rim = mix(vec3(.11,.2,.28), vec3(.045,.085,.137), smoothstep(.85, 1.75, r));
	vec3 color = mix(rim, vec3(.77,.42,.12), 1. - smoothstep(1.10,1.12,r));
	color = mix(color, vec3(.95,.68,.31), 1. - smoothstep(1.074,1.09,r));
	color = mix(color, vec3(.025,.061,.09), 1. - smoothstep(1.02,1.034,r));
	vec3 sclera = vec3(.67,.85,.84) * (.69 + .26 * diffuse) * (1.15 - .26 * r);
	color = mix(color, sclera, 1. - smoothstep(.96,.98,r));
	float angle = atan(p.y, p.x);
	float spokes = .39 + .14 * sin(angle * 67. + r * 5.) + .17 * sin(119. * angle - 7. * r)
		+ .10 * sin(193. * angle + 3. * r);
	vec3 pigment = mix(vec3(.035,.12,.18), vec3(.02,.56,.55), spokes * (.65 + .35 * diffuse));
	pigment += vec3(.04,.15,.12) * exp(-240. * pow(abs(r - .48), 2.));
	vec3 iris = mix(pigment, vec3(.025,.065,.094), smoothstep(.62,.75,r));
	iris = mix(vec3(.026,.052,.082), iris, smoothstep(.37,.4,r));
	color = mix(color, iris, 1. - smoothstep(.76,.77,r));
	if (shine && r < .95) {
		vec3 half_dir = normalize(light_dir + vec3(0., 0., 1.));
		float spec = max(0., dot(n, half_dir));
		color += vec3(.32,.51,.58) * pow(spec, 32.);
		color = mix(color, vec3(1.,1.,.965), smoothstep(.985,.992,spec));
	}
	COLOR = vec4(color, 1.);
}
