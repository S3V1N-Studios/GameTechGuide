#include "valley.h"
#include <algorithm>
#include <cmath>
#include <cstddef>

namespace vox {
namespace {
// Independent streams keep the layout stable when a decoration is added.
uint32_t noise(int x, int z, uint32_t seed) {
    uint32_t n = uint32_t(x) * 0x68bc21ebu ^ uint32_t(z) * 0x2e5be93bu ^ seed;
    n = (n ^ (n >> 16)) * 0x7feb352du;
    n = (n ^ (n >> 15)) * 0x846ca68bu;
    return n ^ (n >> 16);
}

void cabin(Grid &g, int cx, int cz, int radius) {
    for (int dx = -radius; dx <= radius; ++dx)
        for (int dz = -radius; dz <= radius; ++dz) {
            const int x = cx + dx, z = cz + dz;
            for (int y = 1; y <= 6; ++y)
                g.set(x, y, z, Rock);
            const bool edge = std::abs(dx) == radius, end = std::abs(dz) == radius;
            for (int y = 7; y <= 11 + radius - std::abs(dx); ++y) {
                int m = Air;
                if (edge || end) {
                    m = (edge && end) || y == 10 || (!dx && y > 10) ? Wood : Brick;
                    if (!dx && dz == radius && y < 10)
                        m = Wood;
                    if ((y == 8 || y == 9) &&
                        ((edge && std::abs(dz) == 1) || (end && std::abs(dx) == radius - 1)))
                        m = Glass;
                }
                g.set(x, y, z, m);
            }
        }
    for (int dz = -radius - 1; dz <= radius + 1; ++dz)
        for (int dx = -radius - 1; dx <= radius + 1; ++dx) {
            const int y = 12 + radius - std::abs(dx);
            g.set(cx + dx, y - 1, cz + dz, Wood);
            g.set(cx + dx, y, cz + dz, Roof);
        }
    for (int y = 10 + radius; y <= 13 + radius; ++y)
        g.set(cx + radius - 1, y, cz - 1, Rock);
    g.set(cx, 10, cz + radius + 1, Lamp);
}
} // namespace

Grid valley(uint32_t seed) {
    Grid g(64, 32, 64);
    int top[64][64];
    for (int z = 0; z < 64; ++z)
        for (int x = 0; x < 64; ++x) {
            const float rough = (int(noise(x, z, seed) % 101) - 50) / 100.f;
            const float wave = std::sin(x * .4f + z * .18f) + std::cos(z * .51f - x * .11f) + rough;
            float h = 7.7f + .65f * wave;
            auto peak = [&](int px, int pz, float altitude, float sx, float sz) {
                h = std::max(h, altitude - std::hypot((x - px) * sx, (z - pz) * sz) + wave * 1.25f);
            };
            peak(8, 9, 26, 1.12f, .96f);
            peak(21, 4, 31, 1.24f, 1.15f);
            peak(4, 25, 20, 1.12f, .78f);
            peak(18, 19, 21, 1.04f, .83f);
            peak(34, 2, 23, 1.15f, 1.16f);
            peak(48, 7, 28, 1.05f, 1.41f);
            peak(61, 10, 23, 1.26f, .78f);
            peak(61, 46, 15, 1.02f, .59f);
            peak(3, 52, 14, .83f, .48f);
            if (x >= 38 && x <= 57 && z >= 20 && z <= 40)
                h = 6;
            if (x >= 13 && x <= 23 && z >= 27 && z <= 32)
                h = 7;
            if (x >= 19 && x <= 39 && z >= 31 && z <= 35)
                h = 6;
            const float lake = std::hypot((x - 32) * .8f, float(z - 50)) - 12.3f + .49f * wave;
            const float stream = std::abs(x - 33.f - 2.4f * std::sin((z - 33) * .22f)) - 2.8f +
                                 std::max(0, 15 - z) + std::max(0, z - 45) + .28f * wave;
            const float shore = std::min(lake, stream);
            if (shore < 3)
                h = std::min(h, std::max(1.f, 5.95f + shore * .83f));
            const int t = top[x][z] = std::clamp(int(h), 1, 31);
            for (int y = 0; y <= t; ++y) {
                int m = Rock;
                if (y >= t - 2 && t < 13)
                    m = Soil;
                if (y == t) {
                    if (shore < 1.6f || t < 6)
                        m = Sand;
                    else if (t < 13 + wave)
                        m = Grass;
                    else if (t > 19 + wave)
                        m = Snow;
                }
                g.set(x, y, z, m);
            }
            for (int y = t + 1; y <= 5; ++y)
                g.set(x, y, z, Water);
        }
    // Arched mine gallery with a broad turning space at the far end.
    for (int z = 10; z <= 26; ++z)
        for (int x = 13; x <= 23; ++x) {
            const int d = std::abs(x - 18);
            const int width = z < 16 ? 5 : 3 + int(noise(x, z, seed + 1) % 2);
            const int roof = 14 - d * d / 7 + (z < 24 ? int(noise(x, z, seed + 2) % 2) : 0);
            if (z >= 20) {
                int rim = 15 + int(noise(x, z, seed + 4) % 3) - d / 3;
                for (int y = 7; y <= rim; ++y)
                    g.set(x, y, z, Rock);
                if (!g.get(x, rim + 1, z))
                    g.set(x, rim, z, Grass);
            }
            if (d <= width) {
                g.set(x, 7, z, Rock);
                for (int y = 8; y <= roof; ++y)
                    g.set(x, y, z, Air);
                for (int y = roof + 1; y <= 16; ++y)
                    g.set(x, y, z, Rock);
                if (!g.get(x, 17, z))
                    g.set(x, 16, z, Grass);
            }
        }
    for (int z : {12, 18, 24}) {
        for (int x : {15, 21})
            for (int y = 8; y <= 13; ++y)
                g.set(x, y, z, Wood);
        for (int x = 15; x <= 21; ++x)
            g.set(x, 13, z, Wood);
        g.set(z == 18 ? 20 : 16, 11, z, Lamp);
    }
    for (int z = 27; z <= 33; ++z)
        for (int x = 17; x <= 19; ++x)
            g.set(x, top[x][z], z, Sand);
    for (int x = 19; x <= 54; ++x)
        for (int z = 32; z <= 34; ++z) {
            if (x < 28 || x > 38)
                g.set(x, top[x][z], z, Sand);
            else
                g.set(x, 7, z, Wood);
        }
    for (int z : {31, 35})
        for (int x = 28; x <= 38; ++x) {
            g.set(x, 8, z, Wood);
            if (x == 28 || x == 38 || x == 33) {
                for (int y = 3; y <= 7; ++y)
                    g.set(x, y, z, y < 6 ? Rock : Wood);
                if (x != 33)
                    g.set(x, 9, z, Lamp);
            }
        }
    cabin(g, 46, 27, 3);
    cabin(g, 54, 24, 2);
    cabin(g, 53, 38, 2);
    cabin(g, 45, 38, 2);

    // Leave a clearing along the path and in front of each doorway.
    for (int z = 2; z < 62; ++z)
        for (int x = 2; x < 62; ++x) {
            const int t = top[x][z];
            if (g.get(x, t, z) != Grass || g.get(x, t + 1, z) != Air)
                continue;
            if ((x >= 12 && x <= 24 && z >= 10 && z <= 34) || (x >= 37 && x <= 57 && z >= 20 && z <= 41) ||
                (z >= 30 && z <= 36 && x >= 17 && x <= 39))
                continue;
            const uint32_t n = noise(x, z, seed + 3);
            const bool forest = (x < 21 && z > 34) || z < 21;
            if (n % 100 < (forest ? 15u : 5u)) {
                bool clear = true;
                for (int dx = -2; dx <= 2; ++dx)
                    for (int dz = -2; dz <= 2; ++dz)
                        clear &= g.get(x + dx, top[x + dx][z + dz] + 1, z + dz) != Wood;
                if (!clear)
                    continue;
                const int height = 5 + int((n >> 12) % 5);
                for (int y = 1; y < height; ++y)
                    g.set(x, t + y, z, Wood);
                for (int j = 0; j <= height - 3; ++j) {
                    int r = j == 0 ? 0 : j < 3 ? 1 : j % 2 ? 1 : 2;
                    for (int i = -r; i <= r; ++i)
                        for (int k = -r; k <= r; ++k) {
                            const int y = t + height - j;
                            if (std::abs(i) + std::abs(k) <= r + int(j > 2) && !g.get(x + i, y, z + k))
                                g.set(x + i, y, z + k, Leaf);
                        }
                }
            } else if ((n >> 8) % 49 == 0)
                g.set(x, t + 1, z, n & 1 ? Roof : Snow);
        }
    return g;
}

Camera view(int index) {
    switch (index) {
    case 1:
        return {{26, 16, 43}, {42, 10, 31}, 50};
    case 2:
        return {{24, 13, 54}, {10, 11, 41}, 55};
    case 3:
        return {{18.5f, 10.4f, 13.2f}, {18.5f, 10.8f, 26}, 67};
    case 4:
        return {{26, 8.4f, 60}, {36, 10, 31}, 47};
    default:
        return {{24, 31, 74}, {32, 11.5f, 29}, 51};
    }
}

Color color(int m) {
    static constexpr Color palette[] = {
        {0, 0, 0},          {.55f, .76f, .28f}, {.48f, .48f, .55f}, {.57f, .37f, .25f}, {.97f, .82f, .56f},
        {.13f, .68f, .78f}, {.52f, .29f, .18f}, {.16f, .57f, .36f}, {.97f, .78f, .59f}, {.92f, .31f, .18f},
        {1, .77f, .33f},    {1, .91f, .53f},    {.97f, .99f, 1}};
    return (m >= 0 && m <= Snow) ? palette[m] : Color{1, 0, 1};
}

Quads faces(const Grid &g) {
    Quads out;
    for (int z = 0; z < g.nz; ++z)
        for (int y = 0; y < g.ny; ++y)
            for (int x = 0; x < g.nx; ++x) {
                const int m = g.get(x, y, z);
                if (!m)
                    continue;
                for (int a = 0; a < 3; ++a)
                    for (int s : {-1, 1})
                        if (!g.get(x + (a == 0 ? s : 0), y + (a == 1 ? s : 0), z + (a == 2 ? s : 0)))
                            out.push_back({x, y, z, a, s, 1, 1, m});
            }
    return out;
}

Triangles triangles(const Quads &qs) {
    Triangles out;
    out.reserve(6 * qs.size());
    for (const Quad &q : qs) {
        int a = q.axis;
        V3 p = {float(q.x), float(q.y), float(q.z)};
        if (q.sign > 0)
            ++p[a];
        Color c = color(q.material);
        const float brightness[3][2] = {{.91f, .74f}, {.54f, 1.f}, {.68f, .88f}};
        if (q.material != Lamp && q.material != Glass)
            for (float &v : c)
                v *= brightness[a][q.sign > 0];
        V3 corners[] = {p, p, p, p};
        corners[1][(a + 1) % 3] += q.width;
        corners[2][(a + 2) % 3] += q.height;
        corners[3] = corners[1];
        corners[3][(a + 2) % 3] += q.height;
        if (q.sign < 0)
            std::swap(corners[1], corners[2]);
        for (int i : {0, 1, 3, 0, 3, 2})
            out.push_back({corners[i], c});
    }
    return out;
}

namespace {
constexpr int shadowSize = 1024;
// One core context per replay. Compile programs once and reuse across frames.
GLuint worldProgram() {
    static const GLuint p = program(R"(
#version 450 core
layout(location=0) in vec3 position;
layout(location=1) in vec3 tint;
layout(location=0) uniform vec3 eye;
layout(location=1) uniform vec3 target;
layout(location=2) uniform float zoom;
layout(location=3) uniform int pass;
out vec3 pos,base;
out vec3 light;
void main() {
    pos=position;
    base=tint;
    // Shear onto the ground plane along the sun direction (-.65,1,.45).
    vec3 p=position-vec3(32,16,32);
    light=vec3((p.x+.65*p.y)/56.,(p.z-.45*p.y)/56.,-p.y/32.);
    if(pass==0) {
        gl_Position=vec4(light,1.);
        return;
    }
    if(pass==1) {
        vec2 uv=vec2(gl_VertexID==1?3:-1,gl_VertexID==2?3:-1);
        gl_Position=vec4(uv,0.,1.);
        pos=vec3(uv,0.);
        return;
    }
    vec3 f=normalize(target-eye);
    vec3 r=abs(f.y)>.99999?vec3(1,0,0):normalize(cross(f,vec3(0,1,0)));
    vec3 u=cross(r,f);
    vec3 d=position-eye;
    float w=dot(d,f);
    gl_Position=vec4(zoom*dot(d,r)*.5625,zoom*dot(d,u),w*1.0004-.10002,w);
}
)",
                                    R"(
#version 450 core
layout(location=0) uniform vec3 eye;
layout(location=3) uniform int pass;
layout(location=4) uniform float fog;
layout(location=5) uniform int shadows;
layout(binding=0) uniform sampler2DShadow depthMap;
layout(location=6) uniform int lampCount;
layout(location=7) uniform vec3 lamps[16];
in vec3 pos,base,light;
out vec4 pixel;
void main() {
    if(pass==0) return;
    vec3 horizon=vec3(.94,.91,.82);
    if(pass==1) {
        pixel=vec4(mix(horizon,vec3(.33,.71,.93),smoothstep(.08,1.35,pos.y+.45)),1.);
        return;
    }
    vec3 cell=floor(pos+.0005);
    uint k=uint(int(cell.x))*73856093u ^ uint(int(cell.y))*19349663u ^ uint(int(cell.z))*83492791u;
    k=(k^(k>>16))*0x7feb352du;
    float variation=float(k>>24)/255.-.5;
    vec3 c=base*(1.+.115*variation);
    // A fine glint on the water.
    if(abs(base.g-.68)<.001 && abs(base.b-.78)<.001 && abs(base.r-.13)<.001) {
        float ripple=sin(pos.z*7.+sin(pos.x*1.3)+sin(pos.z*3.+pos.x));
        c+=vec3(.27,.22,.15)*smoothstep(.75,1.,ripple)*smoothstep(.1,.45,variation);
    }
    float visibility=1.;
    if(shadows!=0&&all(lessThan(abs(light),vec3(1.)))) {
        vec3 normal=normalize(cross(dFdx(pos),dFdy(pos)));
        vec3 bias=normal*.205;
        vec3 offset=vec3((bias.x+.65*bias.y)/56.,(bias.z-.45*bias.y)/56.,-bias.y/32.);
        visibility=dot(normal,vec3(-.65,1.,.45))<0.?0.:texture(depthMap,(light+offset)*.5+.5);
    }
    // Lamp and window colors retain their brightness in shade.
    bool emissive=base.r>.995&&base.b<.6;
    if(!emissive) c*=mix(vec3(.58,.66,.81),vec3(1.05,1.01,.95),visibility);
    if(shadows!=0&&!emissive) {
        float warm=0.;
        for(int i=0;i<lampCount;++i) {
            vec3 v=lamps[i]-pos;
            float q=max(0.,1.-dot(v,v)/18.);
            warm+=q*q;
        }
        c+=warm*vec3(.40,.20,.045)*(1.-visibility*.8);
    }
    float distanceToEye=length(pos-eye);
    float haze=clamp(fog*.64*smoothstep(8.,100.,distanceToEye),0.,1.);
    pixel=vec4(mix(c,vec3(.78,.87,.96),haze),1.);
}
)");
    return p;
}

// GL state shared with the other demonstrations.
struct SavedState {
    GLint prog, vao, depthFunc, active, texture, sampler;
    GLboolean depth, cull, blend, scissor, write;
    SavedState() {
        glGetIntegerv(GL_CURRENT_PROGRAM, &prog);
        glGetIntegerv(GL_VERTEX_ARRAY_BINDING, &vao);
        glGetIntegerv(GL_DEPTH_FUNC, &depthFunc);
        glGetIntegerv(GL_ACTIVE_TEXTURE, &active);
        glActiveTexture(GL_TEXTURE0);
        glGetIntegerv(GL_TEXTURE_BINDING_2D, &texture);
        glGetIntegerv(GL_SAMPLER_BINDING, &sampler);
        glGetBooleanv(GL_DEPTH_WRITEMASK, &write);
        depth = glIsEnabled(GL_DEPTH_TEST);
        cull = glIsEnabled(GL_CULL_FACE);
        blend = glIsEnabled(GL_BLEND);
        scissor = glIsEnabled(GL_SCISSOR_TEST);
        glBindSampler(0, 0);
        glDisable(GL_CULL_FACE);
        glDisable(GL_BLEND);
        glDisable(GL_SCISSOR_TEST);
        glEnable(GL_DEPTH_TEST);
        glDepthFunc(GL_LESS);
        glDepthMask(GL_TRUE);
    }
    ~SavedState() {
        if (cull)
            glEnable(GL_CULL_FACE);
        if (blend)
            glEnable(GL_BLEND);
        if (scissor)
            glEnable(GL_SCISSOR_TEST);
        if (!depth)
            glDisable(GL_DEPTH_TEST);
        glDepthFunc(depthFunc);
        glDepthMask(write);
        glUseProgram(prog);
        glBindVertexArray(vao);
        glBindTexture(GL_TEXTURE_2D, texture);
        glBindSampler(0, sampler);
        glActiveTexture(active);
    }
};
} // namespace

