shader_type spatial;
render_mode cull_disabled;
varying vec3 strand;

void vertex() {
	strand = normalize(mat3(MODELVIEW_MATRIX) * TANGENT);
}

void fragment() {
	ALBEDO = COLOR.rgb;
}

// Kajiya-Kay reflection around the local fiber axis. A cylindrical fiber
// shines when the incident and outgoing directions make opposite inclinations.
void light() {
	vec3 t = normalize(strand);
	float tl = clamp(dot(t, LIGHT), -1., 1.);
	float tv = clamp(dot(t, VIEW), -1., 1.);
	float sine = sqrt(max(0., 1. - tl * tl));
	float response = max(0., sine * sqrt(max(0., 1. - tv * tv)) - tl * tv);
	float wrap = .52 + .48 * max(0., dot(NORMAL, LIGHT));
	vec3 radiance = ATTENUATION * LIGHT_COLOR / PI;
	DIFFUSE_LIGHT += radiance * wrap * sine;
	SPECULAR_LIGHT += radiance * vec3(.62,.39,.19) * wrap * pow(response, 62.);
}
