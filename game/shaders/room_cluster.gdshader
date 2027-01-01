shader_type spatial;
render_mode unshaded, fog_disabled;

// The orthographic camera looks along -Z. Its grid is axis-aligned in
// world space, with the screen tiles stacked in slices along the view ray.
uniform sampler2D emitters : filter_nearest, repeat_disable;
uniform sampler2D light_lists : filter_nearest, repeat_disable;
uniform vec3 grid_corner;
uniform vec3 cell_size;
uniform ivec3 grid_shape;
uniform bool clustered;
varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	ivec3 cell_id = ivec3(floor((world_position - grid_corner) / cell_size));
	cell_id = clamp(cell_id, ivec3(0), grid_shape - ivec3(1));
	int row = (cell_id.z * grid_shape.y + cell_id.y) * grid_shape.x + cell_id.x;
	int count = textureSize(emitters, 0).x;
	if (clustered) {
		count = int(texelFetch(light_lists, ivec2(0, row), 0).r);
	}

	vec3 outgoing = vec3(0.019, 0.033, 0.059);
	vec3 n = normalize(world_normal);
	for (int i = 0; i < count; i++) {
		int lamp = i;
		if (clustered) {
			lamp = int(texelFetch(light_lists, ivec2(i + 1, row), 0).r);
		}
		vec4 source = texelFetch(emitters, ivec2(lamp, 0), 0);
		vec3 delta = source.xyz - world_position;
		float d2 = dot(delta, delta);
		float radius2 = source.w * source.w;
		if (d2 > 0.0 && d2 < radius2) {
			float cosine = max(dot(n, delta * inversesqrt(d2)), 0.0);
			float fade = 1.0 - d2 / radius2;
			vec3 power = texelFetch(emitters, ivec2(lamp, 1), 0).rgb;
			outgoing += power * cosine * fade * fade / d2;
		}
	}
	ALBEDO = outgoing;
}
