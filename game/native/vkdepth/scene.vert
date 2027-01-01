#version 450
// Every game sprite is a set of opaque, pixel-aligned quads. Each quad
// keeps its original depth when instances are submitted in reverse order.
layout(location = 0) in ivec4 rect;
layout(location = 1) in uvec2 materialLayer;
layout(location = 0) flat out uint style;

void main() {
    vec2 p = vec2((gl_VertexIndex & 1) == 0 ? rect.x : rect.z,
                  gl_VertexIndex < 2 ? rect.y : rect.w);
    float depth = 1.0 - float(materialLayer.y) / 65536.0;
    gl_Position = vec4(2.0 * p / vec2(576, 236) - 1.0, depth, 1.0);
    style = materialLayer.x;
}
