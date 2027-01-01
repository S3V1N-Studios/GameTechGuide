shader_type canvas_item;
render_mode unshaded;

// Pivot Painter for Blender's floating-point PivotPoint_Index image.
// The mesh carries the unmodified PivotPainterMap UV from each face.
uniform sampler2D branch_data : filter_nearest, repeat_disable;
uniform bool articulated;
uniform float gust;

void vertex() {
	ivec2 size = textureSize(branch_data, 0);
	ivec2 pixel = ivec2(floor(UV * vec2(size)));
	vec2 point = VERTEX;
	for (int level = 0; level < 6; level++) {
		vec4 data = texelFetch(branch_data, pixel, 0);
		// Parent IDs in [0,1023] use the first normal half-float bin.
		// Its spacing is 2^-24 and the packed integer has a bias of 1024.
		int parent = int(round(data.a * 16777216.0)) - 1024;
		int index = (size.y - 1 - pixel.y) * size.x + pixel.x;
		bool root = index == parent;
		vec2 pivot = vec2(data.r, -data.b);
		float amplitude = root ? 0.074 : (parent == 0 ? 0.26 : 0.48);
		float lag = root ? 0.0 : 0.52 * float(1 + parent);
		float angle = (root || articulated) ? amplitude * sin(gust - lag) : 0.0;
		float c = cos(angle);
		float s = sin(angle);
		// The exported pivots and vertices share world space. Transform
		// child first, then carry its rotated point through the ancestors.
		point = pivot + mat2(vec2(c, s), vec2(-s, c)) * (point - pivot);
		if (root) { break; }
		pixel = ivec2(parent % size.x, size.y - 1 - parent / size.x);
	}
	VERTEX = point;
}
