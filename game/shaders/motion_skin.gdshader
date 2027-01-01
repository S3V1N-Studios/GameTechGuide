shader_type canvas_item;
uniform float bend;

void vertex() {
	float c = cos(bend);
	float s = sin(bend);
	mat2 arm = mat2(vec2(c, s), vec2(-s, c));
	VERTEX = mix(VERTEX, arm * VERTEX, smoothstep(-23.0, 23.0, VERTEX.x));
}
