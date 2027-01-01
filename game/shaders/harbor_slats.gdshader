shader_type spatial;
// Only the planks are painted here. The sun renders shadows from the actual rail.
varying float plank_z;
void vertex(){
	plank_z = (MODEL_MATRIX * vec4(VERTEX, 1.)).z;
}
void fragment(){
	float board = plank_z*1.6;
	float seam = 1.-smoothstep(.0,.02,fract(board));
	ALBEDO = vec3(.88,.49,.205)*(.96+.04*sin(floor(board)*52.)-.3*seam);
	ROUGHNESS = .85;
}
