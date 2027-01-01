shader_type fog;
// Fade the edges of the local mist bank. Godot integrates the scattered light
// and samples the sun's shadow map for each illuminated volume cell.
uniform float density;
void fog() {
	DENSITY = density * (1.-smoothstep(-.75,0.,SDF));
	ALBEDO = vec3(.94,.96,1.);
}
