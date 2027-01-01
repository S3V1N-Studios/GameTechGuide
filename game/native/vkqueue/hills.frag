#version 450
layout(location=0) out vec4 result;

float hash(float x) {
    x = fract(x * .1031);
    x *= x + 33.33;
    return fract(x * (x + x));
}
float noise(float x) {
    return mix(hash(floor(x)), hash(floor(x)+1.), smoothstep(0., 1., fract(x)));
}
float ridge(float x) {
    return noise(x*.008)*55. + noise(x*.029)*18. + noise(x*.086)*6. + noise(x*.227)*2.;
}
bool box(vec2 p, vec2 halfSize) {
    return all(lessThan(abs(p),halfSize));
}
float segment(vec2 p, vec2 a, vec2 b) {
    vec2 v = b-a;
    return distance(p, a+v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}

vec3 landscape(vec2 p) {
    const vec3 ink = vec3(.04,.102,.18);
    const vec3 pine = vec3(.054,.16,.22);
    const vec3 light = vec3(1.,.82,.43);
    vec3 color = mix(vec3(.107,.21,.43),vec3(.93,.44,.42),smoothstep(0.,84.,p.y));
    vec2 sun = p-vec2(419.,54.);
    float dist = length(sun);
    color += vec3(.46,.20,.02)*exp(-.001*dist*dist);
    if (dist < 27.) color = mix(vec3(1.,.98,.74),vec3(1.,.66,.22),dist/27.);
    // Ridge lines and sunlit snow.
    float farY = 91.-ridge(p.x+10.);
    if (p.y > farY) {
        float slope = ridge(p.x+11.)-ridge(p.x+9.);
        color = mix(vec3(.28,.29,.5),vec3(.48,.38,.56),smoothstep(-1.,2.,slope));
        if (p.y < farY+7.+3.*slope && p.y < 57.+4.*noise(p.x*.11)) {
            color = mix(vec3(.73,.68,.77),vec3(1.,.81,.71),smoothstep(-1.,2.,slope));
        }
    }
    float middle = 112.-ridge(p.x+1302.)*.77;
    if (p.y > middle) color = vec3(.18,.265,.405);
    float nearY = 129.-ridge(p.x+227.)*.57;
    if (p.y > nearY) color = vec3(.09,.198,.293);
    for (int i=0; i<2; ++i) {
        float x = p.x + 8.*float(i);
        float seed = floor(x/15.);
        float h = 9.+19.*hash(seed);
        float dy = p.y - (129.-ridge(seed*15.+234.)*.57) + h;
        if (dy >= 0. && dy < h+10. && abs(mod(x,15.)-7.5)<dy*.26)
            color = vec3(.09,.198,.293);
    }
    // Suspension bridge with lit bollards, wood deck and diagonal braces.
    float cable = 94.+21.*sin(p.x*.013);
    float post = mod(p.x+36.,72.)-36.;
    if (p.y > 140. && min(abs(post-(p.y-140.)),abs(post+(p.y-140.)))<2.8)
        color = ink;
    if (abs(post)<3. && p.y>cable-8.) color = ink;
    if (abs(p.y-cable)<1.6 || abs(p.y-cable-9.)<.9) color = pine;
    if (box(vec2(post,p.y-cable+8.),vec2(3.8,3.))) color = light;
    if (p.y > 131. && p.y < 144.) color = ink;
    if (p.y > 131. && p.y < 135. && mod(p.x,19.) > 1.) color = vec3(.72,.41,.26);
    // The courier stands in front of the bridge, facing the sunset.
    vec2 q = p-vec2(253.,107.);
    if (segment(q,vec2(-2.,6.),vec2(-11.,21.))<3. ||
        segment(q,vec2(2.,6.),vec2(12.,21.))<3.) color = ink;
    if (box(q+vec2(9.,1.), vec2(4.,9.))) color = vec3(.27,.165,.17);
    if (box(q,vec2(7.,10.))) color = vec3(.94,.23,.15);
    if (length(q+vec2(0.,16.))<11.) color = vec3(1.,.7,.18);
    if (length((q-vec2(4.,-15.))*vec2(.86,1.2))<7.5) color = ink;
    if (box(q-vec2(7.,-16.),vec2(1.,2.))) color = vec3(.55,1.,.98);
    if (box(q+vec2(0.,22.),vec2(12.,1.3))) color=light;
    if (q.x<8. && q.x>-30. && abs(q.y+8.+2.*sin(q.x*.21))<2.3)
        color=vec3(.09,.92,.78);
    return color;
}

void main() {
    vec3 sum = vec3(0.);
    // Subpixel coverage for the thin cables, limbs and distant pines.
    for (int y=0; y<4; ++y)
        for (int x=0; x<4; ++x)
            sum += landscape(gl_FragCoord.xy + (vec2(x,y)-1.5)*.25);
    result = vec4(sum/16., 1.);
}
