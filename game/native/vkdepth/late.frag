#version 450
#extension GL_GOOGLE_include_directive : require
#include "shade.glsl"
void main() {
    shade();
    // Keep the incoming depth, but require the test to account for the
    // shader's depth output and observable storage-buffer side effects.
    gl_FragDepth = gl_FragCoord.z;
}
