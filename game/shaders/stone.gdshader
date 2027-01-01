shader_type spatial;

uniform int mode;
uniform float clock;
uniform bool feature;
uniform int part;
uniform float amount;
uniform sampler2D field : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;

varying vec3 local;
varying vec3 world;
varying vec3 facing;

float hash(vec2 uv) {
	return fract(dot(sin(uv), vec2(345.674,543.452)));
}
float stone_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 a = smoothstep(0., 1., fract(p));
	return mix(mix(hash(cell), hash(cell + vec2(1., 0.)), a.x),
		mix(hash(cell + vec2(0., 1.)), hash(cell + vec2(1., 1.)), a.x), a.y);
}
float flecks(vec2 p) {
	return stone_noise(p*1.7)*.52 + stone_noise(p*4.2)*.29 + stone_noise(p*14.3)*.19;
}
float edge_distance(vec2 uv) {
	vec2 d = abs(fract(uv) - .5);
	return .5 - max(d.x, d.y);
}
float hollow(vec2 p) {
	vec2 d = (p - vec2(.36, -.14)) * vec2(.46, .68);
	vec2 e = (p - vec2(-2.05, .96)) * vec2(1.3, 1.86);
	return min(length(d), length(e)) + .41 * (flecks(p * .82) - .5);
}

void vertex() {
	if (mode == 239) {
		VERTEX.y += .32 * cos(VERTEX.x * 5.2 + clock * 4.4);
	}
	if (mode == 100) {
		VERTEX += NORMAL * (.255 * textureLod(field, UV, 0.).r);
	}
	if (mode == 134) {
		// Water fills the depression up to the same level as its rim.
		float h = .09 * (smoothstep(.46, 1., hollow(VERTEX.xz + vec2(0., 1.5))) - 1.);
		VERTEX.y += feature ? max(-.024, h) : h;
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	local = VERTEX;
	facing = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

// Shared brick profile. UV is in two-brick, two-row repeats.
float brick(vec2 uv) {
	vec2 b = uv * 2.;
	b.x += .5 * mod(floor(b.y), 2.);
	vec2 d = (.5 - abs(fract(b) - .5)) * vec2(1., .56);
	return .06 + .94 * smoothstep(.022, .08, min(d.x, d.y));
}
vec3 fired_clay(vec2 uv) {
	float n = flecks(uv * 5.);
	float h = brick(uv);
	return mix(vec3(.085,.064,.069), vec3(.63,.188,.072) * (.67 + n*.61), h);
}
vec2 trace_groove(vec2 uv, vec3 eye) {
	// Fixed layer budget. March from the brick tops until the ray lies
	// below the height field. Refine the first crossing along that ray.
	vec2 shift = vec2(-eye.x*.5, eye.y) * .128 / max(.2, eye.z);
	float lo = 0.;
	float hi = 0.;
	for (int i = 0; i < 36; i++) {
		hi += 1./36.;
		if (hi >= 1. - textureLod(field, uv + shift * hi, 0.).r) {
			break;
		}
		lo = hi;
	}
	for (int k = 0; k < 5; k++) {
		float t = (lo + hi) * .5;
		if (t >= 1. - textureLod(field, uv + shift * t, 0.).r) {
			hi = t;
		} else {
			lo = t;
		}
	}
	return uv + shift * hi;
}
vec3 soil(vec2 p) {
	float n = flecks(p * 3.);
	float rock = smoothstep(.74, .86, stone_noise(p * 21.));
	return mix(vec3(.21,.068,.03), vec3(.68,.39,.14), n) + rock * vec3(.23,.17,.095);
}
vec3 turf(vec2 p) {
	vec2 blade = vec2(p.x + .39*p.y, p.y) * vec2(39., 12.);
	float blade_tips = smoothstep(.48, .83, stone_noise(blade));
	return mix(vec3(.016,.074,.046), vec3(.153,.456,.055), flecks(p * 2.))
		+ vec3(.17,.25,.028) * blade_tips;
}

float blot(vec2 d) {
	d.y *= 1.53;
	float r = length(d) + .048 * (stone_noise(d * 22.) - .5);
	float mark = max(1. - smoothstep(.145, .18, r), 1. - smoothstep(.052, .079, length(d - vec2(.165,.1))));
	mark = max(mark, 1. - smoothstep(.019, .034, length(d - vec2(.245,-.01))));
	mark = max(mark, 1. - smoothstep(.023, .046, length(d - vec2(-.19,-.15))));
	return mark;
}
vec2 rnd(vec2 p) {
	return vec2(hash(p + vec2(2.21, 4.72)), hash(p.yx + vec2(91.4, 11.)));
}
float scatter(vec2 p) {
	float mask = 0.;
	// Search neighbors so a stamp can spill across either cell boundary.
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 cell = floor(p) + vec2(float(x), float(y));
			float count = floor(3. * hash(cell + vec2(8.31, -5.4)));
			for (int k = 0; k < 2; k++) {
				if (float(k) >= count) {
					break;
				}
				vec2 seed = cell + float(k) * 15.6;
				vec2 delta = p - cell - rnd(seed);
				if (length(delta) < .4) {
					float a = hash(seed + 20.7) * TAU;
					delta = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * delta;
					mask = max(mask, blot(delta * (.86 + .45 * hash(seed))));
				}
			}
		}
	}
	return mask;
}
vec3 shifted_sample(vec2 uv, vec2 cell, vec2 dx, vec2 dy) {
	return textureGrad(grain, uv + rnd(cell), dx, dy).rgb;
}
vec3 stochastic(vec2 uv) {
	// Barycentric blend of three independently offset texture reads. Grout
	// uses the original coordinates and never enters this computation.
	vec2 p = vec2(uv.x + uv.y*.55, uv.y*1.15) * 1.24;
	vec2 c = floor(p);
	vec2 t = fract(p);
	float step_dir = 1.;
	if (t.x + t.y > 1.) {
		c += 1.;
		t = 1. - t;
		step_dir = -1.;
	}
	vec3 w = vec3(1. - t.x - t.y, t);
	w *= w;
	w /= dot(w, vec3(1.));
	vec2 dx = dFdx(uv);
	vec2 dy = dFdy(uv);
	return w.x * shifted_sample(uv, c, dx, dy)
		+ w.y * shifted_sample(uv, c + vec2(step_dir, 0.), dx, dy)
		+ w.z * shifted_sample(uv, c + vec2(0., step_dir), dx, dy);
}
vec3 window_light(vec3 p, vec3 to_eye) {
	vec3 reflected = reflect(-to_eye, vec3(0., 1., 0.));
	float t = (-4. - p.z) / min(-.01, reflected.z);
	vec2 hit = abs(p.xy + reflected.xy * t - vec2(0., 1.8));
	float pane = (1. - smoothstep(1.91, 2., hit.x)) * (1. - smoothstep(1.20, 1.31, hit.y));
	pane *= smoothstep(.027, .09, abs(fract(hit.x + .5) - .5)) * smoothstep(.033, .08, hit.y);
	return mix(vec3(.03, .069, .11), vec3(1.53, .80, .28), pane);
}

