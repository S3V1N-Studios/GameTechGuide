shader_type spatial;
render_mode unshaded;

uniform float closed;
varying vec2 point;

void vertex() {
	point = VERTEX.zy / .057;
}

void fragment() {
	float lid = mix(1.08, -.13, closed) + .12 * point.x * point.x;
	float lower = mix(-1.08, -.13, closed) + .12 * point.x * point.x;
	float aperture = min(lid - point.y, point.y - lower);
	vec3 mask = vec3(.015,.034,.061);
	vec3 glow = vec3(.39,.96,.86) * (1. - .32 * dot(point, point));
	ALBEDO = mix(mask, glow, smoothstep(0., .055, aperture));
	ALBEDO += vec3(.055,.20,.21) * closed * (1. - smoothstep(.035,.09,abs(point.y - lid)));
}
