shader_type canvas_item;
uniform int example;
uniform bool feature;
uniform sampler2D frame : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D data_map : filter_nearest, repeat_disable;
uniform vec2 axis;
uniform vec3 weights[37];

void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 color = texture(frame,uv).rgb;
	if (example==205) {
		// Magnify actual resolved pixels from the 4x MSAA viewport.
		vec2 source = vec2(162.0,157.0)+floor(UV*vec2(30.0,30.0));
		color = texture(frame,(source+0.5)*SCREEN_PIXEL_SIZE).rgb;
	} else if (feature && texture(data_map,uv).r>0.5) {
		// A half-resolution or geometry-space reconstruction would sample a
		// different signal. Here both inputs are explicit framebuffer copies.
		vec3 sum = pow(color,vec3(2.2))*weights[0];
		vec3 weight = weights[0];
		for (int side=-1; side<=1; side+=2) {
			for (int i=1; i<=36; i++) {
				vec2 q = uv + float(i*side)*axis*SCREEN_PIXEL_SIZE;
				// Stop at the first gap so separated fingers do not bleed.
				if (texture(data_map,q).r<0.99 || any(lessThan(q,vec2(0.0))) || any(greaterThan(q,vec2(1.0)))) {
					break;
				}
				sum += pow(texture(frame,q).rgb,vec3(2.2))*weights[i];
				weight += weights[i];
			}
		}
		color = pow(sum/weight,vec3(1.0/2.2));
	}
	COLOR = vec4(color,1.0);
}
