shader_type spatial;
uniform vec3 paint : source_color;
uniform vec3 mist : source_color;
uniform sampler2D density_column : filter_linear, repeat_disable;
uniform vec2 height_range;
varying vec3 world;

void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

// The red channel is the extinction coefficient at this height. The green
// channel integrates it vertically from the bottom of the fog volume.
vec2 read_column(float height) {
	float n = float(textureSize(density_column,0).x);
	float u = (height-height_range.x)/(height_range.y-height_range.x);
	return textureLod(density_column,vec2((u*(n-1.)+.5)/n,.5),0.).rg;
}

void fragment(){
	ALBEDO = paint;
	ROUGHNESS = .86;
	vec3 sight = world - CAMERA_POSITION_WORLD;
	vec2 start = read_column(CAMERA_POSITION_WORLD.y);
	vec2 stop = read_column(world.y);
	float mean_density = .5*(start.x + stop.x);
	if (abs(sight.y) > .025){
		mean_density = max(0., (stop.y-start.y)/sight.y);
	}
	float optical_depth = length(sight)*mean_density;
	FOG = vec4(mist,1.-exp(-optical_depth));
}
