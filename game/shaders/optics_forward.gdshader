shader_type spatial;
render_mode unshaded;
uniform vec4 lamps[15]; // View coordinates and radii.
uniform vec3 energy;
uniform sampler2D indices : repeat_disable, filter_nearest;
uniform vec3 grid_min;
uniform vec3 spacing;
uniform ivec3 bins;
uniform bool local_lists;
uniform vec3 diffuse;
void fragment() {
	// Godot supplies the interpolated surface and its normal in view space.
	ivec3 tile = ivec3(floor((VERTEX*vec3(1.,1.,-1.)-grid_min)/spacing));
	tile = clamp(tile,ivec3(0),bins-1);
	int row = tile.x+bins.x*(tile.y+tile.z*bins.y);
	int count = local_lists ? int(texelFetch(indices,ivec2(0,row),0).r) : 15;
	vec3 light = vec3(.23,.31,.39);
	for (int i=0; i<count; i++) {
		int k = local_lists ? int(texelFetch(indices,ivec2(i+1,row),0).r) : i;
		vec3 ray = lamps[k].xyz-VERTEX;
		float d = length(ray);
		float t = max(0.,1.-d/lamps[k].w);
		light += energy * (t*t * max(0.,dot(NORMAL,ray/max(d,.001))));
	}
	ALBEDO = diffuse*light;
}
