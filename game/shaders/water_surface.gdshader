shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D bed : hint_depth_texture, repeat_disable, filter_nearest;
uniform float clock;
uniform int lesson;
uniform bool effect;
varying vec2 world;
varying float height;
varying float slope;
varying float breaker;

// Distance to the nearest two moving cell centers for beads and broken films.
vec2 cells(vec2 p, float t) {
	vec2 nearest = vec2(2.);
	for(int y = -1; y <= 1; y++){
		for(int x = -1; x <= 1; x++){
			vec2 q = vec2(float(x), float(y));
			vec2 cell = floor(p) + q;
			vec2 seed = vec2(dot(cell, vec2(78.5, 9.1)), dot(cell, vec2(17.7, 34.4)));
			vec2 d = q + .5 + .34 * sin(seed + t) - fract(p);
			float r = length(d);
			nearest.y = min(nearest.y, max(nearest.x, r));
			nearest.x = min(nearest.x, r);
		}
	}
	return nearest;
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz;
	height = 0.;
	slope = 0.;
	breaker = 0.;
	if ((lesson == 186 && effect) || lesson == 367) {
		// Same particle orbit as water.gd. Compress the front of the crest.
		float a = 1.55 * world.x - 3.55 * clock;
		VERTEX.x += .34 * cos(a);
		height = .43 * sin(a);
		slope = .6665 * cos(a) / (1. - .527 * sin(a));
	}
	if (lesson == 191) {
		// Bed rises at 0.32 m per metre. Increasing the phase gradient slows
		// each crest in shallower water, then its amplitude collapses.
		float depth = (2.5 - world.x) * .32;
		float shoal = effect ? 1. - smoothstep(.03, 1.35, depth) : 0.;
		float run = max(0., 1.35 - depth);
		float phase = world.x * 2.55 - 4.5 * clock + (effect ? 2.85 * run * run : 0.);
		float crest = sin(phase);
		float peak = mix(crest, 2. * pow(.5 + .5 * crest, 2.6) - 1., shoal);
		float wash = effect ? smoothstep(-.04, .37, depth) : 1.;
		height = (.12 + .095 * shoal) * peak * wash;
		slope = cos(phase) * (.4 + shoal * .42);
		breaker = shoal * smoothstep(-.08, .7, crest) * (1. - smoothstep(.54, .84, depth));
	}
	VERTEX.y += height;
}

void fragment() {
	vec2 p = world;
	float t = clock;
	float fleck = sin(5. * p.x + 3. * p.y + t) + sin(11. * p.y + 2. * sin(3. * p.x - t));
	vec3 water = mix(vec3(.009,.10,.19), vec3(.025,.44,.48), .5 + .038 * fleck);
	if (lesson == 186 || lesson == 367 || lesson == 191) {
		float intensity = .37 + .44 * height - .43 * slope + .017 * fleck;
		if(lesson == 191){
			intensity += .22 * smoothstep(-2., 2., p.x);
		}
		water = mix(vec3(.006,.077,.163), vec3(.04,.62,.56), clamp(intensity, 0., 1.));
		water += vec3(.32,.48,.42) * smoothstep(.7, .85, intensity);
		if(lesson == 191 && effect && breaker > .02) {
			vec2 bead = cells(p * 6. - vec2(t, 0.), t * 3.);
			float lace = 1. - smoothstep(.05, .33, bead.y - bead.x);
			water = mix(water, vec3(1.2), breaker * (.48 + .52 * lace));
		}
	}
	if(lesson == 189 || lesson == 193 || lesson == 194){
		vec2 uv = SCREEN_UV;
		float z = texture(bed, uv).r;
		vec4 view = INV_PROJECTION_MATRIX * vec4(uv * 2. - 1., z, 1.);
		float path = length(view.xyz / view.w - VERTEX);
		if (lesson == 189) {
			vec2 offset = vec2(.046 * sin(p.y * 4.2 + 3.2 * t) + .012 * fleck, .012 * cos(5. * p.y + t));
			if (effect) {
				vec2 sample_uv = uv + offset * smoothstep(0., .44, path);
				// Reject a sample from the part of the pole above the waterline.
				float sz = texture(bed, sample_uv).r;
				vec4 v = INV_PROJECTION_MATRIX * vec4(sample_uv * 2. - 1., sz, 1.);
				if ((INV_VIEW_MATRIX * (v / v.w)).y < 0.) {
					uv = sample_uv;
				}
			}
			water = mix(texture(scene, uv).rgb, water, .31);
		}
		if (lesson == 193) {
			// Exponential attenuation over the actual camera ray below water.
			vec3 tint = exp(-vec3(1.4,.55,.34) * (effect ? path : 1.35));
			water = mix(vec3(.002,.044,.09), texture(scene, uv).rgb, tint);
		}
		if (lesson == 194) {
			float waves = smoothstep(.68, 1.65, t);
			uv.x += waves * .017 * fleck;
			uv.y += waves * .007 * sin(p.y * 14. + 2. * t);
			water = vec3(.029,.22,.31) + .012 * fleck * waves;
			if (effect) {
				water = mix(water, texture(scene, uv).rgb, .74);
			}
		}
	}
	if(lesson == 190 && effect) {
		float edge = length(p) - 1.;
		float pulse = .5 + .5 * sin(5. * t - 11. * edge + fleck * .55);
		float band = 1. - smoothstep(.07, .27 + .24 * pulse, edge);
		vec2 bead = cells((p * (1. + .05 * sin(4. * t))) * 6.6, 1.75 * t);
		float film = 1. - smoothstep(.025, .17, bead.y - bead.x);
		float dot_foam = 1. - smoothstep(.04, .2, bead.x);
		float fade = .46 + .53 * pulse;
		water = mix(water, vec3(1.6,1.9,1.9), band * max(film, dot_foam) * fade);
	}
	if(lesson == 196) {
		float age = t - .5;
		water = vec3(.014,.205,.307) + .01 * sin(3. * p.x + 4. * p.y);
		if(effect && age > 0.) {
			float front = length(p) - age * 1.86;
			float decay = smoothstep(-1.4, -.4, front) * (1. - smoothstep(.02, .19, front));
			decay *= 1. - smoothstep(.78, 2.14, age);
			float ring = sin(17. * front);
			water += decay * (vec3(.39,.88,.85) * pow(max(0., ring), 3.)
				- vec3(.01,.15,.19) * max(0., -ring));
		}
	}
	ALBEDO = water;
}
