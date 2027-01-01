shader_type canvas_item;
render_mode unshaded;

uniform vec2 sites[13];
uniform vec3 palette[13];
uniform bool nearest_only;

void fragment() {
	vec2 point = UV * vec2(576.0, 324.0);
	vec3 weighted = vec3(0.0);
	float total = 0.0;
	float best = 1e8;
	float second = 1e8;
	int chosen = 0;
	for (int i = 0; i < 13; i++) {
		vec2 offset = point - sites[i];
		float d = dot(offset, offset);
		if (d < best) {
			second = best;
			best = d;
			chosen = i;
		} else {
			second = min(second, d);
		}
		if (!nearest_only) {
			float weight = 1.0 / (1.0 + d);
			weighted += palette[i] * weight;
			total += weight;
		}
	}

	vec3 ink = vec3(18.0, 37.0, 57.0) / 255.0;
	float distance_to_site = sqrt(best);
	vec3 color;
	if (nearest_only) {
		// A border appears where the two closest seeds are almost tied.
		float gap = sqrt(second) - distance_to_site;
		color = mix(ink, palette[chosen], smoothstep(1.8, 3.5, gap));
	} else {
		color = weighted / total;
	}
	color = mix(ink, color, smoothstep(8.5, 9.5, distance_to_site));
	color = mix(vec3(1.0), color, smoothstep(4.5, 5.5, distance_to_site));
	COLOR = vec4(color, 1.0);
}
