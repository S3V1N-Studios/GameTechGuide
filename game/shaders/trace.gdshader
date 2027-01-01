shader_type canvas_item;
render_mode unshaded;

// One-pixel camera rays, analytic spheres and planes. Mode sign selects A or B.
// Scene geometry, seeds, camera and timing are identical within each pair.
uniform vec3 eye;
uniform vec3 forward;
uniform int mode;
uniform float phase;
uniform int paths;
uniform float gloss;

const int FLOOR = 7;
const int BACK = 8;
const int RED_WALL = 9;
const int BEACON = 10;
const float FAR = 80.0;
const vec3 Y = vec3(0., 1., 0.);

float random_value(vec2 v) {
	vec3 h = fract(v.xyx * vec3(.1031, .1030, .0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.x + h.y) * h.z);
}

vec3 camera_ray(vec2 pixel) {
	vec2 uv = (pixel - vec2(288., 162.)) * vec2(1., -1.) / 385.;
	vec3 right = normalize(cross(forward, Y));
	return normalize(forward + right * uv.x + cross(right, forward) * uv.y);
}

vec4 sphere(int index) {
	int scene = abs(mode);
	if (scene == 53) { return vec4(0., 1.12, 0., .81); }
	if (scene == 60) {
		if (index == 0) { return vec4(-1.99, .89, 1.14, .89); }
		if (index == 1) { return vec4(-.15, .61, .35, .61); }
		return vec4(1.28, .44, .89, .44);
	}
	if (scene == 71 || scene == 88) {
		if (index == 0) { return vec4(-1.38, .7, -.58, .7); }
		if (index == 1) { return vec4(.18, .93, -.8, .93); }
		return vec4(1.5, .53, .13, .53);
	}
	if (scene == 83) { return vec4(-.38, 1., 0., 1.); }
	if (scene == 84) {
		if (index == 0) { return vec4(0., 1.35, 0., 1.21); }
		return vec4(index == 1 ? -1.11 : 1.11, 1.31, -.04, .36);
	}
	if (scene == 85) { return vec4(-1.52, .61, -.51, .61); }
	if (scene == 89) { return vec4(.12, 1.2, 0., 1.2); }
	return vec4(0., 1.09, 0., 1.09);
}

// The striped red beacon is entirely behind the primary camera for both tests.
vec4 marker() {
	float pan = phase * 2. - 1.;
	if (abs(mode) == 84) { return vec4(pan * 5.7, 2.45, 6.8, 2.4); }
	return vec4(pan * 2., 1.48 + .48 * sin(phase * PI), 5.85, .97);
}

float sphere_hit(vec3 o, vec3 d, vec4 ball) {
	vec3 v = o - ball.xyz;
	float b = dot(v, d);
	float h = b * b - dot(v, v) + ball.w * ball.w;
	if (h < 0.) { return FAR; }
	float t = -b - sqrt(h);
	return t > .001 ? t : FAR;
}

float intersect(vec3 o, vec3 d, out int obj) {
	int scene = abs(mode);
	float dist = FAR;
	obj = -1;
	if (d.y < -.0001 && o.y > 0. && -o.y / d.y < dist) {
		dist = -o.y / d.y;
		obj = FLOOR;
	}
	if (scene == 71 || scene == 83 || scene == 86 || scene == 88) {
		if (d.z < -.0001 && (-3.4 - o.z) / d.z < dist) {
			dist = (-3.4 - o.z) / d.z;
			obj = BACK;
		}
	}
	if (scene == 83 && d.x < -.0001 && (-1.65 - o.x) / d.x < dist) {
		dist = (-1.65 - o.x) / d.x;
		obj = RED_WALL;
	}
	int count = (scene == 60 || scene == 71 || scene == 84 || scene == 88) ? 3 : 1;
	for (int j = 0; j < count; j++) {
		float t = sphere_hit(o, d, sphere(j));
		if (t < dist) {
			dist = t;
			obj = j;
		}
	}
	return dist;
}

vec3 normal_at(vec3 p, int obj) {
	if (obj == FLOOR) { return Y; }
	if (obj == BACK) { return vec3(0., 0., 1.); }
	if (obj == RED_WALL) { return vec3(1., 0., 0.); }
	if (obj == BEACON) { return normalize(p - marker().xyz); }
	return normalize(p - sphere(obj).xyz);
}

float checker(vec2 p) {
	return mod(floor(p.x) + floor(p.y), 2.);
}

