shader_type canvas_item;
uniform int example;
uniform bool feature;
uniform float sweep;
uniform sampler2D frame : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D data_map : filter_linear, repeat_disable;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 color = texture(frame,uv).rgb;
	if (example==205) {
		// Magnify the actual resolved scene. Each texel here is one pixel
		// from the 4x MSAA viewport before the overlay is drawn.
		vec2 source = vec2(162.0,157.0)+floor(UV*vec2(30.0,30.0));
		color = texture(frame,(source+0.5)*SCREEN_PIXEL_SIZE).rgb;
	} else if (feature && texture(data_map,uv).r>0.5) {
		// The edge of the light is nearly vertical. Gather horizontally
		// in linear light, giving red a wider diffusion radius.
		vec3 sum = vec3(0.0);
		vec3 weight = vec3(0.0);
		for (int i=-36; i<=36; i++) {
			vec2 q = uv+vec2(float(i)*SCREEN_PIXEL_SIZE.x,0.0);
			float skin = texture(data_map,q).r;
			vec3 dist = vec3(float(i))/vec3(15.0,9.0,5.0);
			vec3 w = skin*exp(-0.5*dist*dist);
			sum += pow(texture(frame,q).rgb,vec3(2.2))*w;
			weight += w;
		}
		color = pow(sum/max(weight,vec3(0.001)),vec3(1.0/2.2));
	}
	COLOR = vec4(color,1.0);
}
