shader_type spatial;
render_mode unshaded;

uniform vec3 lamp_direction;
uniform vec3 observer;
uniform vec3 glint_normal;
uniform float eta;
uniform float iris_plane;
uniform bool cornea;

varying vec3 eye_position;

void vertex() {
	eye_position = VERTEX;
}

// Radial fibers in iris coordinates, with a dark pupil and outer ring.
vec3 pigment(vec2 uv) {
	float radius = length(uv);
	float angle = atan(uv.y, uv.x + .00001);
	float fibers = .42 + .15 * sin(angle * 67. + radius * 5.)
		+ .18 * sin(angle * 119. - radius * 7.) + .11 * sin(angle * 193. + radius * 3.);
	vec3 iris = mix(vec3(.002,.018,.032), vec3(.006,.32,.27), fibers);
	iris += vec3(.014,.11,.067) * exp(-300. * pow(abs(radius - .431), 2.));
	iris = mix(iris, vec3(.002,.008,.015), smoothstep(.54,.66,radius));
	return mix(vec3(.001,.003,.009), iris, smoothstep(.305,.32,radius));
}

void fragment() {
	// The eye is a unit sphere at the origin. In A the pattern lies on the
	// shell. In B trace the camera ray into the eye to the recessed iris.
	vec3 n = normalize(eye_position);
	vec2 uv = n.xy;
	if (cornea && n.z > iris_plane) {
		vec3 ray = refract(-observer, n, eta);
		float distance_to_iris = (iris_plane - n.z) / ray.z;
		uv += distance_to_iris * ray.xy;
	}
	float diffuse = max(0., dot(n, lamp_direction));
	vec3 sclera = vec3(.39,.68,.67) * (.43 + .47 * diffuse);
	vec3 iris = pigment(uv) * (.64 + .46 * diffuse);
	vec3 color = mix(iris, sclera, smoothstep(.66, .683, length(uv)));
	if (cornea && n.z > iris_plane) {
		float f0 = (1. - eta) / (1. + eta);
		float grazing = pow(1. - clamp(dot(observer,n), 0., 1.), 5.);
		float fresnel = mix(f0 * f0, 1., grazing);
		float alignment = clamp(dot(n, glint_normal), 0., 1.);
		float light = 145. * smoothstep(.985,.998,alignment) + 13. * pow(alignment, 38.);
		color = mix(color, vec3(.94, 1., 1.) * light, fresnel);
	}
	ALBEDO = color;
}
