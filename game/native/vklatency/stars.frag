#version 450
layout(location=0) out vec4 color;
layout(push_constant) uniform Replay {
    float frame;
    float fire;
} inputState;

const vec3 ink = vec3(.025,.064,.13);
const vec3 gold = vec3(1.,.64,.12);
const vec3 aqua = vec3(.16,1.,.86);
const vec3 ice = vec3(.79,.97,1.);
const vec3 coral = vec3(1.,.19,.21);
const vec3 armor = vec3(.26,.39,.61);
float hash(vec3 q) {
    q=fract(q*.1031);
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float noise(vec3 p) {
    vec3 b=floor(p), f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(
        mix(mix(hash(b),hash(b+vec3(1,0,0)),f.x),
            mix(hash(b+vec3(0,1,0)),hash(b+vec3(1,1,0)),f.x),f.y),
        mix(mix(hash(b+vec3(0,0,1)),hash(b+vec3(1,0,1)),f.x),
            mix(hash(b+vec3(0,1,1)),hash(b+vec3(1)),f.x),f.y),f.z);
}
// Integrate a volume of backlit interstellar dust. This same fragment pass
// runs on every submitted frame in both modes, including the warmup.
vec3 nebula(vec2 px) {
    vec2 uv=(px-vec2(288,100))/200.;
    vec3 dir=normalize(vec3(uv,1.4));
    vec3 cloud=vec3(0.);
    float transmission=1.;
    for(int i=0; i<42; ++i) {
        vec3 p=dir*(1.6+float(i)*.066) + vec3(3.7+inputState.frame*.013,1.9,7.1);
        float density=noise(p)*.56+noise(p*2.11)*.26+noise(p*4.07)*.12+noise(p*8.17)*.06;
        float haze=max(0.,density-.43)*.29;
        vec3 light=mix(vec3(.15,.23,.58),vec3(.81,.24,.56),smoothstep(.3,1.,p.y*.34));
        cloud+=haze*light*transmission;
        transmission*=1.-haze;
    }
    return cloud+ink*transmission;
}
bool box(vec2 a,vec2 h) {
    return all(lessThan(abs(a),h));
}
float segment(vec2 p,vec2 a,vec2 b) {
    vec2 v=b-a;
    return distance(p,a+v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}
float hex(vec2 p) {
    p=abs(p);
    return max(p.x,dot(p,vec2(.5,.8660254)));
}
vec3 battle(vec2 p) {
    float t=inputState.frame;
    vec3 bg=nebula(p);
    for(int i=0;i<2;++i) {
        vec2 grid=(p+vec2(t*(2.+float(i)),0))/(27.+float(i)*21.);
        vec3 seed=vec3(floor(grid),float(i));
        vec2 delta=fract(grid)-.8*vec2(hash(seed),hash(seed+vec3(17.)))-.1;
        float radial=dot(delta,delta);
        bg+=vec3(.44,.65,.9)*exp(-radial*940.)*hash(seed.zyx+8.);
    }
    // Curved limb of an ice planet and its high atmosphere.
    vec2 planet=p-vec2(334.,585.);
    float alt=length(planet)-422.;
    bg+=vec3(.04,.39,.81)*exp(-abs(alt)*.105);
    if (alt<0.) {
        float stripe=noise(vec3(planet*.021,t*.016));
        bg=mix(vec3(.065,.143,.304),vec3(.13,.46,.68),stripe);
        bg+=ice*.62*exp(alt*.42);
    }
    // Wasp fighter and twin thrusters.
    vec2 ship=p-vec2(89.+3.*sin(t*.41),100.);
    vec2 wing=vec2(ship.x,abs(ship.y));
    float engine=abs(wing.y-16.);
    if(wing.x < -25. && wing.x > -82.+4.*sin(t*1.23)) {
        bg+=aqua*exp(-engine*.19)*smoothstep(-84.,-26.,wing.x);
        if (engine<.072*(wing.x+82.)) bg=ice;
    }
    if (segment(wing,vec2(-26,38),vec2(10,5))<9.) bg=ink;
    if (segment(wing,vec2(-26,38),vec2(10,5))<6.) bg=gold;
    if (box(wing-vec2(-22.,16.),vec2(17.,8.))) bg=ink;
    if (box(wing-vec2(-21.,16.),vec2(15.,5.))) bg=armor;
    if (box(wing-vec2(-36.,16.),vec2(3.,5.))) bg=aqua;
    if (wing.x>-30. && wing.x<44. && wing.y<17.-wing.x*.25) bg=ink;
    if (wing.x>-26. && wing.x<41. && wing.y<14.-wing.x*.25) bg=gold;
    if (length((ship-vec2(6,-3))*vec2(.62,1.))<10.) bg=ink;
    if (length((ship-vec2(9,-5))*vec2(.7,1.))<6.) bg=vec3(.25,.84,.97);
    if (box(ship-vec2(46.,0.),vec2(10.,5.))) bg=armor;
    // Red armored target with a rotating sight and luminous core.
    vec2 d=p-vec2(462.,100.);
    float a=.14*t;
    vec2 r=mat2(cos(a),sin(a),-sin(a),cos(a))*d;
    float shell=hex(r);
    if(shell<34.) bg=ink;
    if(shell>25. && shell<30.) bg=coral;
    if(shell>19. && shell<23.) bg=armor;
    float core=length(d);
    if(core<12.) bg=coral;
    if(core<5.) bg=ice;
    if(abs(core-52.)<1.5 && abs(r.x*r.y)<900.) bg=vec3(1.,.5,.28);
    if(abs(abs(d.y)-52.)<8. && abs(d.x)<1.5) bg=gold;
    if(abs(abs(d.x)-52.)<8. && abs(d.y)<1.5) bg=gold;
    if(inputState.fire>.5) {
        float beam=segment(p,vec2(143.,100.),vec2(462.,100.));
        bg+=aqua*(.92*exp(-beam*.13)+.74*exp(-abs(core-8.-(t-6.)*7.)*.38));
        if(beam<3.1 || core<15.) bg=ice;
        if(abs(r.x*r.y)<66. && core<48.) bg+=aqua;
    }
    return bg;
}

void main() {
    // Sixteen subpixel rays per output pixel for the fine sights and star field.
    vec3 sum=vec3(0.);
    for(int y=0;y<4;++y)
        for(int x=0;x<4;++x)
            sum+=battle(gl_FragCoord.xy+(vec2(x,y)-1.5)*.25);
    color=vec4(sum*.0625,1.);
}
