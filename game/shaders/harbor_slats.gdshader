shader_type spatial;
render_mode unshaded;
uniform sampler2D fine : filter_nearest, repeat_disable;
uniform sampler2D middle : filter_nearest, repeat_disable;
uniform sampler2D coarse : filter_nearest, repeat_disable;
uniform bool cascaded;
uniform bool blend_edge;
uniform float eye_z;
varying vec3 world;

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	float distance_z = eye_z - world.z;
	vec2 map = vec2(world.x, -world.z);
	float far_shadow = texture(coarse, (map - vec2(-12.,-4.)) / 24.).r;
	float mid_shadow = texture(middle, (map - vec2(-4.,-2.)) / 8.).r;
	float close_shadow = texture(fine, (map - vec2(-2.,-1.)) / 4.).r;
	float shadow = far_shadow;
	if (cascaded){
		float split1 = blend_edge ? smoothstep(1.35,3.45,distance_z) : step(2.4,distance_z);
		float split2 = blend_edge ? smoothstep(4.8,5.8,distance_z) : step(5.3,distance_z);
		shadow = mix(mix(close_shadow,mid_shadow,split1),far_shadow,split2);
	}
	vec3 color = mix(vec3(.88,.49,.205),vec3(.12,.065,.054),shadow);
	float plank = fract(world.z*1.6);
	color *= .96 + .04*sin(floor(world.z*1.6)*52.) - .28*(1.-smoothstep(.0,.022,plank));
	ALBEDO = color;
}
