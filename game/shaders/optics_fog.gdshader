shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D volume : repeat_disable, filter_linear;
uniform float front_plane;
uniform float layer_depth;
uniform int layers;
void vertex() {
	POSITION = vec4(VERTEX.xy,1.,1.);
}
// The atlas stores radiance and transmittance at each depth boundary.
// Clamp to the slice's outer texel centers to keep interpolation local.
vec4 boundary(vec2 uv, float slice) {
	vec2 size = vec2(textureSize(volume,0)) / vec2(1.,float(layers+1));
	vec2 at = clamp(uv, .5/size, 1.-.5/size);
	return textureLod(volume,vec2(at.x,(slice+at.y)/float(layers+1)),0.);
}
void fragment() {
	float z = textureLod(depth_map, SCREEN_UV, 0.).r;
	vec4 p = INV_PROJECTION_MATRIX * vec4(SCREEN_UV*2.-1., z, 1.);
	float level = clamp((-p.z/p.w-front_plane)/layer_depth,0.,float(layers));
	vec4 fog = mix(boundary(SCREEN_UV,floor(level)),boundary(SCREEN_UV,ceil(level)),fract(level));
	ALBEDO = fog.rgb + fog.a*textureLod(scene,SCREEN_UV,0.).rgb;
}
