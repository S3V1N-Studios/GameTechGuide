#include "bench.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <numeric>

namespace vox {
namespace {
using Samples = std::vector<double>;
using Clock = std::chrono::steady_clock;
double median(Samples a) {
    std::sort(a.begin(), a.end());
    return a[a.size() / 2];
}
struct Timings {
    double cpu, gpu;
};
struct Timer {
    GLuint q[2];
    Timer() {
        GLint bits = 0;
        glGetQueryiv(GL_TIMESTAMP, GL_QUERY_COUNTER_BITS, &bits);
        check(bits > 0, "GL timestamps unavailable");
        glGenQueries(2, q);
    }
    ~Timer() { glDeleteQueries(2, q); }
    template <class Fn> Timings measure(Fn fn) {
        glQueryCounter(q[0], GL_TIMESTAMP);
        auto begin = Clock::now();
        fn();
        auto end = Clock::now();
        glQueryCounter(q[1], GL_TIMESTAMP);
        GLuint64 a, b;
        glGetQueryObjectui64v(q[1], GL_QUERY_RESULT, &b);
        glGetQueryObjectui64v(q[0], GL_QUERY_RESULT, &a);
        check(b >= a, "non-monotonic timestamp");
        return {std::chrono::duration<double, std::micro>(end - begin).count(), (b - a) * .001};
    }
};

struct Shadows {
    GLuint vao, vbo, tex, prog;
    GLsizei count;
    Shadows(const Grid &g, Camera c) {
        prog = program(R"(#version 450 core
layout(location=0) in vec3 p;
layout(location=1) in vec3 col;
layout(location=0) uniform vec3 eye;
layout(location=1) uniform vec3 target;
layout(location=2) uniform float focal;
out vec3 world;
out vec3 albedo;
void main(){
    vec3 f=normalize(target-eye),r=normalize(cross(f,vec3(0,1,0))),u=cross(r,f);
    vec3 v=p-eye;
    float z=dot(v,f);
    gl_Position=vec4(dot(v,r)*focal*9./16.,dot(v,u)*focal,1.001*z-.2,z);
    world=p;
    albedo=col;
})",
                       R"(#version 450 core
layout(early_fragment_tests) in;
layout(binding=0) uniform usampler3D volume;
layout(location=3) uniform int rays;
in vec3 world;
in vec3 albedo;
out vec4 frag;
void main(){
    vec3 n=normalize(cross(dFdx(world),dFdy(world)));
    vec3 start=world+.035*n;
    float sun=0.;
    for(int i=0;i<rays;++i){
        vec2 disk=sqrt((float(i)+.5)/float(rays))*vec2(cos(2.4*i),sin(2.4*i));
        vec3 dir=normalize(vec3(-.64+.35*disk.x,1.,.37+.35*disk.y));
        if(dot(dir,n)<0.)continue;
        float light=1.;
        for(int j=1;j<=22;++j){
            if(textureLod(volume,(start+dir*(.6*j))/vec3(textureSize(volume,0)),0.).r!=0u){
                light=0.;break;
            }
        }
        sun+=light;
    }
    vec3 rgb=albedo*(vec3(.68,.74,.86)+vec3(.48,.40,.22)*sun/float(rays));
    frag=vec4(mix(rgb,vec3(.70,.85,.96),smoothstep(10.,105.,gl_FragCoord.w>0.?1./gl_FragCoord.w:105.)*.62),1.);
})");
        glUseProgram(prog);
        glUniform3fv(0, 1, c.eye.data());
        glUniform3fv(1, 1, c.target.data());
        glUniform1f(2, 1.f / std::tan(c.fov * .00872664626f));
        glCreateTextures(GL_TEXTURE_3D, 1, &tex);
        glTextureStorage3D(tex, 1, GL_R8UI, g.nx, g.ny, g.nz);
        glTextureSubImage3D(tex, 0, 0, 0, 0, g.nx, g.ny, g.nz, GL_RED_INTEGER, GL_UNSIGNED_BYTE,
                            g.cells.data());
        for (auto p : {GL_TEXTURE_MIN_FILTER, GL_TEXTURE_MAG_FILTER})
            glTextureParameteri(tex, p, GL_NEAREST);
        for (auto p : {GL_TEXTURE_WRAP_S, GL_TEXTURE_WRAP_T, GL_TEXTURE_WRAP_R})
            glTextureParameteri(tex, p, GL_CLAMP_TO_BORDER);
        GLuint border[4] = {};
        glTextureParameterIuiv(tex, GL_TEXTURE_BORDER_COLOR, border);
        glBindTextureUnit(0, tex);
        glCreateBuffers(1, &vbo);
        glCreateVertexArrays(1, &vao);
        glVertexArrayVertexBuffer(vao, 0, vbo, 0, sizeof(Vertex));
        for (int i = 0; i < 2; ++i) {
            glEnableVertexArrayAttrib(vao, i);
            glVertexArrayAttribFormat(vao, i, 3, GL_FLOAT, GL_FALSE, i ? offsetof(Vertex, color) : 0);
            glVertexArrayAttribBinding(vao, i, 0);
        }
        glBindVertexArray(vao);
        upload(triangles(faces(g)));
        canvas();
        glEnable(GL_DEPTH_TEST);
        glDepthFunc(GL_LESS);
        glDisable(GL_CULL_FACE);
        glDisable(GL_BLEND);
        glClearColor(.60f, .80f, .96f, 1.f);
    }
    void upload(const Triangles &t) {
        count = GLsizei(t.size());
        glNamedBufferData(vbo, t.size() * sizeof(Vertex), t.data(), GL_STATIC_DRAW);
    }
    void draw(int rays) {
        glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
        glUniform1i(3, rays);
        glDrawArrays(GL_TRIANGLES, 0, count);
    }
    ~Shadows() {
        glUseProgram(0);
        glDeleteVertexArrays(1, &vao);
        glDeleteBuffers(1, &vbo);
        glDeleteTextures(1, &tex);
        glDeleteProgram(prog);
    }
};
constexpr int trials = 51;
void timestamp(Result &r) {
    Shadows scene(valley(), view(4));
    Timer timer;
    Samples cpu, gpu;
    for (int i = -6; i < trials; ++i) {
        auto t = timer.measure([&] { scene.draw(12); });
        if (i >= 0) {
            cpu.push_back(t.cpu);
            gpu.push_back(t.gpu);
        }
        if (i >= trials - 2)
            r.frames[i % 2].push_back(read_pixels());
    }
    check(r.frames[0] == r.frames[1], "draw mismatch");
    r.samples("Interval", "us", cpu, gpu);
    r.metric("Triangles", "count", scene.count / 3, scene.count / 3);
    r.metric("Sun directions", "/fragment", 12, 12);
}
void adaptive(Result &r) {
    Shadows scene(valley(), view(1));
    Timer timer;
    Samples calibration, times[2], counts[2];
    auto run = [&](int rays) { return timer.measure([&] { scene.draw(rays); }).gpu; };
    for (int i = -5; i < 11; ++i) {
        double t = run(24);
        if (i >= 0)
            calibration.push_back(t);
    }
    const double budget = median(calibration) * .60;
    int rays = 24, misses[2] = {};
    for (int i = 0; i < trials; ++i)
        for (int k = 0; k < 2; ++k) {
            int side = k ^ (i & 1), n = side ? rays : 24;
            double t = run(n);
            times[side].push_back(t);
            counts[side].push_back(n);
            misses[side] += t > budget;
            if (side) {
                if (t > budget)
                    rays = std::max(1, rays - 2);
                else if (t < .80 * budget)
                    rays = std::min(24, rays + 1);
            }
        }
    // Capture the most representative quality setting, independent of the last outlier.
    for (int s = 0; s < 2; ++s) {
        scene.draw(int(median(counts[s])));
        r.frames[s].push_back(read_pixels());
    }
    double error = 0;
    for (int i = 0; i < W * H * 4; ++i)
        if (i % 4 != 3)
            error += std::abs(int(r.frames[0][0][i]) - r.frames[1][0][i]);
    r.samples("GPU pass", "us", times[0], times[1]);
    r.samples("Sun directions", "/fragment", counts[0], counts[1]);
    r.metric("Budget", "us", budget, budget);
    r.metric("Over budget", "/51", misses[0], misses[1]);
    r.metric("Mean RGB error", "/255", 0, error / (W * H * 3));
}
void bottleneck(Result &r) {
    auto g = valley();
    Shadows scene(g, view(0));
    Timer timer;
    Samples cpu[2], gpu[2], total[2];
    for (int i = -6; i < trials; ++i)
        for (int k = 0; k < 2; ++k) {
            int s = k ^ (i & 1);
            auto start = Clock::now();
            if (!s)
                scene.upload(triangles(faces(g)));
            auto prepared = Clock::now();
            auto t = timer.measure([&] { scene.draw(12); });
            auto end = Clock::now();
            if (i >= 0) {
                cpu[s].push_back(std::chrono::duration<double, std::micro>(prepared - start).count() + t.cpu);
                gpu[s].push_back(t.gpu);
                total[s].push_back(std::chrono::duration<double, std::micro>(end - start).count());
            }
            if (i == trials - 1)
                r.frames[s].push_back(read_pixels());
        }
    check(r.frames[0] == r.frames[1], "cached mesh mismatch");
    r.samples("CPU work", "us", cpu[0], cpu[1]);
    r.samples("GPU draw", "us", gpu[0], gpu[1]);
    r.samples("Wait included", "us", total[0], total[1]);
    r.metric("Triangles", "count", scene.count / 3, scene.count / 3);
    r.metric("Mesh uploads", "B", scene.count * sizeof(Vertex), 0);
}

void divergence(Result &r) {
    const auto g = valley();
    const int n = int(g.cells.size());
    std::vector<GLuint> cells(g.cells.begin(), g.cells.end()), order(n), light(n), reference;
    std::iota(order.begin(), order.end(), 0);
    GLuint buf[4], p = compute(R"(#version 450 core
layout(local_size_x=128) in;
layout(binding=0,std430) readonly buffer Cells {uint cells[];};
layout(binding=1,std430) readonly buffer Order {uint ids[];};
layout(binding=2,std430) writeonly buffer Light {uint light[];};
void main(){
    uint id=ids[gl_GlobalInvocationID.x];
    int x=int(id%64u),y=int(id/64u%32u),z=int(id/2048u);
    uint clear=0;
    if(cells[id]!=0u){
        for(int dy=1;dy<=10;++dy){
            int row=64*(y+dy)+2048*z;
            if(y+dy>=32)clear+=3u;
            else {
                clear+=uint(cells[row+x]==0u);
                clear+=uint(x<dy || cells[row+x-dy]==0u);
                clear+=uint(x+dy>=64 || cells[row+x+dy]==0u);
            }
        }
    }
    light[id]=clear;
})");
    glUseProgram(p);
    glCreateBuffers(4, buf);
    glNamedBufferData(buf[0], 4 * n, cells.data(), GL_STATIC_DRAW);
    glNamedBufferData(buf[3], 4 * n, nullptr, GL_DYNAMIC_COPY);
    glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 0, buf[0]);
    glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 2, buf[3]);
    int mixed[2] = {};
    for (int s = 0; s < 2; ++s) {
        if (s)
            std::stable_partition(order.begin(), order.end(), [&](int i) { return cells[i] != 0; });
        for (int j = 0; j < n; j += 32) {
            int occupied = 0;
            for (int k = 0; k < 32; ++k)
                occupied += cells[order[j + k]] != 0;
            mixed[s] += occupied > 0 && occupied < 32;
        }
        glNamedBufferData(buf[s + 1], 4 * n, order.data(), GL_STATIC_DRAW);
    }
    auto run = [&](int s) {
        glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 1, buf[s + 1]);
        glDispatchCompute(n / 128, 1, 1);
        glMemoryBarrier(GL_SHADER_STORAGE_BARRIER_BIT | GL_BUFFER_UPDATE_BARRIER_BIT);
    };
    r.metric("Mixed groups", "/4096", mixed[0], mixed[1]);
    r.gpu("GPU skylight", run, 51, 5, 16);
    r.metric("Cell visits", "count", n, n);
    for (int s = 0; s < 2; ++s) {
        GLuint sentinel = ~0u;
        glClearNamedBufferData(buf[3], GL_R32UI, GL_RED_INTEGER, GL_UNSIGNED_INT, &sentinel);
        run(s);
        glGetNamedBufferSubData(buf[3], 0, 4 * n, light.data());
        check(*std::max_element(light.begin(), light.end()) <= 30, "missing skylight result");
        if (!s)
            reference = light;
        else
            check(reference == light, "skylight mismatch");
        auto qs = faces(g);
        auto t = triangles(qs);
        for (size_t j = 0; j < qs.size(); ++j) {
            auto q = qs[j];
            float f = .60f + .40f * light[g.index(q.x, q.y, q.z)] / 30.f;
            for (int k = 0; k < 6; ++k)
                for (float &c : t[j * 6 + k].color)
                    c *= f;
        }
        r.frames[s].push_back(render(t, view(2)));
        glUseProgram(p);
    }
    r.metric("Mismatched cells", "count", 0, 0);
    glUseProgram(0);
    glDeleteProgram(p);
    glDeleteBuffers(4, buf);
}
void bandwidth(Result &r) {
    constexpr size_t worlds = 256;
    auto g = valley();
    size_t n = g.cells.size() * worlds;
    std::vector<uint8_t> ids;
    ids.reserve(n);
    for (unsigned i = 0; i < worlds; ++i) {
        auto world = valley(73 + i);
        ids.insert(ids.end(), world.cells.begin(), world.cells.end());
    }
    std::vector<GLuint> wide(ids.begin(), ids.end());
    GLuint src[2], dst[2];
    glCreateBuffers(2, src);
    glCreateBuffers(2, dst);
    const size_t bytes[] = {4 * n, n};
    for (int s = 0; s < 2; ++s) {
        const void *data = s ? static_cast<const void *>(ids.data()) : static_cast<const void *>(wide.data());
        glNamedBufferData(src[s], bytes[s], data, GL_STATIC_COPY);
        glNamedBufferData(dst[s], bytes[s], nullptr, GL_DYNAMIC_COPY);
    }
    auto copy = [&](int s) { glCopyNamedBufferSubData(src[s], dst[s], 0, 0, bytes[s]); };
    Timer timer;
    Samples elapsed[2], rate[2];
    for (int i = -5; i < trials; ++i)
        for (int k = 0; k < 2; ++k) {
            int s = k ^ (i & 1);
            double us = timer.measure([&] { copy(s); }).gpu;
            if (i >= 0) {
                check(us > 0, "invalid copy duration");
                elapsed[s].push_back(us);
                rate[s].push_back(2. * bytes[s] / (us * 1000.));
            }
        }
    r.samples("GPU copy", "us", elapsed[0], elapsed[1]);
    r.samples("Read + write", "GB/s", rate[0], rate[1]);
    r.metric("Traffic", "MiB", 2 * bytes[0] / 1048576., 2 * bytes[1] / 1048576.);
    r.metric("Voxel IDs", "count", n, n);
    glGetNamedBufferSubData(dst[0], 0, bytes[0], wide.data());
    check(std::equal(ids.begin(), ids.end(), wide.begin()), "32-bit copy mismatch");
    std::copy_n(wide.begin(), g.cells.size(), g.cells.begin());
    r.frames[0].push_back(render(g, view(3)));
    std::vector<uint8_t> compact(n);
    glGetNamedBufferSubData(dst[1], 0, bytes[1], compact.data());
    check(compact == ids, "8-bit copy mismatch");
    std::copy_n(compact.begin(), g.cells.size(), g.cells.begin());
    r.frames[1].push_back(render(g, view(3)));
    r.metric("Mismatched IDs", "count", 0, 0);
    glDeleteBuffers(2, src);
    glDeleteBuffers(2, dst);
}
} // namespace
void profiling(int id, Result &r) {
    switch (id) {
    case 616:
        timestamp(r);
        break;
    case 617:
        adaptive(r);
        break;
    case 621:
        divergence(r);
        break;
    case 622:
        bandwidth(r);
        break;
    case 623:
        bottleneck(r);
        break;
    default:
        check(false, "unknown profiling case");
    }
    glcheck("profiling");
}
} // namespace vox