vec3 paint(vec3 p, int obj) {
	int scene = abs(mode);
	if (obj == RED_WALL) { return vec3(.95, .026, .009); }
	if (obj == BACK) {
		if (scene == 86) {
			return mix(vec3(.024, .085, .18), vec3(1.15, .86, .49), checker(p.xy * 1.59));
		}
		if (scene == 83) { return vec3(.31, .42, .51); }
		return vec3(.033, .095, .18);
	}
	if (obj == FLOOR) {
		if (scene == 71) { return vec3(.052, .11, .17); }
		if (scene == 83 || scene == 88) { return vec3(.69, .72, .74); }
		if (scene == 89) { return vec3(.23, .3, .37); }
		if (scene == 113 || scene == 273) { return vec3(.051, .104, .167); }
		float tile = checker(p.xz * 1.32);
		if (scene == 86) { return mix(vec3(.024, .085, .18), vec3(1.15, .86, .49), tile); }
		return mix(vec3(.72, .67, .54), vec3(.29, .39, .48), tile);
	}
	if (scene == 83) { return vec3(.85); }
	if (scene == 84) {
		if (obj > 0) { return vec3(.028, .091, .15); }
		vec3 n = normal_at(p, obj);
		return abs(n.y) > .55 ? vec3(.97, .4, .029) : vec3(.031, .078, .14);
	}
	if (scene == 53 || scene == 85) {
		return abs(p.y - sphere(0).y) < .075 ? vec3(.97, .92, .69) : vec3(1., .39, .013);
	}
	if (scene == 113) { return vec3(.46, .55, .62); }
	if (scene == 273) { return vec3(.01, .42, .47); }
	if (scene == 89) { return vec3(.034, .31, .44); }
	if (obj == 0) { return vec3(.89, .071, .031); }
	if (obj == 1) { return vec3(.019, .55, .42); }
	return vec3(1., .43, .043);
}

vec3 sky(vec3 d) {
	return mix(vec3(.35, .56, .79), vec3(.027, .091, .24), smoothstep(-.14, .36, d.y));
}

vec3 lamp() {
	float pan = phase * 2. - 1.;
	int scene = abs(mode);
	if (scene == 53) { return vec3(4.45 * pan, 4.55, -2.6); }
	if (scene == 83) { return vec3(2.52, 3.6, 2.47); }
	if (scene == 85) { return vec3(2.7 * pan, 8., 10.); }
	if (scene == 273) { return vec3(4.35 * pan, 2.89, 2.73); }
	return vec3(-2.8, 4.5, 3.4);
}

bool shadow_test(vec3 p, vec3 n) {
	vec3 origin = p + n * .003;
	vec3 to_lamp = lamp() - origin;
	vec3 ray = normalize(to_lamp);
	// A fence of vertical slats stands behind the camera at z = 4.5.
	if (mode == 85 && origin.z < 4.5) {
		vec3 at_fence = origin + ray * ((4.5 - origin.z) / ray.z);
		if (at_fence.y < 6.3 && fract(at_fence.x / .76) < .36) { return true; }
	}
	int blocker;
	return intersect(origin, ray, blocker) < length(to_lamp);
}

vec3 direct(vec3 p, vec3 d, int obj) {
	int scene = abs(mode);
	vec3 n = normal_at(p, obj);
	vec3 l = normalize(lamp() - p);
	float diffuse = max(dot(n, l), 0.);
	float half_cos = max(dot(normalize(l - d), n), 0.);
	float specular = obj < FLOOR ? .58 * pow(half_cos, 58.) : 0.;
	if (scene == 273) {
		specular = mode > 0 && obj == 0 ? 1.85 * pow(half_cos, gloss) : 0.;
	}
	if ((scene == 71 || scene == 88) && obj == BACK && p.y > .25 && p.y < 2.95
			&& abs(p.x) < 3.8 && fract(p.x * .67 + .25) > .32) {
		return vec3(2.4, 1.45, .56);
	}
	if (scene == 60 || scene == 89) {
		// Broad ambient illumination isolates contact occlusion from cast shadows.
		return paint(p, obj) * (.47 + .59 * diffuse) + vec3(specular);
	}
	float ambient = scene == 83 ? .045 : .15;
	if (mode != -53 && mode != -85 && shadow_test(p, n)) {
		diffuse = 0.;
		specular = 0.;
	}
	return paint(p, obj) * (ambient + diffuse) + vec3(specular);
}

