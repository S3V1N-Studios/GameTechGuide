shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float z = texture(scene_depth, SCREEN_UV).r;
	vec4 eye = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float depth = -eye.z / eye.w;
	ALBEDO = vec3(1.0 - smoothstep(2.4, 6.5, depth));
}
