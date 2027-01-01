#include "bench.h"
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <set>

namespace vox {
namespace {
using Cell = std::array<int, 3>;
using F4 = std::array<float, 4>;
struct Point {
    V3 p, n, rgb;
    F4 data; // material, edge mask, corner light, terrain weight
    F4 st;   // face coordinates and physical spans
};
using Mesh = std::vector<Point>;
struct Scene {
    Grid g{40, 18, 40};
    V3 focus{20, 5, 20};
    float yaw = .28f, pitch = .29f, width = 29;
    float levels[40][40]{};
    void box(int x, int y, int z, int w, int h, int d, int m) {
        for (int i = x; i < x + w; i++)
            for (int j = y; j < y + h; j++)
                for (int k = z; k < z + d; k++)
                    g.set(i, j, k, m);
    }
    void pine(int x, int y, int z, int h) {
        box(x, y, z, 1, h, 1, Wood);
        for (int j = 2; j <= h; j++) {
            int r = std::min((h - j + 1) / 2, (j % 2) ? 1 : 2);
            for (int a = -r; a <= r; a++)
                for (int b = -r; b <= r; b++)
                    if (abs(a) + abs(b) <= r + 1)
                        g.set(x + a, y + j, z + b, Leaf);
        }
    }
};
Scene build(int id) {
    Scene s;
    auto box = [&](int x, int y, int z, int w, int h, int d, int m) { s.box(x, y, z, w, h, d, m); };
    if (id == 602 || id == 606) {
        bool fort = id == 602;
        s.focus = {20, fort ? 7.5f : 6.f, 20};
        s.pitch = .21;
        s.yaw = fort ? .30 : -.23;
        s.width = fort ? 31 : 29;
        box(0, 0, 0, 40, 1, 40, Grass);
        box(7, 1, 15, 26, 1, 7, Rock);
        box(8, 2, 15, 24, 8, 6, fort ? Brick : Rock);
        for (int x : {7, 30}) {
            box(x, 1, 14, 3, 10, 8, fort ? Sand : Wood);
            box(x - 1, 10, 14, 5, 1, 9, fort ? Sand : Wood);
            if (fort) {
                for (int a : {x - 1, x + 1, x + 3})
                    box(a, 11, 22, 1, 1, 1, Sand);
                box(x + 1, 11, 17, 1, 3, 1, Wood);
                box(x + 2, 12, 17, 3, 2, 1, Roof);
            }
            box(x + 1, 5, 22, 1, 3, 1, Wood);
            box(x + 1, 6, 23, 1, 1, 1, Lamp);
        }
        if (fort) {
            box(10, 10, 19, 20, 1, 2, Sand);
            for (int x = 11; x < 30; x += 2)
                box(x, 11, 20, 1, 1, 1, Brick);
        } else {
            box(6, 10, 14, 28, 1, 9, Wood);
            for (int i = 0; i < 5; i++)
                box(5, 11 + i, 14 + i, 30, 1, 10 - 2 * i, Roof);
            box(25, 12, 16, 2, 5, 2, Brick);
        }
        for (int x : {4, 34, 37})
            s.pine(x, 1, 17, 10);
        for (int x = 0; x < 40; x++)
            if (x < 13 || x >= 27)
                box(x, 1, 23 + x % 2, 1, 1 + (x * x % 5 == 1), 2, Leaf);
    } else if (id == 603) {
        s.focus = {20, 4.7f, 20};
        s.pitch = .49;
        s.yaw = .37;
        s.width = 26;
        box(0, 0, 0, 40, 1, 40, Rock);
        for (int i = 0; i < 3; i++)
            box(13 + i, 1 + i, 13 + i, 14 - 2 * i, 1, 14 - 2 * i, i == 1 ? Wood : Rock);
        for (int x : {16, 22})
            for (int z : {16, 22}) {
                box(x, 4, z, 2, 3, 2, Roof);
                box(x, 7, z, 2, 1, 2, Sand);
                box(x, 8, z, 2, 1, 2, Brick);
            }
        box(18, 4, 18, 4, 1, 4, Sand);
        box(19, 5, 19, 2, 3, 2, Lamp);
        box(18, 8, 18, 4, 1, 4, Roof);
        box(19, 9, 19, 2, 1, 2, Sand);
        for (int j = 0; j < 3; j++)
            box(18, 1 + j, 27 - j, 4, 1, 1, Roof);
    } else if (id == 604) {
        s.focus = {20.5f, 6.75f, 20};
        s.pitch = .085;
        s.yaw = .055;
        s.width = 25;
        box(0, 0, 0, 40, 1, 40, Rock);
        box(0, 1, 17, 40, 14, 3, Rock);
        for (int x : {10, 17, 24, 31}) {
            box(x, 1, 20, 1, 12, 1, Wood);
            for (int j : {1, 10, 12})
                box(x - 1, j, 20, 3, 1, 2, Sand);
            box(x, 6, 21, 1, 2, 1, Lamp);
        }
        for (int x : {13, 20, 27}) {
            int h = x == 20 ? 8 : 6;
            for (int i = -2; i <= 2; i++)
                box(x + i, 3, 19, 1, h + 2 - abs(i), 1, Glass);
            box(x - 2, 2, 20, 5, 1, 1, Sand);
            box(x - 2, 1, 21, 5, 1, 1, Leaf);
        }
    } else if (id == 605) {
        s.focus = {20, 1, 20};
        s.pitch = .94;
        s.width = 23;
        s.yaw = -.28;
        for (int x = 0; x < 40; x++)
            for (int z = 0; z < 40; z++) {
                float d = std::abs(z - 19 - 3 * std::sin(.42 * x));
                s.g.set(x, 0, z, (d < 2 || (z < 21 && abs(x - 21) < 2)) ? Soil : Grass);
            }
        for (auto x : {7, 10, 13, 16, 25, 28, 31, 34}) {
            s.pine(x, 1, 10 + x % 3, 5 + x % 3);
            if (x < 14 || x > 24)
                s.pine(x, 1, 29 - x % 3, 6);
        }
        for (int x : {10, 16, 23, 28}) {
            int z = 23 + int(3 * std::sin(.42 * x));
            box(x, 1, z, 1, 2, 1, Wood);
            box(x, 3, z, 1, 1, 1, Lamp);
            box(x + 1, 1, z, 2, 1, 1, Leaf);
        }
    } else {
        s.focus = {20, 4.5, 20};
        s.pitch = .83;
        s.yaw = -.43;
        s.width = 22;
        for (int x = 0; x < 40; x++)
            for (int z = 0; z < 40; z++) {
                float stream = 20 + 2 * std::sin(.42 * x);
                float d = std::abs(z - stream);
                float level = 4.3f + (20 - x) * .29f + .62f * std::sin(x * .82f + z * .35f) +
                              .31f * std::sin(z * 1.51f);
                level = std::max(1.f, roundf(level * 4) * .25f);
                if (d < 5.2f) {
                    s.levels[x][z] = level;
                } else {
                    int h = int(std::ceil(6.1f + (20 - x) * .29f)) + (d > 7 ? 1 : 0);
                    box(x, 0, z, 1, h, 1, Rock);
                    if (d > 6)
                        s.g.set(x, h - 1, z, Grass);
                    if (d > 7 && d < 8 && x % 4 == 0 && z < 20)
                        s.pine(x, h, z, 6);
                    if (d > 6 && d < 7 && x % 5 == 2)
                        box(x, h, z, 1, 1, 1, Leaf);
                }
            }
    }
    return s;
}
uint32_t hashCell(Cell p) {
    uint32_t v = p[0] * 8191u + p[1] * 101u + p[2] * 1571u;
    v = (v ^ (v >> 16)) * 0x7feb352du;
    return v ^ (v >> 15);
}
V3 paint(int id, int m, Cell p, bool tinted) {
    static constexpr unsigned palette[] = {0,        0x93bf53, 0x637791, 0xdb9f60, 0xf9c878,
                                           0x28b8cb, 0x88482e, 0x398358, 0xd7724c, 0xa9323a,
                                           0x4bc7d8, 0xffef91, 0xffffff};
    unsigned c = palette[m];
    if (id == 603 && m == Roof)
        c = 0x32ab9f;
    if ((id == 603 || id == 604) && m == Rock)
        c = 0x34405a;
    bool wall = (id == 602 && m == Brick) || (id == 606 && m == Rock);
    float k = wall ? 1.f : .88f + .22f * (hashCell(p) % 97) / 96.f;
    float t = tinted && m == Brick ? float(hashCell(p) % 17) / 16.f - .5f : 0.f;
    V3 result{};
    for (int i = 0; i < 3; i++)
        result[i] = ((c >> (16 - 8 * i)) & 255) / 255.f * k * (1 + t * (.48f + .24f * i));
    return result;
}
void quad(Mesh &out, Point (&v)[4]) {
    for (int i : {0, 1, 2, 2, 3, 0})
        out.push_back(v[i]);
}
constexpr int du[] = {0, 1, 1, 0}, dv[] = {0, 0, 1, 1};
struct Stats {
    int area = 0, count = 0, edges = 0, mixed = 0, risers = 0;
    std::set<int> tones;
};
// Coalesce same-material +Z runs into maximal rectangles on each wall slice.
Quads wallFaces(const Grid &g, int target, bool split, Stats &stats) {
    Quads out;
    Grid pending(g.nx, g.ny, g.nz);
    for (auto q : faces(g)) {
        if (q.material == target && q.axis == 2 && q.sign == 1)
            pending.set(q.x, q.y, q.z, 1);
        else
            out.push_back(q);
    }
    for (int z = 0; z < g.nz; z++)
        for (int y = 0; y < g.ny; y++)
            for (int x = 0; x < g.nx; x++) {
                if (!pending.get(x, y, z))
                    continue;
                int w = 1, h = 1;
                if (!split) {
                    while (pending.get(x + w, y, z))
                        w++;
                    while (true) {
                        int i = 0;
                        while (i < w && pending.get(x + i, y + h, z))
                            i++;
                        if (i < w)
                            break;
                        h++;
                    }
                }
                for (int i = 0; i < w; i++)
                    for (int j = 0; j < h; j++) {
                        pending.set(x + i, y + j, z, 0);
                        stats.tones.insert(hashCell({x + i, y + j, z}) % 17);
                    }
                out.push_back({x, y, z, 2, 1, w, h, target});
                stats.area += w * h;
                stats.count++;
            }
    return out;
}
Mesh solids(const Scene &s, int id, bool split, Stats &stats) {
    const Grid &g = s.g;
    Mesh out;
    int target = id == 602 ? Brick : id == 606 ? Rock : -1;
    auto get = [&](Cell p) { return g.get(p[0], p[1], p[2]); };
    for (auto q : wallFaces(g, target, split, stats)) {
        Cell p{q.x, q.y, q.z};
        int a = q.axis, b = (a + 1) % 3, c = (a + 2) % 3, m = q.material;
        int mask = 0;
        for (int k = 0; k < 4; k++) {
            Cell adj = p;
            adj[k < 2 ? b : c] += (k % 2 ? 1 : -1);
            Cell over = adj;
            over[a] += q.sign;
            bool join = id == 604 ? get(adj) == m && !get(over) : get(adj) != Air;
            if (join)
                mask |= 1 << k;
            if (!join && m != Lamp && (id == 603 || m == Glass))
                stats.edges++;
        }
        Point v[4]{};
        for (int i = 0; i < 4; i++) {
            Point &t = v[i];
            for (int j = 0; j < 3; j++)
                t.p[j] = float(p[j]);
            t.n[a] = float(q.sign);
            t.p[a] += (q.sign == 1);
            t.p[b] += du[i] * q.width;
            t.p[c] += dv[i] * q.height;
            t.st = {float(du[i] * q.width), float(dv[i] * q.height), float(q.width), float(q.height)};
            t.rgb = paint(id, m, p, split);
            Cell adj = p;
            adj[a] += q.sign;
            Cell l = adj, r = adj;
            l[b] += 2 * du[i] - 1;
            r[c] += 2 * dv[i] - 1;
            adj[b] = l[b];
            adj[c] = r[c];
            float light =
                m == target ? 1.f : 1.f - .115f * ((get(l) != Air) + (get(r) != Air) + (get(adj) != Air));
            if (a == 1 && q.sign == 1 && (m == Grass || m == Soil || m == Rock)) {
                for (int k = 1; k <= 10; k++) {
                    int hit = g.get(int(t.p[0] - .55f * k), int(t.p[1] + .84f * k), int(t.p[2] + .39f * k));
                    if (hit) {
                        light *= .68f;
                        break;
                    }
                }
            }
            float weight = 0;
            if (id == 605 && q.axis == 1 && q.sign == 1 && p[1] == 0) {
                for (int dx : {-1, 0})
                    for (int dz : {-1, 0})
                        weight += g.get(int(t.p[0]) + dx, 0, int(t.p[2]) + dz) == Soil ? .25f : 0.f;
                stats.mixed += weight > 0 && weight < 1;
            }
            t.data = {float(m), float(mask), light, weight};
        }
        quad(out, v);
    }
    return out;
}
// Each wet column contributes to the four incident corners. Ignore dry land
// when averaging, so the surface meets the bank without sloping down to zero.
Mesh water(const Scene &s, bool smooth, Stats &stats) {
    Mesh out;
    auto h = [&](int x, int z) { return x >= 0 && x < 40 && z >= 0 && z < 40 ? s.levels[x][z] : 0.f; };
    float corner[41][41]{};
    if (smooth)
        for (int x = 0; x <= 40; x++)
            for (int z = 0; z <= 40; z++) {
                int n = 0;
                float sum = 0;
                for (int a : {x - 1, x})
                    for (int b : {z - 1, z})
                        if (h(a, b) > 0) {
                            n++;
                            sum += h(a, b);
                        }
                if (n)
                    corner[x][z] = sum / n;
            }
    for (int x = 0; x < 40; x++)
        for (int z = 0; z < 40; z++)
            if (h(x, z) > 0) {
                Point top[4]{};
                for (int i = 0; i < 4; i++) {
                    int a = x + du[i], b = z + dv[i];
                    top[i].p = {float(a), smooth ? corner[a][b] : h(x, z), float(b)};
                    top[i].data[0] = Water;
                    top[i].n = {0, 1, 0};
                }
                quad(out, top);
                if (!smooth)
                    for (int i = 0; i < 4; i++) {
                        int j = (i + 1) % 4;
                        float low = h(x + du[i] + du[j] - 1, z + dv[i] + dv[j] - 1);
                        if (low <= 0 || low >= h(x, z))
                            continue;
                        Point side[4] = {top[i], top[j], top[j], top[i]};
                        side[2].p[1] = side[3].p[1] = low;
                        quad(out, side);
                        stats.risers++;
                    }
            }
    return out;
}
// Check the emitted vertices rather than the source height table. This also
// catches accidentally swapping two corner indices when triangulating a cell.
void checkWater(const Scene &s, const Mesh &mesh) {
    float seen[41][41]{};
    size_t k = 0;
    constexpr int order[] = {0, 1, 2, 2, 3, 0};
    for (int x = 0; x < 40; x++)
        for (int z = 0; z < 40; z++)
            if (s.levels[x][z] > 0) {
                for (int i : order) {
                    int a = x + du[i], b = z + dv[i];
                    const auto &p = mesh.at(k++).p;
                    check(p[0] == a && p[2] == b && p[1] > 0, "water vertex placement");
                    check(!seen[a][b] || seen[a][b] == p[1], "water corner discontinuity");
                    seen[a][b] = p[1];
                }
            }
    check(k == mesh.size(), "unexpected water faces");
}
const char *vs = R"(#version 450 core
layout(location=0) in vec3 pos;
layout(location=1) in vec3 norm;
layout(location=2) in vec3 rgb;
layout(location=3) in vec4 data;
layout(location=4) in vec4 st;
layout(location=0) uniform vec3 center;
layout(location=1) uniform vec3 camera;
out vec3 p,n,col;
out vec4 attr,uv;
void main(){
    p=pos; n=norm; col=rgb; attr=data; uv=st;
    vec3 d=pos-center;
    vec3 x=vec3(cos(camera.x),0,-sin(camera.x));
    vec3 z=vec3(-x.z*cos(camera.y),sin(camera.y),x.x*cos(camera.y));
    gl_Position=vec4(vec2(dot(d,x),dot(d,cross(z,x))*16./9.)*2./camera.z,-dot(d,z)/80.,1.);
}
)";
const char *fs = R"(
in vec3 p,n,col;
in vec4 attr,uv;
layout(binding=0) uniform sampler2D tile;
out vec4 outColor;
float grain(vec2 pt){
    uvec2 cell=uvec2(ivec2(pt));
    uint v=cell.x*8191u+cell.y*101u+1571u;
    v=(v^(v>>16))*0x7feb352du;
    return float((v^(v>>15))%1024u)/1023.;
}
void main(){
    int m=int(attr.x+.5), mask=int(attr.y+.5);
    vec3 N=n, c=col;
    vec2 plane=abs(n.x)>.5?p.yz:abs(n.y)>.5?p.zx:p.xy;
    float dust=grain(floor(plane*12.))-.5;
    vec4 e=vec4(uv.x,uv.z-uv.x,uv.y,uv.w-uv.y);
    float d=min(min(e.x,e.y),min(e.z,e.w));
    vec3 L=normalize(vec3(-.55,.84,.39));
#if CASE == 602
    if(m==8){
#if ALT
        uvec3 b=uvec3(floor(p-n*.001));
        uint v=b.x*8191u+b.y*101u+b.z*1571u;
        v=(v^(v>>16))*0x7feb352du;
        v^=v>>15;
        c*=1.+(float(v%17u)/16.-.5)*vec3(.48,.72,.96);
#endif
        vec2 seam=abs(fract(plane)-.5);
        c*=1.-.33*smoothstep(.45,.5,max(seam.x,seam.y));
    }
#elif CASE == 603
#if ALT
    vec4 influence=1.-smoothstep(vec4(0.),vec4(.165),e);
    for(int i=0;i<4;i++)if((mask&(1<<i))!=0)influence[i]=0.;
    vec2 shift=influence.yw-influence.xz;
    N=normalize(n+abs(n.zxy)*shift.x+abs(n.yzx)*shift.y);
#endif
    c*=.92+.08*smoothstep(0.,.025,d);
#elif CASE == 604
    if(m==10){
#if ALT
        for(int i=0;i<4;i++)if((mask&(1<<i))!=0)e[i]=1.;
        d=min(min(e.x,e.y),min(e.z,e.w));
#endif
        float beam=fract((p.x-.57*p.y)*.23);
        float glint=beam<.19||abs(beam-.26)<.027?1.:0.;
        c=mix(vec3(.04,.23,.52),vec3(.29,.94,.98),p.y*.083)+.13*glint;
        if(d<.09)c=vec3(.11,.13,.21);
        else if(d<.14)c=vec3(.96,.72,.37);
        outColor=vec4(c,1.);return;
    }
#elif CASE == 605
    if(m==1||m==3){
        float w=m==3?1.:0.;
#if ALT
        w=smoothstep(.12,.88,attr.w+.25*dust+.14*(grain(floor(plane*3.))-.5));
#endif
        vec3 grass=vec3(.42,.68,.21)+.09*grain(floor(plane*3.));
        vec3 dirt=vec3(.87,.63,.34)+.05*grain(floor(plane*4.));
        c=mix(grass,dirt,w);
    }
#elif CASE == 606
    if(m==2){
#if ALT
        c=texture(tile,uv.xy).rgb;
#else
        c=texture(tile,uv.xy/uv.zw).rgb;
#endif
    }
#elif CASE == 607
    if(m==5){
        vec3 normal=normalize(cross(dFdx(p),dFdy(p)));
        float light=dot(normal,normalize(vec3(.50,.60,.59)));
        float ripple=grain(floor(p.xz*vec2(2.,12.)));
        c=mix(vec3(.02,.30,.53),vec3(.16,.92,.88),clamp(light,0.,1.));
        c+=.52*smoothstep(.88,.98,light)+.13*(ripple-.5);
        if(ripple>.965)c+=.28;
        outColor=vec4(c,1.);return;
    }
#endif
    c*=vec3(.58,.63,.75)+vec3(.55,.50,.37)*max(0.,dot(N,L));
#if CASE == 603
    c+=vec3(.79,.73,.49)*pow(max(0.,dot(N,normalize(vec3(.04,.66,.74)))),22.);
    c+=vec3(.24,.51,.62)*pow(max(0.,dot(N,normalize(vec3(.85,.53,.07)))),16.);
#endif
    c*=attr.z;
    c+=dust*(m==7||m==1||m==3?.145:.056);
    if(m==11)c=vec3(1.,.87,.41)+.28*smoothstep(0.,.17,d);
    outColor=vec4(c,1.);
}
)";
// One standalone repeatable 32 x 32 tile, with offset courses and mortar.
GLuint masonry() {
    uint8_t pixels[32][32][4];
    for (int y = 0; y < 32; y++)
        for (int x = 0; x < 32; x++) {
            int u = (x + 8 * (y / 16)) % 16, v = y % 16;
            int value = 127 + int(hashCell({(x + 8 * (y / 16)) / 16 % 2, y / 16, 1}) % 38) +
                        int(hashCell({x, y, 3}) % 19);
            if (v == 15 || u == 15)
                value += 26;
            if (v == 1 || u == 1)
                value -= 20;
            if (u == 0 || v == 0)
                value = 63;
            auto b = pixels[y][x];
            b[0] = value - 28;
            b[1] = value;
            b[2] = value + 19;
            b[3] = 255;
        }
    GLuint tex;
    glGenTextures(1, &tex);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, tex);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 32, 32, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_REPEAT);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_REPEAT);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    return tex;
}
struct Draw {
    GLuint vao = 0, vbo = 0, shader = 0;
    int size = 0;
    void init(const Mesh &mesh, int id, bool alt, const Scene &s) {
        std::string fragment = "#version 450 core\n#define CASE " + std::to_string(id) + "\n#define ALT " +
                               std::to_string(int(alt)) + "\n" + fs;
        shader = program(vs, fragment.c_str());
        glUseProgram(shader);
        glUniform3fv(0, 1, s.focus.data());
        glUniform3f(1, s.yaw, s.pitch, s.width);
        glGenVertexArrays(1, &vao);
        glBindVertexArray(vao);
        glGenBuffers(1, &vbo);
        glBindBuffer(GL_ARRAY_BUFFER, vbo);
        size = int(mesh.size());
        glBufferData(GL_ARRAY_BUFFER, size * sizeof(Point), mesh.data(), GL_STATIC_DRAW);
        size_t offsets[] = {offsetof(Point, p), offsetof(Point, n), offsetof(Point, rgb),
                            offsetof(Point, data), offsetof(Point, st)};
        for (int i = 0; i < 5; i++) {
            glVertexAttribPointer(i, i < 3 ? 3 : 4, GL_FLOAT, GL_FALSE, sizeof(Point), (void *)offsets[i]);
            glEnableVertexAttribArray(i);
        }
    }
    void draw() const {
        glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
        glBindVertexArray(vao);
        glUseProgram(shader);
        glDrawArrays(GL_TRIANGLES, 0, size);
    }
    ~Draw() {
        glDeleteVertexArrays(1, &vao);
        glDeleteBuffers(1, &vbo);
        glDeleteProgram(shader);
    }
};
} // namespace
void materials(int id, Result &r) {
    auto s = build(id);
    Stats stats;
    auto mesh = solids(s, id, false, stats);
    canvas();
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LESS);
    glClearDepth(1);
    glDepthMask(GL_TRUE);
    glDisable(GL_CULL_FACE);
    glDisable(GL_BLEND);
    if (id == 603)
        glClearColor(.095, .12, .21, 1.);
    else
        glClearColor(.53, .78, .93, 1.);
    GLuint tex = id == 606 ? masonry() : 0;
    Draw draws[3];
    if (id == 607) {
        Stats st[2];
        for (int i = 0; i < 2; i++) {
            auto combined = mesh;
            auto surface = water(s, i, st[i]);
            if (i)
                checkWater(s, surface);
            combined.insert(combined.end(), surface.begin(), surface.end());
            draws[i].init(combined, id, i, s);
        }
        check(st[0].risers > 0 && st[1].risers == 0, "water step faces");
        r.metric("Internal step faces", "faces", st[0].risers, st[1].risers);
        r.cpu("Water mesh", [&](int i) {
            Stats t;
            auto surface = water(s, i, t);
            check(!surface.empty(), "empty water");
        });
    } else {
        for (int i = 0; i < 2; i++)
            draws[i].init(mesh, id, i, s);
        if (id == 602) {
            Stats split;
            auto ref = solids(s, id, true, split);
            check(split.area == stats.area && split.count == stats.area && stats.count < split.count,
                  "merged wall area");
            draws[2].init(ref, id, false, s);
            draws[2].draw();
            auto baked = read_pixels();
            draws[1].draw();
            auto proc = read_pixels();
            size_t mismatches = 0;
            for (size_t i = 0; i < proc.size(); i++)
                mismatches += std::abs(int(proc[i]) - baked[i]) > 2;
            check(mismatches < proc.size() / 100, "split and merged tint agreement");
            r.metric("Wall tint levels", "levels", 1, stats.tones.size());
        }
        if (id == 603)
            r.metric("Beveled edge spans", "spans", 0, stats.edges);
        if (id == 604) {
            int borders = 0;
            for (size_t i = 0; i < mesh.size(); i += 6)
                if (mesh[i].data[0] == Glass)
                    borders += 4;
            check(stats.edges > 0 && stats.edges < borders, "connected pane borders");
            r.metric("Frame segments", "edges", borders, stats.edges);
        }
        if (id == 605) {
            check(stats.mixed > 0, "terrain blend zone");
            r.metric("Mixed face corners", "corners", 0, stats.mixed);
        }
        if (id == 606) {
            check(stats.area > stats.count, "wall texture span");
            r.metric("Front tile copies", "tiles", stats.count, stats.area);
        }
    }
    for (int i = 0; i < 2; i++) {
        draws[i].draw();
        r.frames[i].push_back(read_pixels());
    }
    check(r.frames[0][0] != r.frames[1][0], "material effect invisible");
    r.gpu("Scene draw", [&](int i) { draws[i].draw(); });
    if (id == 602) {
        r.metric("Split vs merged wall", "quads", stats.area, stats.count);
        r.gpu("Split tint vs shader", [&](int i) { draws[i ? 1 : 2].draw(); });
    }
    r.metric("Scene triangles", "triangles", draws[0].size / 3, draws[1].size / 3);
    glUseProgram(0);
    glBindVertexArray(0);
    glDeleteTextures(1, &tex);
    glcheck("voxel materials");
}
} // namespace vox