vec3 hemisphere(vec3 n, vec2 seed) {
	// Cosine-weighted diffuse sampling cancels the Lambertian cosine and pi.
	vec3 x = normalize(cross(n, abs(n.y) > .95 ? vec3(1., 0., 0.) : Y));
	float z = sqrt(random_value(seed));
	float angle = TAU * random_value(-seed.yx);
	return n * z + (x * cos(angle) + cross(n, x) * sin(angle)) * sqrt(max(0., 1. - z * z));
}

vec3 bounce(vec3 p, vec3 n, vec2 seed) {
	int count = mode == 83 ? 48 : paths;
	vec3 sum = vec3(0.);
	vec3 origin = p + n * .003;
	for (int j = 0; j < count; j++) {
		// Recompute a growing prefix of the same sequence for frame-exact replays.
		vec3 ray = hemisphere(n, seed + vec2(float(j) * 12.3, 127. + float(j)));
		int obj;
		float t = intersect(origin, ray, obj);
		if (mode == 83 && obj != RED_WALL) { continue; }
		sum += obj < 0 ? sky(ray) : direct(origin + ray * t, ray, obj);
	}
	return sum / float(count);
}

float contact(vec3 p, vec3 n, vec2 pixel, int count) {
	float total = 0.;
	for (int j = 0; j < count; j++) {
		vec3 ray = hemisphere(n, pixel + vec2(91.7, 3.27) * float(j));
		int obj;
		float t = intersect(p + n * .003, ray, obj);
		total += smoothstep(.01, 1.92, t);
	}
	return .085 + .915 * total / float(count);
}

float filtered_floor(vec2 pixel) {
	float sum = 0.;
	float weight = 0.;
	for (int a = -2; a <= 2; a++) {
		for (int b = -2; b <= 2; b++) {
			vec2 q = pixel + vec2(float(a), float(b));
			vec3 ray = camera_ray(q);
			int obj;
			float t = intersect(eye, ray, obj);
			// Filter the same single-sample floor buffer as A, excluding the silhouette.
			if (obj != FLOOR) { continue; }
			float w = exp(-.29 * float(a * a + b * b));
			sum += w * contact(eye + ray * t, Y, q, 1);
			weight += w;
		}
	}
	return sum / max(.0001, weight);
}

vec3 distant(vec3 o, vec3 d) {
	int j;
	float t = intersect(o, d, j);
	return j < 0 ? sky(d) : direct(o + d * t, d, j);
}

vec3 rear_scene(vec3 o, vec3 ray, bool include_beacon) {
	float t = include_beacon ? sphere_hit(o, ray, marker()) : FAR;
	float ground = ray.y < -.0001 ? -o.y / ray.y : FAR;
	if (t < ground && t < FAR) {
		vec3 n = normal_at(o + t * ray, BEACON);
		vec3 color = abs(n.y) < .115 ? vec3(1.7, 1.49, 1.15) : vec3(2., .011, .007);
		return color * (.33 + .82 * max(dot(n, normalize(vec3(-.7, .66, -.94))), 0.));
	}
	if (abs(mode) == 72 && ground < FAR) {
		return mix(vec3(.085, .13, .19), vec3(.21, .29, .38), checker((o + ground * ray).xz));
	}
	return sky(ray) + vec3(.65) * pow(max(0., 1. - abs(ray.y)), 12.);
}

vec3 mirror(vec3 ray, vec2 pixel) {
	// A brief rear view establishes the moving target's location in both panels.
	if (phase < .53 && pixel.x > 416. && pixel.x < 564. && pixel.y > 10. && pixel.y < 84.) {
		vec2 uv = (pixel - vec2(490., 47.)) / vec2(74., 37.);
		if (max(abs(uv.x), abs(uv.y)) > .94) { return vec3(3., 1.23, .09); }
		return rear_scene(eye, normalize(vec3(-uv.x * 1.35, -uv.y * .675, 1.)), true);
	}
	vec3 p = eye - ray * (eye.z / ray.z);
	vec2 rim = abs(p.xy - vec2(0., 1.6)) - vec2(2.04, 1.02);
	float frame = length(max(rim, vec2(0.))) + min(max(rim.x, rim.y), 0.) - .13;
	if (frame > .085) { return vec3(.019, .044, .08); }
	if (frame > 0.) { return vec3(.99, .43, .063) * (.9 - .13 * p.y); }
	return rear_scene(p, reflect(ray, vec3(0., 0., 1.)), mode > 0);
}

