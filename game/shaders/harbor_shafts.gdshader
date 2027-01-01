shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene : hint_screen_texture, filter_nearest;
uniform sampler2D depth : hint_depth_texture, filter_nearest;
uniform float beam_strength;
void vertex(){
	POSITION = vec4(VERTEX.xy,1.,1.);
}
void fragment(){
	float z = texture(depth,SCREEN_UV).r;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV*2.-1.,z,1.);
	vec3 target = view.xyz / max(view.w,.00001);
	float reach = min(length(target),22.);
	vec3 ray = mat3(INV_VIEW_MATRIX) * normalize(target);
	// Sample the part of a mist bank illuminated through gaps in a high canopy.
	float shafts = 0.;
	for(int i = 0; i < 40; i++){
		vec3 p = CAMERA_POSITION_WORLD + ray * (float(i)+.5) * reach / 40.;
		float layer = smoothstep(-6.,-3.5,p.z) * (1. - smoothstep(-3.,-.6,p.z));
		vec3 sunward = p + (9.-p.y) * vec3(.62,1.,-.16);
		float gap = min(min(abs(sunward.x-2.3),abs(sunward.x-3.55)*1.7),
			min(abs(sunward.x-5.9)*.67,abs(sunward.x-7.35)*1.4));
		shafts += layer * (1. - smoothstep(.19,.55,gap)) * (1.-smoothstep(6.,8.,p.y));
	}
	vec3 rgb = texture(scene,SCREEN_UV).rgb;
	ALBEDO = mix(rgb,vec3(.57,.65,.74),1.-exp(-.007*reach))
	       + vec3(1.,.78,.39)*shafts*(reach/40.)*.15*beam_strength;
}
