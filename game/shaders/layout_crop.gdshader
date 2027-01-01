shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 center_px;

void fragment() {
	vec2 p = center_px + (UV - 0.5) * vec2(181.0, 257.0) / 1.31;
	vec3 source = textureLod(screen, p * SCREEN_PIXEL_SIZE, 0.0).rgb;
	float gray = dot(source, vec3(.2126, .7152, .0722));
	vec2 edge = min(UV, 1.0 - UV) * vec2(181.0, 257.0);
	COLOR = vec4(vec3(min(edge.x, edge.y) < 2.5 ? 1.0 : gray), 1.0);
}
