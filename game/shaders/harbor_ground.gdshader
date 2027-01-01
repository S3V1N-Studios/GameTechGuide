shader_type spatial;
uniform vec3 paint : source_color;
uniform int effect;
uniform float cloud_x;
uniform sampler2D cloud_pattern : filter_linear, repeat_disable;
varying vec3 world;

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	ALBEDO = paint;
	ROUGHNESS = .86;
	float reach = length(VERTEX);
	float density = 0.;
	if(effect == 1){
		density = .026;
	} else if(effect == 2){
		density = .044;
	} else if(effect == 3){
		density = .128 * (1. - smoothstep(.3, 5.7, world.y));
	} else if(effect == 4 || effect == 5){
		float height = max(0.,world.y - .42);
		float concentration = effect == 4 ? max(0.,1. - height / 9.) : exp(-height / 2.4);
		density = .16 * concentration;
	} else if(effect == 6){
		// Trace the sunlight back to the moving cloud layer at y = 10.
		vec2 projected = world.xz + (10. - world.y) * vec2(-.24,.16);
		vec2 uv = (projected - vec2(cloud_x,-1.)) / vec2(15.,21.) + .5;
		ALBEDO *= 1. - .82 * texture(cloud_pattern, uv).r;
	}
	FOG = vec4(vec3(.53,.72,.83),1. - exp(-density * reach));
}
