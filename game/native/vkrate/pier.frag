#version 450
#extension GL_EXT_fragment_shading_rate : require

layout(location=0) out vec4 result;
// Screen coordinates in pixels, origin at the upper left. RGB never reads
// the requested or measured rate. All sharing is done by the rasterizer.
const vec3 ink = vec3(.075,.135,.205);
const vec3 cream = vec3(1.,.93,.71);
const vec3 gold = vec3(1.,.69,.22);
const vec3 red = vec3(.83,.215,.175);
const vec2 sun = vec2(425,58);

float hash(vec2 p) {
    vec3 q = fract(p.xyx * vec3(.1031,.11369,.13787));
    q += dot(q,q.yzx+19.19);
    return fract((q.x+q.y)*q.z);
}

float segment(vec2 p, vec2 a, vec2 b) {
    vec2 v = b-a;
    return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}

float pineLine(float x) {
    float n = floor(x/10.);
    float h = 3.+13.*hash(vec2(n,19.));
    return h*max(0.,1.-abs(fract(x/10.)-.5)*2.5);
}

vec3 sunset(vec2 p) {
    float x=p.x, y=p.y;
    vec3 c = mix(vec3(.145,.27,.50),vec3(.95,.505,.45),smoothstep(-14.,81.,y));
    c = mix(c, vec3(1.,.76,.43), smoothstep(48.,102.,y));
    float d = distance(p,sun);
    c += vec3(.32,.205,.025)*exp(-d*d/6100.);
    c = mix(c,vec3(1.,.955,.73),1.-smoothstep(26.5,27.5,d));
    // Long narrow cloud streaks and cool, overlapping islands.
    float clouds = sin(.033*x+.18*y)+.54*sin(.053*x-.62*y)+.23*sin(.141*x+.82*y);
    if (clouds>1.17 && y<70.) c = mix(c,vec3(1.,.744,.61), .63*smoothstep(1.17,1.42,clouds));
    float farRidge = 80.+10.*sin(.026*x+.4)+3.1*sin(.094*x)+sin(.24*x);
    if (y>farRidge) c = vec3(.37,.32,.46);
    float nearRidge = 99.-max(0.,abs(x-272.)-162.)*.16+4.*sin(.047*x);
    if (y>nearRidge-pineLine(x)) c = vec3(.175,.235,.35);
    if (x<270. && x>59.) {
        float center = 41.+(x-270.)*.115;
        float w = 1.+(270.-x)*.074;
        c = mix(c,cream,.42*(x-59.)/211.*(1.-smoothstep(.65*w,w,abs(y-center))));
    }
    for (int i=0;i<4;i++) {
        vec2 q = p-vec2(82.+float(i)*21.,33.+8.*sin(float(i)*2.3));
        if (segment(vec2(abs(q.x),q.y),vec2(0,1.4),vec2(5,-1.7)) < .82) c=ink;
    }
    return c;
}

vec3 island(vec2 p, vec3 c) {
    float x=p.x-288., y=p.y, u=abs(x);
    float shelf=87.+.0018*x*x+1.7*sin(x*.33);
    if (y>=shelf && y<112.-u*.039) c = (y<shelf+4.) ? vec3(.33,.52,.39) : ink;
    // The keeper's house and warm window panes.
    vec2 h = p-vec2(327.,82.);
    if (abs(h.x)<22. && h.y>-10. && h.y<7.) {
        c = cream;
        if (abs(h.x)<4. && h.y>-4.) c=ink;
        if (abs(abs(h.x)-13.)<3.5 && abs(h.y)<4.) c=vec3(.84,.34,.16);
    }
    if (abs(h.x)<27. && h.y< -6. && h.y>-17.+.34*abs(h.x)) c=red;
    // Striped tower with a shaded side, balcony, lantern and finial.
    float w=10.+.146*(y-48.);
    if (y>=48. && y<=91. && u<w) {
        c=(y>61. && y<74.) ? red : cream;
        if (x>.40*w) c *= vec3(.68,.69,.78);
        if (abs(x+2.)<2.65 && (abs(y-55.)<3.85 || abs(y-81.)<4.5)) c=ink;
    }
    if (u<12. && y>=28. && y<48.) {
        c = abs(x)<9.5 && abs(x)>1. ? gold : ink;
        if (distance(p,vec2(283.,37.))<4.) c=vec3(1.);
    }
    if (u<16. && y>14.+.825*u && y<30.) c = x<4. ? red : vec3(.59,.115,.145);
    if ((u<1.35 && y>=8. && y<=18.) || (u<17. && abs(y-30.)<1.5)) c=ink;
    if (u<19. && ((y>39. && y<41.) || (y>46. && y<50.) ||
        (y>=41. && y<=46. && mod(u,6.)<1.3))) c=ink;
    return c;
}

