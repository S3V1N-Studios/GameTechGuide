shader_type spatial;
render_mode unshaded, cull_disabled;
uniform int lesson;
uniform bool applied;
uniform vec3 source;
uniform vec3 beam;
varying vec3 local_point;
void vertex() { local_point = VERTEX; }

void fragment() {
	if (lesson == 246) {
		if (local_point.z > .46) { discard; }
		ALBEDO = FRONT_FACING ? vec3(.025,.54,.53) : vec3(1.,.34,.034);
		ALBEDO *= .45+.55*abs(NORMAL.z);
	} else if (lesson == 469) {
		float d = dot(NORMAL,normalize(beam));
		float band = applied ? (d < .02 ? .1 : (d < .66 ? .42 : 1.)) : .1+.9*max(0.,d);
		ALBEDO = vec3(.99,.126,.044)*band;
	} else {
		ALBEDO = source;
	}
}