void fragment() {
	vec2 uv = UV * vec2(8., 6.);
	float n = flecks(uv);
	float edge = edge_distance(uv);
	vec3 col = mix(vec3(.095,.055,.041), vec3(.57,.29,.12), smoothstep(.012,.038,edge));
	ROUGHNESS = .84;
	// Retain the workshop's original unrelated surface modes.
	if (mode == 240) {
		col = mix(vec3(.07,.41,.33),vec3(.88,.34,.038),smoothstep(.39,.51,n));
	} else if (mode == 64) {
		col *= smoothstep(.02,.11,edge);
	} else if (mode == 211 || mode == 212) {
		float cover = smoothstep(.65,.9,UV.y+n*.43);
		col = mix(col,vec3(.081,.276,.043)*(.47+n),cover);
	} else if (mode == 195) {
		float wet = smoothstep(.34,.59,n);
		col *= 1. - wet*.57;
		ROUGHNESS = mix(.93,.07,wet);
	} else if (mode == 98) {
		vec2 p = UV * vec2(2.18, 1.17);
		vec3 large = texture(field, p).xyz * 2. - 1.;
		vec3 fine = texture(grain, p * 8.).xyz * 2. - 1.;
		vec2 slopes = large.xy / large.z;
		if (feature) {
			slopes += fine.xy / fine.z;
		}
		NORMAL = normalize(NORMAL + TANGENT * slopes.x + BINORMAL * slopes.y);
		col = vec3(.042,.281,.29);
		ROUGHNESS = .32;
		METALLIC = .39;
	} else if (mode == 100) {
		// No normal-map switch. Only the vertex heights above differ.
		col = fired_clay(UV);
	} else if (mode == 101) {
		vec2 p = UV * 6. + vec2(0., .125);
		if (feature) {
			p = trace_groove(p, normalize(CAMERA_POSITION_WORLD - world));
		}
		float x = brick(p - vec2(.009,0.)) - brick(p + vec2(.009,0.));
		float y = brick(p - vec2(0.,.016)) - brick(p + vec2(0.,.016));
		NORMAL = normalize(NORMAL + TANGENT * 1.4 * x + BINORMAL * 1.4 * y);
		col = fired_clay(p);
	} else if (mode == 102 || mode == 103 || mode == 104) {
		float rock = flecks(local.xz * (mode == 104 ? 7. : 2.));
		col = mix(vec3(.34,.137,.044), vec3(.92,.61,.29), rock);
		if (mode == 103) {
			vec3 dist = COLOR.rgb / max(fwidth(COLOR.rgb), vec3(.0001));
			float wire = 1. - smoothstep(.20, 1.30, min(dist.x, min(dist.y, dist.z)));
			col = mix(col, vec3(.007,.028,.045), wire);
		}
	} else if (mode == 105) {
		vec3 p = (world + vec3(.17,.18,.16)) * vec3(.62,1.24,1.24);
		vec3 w = pow(abs(facing), vec3(5.));
		w /= dot(w, vec3(1.));
		col = fired_clay(p.xz);
		if (feature) {
			col = col * w.y + fired_clay(vec2(p.z * .5, p.y)) * w.x + fired_clay(p.xy) * w.z;
		}
	} else if (mode == 106) {
		if (part == 1) {
			float brush = stone_noise(uv * vec2(3., 55.));
			col = vec3(.77,.71,.57) * (.65 + brush * .49);
			METALLIC = .79;
			ROUGHNESS = .21 + .24 * brush;
		} else {
			vec2 p = UV - vec2(.5);
			p.y += p.x * .57 + .023 * sin(17. * p.x);
			float rip = abs(p.x) * 2.6 + abs(p.y) * 6.9 + .58 * (n - .5);
			float chip = length((p - vec2(.205,.136)) * vec2(10.,26.)) + .41 * (n-.5);
			float peel = min(rip, chip);
			if (feature && peel < 1.) {
				discard;
			}
			col = vec3(.012,.235,.254) * (.89 + .23*n);
			if (feature && peel < 1.076) {
				col *= .27;
			}
			ROUGHNESS = .43;
		}
	} else if (mode == 107) {
		vec2 p = UV * vec2(6., 3.33);
		float blend = feature ? smoothstep(.27, .73, UV.x + .26 * (flecks(p) - .5)) : step(.5, UV.x);
		col = mix(soil(p), turf(p), blend);
	} else if (mode == 108) {
		vec2 p = UV * vec2(4., 3.);
		vec3 slab = mix(vec3(.28,.239,.221), vec3(.68,.55,.46), n);
		float moss = smoothstep(.15, .86, COLOR.r + (n - .5) * .36);
		col = mix(slab, turf(p), moss);
	} else if (mode == 109 || mode == 132) {
		vec2 data = texture(field, UV).rg;
		float ridge = data.r;
		vec3 slab = mix(vec3(.072,.049,.044), vec3(.252,.306,.343), ridge) * (.5+n);
		if (mode == 109) {
			vec3 sand = vec3(.94,.594,.235) * (.72 + .56 * stone_noise(uv*30.));
			col = mix(slab, sand, data.g);
		} else {
			col = mix(slab * 1.68, vec3(.063,.027,.01) * (.37 + n), amount * data.g);
		}
	} else if (mode == 121) {
		float concrete = texture(field, UV).r;
		col = mix(vec3(.124,.15,.165), vec3(.65,.628,.565), concrete);
		if (feature) {
			vec2 p = UV * vec2(164., 100.);
			float pores = stone_noise(p * 2.);
			float fine = flecks(p * .72);
			col *= .71 + fine * .58;
			col *= 1. - .72 * smoothstep(.71,.857,pores);
		}
	} else if (mode == 124 || mode == 125 || mode == 126 || mode == 137) {
		vec2 p = UV * vec2(6., 3.);
		float tile = smoothstep(.008, .032, edge_distance(p));
		col = vec3(.53,.354,.216) * (.71 + n*.61);
		if (mode == 124 || mode == 126) {
			vec3 rock = texture(grain, p).rgb;
			if (mode == 126 && feature) {
				rock = stochastic(p);
			}
			col = rock * rock;
		} else if (mode == 125) {
			float stain = feature ? scatter(p) : blot(fract(p) - vec2(.44,.57));
			col = mix(col, vec3(.054,.036,.044), stain*.91);
		} else {
			vec2 q = fract(p);
			float phase = hash(floor(p) + vec2(9., 23.)) * TAU * amount;
			float veins = q.y * 15. + q.x * 7. + phase + 3.7 * flecks(q * 1.9 + phase * .34);
			float line = 1. - smoothstep(.02, .21, abs(sin(veins*.5)));
			col = mix(vec3(.105,.284,.262), vec3(.57,.80,.69), .5 + .5 * cos(veins));
			col = mix(col, vec3(.014,.059,.074), line);
		}
		if (mode != 124) {
			col = mix(vec3(.056,.043,.047), col, tile);
		}
	} else if (mode == 130) {
		float chips = flecks(world.xy * 9.);
		float wear = 0.;
		if (part == 1) {
			float corner = max(abs(local.x)/.24, abs(local.y)/.25);
			wear = smoothstep(.83, 1., corner + (chips - .46)*.87);
		} else {
			float hand = 1. - smoothstep(.37, .76, abs(local.y));
			wear = smoothstep(.76, 1.18, hand * .67 + chips);
		}
		wear *= feature ? 1. : 0.;
		col = mix(vec3(.014,.129,.169), vec3(.95,.537,.196), wear);
		ROUGHNESS = mix(.43, .68, wear);
		METALLIC = .22;
	} else if (mode == 131) {
		col = vec3(.548,.63,.634) * (.77 + .46*n);
		if (feature) {
			vec2 p = vec2(world.x + .38, .79 - world.y);
			float distance_to_bolt = length(p);
			float rust = 1. - smoothstep(.496, .726, distance_to_bolt + .19*(n-.5));
			for (int k = -1; k <= 1; k++) {
				float s = float(k);
				float drift = abs(p.x - .273*s - .017*sin(14.*p.y+s)) + (n-.5)*.084;
				float run = (1. - smoothstep(.018, .216 - .056*p.y, drift)) * smoothstep(.29, .52, p.y);
				rust = max(rust, run * (1. - smoothstep(1.08+.29*s, 2.29+.27*s, p.y)));
			}
			col = mix(col, mix(vec3(.187,.028,.012), vec3(.76,.187,.018), n), rust);
		}
	} else if (mode == 134) {
		vec2 p = world.xz;
		float joints = smoothstep(.009,.041,edge_distance(p * vec2(.85, 1.23)));
		col = mix(vec3(.048,.04,.04), vec3(.415,.353,.298) * (.68 + .64*flecks(p)), joints);
		if (feature) {
			float pool = 1. - smoothstep(.775, .845, hollow(p));
			col *= .50 - .45 * pool;
			EMISSION = window_light(world, normalize(CAMERA_POSITION_WORLD - world)) * pool;
			ROUGHNESS = mix(.47, .12, pool);
		}
	} else if (mode == 135) {
		float board = smoothstep(.01, .063, abs(fract((world.y + .02) * 6.) - .5));
		col = part == 1 ? vec3(.48,.118,.041) * (.51 + .49*board) : vec3(.048,.116,.179);
		if (part == 2) {
			col = vec3(.213,.105,.084);
		}
		float snow = smoothstep(.48,.79,facing.y) * (feature ? 1. : 0.);
		col = mix(col, vec3(.653,.747,.805) * (.82 + n*.31), snow);
	} else if (mode == 136) {
		vec2 p = UV * vec2(4., 5.);
		p.x += .5 * mod(floor(p.y), 2.);
		float gap = edge_distance(p);
		float raised = smoothstep(.021,.074,gap);
		col = mix(vec3(.092,.065,.042), vec3(.467,.369,.269) * (.59 + n*.76), raised);
		if (feature) {
			float damp = (1. - smoothstep(.26,.77,UV.x)) * smoothstep(.20,.87,UV.y);
			float moss = smoothstep(.05,.24, damp*.33 - gap + .23*(n-.43));
			col = mix(col, turf(p), moss);
		}
	}
	ALBEDO = col;
}
