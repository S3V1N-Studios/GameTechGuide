#version 450
layout(set=0, binding=0) uniform sampler2D panel;
layout(location=0) out vec4 color;
void main() {
    // One texel per pixel. There is deliberately no branch for the bad panel.
    color = texelFetch(panel, ivec2(gl_FragCoord.xy) % textureSize(panel, 0), 0);
}
