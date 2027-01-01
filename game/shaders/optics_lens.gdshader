shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D zmap : hint_depth_texture, repeat_disable, filter_nearest;
uniform float focus;
uniform bool diamond;

// One gather per pixel. Keep the foreground sharp and reject foreground
// samples when integrating distant light through the simulated pupil.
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
	float radius = 24.*smoothstep(focus+.4,focus+3.,depth);
	vec3 total = textureLod(scene,SCREEN_UV,0.).rgb;
	float weight = 1.;
	if (radius > .5) {
		for (int i=1; i<=360; i++) {
			float a = float(i)*2.39996323;
			vec2 p = vec2(cos(a),sin(a));
			if (diamond) {
				p *= 1.2/(abs(p.x)+abs(p.y));
			}
			vec2 at = SCREEN_UV + p*sqrt(float(i)/360.)*radius/VIEWPORT_SIZE;
			float w = step(focus+.4,distance_at(at,INV_PROJECTION_MATRIX));
			total += w*textureLod(scene,at,0.).rgb;
			weight += w;
		}
	}
	ALBEDO = total/weight;
}
