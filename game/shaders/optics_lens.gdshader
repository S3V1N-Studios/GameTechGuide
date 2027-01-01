shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D zmap : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D pupil : repeat_disable, filter_nearest;
uniform float focus;
void vertex() {
	POSITION = vec4(VERTEX.xy,1.,1.);
}
float distance_at(vec2 at, mat4 inverse_projection) {
	float z = textureLod(zmap,at,0.).r;
	vec4 view = inverse_projection*vec4(at*2.-1.,z,1.);
	return -view.z/view.w;
}
void fragment() {
	float depth = distance_at(SCREEN_UV,INV_PROJECTION_MATRIX);
	// Behind the focal plane, blur grows with the difference in inverse
	// depth. Leave a short in-focus interval for the whole helmet.
	float radius = 33.*max(0.,1.-focus/depth)*smoothstep(focus+.42,focus+.92,depth);
	vec3 total = textureLod(scene,SCREEN_UV,0.).rgb;
	float weight = 1.;
	if (radius > .5) {
		for (int i=0; i<400; i++) {
			vec2 p = texelFetch(pupil,ivec2(i,0),0).rg;
			vec2 at = SCREEN_UV + p*radius/VIEWPORT_SIZE;
			float w = step(focus+.42,distance_at(at,INV_PROJECTION_MATRIX));
			total += w*textureLod(scene,at,0.).rgb;
			weight += w;
		}
	}
	ALBEDO = total/weight;
}