vec3 water(vec2 p) {
    float x=p.x, y=p.y;
    float depth=clamp((y-104.)/64.,0.,1.);
    vec3 c=mix(vec3(.235,.644,.71),vec3(.035,.30,.415),depth);
    float row = floor(y/2.);
    float shift = hash(vec2(row,7.))*23.;
    float t = x+shift;
    float ripple = hash(vec2(floor(t/17.),row));
    if (abs(x-288.+shift-11.)<max(9.,89.-(y-104.)*1.8)) c*=vec3(.53,.63,.71);
    if (ripple>.67 && mod(t,17.)<12.) c += vec3(.14,.215,.176);
    if (ripple<.23 && mod(t,17.)<14.) c*=.79;
    if (abs(x-sun.x+shift-10.)<18.+32.*ripple && ripple>.36 && mod(t,17.)>3.)
        c=mix(c,cream,.42+.54*ripple);
    return c;
}

vec3 sailboat(vec2 p, vec3 c) {
    vec2 q=p-vec2(100.,131.);
    if (q.y>6. && q.y<18. && abs(q.x)<26.-q.y*.64 && mod(q.y,4.)<1.45) c=ink;
    if (q.y>=0. && q.y<7. && abs(q.x)<25.-q.y*1.35) c=q.y<2.?red:ink;
    if (abs(q.x)<1.2 && q.y<=0. && q.y> -49.) c=ink;
    if (q.y< -4. && q.x>2. && q.y> -44.+q.x*1.9) c = q.y< -13.?cream:gold;
    if (q.y< -5. && q.x< -2. && q.y> -39.-q.x*1.72) c = vec3(.81,.96,.945);
    return c;
}

vec3 decking(vec2 p) {
    int row = p.y<178.?0:(p.y<198.?1:2);
    float top = row==0?165.:(row==1?178.:198.);
    float span = 78.+.25*(p.y-165.);
    float px=(p.x-288.)/span+.5+float(row)*.37;
    vec2 board = vec2(floor(px),float(row));
    vec2 q = vec2(fract(px)*span,p.y-top);
    if (q.y<1.75 || q.x<1.7) return vec3(.184,.125,.16);
    float seed=hash(board);
    float grain = q.y*1.82+.842*sin(q.x*.16+seed*19.)+.43*sin(q.x*.4);
    grain += 2.8*exp(-abs(q.x-32.)*.15)*sin(q.y*.44);
    vec3 c=mix(vec3(.62,.285,.165),vec3(.93,.591,.308),seed);
    c+=vec3(.137,.122,.086)*sin(grain);
    if (cos(grain*1.43)<-.86) c*=.76;
    if (q.y<3.6 || q.x<3.) c=vec3(.98,.725,.41);
    if (abs(q.y-7.)<1.45 && (abs(q.x-8.)<1.6 || abs(q.x-span+7.)<1.6)) c=ink;
    return c;
}

vec3 mooring(vec2 p, vec3 c) {
    float x=min(p.x,576.-p.x), y=p.y;
    float t=(x-36.)/125.;
    float rope=132.+13.*t+68.*t*(1.-t);
    if (t>0. && t<1. && abs(y-rope)<3.5) {
        c = abs(y-rope)>2.6?ink:mix(cream,gold,.53+.47*sin(x*1.36+y*.7));
    }
    for (int j=0;j<2;j++) {
        vec2 q = vec2(x,y)-(j==0 ? vec2(36.,117.) : vec2(161.,130.));
        float w = j==0?13.:10.;
        if (abs(q.x)<w && q.y>=0. && q.y<66.) {
            c=mix(vec3(.565,.256,.155),vec3(.291,.141,.157),.5+.5*q.x/w);
            c+=.047*sin(q.x*1.51+sin(q.y*.35));
            if (q.y>9. && q.y<21.) c=mod(q.y,4.)<1.3?ink:gold;
            if (q.y>47. && q.y<54.) c=ink;
        }
        if (length(q/vec2(w,4.))<=1.) c=cream;
    }
    return c;
}

void main() {
    vec2 p=gl_FragCoord.xy;
    vec3 c = p.y<104. ? sunset(p) : water(p);
    c=island(p,c);
    c=sailboat(p,c);
    if (p.y>=165.) c=decking(p);
    c=mooring(p,c);
    result=vec4(c,float(gl_ShadingRateEXT)/255.);
}
