shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never;
uniform mat4 previous_mvp;
uniform mat4 current_mvp;
varying vec4 previous_clip;
varying vec4 current_clip;
void vertex() {
	// Interpolate homogeneous positions, then divide per pixel.
	previous_clip = previous_mvp * vec4(VERTEX,1.);
	current_clip = current_mvp * vec4(VERTEX,1.);
}
void fragment() {
	vec2 motion = current_clip.xy/current_clip.w - previous_clip.xy/previous_clip.w;
	vec2 pixels = motion*VIEWPORT_SIZE*vec2(.5,-.5);
	float speed = length(pixels);
	vec2 dir = pixels/max(speed,.001);
	ALBEDO = mix(vec3(.85,.06,.45),vec3(.019,.82,.74),.5+.5*dir.x);
	ALBEDO.b += .26*dir.y;
	ALPHA = .67*smoothstep(.05,2.,speed);
}
