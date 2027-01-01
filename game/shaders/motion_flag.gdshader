shader_type canvas_item;
uniform sampler2D positions : filter_nearest, repeat_disable;
uniform int row;

void vertex() {
	VERTEX = texelFetch(positions, ivec2(int(round(VERTEX.x / 17.0)) + 17 * int(round(VERTEX.y / 19.0)), row), 0).rg;
}
