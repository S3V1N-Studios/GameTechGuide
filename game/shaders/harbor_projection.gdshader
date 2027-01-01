shader_type spatial;
uniform vec3 paint : source_color;
uniform sampler2D cloud_pattern : filter_linear, repeat_disable;
uniform vec3 layer_center;
uniform vec2 layer_size;
uniform vec3 to_sun;
uniform bool project_cloud;
varying vec3 world;
varying float transmission;

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	ALBEDO = paint;
	ROUGHNESS = .86;
	transmission = 1.;
	float height = layer_center.y-world.y;
	if(project_cloud && height>0. && to_sun.y>.001){
		vec3 hit = world + to_sun*(height/to_sun.y);
		vec2 uv = (hit.xz-layer_center.xz)/layer_size + .5;
		float optical_depth = texture(cloud_pattern,uv).r;
		transmission = exp(-optical_depth / to_sun.y);
	}
}
void light(){
	float shade = LIGHT_IS_DIRECTIONAL ? transmission : 1.;
	DIFFUSE_LIGHT += max(dot(NORMAL,LIGHT),0.) * ATTENUATION * LIGHT_COLOR * shade/PI;
}
