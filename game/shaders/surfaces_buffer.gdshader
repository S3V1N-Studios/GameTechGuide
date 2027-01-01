shader_type canvas_item;
// The decal has already modified the full screen-space surface records.
// This pass knows only the lamp and the visible material at each pixel.
uniform sampler2D surfaces : filter_nearest, repeat_disable;
uniform sampler2D normals : filter_nearest, repeat_disable;
uniform float sweep;

void fragment() {
	vec4 s = texture(surfaces,UV);
	vec3 n = normalize(texture(normals,UV).rgb*2.0-1.0);
	vec3 r = reflect(vec3(0.0,0.0,-1.0),n);
	float offset = atan(r.x,r.z)-1.04*sweep;
	float width = 0.07+s.a*s.a*0.88;
	float response = exp(-0.5*offset*offset/(width*width))/width;
	vec3 color = pow(s.rgb,vec3(2.2))*(0.4+0.35*n.z)+vec3(0.14*response);
	COLOR = vec4(pow(color,vec3(1.0/2.2)),1.0);
}
