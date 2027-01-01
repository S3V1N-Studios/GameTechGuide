shader_type canvas_item;
render_mode unshaded;
uniform bool volume;
uniform float flight;

float lattice(vec3 p) {
	p = fract(p * vec3(.1031, .1030, .0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3(vec3 p) {
	vec3 b = floor(p);
	vec3 f = smoothstep(vec3(0.), vec3(1.), fract(p));
	return mix(
		mix(mix(lattice(b), lattice(b + vec3(1,0,0)), f.x),
			mix(lattice(b + vec3(0,1,0)), lattice(b + vec3(1,1,0)), f.x), f.y),
		mix(mix(lattice(b + vec3(0,0,1)), lattice(b + vec3(1,0,1)), f.x),
			mix(lattice(b + vec3(0,1,1)), lattice(b + vec3(1,1,1)), f.x), f.y), f.z);
}

float density(vec3 p) {
	float d = 1. - abs(p.y) * .64;
	float detail = noise3(p * .93) * .71 + noise3(p * 2.65) * .29;
	return smoothstep(.31, .67, d + detail - .81);
}

void fragment() {
	vec2 uv = vec2((UV.x - .5) * 1.78, .5 - UV.y);
	vec3 eye = vec3(flight * 1.7, mix(-2.4, 2.4, flight), flight * 6.);
	vec3 ray = normalize(vec3(uv.x, uv.y + .18 - .33 * flight, 1.));
	vec3 light = normalize(vec3(.54, .44, 1.));
	float sun = max(dot(ray, light), 0.);
	vec3 sky = mix(vec3(.96, .86, .71), vec3(.12, .47, .76), smoothstep(-.27, .59, ray.y));
	sky += vec3(1., .9, .7) * (pow(sun, 300.) + .35 * pow(sun, 24.));
	if (ray.y < -.015) {
		float t = (-5. - eye.y) / ray.y;
		float hills = noise3((eye + t * ray) * .3);
		sky = mix(sky, mix(vec3(.22,.43,.48), vec3(.46,.63,.46), hills), smoothstep(.015,.57,-ray.y));
	}
	if (!volume) {
		// The same flight crosses one infinitesimally thin painted sheet.
		float t = -eye.y / (ray.y + .00001);
		if (t > .0 && t < 55.) {
			vec3 p = eye + ray * t;
			float d = density(p + vec3(0.,.36,0.));
			sky = mix(sky, mix(vec3(.64,.74,.85), vec3(1.,.98,.94), d), d);
		}
	} else {
		vec3 acc = vec3(0.);
		float transmittance = 1.;
		for (int i = 0; i < 64; i++) {
			float t = float(i) * .22 + .08;
			vec3 p = eye + ray * t;
			if (abs(p.y) > 1.64) { continue; }
			float d = density(p);
			if (d < .001) { continue; }
			float shadow = .61 * density(p + light * .39) + .39 * density(p + light * .92);
			vec3 shade = mix(vec3(1., .98, .92), vec3(.40, .56, .72), shadow);
			shade += vec3(.18,.14,.10) * max(.0, p.y);
			float a = 1. - exp(-d * .46);
			acc += shade * transmittance * a;
			transmittance *= 1. - a;
			if (transmittance < .012) { break; }
		}
		sky = acc + sky * transmittance;
	}
	COLOR = vec4(sky, 1.);
}
