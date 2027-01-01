// Measure actual color-shader work at single-sample resolution. No invocation
// writes the depth-only pass's counters because that pass has no fragment shader.
layout(std430, set = 0, binding = 0) buffer Counts { uint runs[]; };
layout(location = 0) flat in uint style;
layout(location = 0) out vec4 outColor;

void shade() {
    uvec2 pixel = uvec2(gl_FragCoord.xy);
    atomicAdd(runs[pixel.y * 576u + pixel.x], 1u);

    int kind = int(style >> 24);
    vec3 color = vec3((style >> 16) & 255u, (style >> 8) & 255u, style & 255u) / 255.0;
    vec2 p = floor(gl_FragCoord.xy * 0.5);
    if (kind == 1) {
        color = mix(color, vec3(1.0, 0.75, 0.54), smoothstep(-14., 69., p.y));
        color += vec3(0.32, 0.16, 0.06) * exp(-length(p - vec2(82, 28)) / 27.);
    } else if (kind == 2) {
        // Staggered stones with a narrow bevel and two warm lanterns.
        float row = floor(p.y / 7.);
        vec2 brick = vec2(p.x + mod(row, 2.) * 7., p.y);
        vec2 local = mod(brick, vec2(14., 7.));
        float grain = fract(dot(floor(brick / vec2(14., 7.)), vec2(0.41, 0.67)));
        color *= 0.9 + grain * 0.2;
        if (local.x == 13. || local.y == 6.) color *= 0.72;
        else if (local.y == 0.) color += vec3(0.095, 0.096, 0.087);
        for (int i = 0; i < 2; ++i) {
            vec2 delta = p - vec2(114 + i * 60, 69);
            color += vec3(0.8, 0.32, 0.06) * exp(-dot(delta,delta) / 105.);
        }
    } else if (kind == 3) {
        color *= 0.78 + 0.22 * step(2., mod(p.x, 6.));
    }
    outColor = vec4(color, 1.);
}
