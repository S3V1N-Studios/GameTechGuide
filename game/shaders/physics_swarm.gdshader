shader_type canvas_item;
render_mode unshaded;
uniform int step_index = 0;

// Closed-form ballistic motion. Keep in sync with physics.gd::_update_swarm.
void vertex() {
	int i = INSTANCE_ID;
	float t = float((i * 13 + step_index) % 96);
	float dx = float((i * 47) % 113 - 56) * .042;
	float dy = float((i * 83) % 103) * .031 + 3.7;
	VERTEX += vec2(288. + dx * t, 261. + (.044 * t - dy) * t);
}