Landscape::Landscape(const Triangles &mesh) : count(GLsizei(mesh.size())) {
    SavedState state;
    // Recognize unmodified unit lamp faces. Collect one light per cell.
    for (size_t i = 0; i + 2 < mesh.size() && lampCount < 16; i += 3) {
        if (mesh[i].color != color(Lamp))
            continue;
        V3 center{};
        for (int a = 0; a < 3; ++a) {
            const V3 &p = mesh[i].p, &q = mesh[i + 1].p, &r = mesh[i + 2].p;
            int b = (a + 1) % 3, c = (a + 2) % 3;
            float normal = (q[b] - p[b]) * (r[c] - p[c]) - (q[c] - p[c]) * (r[b] - p[b]);
            center[a] = std::floor((p[a] + q[a] + r[a]) / 3.f - normal * .1f) + .5f;
        }
        if (std::find(lamps, lamps + lampCount, center) == lamps + lampCount)
            lamps[lampCount++] = center;
    }
    glCreateVertexArrays(1, &vao);
    glCreateBuffers(1, &buffer);
    // Full-screen sky pass always submits three vertices, including for an empty grid.
    if (mesh.size() < 3)
        glNamedBufferData(buffer, 3 * sizeof(Vertex), nullptr, GL_STATIC_DRAW);
    else
        glNamedBufferData(buffer, mesh.size() * sizeof(Vertex), mesh.data(), GL_STATIC_DRAW);
    glVertexArrayVertexBuffer(vao, 0, buffer, 0, sizeof(Vertex));
    for (GLuint i : {0u, 1u}) {
        glEnableVertexArrayAttrib(vao, i);
        glVertexArrayAttribBinding(vao, i, 0);
        glVertexArrayAttribFormat(vao, i, 3, GL_FLOAT, GL_FALSE,
                                  i ? offsetof(Vertex, color) : offsetof(Vertex, p));
    }
    glCreateTextures(GL_TEXTURE_2D, 1, &shadow);
    glTextureStorage2D(shadow, 1, GL_DEPTH_COMPONENT24, shadowSize, shadowSize);
    glTextureParameteri(shadow, GL_TEXTURE_COMPARE_MODE, GL_COMPARE_REF_TO_TEXTURE);
    for (GLenum key : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER})
        glTextureParameteri(shadow, key, GL_LINEAR);
    for (GLenum key : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T})
        glTextureParameteri(shadow, key, GL_CLAMP_TO_EDGE);
    GLuint fbo;
    glCreateFramebuffers(1, &fbo);
    glNamedFramebufferTexture(fbo, GL_DEPTH_ATTACHMENT, shadow, 0);
    glNamedFramebufferDrawBuffer(fbo, GL_NONE);
    glNamedFramebufferReadBuffer(fbo, GL_NONE);
    check(glCheckNamedFramebufferStatus(fbo, GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE,
          "Shadow map incomplete");
    GLint oldFbo, viewport[4];
    glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &oldFbo);
    glGetIntegerv(GL_VIEWPORT, viewport);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, fbo);
    glViewport(0, 0, shadowSize, shadowSize);
    const GLfloat farPlane = 1;
    glClearBufferfv(GL_DEPTH, 0, &farPlane);
    glUseProgram(worldProgram());
    glUniform1i(3, 0);
    glBindVertexArray(vao);
    glDrawArrays(GL_TRIANGLES, 0, count);
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, oldFbo);
    glViewport(viewport[0], viewport[1], viewport[2], viewport[3]);
    glDeleteFramebuffers(1, &fbo);
}

