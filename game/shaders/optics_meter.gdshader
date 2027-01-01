shader_type spatial;
render_mode unshaded;
uniform sampler2D radiance : repeat_disable, filter_linear;
void fragment() {
	ALBEDO = textureLod(radiance,UV,0.).rgb;
}
