#include "bench.h"
#include <algorithm>
#include <cmath>
#include <numeric>

namespace vox {
namespace {
constexpr int N = 24;
float pan(int f) { return 1 - std::cos(6.2831853f * f / N); }
struct Mesh {
    GLuint vao, buf;
    GLsizei n;
    Mesh(const Triangles &t) : n(t.size()) {
        glGenVertexArrays(1, &vao);
        glBindVertexArray(vao);
        glGenBuffers(1, &buf);
        glBindBuffer(GL_ARRAY_BUFFER, buf);
        glBufferData(GL_ARRAY_BUFFER, n * sizeof(Vertex), t.data(), GL_STATIC_DRAW);
        for (int i = 0; i < 2; i++) {
            glEnableVertexAttribArray(i);
            glVertexAttribPointer(i, 3, GL_FLOAT, GL_FALSE, sizeof(Vertex), (void *)(i * sizeof(V3)));
        }
    }
    void draw() const {
        glBindVertexArray(vao);
        glDrawArrays(GL_TRIANGLES, 0, n);
    }
    ~Mesh() {
        glDeleteBuffers(1, &buf);
        glDeleteVertexArrays(1, &vao);
    }
};
void clear() {
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LESS);
    glDepthMask(GL_TRUE);
    glDisable(GL_BLEND);
    glDisable(GL_CULL_FACE);
    glClearColor(.54f, .78f, .92f, 1);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
}
// Open lawn with a split-rail fence. A break in the fence frames the trees.
Grid field() {
    Grid g(64, 24, 64);
    for (int z = 0; z < 64; z++)
        for (int x = 0; x < 64; x++) {
            g.set(x, 0, z, (x >= 29 && x <= 34) ? Sand : Grass);
            if (z == 31 && (x < 29 || x > 34)) {
                g.set(x, 3, z, Wood);
                if (x % 4 == 0)
                    for (int y = 1; y <= 4; y++)
                        g.set(x, y, z, Wood);
            }
        }
    for (auto p : std::vector<std::array<int, 2>>{
             {18, 36}, {43, 35}, {25, 23}, {39, 18}, {11, 19}, {53, 23}, {32, 10}}) {
        int x = p[0], z = p[1];
        for (int y = 1; y < 9; y++)
            g.set(x, y, z, Wood);
        for (int y = 5; y <= 12; y++) {
            int w = 1 + (12 - y) / 3;
            for (int a = -w; a <= w; a++)
                for (int b = -w; b <= w; b++)
                    if (abs(a) + abs(b) <= w + 1)
                        g.set(x + a, y, z + b, Leaf);
        }
    }
    return g;
}
void shadows(Result &r) {
    Mesh scene(triangles(faces(field())));
    constexpr int res = 128;
    GLuint maps[2], fb;
    glGenFramebuffers(1, &fb);
    glBindFramebuffer(GL_FRAMEBUFFER, fb);
    glDrawBuffer(GL_NONE);
    glReadBuffer(GL_NONE);
    glCreateTextures(GL_TEXTURE_2D, 2, maps);
    for (GLuint m : maps) {
        glTextureStorage2D(m, 1, GL_DEPTH_COMPONENT24, res, res);
        glTextureParameteri(m, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
        glTextureParameteri(m, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    }
    auto depth = program(R"(#version 450
layout(location=0) in vec3 p;
layout(location=0) uniform vec3 box;
void main(){gl_Position=vec4((p.xz+vec2(.82,-.63)*p.y-box.xy)*2./box.z,1.-p.y/16.,1);}
)",
                         R"(#version 450
void main(){}
)");
    auto shade = program(R"(#version 450
layout(location=0) in vec3 p;
layout(location=1) in vec3 c;
layout(location=0) uniform float center;
out vec3 world, tint;
void main(){
    world=p;tint=c;
    vec3 q=p-vec3(center,2,32);
    gl_Position=vec4(q.x/24.,(.8*q.y-.6*q.z)/13.5,-(.6*q.y+.8*q.z)/64.,1);
}
)",
                         R"(#version 450
in vec3 world,tint;
layout(binding=0) uniform sampler2D maps[2];
layout(location=1) uniform vec3 box[2];
out vec4 pixel;
void main(){
    int i=(.6*world.y+.8*(world.z-32.)>0.)?0:1;
    vec2 uv=(world.xz+vec2(.82,-.63)*world.y-box[i].xy)/box[i].z+.5;
    float d=i==0?texture(maps[0],uv).x:texture(maps[1],uv).x;
    bool shadow=d<1.-(world.y+.35)/32. && all(lessThan(abs(uv-.5),vec2(.5)));
    pixel=vec4(tint*(shadow?vec3(.42,.5,.62):vec3(1.08,1.05,1.)),1);
}
)");
    auto draw = [&](int side, int f) {
        float x = 29 + std::round(36 * pan(f)) / 12;
        V3 boxes[] = {{x, 41, 54}, {x, 21, 80}};
        glBindFramebuffer(GL_FRAMEBUFFER, fb);
        glViewport(0, 0, res, res);
        glUseProgram(depth);
        for (int i = 0; i < 2; i++) {
            auto &b = boxes[i];
            if (side)
                for (int k = 0; k < 2; k++)
                    b[k] = std::round(b[k] * res / b[2]) * b[2] / res;
            glFramebufferTexture2D(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_TEXTURE_2D, maps[i], 0);
            clear();
            glUniform3fv(0, 1, b.data());
            scene.draw();
        }
        canvas();
        clear();
        glUseProgram(shade);
        glUniform1f(0, x);
        glUniform3fv(1, 2, boxes[0].data());
        glBindTextures(0, 2, maps);
        scene.draw();
    };
    double flips[2] = {};
    for (int s = 0; s < 2; s++)
        for (int f = 0; f < N; f++) {
            draw(s, f);
            auto img = read_pixels();
            if (f) {
                const auto &prev = r.frames[s].back();
                int dx = int(std::round(36 * pan(f)) - std::round(36 * pan(f - 1)));
                for (int y = 0; y < H; y++)
                    for (int x = 12; x < W - 12; x++) {
                        int i = 4 * (y * W + x) + 1;
                        flips[s] += abs(int(img[i]) - prev[i + 4 * dx]) > 35;
                    }
            }
            r.frames[s].push_back(std::move(img));
        }
    check(flips[1] < flips[0], "snapping must reduce changes after pan compensation");
    r.metric("Changed pixels", "px/frame", flips[0] / (N - 1), flips[1] / (N - 1));
    r.gpu("Shadow maps + shading", [&](int s) { draw(s, 6); });
    glDeleteFramebuffers(1, &fb);
    glDeleteTextures(2, maps);
    glDeleteProgram(depth);
    glDeleteProgram(shade);
}
// The source alpha is a cutout of individual grass blades. Always downsample
// the unmodified averages so rescaling does not compound between levels.
using Alpha = std::vector<float>;
Alpha grass() {
    Alpha a(128 * 128);
    for (int i = 0; i < 16; i++) {
        float h = 51 + (i * 41) % 76, lean = std::sin(i * 3.68f) * 4;
        for (int y = 0; y < h; y++) {
            float t = y / h, center = 4 + i * 8.f + lean * t * t;
            for (int x = 0; x < 128; x++)
                if (std::abs(x - center) < 1.18f * (1 - t) + .34f)
                    a[y * 128 + x] = 1;
        }
    }
    return a;
}
double coverage(const Alpha &a) {
    return double(std::count_if(a.begin(), a.end(), [](float v) { return v >= .5f; })) / a.size();
}
std::vector<Alpha> pyramid(const Alpha &src, bool preserve) {
    std::vector<Alpha> levels{src};
    const double goal = coverage(src);
    for (int n = 64; n >= 1; n /= 2) {
        auto &prev = levels.back();
        Alpha next(n * n);
        for (int y = 0; y < n; y++)
            for (int x = 0; x < n; x++) {
                int k = y * 4 * n + x * 2;
                next[y * n + x] = .25f * (prev[k] + prev[k + 1] + prev[k + 2 * n] + prev[k + 2 * n + 1]);
            }
        levels.push_back(std::move(next));
    }
    if (preserve)
        for (size_t l = 1; l < levels.size(); l++) {
            auto &a = levels[l];
            float lo = 0, hi = 8, best = 1;
            double err = std::abs(coverage(a) - goal);
            for (int i = 0; i < 14; i++) {
                float k = (lo + hi) * .5f;
                double frac =
                    double(std::count_if(a.begin(), a.end(), [=](float v) { return v * k >= .5f; })) /
                    a.size();
                if (std::abs(frac - goal) < err) {
                    best = k;
                    err = std::abs(frac - goal);
                }
                if (frac < goal)
                    lo = k;
                else
                    hi = k;
            }
            for (float &p : a)
                p = std::min(1.f, p * best);
        }
    return levels;
}
void foliage(Result &r) {
    const auto src = grass();
    GLuint tex[2];
    glCreateTextures(GL_TEXTURE_2D, 2, tex);
    double cover[2];
    for (int s = 0; s < 2; s++) {
        auto levels = pyramid(src, s);
        cover[s] = coverage(levels[3]);
        glTextureStorage2D(tex[s], 8, GL_R32F, 128, 128);
        for (int i = 0; i < 8; i++)
            glTextureSubImage2D(tex[s], i, 0, 0, 128 >> i, 128 >> i, GL_RED, GL_FLOAT, levels[i].data());
        glTextureParameteri(tex[s], GL_TEXTURE_MIN_FILTER, GL_NEAREST_MIPMAP_NEAREST);
        glTextureParameteri(tex[s], GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    }
    check(std::abs(cover[1] - coverage(src)) < std::abs(cover[0] - coverage(src)), "grass mip coverage");
    r.metric("16×16 coverage", "%", 100 * cover[0], 100 * cover[1]);
    r.metric("Source coverage", "%", 100 * coverage(src), 100 * coverage(src));
    std::vector<Alpha> scratch;
    r.cpu("Build mip chain", [&](int s) { scratch = pyramid(src, s); });
    Mesh scene(triangles(faces(field())));
    Triangles cards;
    for (int z = 26; z <= 50; z += 4)
        for (int x = 8; x < 56; x += 2) {
            if (x >= 28 && x <= 34)
                continue;
            float a = x + .42f * std::sin(19 * x + 5 * z), b = z + .53f * std::cos(7.f * x + z);
            for (int i : {0, 1, 3, 0, 3, 2}) {
                float u = i % 2, v = i / 2;
                cards.push_back(
                    {{a + 1.8f * u, 1 + 3.6f * v, b}, {u, v, .88f + .12f * std::cos(7.f * x + z)}});
            }
        }
    Mesh blades(cards);
    auto p = program(R"(#version 450
layout(location=0) in vec3 pos;
layout(location=1) in vec3 color;
layout(location=0) uniform float eye;
out vec3 c;
void main(){
    vec3 d=pos-vec3(32,5,eye);
    gl_Position=vec4(d.x*1.125,d.y*2.-d.z*.22,-d.z*1.002-.2,-d.z);
    c=color;
}
)",
                     R"(#version 450
in vec3 c;
layout(location=1) uniform int cutout;
layout(binding=0) uniform sampler2D mask;
out vec4 pixel;
void main(){
    vec3 rgb=c;
    if(cutout!=0){
        if(texture(mask,c.xy).r<.5)discard;
        rgb=mix(vec3(.04,.24,.12),vec3(.94,.83,.16),c.y)*c.z;
    }
    pixel=vec4(rgb,1);
}
)");
    auto draw = [&](int s, int f) {
        canvas();
        clear();
        glUseProgram(p);
        glUniform1f(0, 55 + 6 * pan(f));
        glBindTextureUnit(0, tex[s]);
        glUniform1i(1, 0);
        scene.draw();
        glUniform1i(1, 1);
        blades.draw();
    };
    for (int s = 0; s < 2; s++)
        for (int f = 0; f < N; f++) {
            draw(s, f);
            r.frames[s].push_back(read_pixels());
        }
    check(r.frames[0][12] != r.frames[1][12], "coverage change must reach the frame");
    r.gpu("Scene + cutouts", [&](int s) { draw(s, 6); });
    glDeleteTextures(2, tex);
    glDeleteProgram(p);
}

// A GPU command per nonempty 4^3 chunk. First pass renders last frame's
// visible set. Second pass rejects the remaining bounds only when every
// covered pixel already has a nearer sample. Rebuild history from final IDs.
void temporal(Result &r) {
    std::array<Quads, 16 * 8 * 16> groups;
    for (auto q : faces(valley()))
        groups[q.x / 4 + 16 * (q.y / 4 + 8 * (q.z / 4))].push_back(q);
    using U4 = std::array<GLuint, 4>;
    std::vector<U4> commands;
    std::vector<V3> origins;
    std::vector<GLuint> ids;
    Triangles mesh;
    for (auto &qs : groups)
        if (!qs.empty()) {
            auto t = triangles(qs);
            auto q = qs.front();
            origins.push_back({float(q.x / 4 * 4), float(q.y / 4 * 4), float(q.z / 4 * 4)});
            ids.push_back(origins.size());
            commands.push_back({GLuint(t.size()), 1, GLuint(mesh.size()), GLuint(ids.size() - 1)});
            mesh.insert(mesh.end(), t.begin(), t.end());
        }
    Mesh scene(mesh);
    GLuint buffers[5];
    glCreateBuffers(5, buffers);
    int n = ids.size();
    glNamedBufferData(buffers[0], 16 * n, commands.data(), GL_STATIC_DRAW);
    glNamedBufferData(buffers[1], 16 * n, nullptr, GL_DYNAMIC_DRAW);
    glNamedBufferData(buffers[2], 12 * n, origins.data(), GL_STATIC_DRAW);
    glNamedBufferData(buffers[3], 4 * (n + 1), nullptr, GL_DYNAMIC_DRAW);
    glNamedBufferData(buffers[4], 4 * n, ids.data(), GL_STATIC_DRAW);
    glBindBuffer(GL_ARRAY_BUFFER, buffers[4]);
    glEnableVertexAttribArray(2);
    glVertexAttribIPointer(2, 1, GL_UNSIGNED_INT, 4, nullptr);
    glVertexAttribDivisor(2, 1);
    glBindBuffersBase(GL_SHADER_STORAGE_BUFFER, 0, 4, buffers);
    GLuint fbo, images[3];
    glCreateFramebuffers(1, &fbo);
    glCreateTextures(GL_TEXTURE_2D, 3, images);
    GLenum format[] = {GL_RGBA8, GL_R32UI, GL_DEPTH_COMPONENT32F};
    GLenum attachment[] = {GL_COLOR_ATTACHMENT0, GL_COLOR_ATTACHMENT1, GL_DEPTH_ATTACHMENT};
    for (int i = 0; i < 3; i++) {
        glTextureStorage2D(images[i], 1, format[i], W, H);
        glTextureParameteri(images[i], GL_TEXTURE_MIN_FILTER, GL_NEAREST);
        glTextureParameteri(images[i], GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        glNamedFramebufferTexture(fbo, attachment[i], images[i], 0);
    }
    glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glViewport(0, 0, W, H);
    check(glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE, "visibility framebuffer");
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LESS);
    glDepthMask(GL_TRUE);
    glDisable(GL_BLEND);
    glDisable(GL_CULL_FACE);
    std::string projection = R"(#version 450
layout(location=0) uniform float eye;
vec4 project(vec3 p){
    vec3 d=p-vec3(eye,13,57);
    return vec4(d.x*.94,d.y*1.67-d.z*.22,-d.z*1.002-.2,-d.z);
}
)";
    GLuint draw = program((projection + R"(
layout(location=0) in vec3 p;
layout(location=1) in vec3 c;
layout(location=2) in uint id;
flat out uint chunk;
out vec3 tint;
void main(){
    gl_Position=project(p);chunk=id;
    tint=mix(c,vec3(.63,.82,.95),smoothstep(25.,80.,57.-p.z)*.65);
}
)")
                              .c_str(),
                          R"(#version 450
flat in uint chunk;
in vec3 tint;
layout(location=0) out vec4 rgba;
layout(location=1) out uint owner;
void main(){rgba=vec4(tint,1);owner=chunk;}
)");
    // A max-depth texture gives conservative 8x8 tile tests, including the
    // partially filled row of tiles at the top of the framebuffer.
    GLuint tiles;
    glCreateTextures(GL_TEXTURE_2D, 1, &tiles);
    glTextureStorage2D(tiles, 1, GL_R32F, (W + 7) / 8, (H + 7) / 8);
    glTextureParameteri(tiles, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTextureParameteri(tiles, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    GLuint reduce = compute(R"(#version 450
layout(local_size_x=8,local_size_y=8) in;
layout(binding=0) uniform sampler2D depth;
layout(r32f,binding=0) writeonly uniform image2D reduced;
shared uint farthest;
void main(){
    if(gl_LocalInvocationIndex==0)farthest=0;
    barrier();
    ivec2 p=ivec2(gl_GlobalInvocationID.xy);
    if(all(lessThan(p,textureSize(depth,0))))atomicMax(farthest,floatBitsToUint(texelFetch(depth,p,0).r));
    barrier();
    if(gl_LocalInvocationIndex==0)imageStore(reduced,ivec2(gl_WorkGroupID.xy),vec4(uintBitsToFloat(farthest)));
}
)");
    GLuint cull = compute((projection + R"(
layout(local_size_x=64) in;
layout(location=1) uniform int pass;
layout(std430,binding=0) readonly buffer InputList {uvec4 cmds[];};
layout(std430,binding=1) writeonly buffer OutputList {uvec4 outcmd[];};
layout(std430,binding=2) readonly buffer Bounds {float xyz[];};
layout(std430,binding=3) readonly buffer History {uint visible[];};
layout(binding=0) uniform sampler2D zmap;
bool exposed(uint i){
    vec3 o=vec3(xyz[3*i],xyz[3*i+1],xyz[3*i+2]);
    if(o.z>=57.)return false;
    if(o.z+4.>=56.9)return true;
    ivec2 size=ivec2(576,324);
    vec3 lo=vec3(1e6),hi=-lo;
    for(int k=0;k<8;k++){
        vec4 v=project(o+vec3(k&1,(k>>1)&1,k>>2)*4.);
        vec3 t=.5+.5*v.xyz/v.w;
        lo=min(lo,t);hi=max(hi,t);
    }
    ivec2 a=max(ivec2(0),ivec2(floor(lo.xy*size))-1)/8;
    ivec2 b=(min(size,ivec2(ceil(hi.xy*size))+1)+7)/8;
    if(pass==2)return all(lessThan(a,b));
    for(int y=a.y;y<b.y;y++)for(int x=a.x;x<b.x;x++)
        if(texelFetch(zmap,ivec2(x,y),0).r>=lo.z-.00001)return true;
    return false;
}
void main(){
    uint i=gl_GlobalInvocationID.x;
    if(i>=cmds.length())return;
    bool prior=visible[i+1]!=0;
    bool keep=pass==0?prior:((pass==2||!prior)&&exposed(i));
    uvec4 c=cmds[i];c.y=keep?1:0;outcmd[i]=c;
}
)")
                              .c_str());
    GLuint gather = compute(R"(#version 450
layout(local_size_x=8,local_size_y=8) in;
layout(binding=0) uniform usampler2D owners;
layout(std430,binding=3) buffer History {uint visible[];};
void main(){
    ivec2 p=ivec2(gl_GlobalInvocationID.xy);
    if(all(lessThan(p,textureSize(owners,0))))atomicOr(visible[texelFetch(owners,p,0).x],1u);
}
)");
    const GLuint zero[4] = {};
    const GLfloat sky[] = {.63f, .82f, .95f, 1}, one = 1;
    auto reset = [&]() {
        glMemoryBarrier(GL_BUFFER_UPDATE_BARRIER_BIT);
        glClearNamedBufferData(buffers[3], GL_R32UI, GL_RED_INTEGER, GL_UNSIGNED_INT, zero);
    };
    reset();
    auto frame = [&](int s, int f, bool stats) {
        float x = 29 + 6 * pan(f);
        glDrawBuffers(s ? 2 : 1, attachment);
        glClearBufferfv(GL_COLOR, 0, sky);
        if (s)
            glClearBufferuiv(GL_COLOR, 1, zero);
        glClearBufferfv(GL_DEPTH, 0, &one);
        glBindBuffer(GL_DRAW_INDIRECT_BUFFER, buffers[1]);
        int counts[2] = {};
        for (int pass = 0; pass <= s; pass++) {
            if (pass) {
                glUseProgram(reduce);
                glBindTextureUnit(0, images[2]);
                glBindImageTexture(0, tiles, 0, GL_FALSE, 0, GL_WRITE_ONLY, GL_R32F);
                glDispatchCompute((W + 7) / 8, (H + 7) / 8, 1);
                glMemoryBarrier(GL_TEXTURE_FETCH_BARRIER_BIT);
            }
            glUseProgram(cull);
            glUniform1f(0, x);
            glUniform1i(1, s ? pass : 2);
            glBindTextureUnit(0, tiles);
            glDispatchCompute((n + 63) / 64, 1, 1);
            glMemoryBarrier(GL_COMMAND_BARRIER_BIT | GL_BUFFER_UPDATE_BARRIER_BIT);
            glUseProgram(draw);
            glUniform1f(0, x);
            glMultiDrawArraysIndirect(GL_TRIANGLES, nullptr, n, 0);
            if (stats) {
                glGetNamedBufferSubData(buffers[1], 0, 16 * n, commands.data());
                for (auto c : commands)
                    counts[pass] += c[1];
            }
        }
        if (s) {
            reset();
            glUseProgram(gather);
            glBindTextureUnit(0, images[1]);
            glDispatchCompute((W + 7) / 8, (H + 7) / 8, 1);
            glMemoryBarrier(GL_SHADER_STORAGE_BARRIER_BIT);
        }
        return std::pair<int, int>{counts[0] + counts[1], counts[1]};
    };
    double total[2] = {}, retested = 0;
    std::vector<GLuint> prior(n + 1), now(n + 1);
    int newlyVisible = 0;
    for (int f = 0; f < N; f++) {
        for (int s = 0; s < 2; s++) {
            auto count = frame(s, f, true);
            total[s] += count.first;
            if (s) {
                glMemoryBarrier(GL_BUFFER_UPDATE_BARRIER_BIT);
                glGetNamedBufferSubData(buffers[3], 0, 4 * (n + 1), now.data());
                if (f) {
                    retested += count.second;
                    check(count.first - count.second == std::accumulate(prior.begin() + 1, prior.end(), 0),
                          "previous visibility reuse");
                    for (int i = 1; i <= n; i++)
                        newlyVisible += now[i] && !prior[i];
                }
                now.swap(prior);
            }
            r.frames[s].push_back(read_pixels());
        }
        check(r.frames[0].back() == r.frames[1].back(), "visibility mismatch frame " + std::to_string(f));
    }
    check(total[0] > total[1] && newlyVisible > 0, "expected culling and rediscovery");
    r.metric("Chunks drawn", "per frame", total[0] / N, total[1] / N);
    int f[] = {0, 0};
    r.gpu("GPU frame", [&](int s) { frame(s, (f[s]++) % N, false); }, 48, 24);
    r.metric("Second pass draws", "per frame", 0, retested / (N - 1));
    canvas();
    glDeleteBuffers(5, buffers);
    glDeleteFramebuffers(1, &fbo);
    glDeleteTextures(3, images);
    glDeleteTextures(1, &tiles);
    glDeleteProgram(reduce);
    glDeleteProgram(draw);
    glDeleteProgram(cull);
    glDeleteProgram(gather);
}
} // namespace
void effects(int id, Result &r) {
    if (id == 618)
        shadows(r);
    else if (id == 619)
        foliage(r);
    else
        temporal(r);
}
} // namespace vox