Landscape::~Landscape() {
    glDeleteTextures(1, &shadow);
    glDeleteBuffers(1, &buffer);
    glDeleteVertexArrays(1, &vao);
}

void Landscape::draw(Camera camera, bool shadows, float fog) const {
    SavedState state;
    canvas();
    glUseProgram(worldProgram());
    glBindVertexArray(vao);
    glBindTexture(GL_TEXTURE_2D, shadow);
    const GLfloat farPlane = 1;
    glClearBufferfv(GL_DEPTH, 0, &farPlane);
    glUniform3fv(0, 1, camera.eye.data());
    glUniform3fv(1, 1, camera.target.data());
    glUniform1f(2, 1.f / std::tan(camera.fov * .00872664626f));
    glUniform1f(4, fog);
    glUniform1i(5, shadows);
    glUniform1i(6, lampCount);
    glUniform3fv(7, lampCount, lamps[0].data());
    glDisable(GL_DEPTH_TEST);
    glUniform1i(3, 1);
    glDrawArrays(GL_TRIANGLES, 0, 3);
    glEnable(GL_DEPTH_TEST);
    glUniform1i(3, 2);
    glDrawArrays(GL_TRIANGLES, 0, count);
}

Image render(const Triangles &mesh, Camera camera, bool shadows, float fog) {
    struct RestoreCanvas {
        GLint drawFbo, readFbo, viewport[4];
        RestoreCanvas() {
            glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &drawFbo);
            glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &readFbo);
            glGetIntegerv(GL_VIEWPORT, viewport);
        }
        ~RestoreCanvas() {
            glBindFramebuffer(GL_DRAW_FRAMEBUFFER, drawFbo);
            glBindFramebuffer(GL_READ_FRAMEBUFFER, readFbo);
            glViewport(viewport[0], viewport[1], viewport[2], viewport[3]);
        }
    } restore;
    Landscape(mesh).draw(camera, shadows, fog);
    return read_pixels();
}
Image render(const Triangles &mesh, Camera camera) { return render(mesh, camera, true, 1.f); }
Image render(const Grid &g, Camera camera) { return render(triangles(faces(g)), camera); }
} // namespace vox