vec3 water(vec3 d) {
	// The same flat sheet and sky from almost overhead to a grazing view.
	vec3 reflected = d.y < 0. ? reflect(d, Y) : d;
	vec3 sky_tint = mix(vec3(3.8, 1.42, .5), vec3(.24, .7, 1.4), smoothstep(0., .39, abs(d.y)));
	float disc = length(reflected.xy - vec2(.24, .109));
	sky_tint += vec3(12., 7., 2.) * (1. - smoothstep(.064, .067, disc));
	if (d.y >= 0.) { return sky_tint; }
	vec3 p = eye - d * (eye.y / d.y);
	float tile = checker(p.xz * 1.25);
	float fade = 1. - smoothstep(7., 22., distance(eye, p));
	vec3 pool = mix(vec3(.009, .17, .21), vec3(.019, .43, .36), .5 + (tile - .5) * fade);
	float reflected_fraction = mode < 0 ? .025 : .025 + .975 * pow(1. + d.y, 5.);
	return mix(pool, sky_tint, reflected_fraction);
}

vec3 trace_ray(vec3 d, vec2 pixel) {
	int scene = abs(mode);
	if (scene == 72) { return mirror(d, pixel); }
	if (scene == 76) { return water(d); }
	int obj;
	float t = intersect(eye, d, obj);
	if (obj < 0) { return sky(d); }
	vec3 p = eye + t * d;
	vec3 n = normal_at(p, obj);
	vec3 col = direct(p, d, obj);
	if (mode == 60) { col *= contact(p, n, pixel, 48); }
	if (scene == 89 && obj == FLOOR) {
		col *= mode < 0 ? contact(p, n, pixel, 1) : filtered_floor(pixel);
	}
	if (mode == 83 || scene == 88) {
		col += paint(p, obj) * bounce(p, n, pixel);
	}
	if (mode == 71 && obj == FLOOR) {
		// Mirror the camera position and direction. Clip the virtual ray at y=0.
		vec3 mirrored_eye = reflect(eye, Y);
		vec3 ray = reflect(d, Y);
		vec3 clipped = mirrored_eye + t * ray;
		col = mix(col, distant(clipped + ray * .002, ray), .77);
	}
	if (scene == 84 && obj == 0 && abs(n.y) < .48 && n.z > .45) {
		vec3 ray = reflect(d, n);
		col = rear_scene(p + .003 * n, ray, mode > 0) * vec3(.8, .93, 1.);
	}
	if (scene == 86 && obj == 0) {
		// Analytic chord through the glass. The outward normal must be relative
		// to this sphere's center at BOTH interfaces.
		vec3 inside = mode < 0 ? d : refract(d, n, 1. / 1.45);
		vec3 exit_point = p - inside * (2. * sphere(0).w * dot(inside, n));
		vec3 through = mode < 0 ? d : refract(inside, -normal_at(exit_point, 0), 1.45);
		vec3 transmitted = distant(exit_point + through * .003, through);
		float rim = .042 + .82 * pow(1. + min(0., dot(n, d)), 4.);
		col = mix(transmitted, sky(reflect(d, n)) * 2., rim);
		col += vec3(1.25 * pow(max(0., dot(n, normalize(normalize(lamp() - p) - d))), 88.));
	}
	if (mode == 113 && obj == 0) {
		float angle = max(0., dot(-d, n));
		float thickness = 1. + .13 * sin(4. * n.y + 1.8 * n.x);
		vec3 bands = cos(vec3(14., 17., 21.) * angle * thickness + .8);
		col *= vec3(1.) + .43 * bands;
	}
	return col;
}

vec3 light_card(vec2 pixel) {
	// A flat calibration target beside a circular emitter with a brighter core.
	vec2 panel = abs(pixel - vec2(152., 154.));
	float r = length(pixel - vec2(415., 154.));
	if (max(panel.x, panel.y) < 81.) { return vec3(.18); }
	if (max(panel.x, panel.y) < 87.) { return vec3(.45, .58, .68); }
	if (r < 82.) { return vec3(1. + 7. * phase * (1. - smoothstep(38., 82., r))); }
	if (r < 88.) { return vec3(.3, .18, .05); }
	return vec3(.003, .01, .021);
}

void fragment() {
	// Snap to pixel centers so neighboring filter taps reproduce A exactly.
	vec2 pixel = floor(UV * vec2(576., 324.)) + .5;
	vec3 c = abs(mode) == 437 ? light_card(pixel) : trace_ray(camera_ray(pixel), pixel);
	if (mode == -437) { c = min(vec3(1.), c); }
	COLOR = vec4(pow(c / (vec3(.65) + c), vec3(.455)), 1.);
}
