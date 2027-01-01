#include "bench.h"
#include <algorithm>
#include <cmath>
#include <cstring>

namespace vox {
namespace {
using Words = std::vector<uint32_t>;
// The cell's linear index fits 17 bits in this valley. Store the outward
// direction in the next three bits, then the material.
uint32_t pack(int index, int direction, int material) {
    return uint32_t(index | direction << 17 | material << 20);
}
struct Command {
    uint32_t count = 0, instances = 1, first = 0, base = 0;
};
static_assert(sizeof(Command) == 16);

struct Buffers {
    std::vector<GLuint> ids;
    explicit Buffers(size_t n) : ids(n) { glCreateBuffers(n, ids.data()); }
    ~Buffers() { glDeleteBuffers(ids.size(), ids.data()); }
    GLuint operator[](size_t i) const { return ids[i]; }
    Buffers(const Buffers &) = delete;
    Buffers &operator=(const Buffers &) = delete;
};

const char *vertex = R"(
layout(location=0) uniform vec3 eye;
layout(location=1) uniform vec3 target;
layout(location=2) uniform vec2 scale;
layout(location=3) uniform vec3 palette[16];
#ifdef EXPANDED
layout(location=0) in uvec4 corner;
#else
layout(std430,binding=0) readonly buffer Mesh { uint faces[]; };
const int corners[6]=int[](0,1,3,0,3,2);
#endif
flat out vec3 albedo;
out float distanceZ;
void main(){
#ifdef EXPANDED
    vec3 p=vec3(corner.xyz);
    uint key=corner.w;
#else
    uint key=faces[gl_VertexID/6];
    vec3 p=vec3(key&63u,(key>>6)&31u,(key>>11)&63u);
    int axis=int((key>>18)&3u);
    int k=corners[gl_VertexID%6];
    p[axis]+=float((key>>17)&1u);
    p[(axis+1)%3]+=float(k&1);
    p[(axis+2)%3]+=float(k>>1);
#endif
    const float shade[6]=float[](.72,.86,.53,1.10,.64,.93);
    uint hash=(key*2654435761u)>>24;
    albedo=palette[key>>20]*shade[(key>>17)&7u]*(.93+.14*float(hash)/255.);
    vec3 forward=normalize(target-eye);
    vec3 right=normalize(cross(forward,vec3(0,1,0)));
    vec3 v=p-eye;
    distanceZ=dot(v,forward);
    gl_Position=vec4(scale*vec2(dot(v,right),dot(v,cross(right,forward))),
                     1.001*distanceZ-.2,distanceZ);
}
)";
const char *fragment = R"(#version 450 core
flat in vec3 albedo;
in float distanceZ;
out vec4 rgba;
void main(){
    rgba=vec4(mix(albedo,vec3(.76,.87,.96),smoothstep(10.,120.,distanceZ)*.52),1.);
}
)";
struct Pipeline {
    GLuint vao, shader;
    Pipeline(Camera c, bool expanded = false) {
        std::string source = "#version 450 core\n";
        if (expanded)
            source += "#define EXPANDED\n";
        shader = program((source + vertex).c_str(), fragment);
        glCreateVertexArrays(1, &vao);
        glProgramUniform3fv(shader, 0, 1, c.eye.data());
        glProgramUniform3fv(shader, 1, 1, c.target.data());
        float f = 1.f / std::tan(c.fov * .00872664626f);
        glProgramUniform2f(shader, 2, f * H / W, f);
        for (int i = 1; i <= Snow; ++i)
            glProgramUniform3fv(shader, 3 + i, 1, color(i).data());
    }
    ~Pipeline() {
        glDeleteVertexArrays(1, &vao);
        glDeleteProgram(shader);
    }
    void start() const {
        glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
        glUseProgram(shader);
        glBindVertexArray(vao);
    }
};
void capture(Result &r, const std::function<void(int)> &draw) {
    for (int side : {0, 1}) {
        draw(side);
        r.frames[side].push_back(read_pixels());
        glcheck("voxel geometry capture");
    }
    check(r.frames[0].back() == r.frames[1].back(), "geometry A/B pixels differ");
}
void packed(Result &r, Camera c, const Words &mesh) {
    Pipeline a(c, true), b(c);
    std::vector<std::array<uint32_t, 4>> vertices;
    for (auto key : mesh) {
        int axis = (key >> 18) & 3;
        for (int corner : {0, 1, 3, 0, 3, 2}) {
            std::array<uint32_t, 4> v = {key & 63, (key >> 6) & 31, (key >> 11) & 63, key};
            v[axis] += (key >> 17) & 1;
            v[(axis + 1) % 3] += corner & 1;
            v[(axis + 2) % 3] += corner >> 1;
            vertices.push_back(v);
        }
    }
    Buffers storage(2);
    size_t bytes = vertices.size() * sizeof(vertices[0]);
    glNamedBufferStorage(storage[0], bytes, vertices.data(), 0);
    glVertexArrayVertexBuffer(a.vao, 0, storage[0], 0, sizeof(vertices[0]));
    glVertexArrayAttribIFormat(a.vao, 0, 4, GL_UNSIGNED_INT, 0);
    glEnableVertexArrayAttrib(a.vao, 0);
    glNamedBufferStorage(storage[1], mesh.size() * 4, mesh.data(), 0);
    glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 0, storage[1]);
    auto draw = [&](int side) {
        (side ? b : a).start();
        glDrawArrays(GL_TRIANGLES, 0, vertices.size());
    };
    capture(r, draw);
    r.metric("Mesh payload", "B", bytes, mesh.size() * 4);
    r.gpu("GPU clear + draw", draw);
    r.metric("Vertices submitted", "vertices", vertices.size(), vertices.size());
}

// One invocation per cell. The indirect vertex count doubles as the append
// cursor so the draw never needs a count transfer back to the CPU.
const char *mesher = R"(#version 450 core
layout(local_size_x=128) in;
layout(binding=0) uniform usamplerBuffer grid;
layout(std430,binding=0) writeonly buffer Mesh { uint faces[]; };
layout(std430,binding=1) buffer Draw { uint count; };
void main(){
    int i=int(gl_GlobalInvocationID.x);
    uint m=texelFetch(grid,i).r;
    if(m==0u)return;
    ivec3 p=ivec3(i&63,(i>>6)&31,i>>11);
    const ivec3 hi=ivec3(63,31,63),stride=ivec3(1,64,2048);
    for(int d=0;d<6;d++){
        int a=d/2;
        bool positive=(d&1)!=0;
        if(p[a]==(positive?hi[a]:0) ||
           texelFetch(grid,i+(positive?stride[a]:-stride[a])).r==0u){
            uint slot=atomicAdd(count,6u)/6u;
            faces[slot]=uint(i)|(uint(d)<<17)|(m<<20);
        }
    }
}
)";
void meshing(Result &r, Pipeline &pipe, const Grid &g, Words expected) {
    Buffers buffers(5);
    GLuint cells = buffers[4], texture, kernel = compute(mesher);
    glNamedBufferStorage(cells, g.cells.size(), nullptr, GL_DYNAMIC_STORAGE_BIT);
    glCreateTextures(GL_TEXTURE_BUFFER, 1, &texture);
    glTextureBuffer(texture, GL_R8UI, cells);
    glBindTextureUnit(0, texture);
    for (int i = 0; i < 2; i++) {
        glNamedBufferStorage(buffers[i], 6 * g.cells.size() * 4, nullptr, GL_DYNAMIC_STORAGE_BIT);
        glNamedBufferStorage(buffers[2 + i], sizeof(Command), nullptr, GL_DYNAMIC_STORAGE_BIT);
    }
    Words cpu;
    cpu.reserve(expected.size());
    auto rebuild = [&](int side) {
        GLuint output = buffers[side], args = buffers[2 + side];
        glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 0, output);
        glBindBuffer(GL_DRAW_INDIRECT_BUFFER, args);
        Command cmd;
        if (side) {
            glNamedBufferSubData(cells, 0, g.cells.size(), g.cells.data());
            glNamedBufferSubData(args, 0, sizeof(cmd), &cmd);
            glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 1, args);
            glUseProgram(kernel);
            glDispatchCompute(g.cells.size() / 128, 1, 1);
            glMemoryBarrier(GL_COMMAND_BARRIER_BIT | GL_SHADER_STORAGE_BARRIER_BIT |
                            GL_BUFFER_UPDATE_BARRIER_BIT);
        } else {
            cpu.clear();
            for (int z = 0; z < g.nz; z++)
                for (int y = 0; y < g.ny; y++)
                    for (int x = 0; x < g.nx; x++) {
                        int i = g.index(x, y, z), m = g.cells[i];
                        if (!m)
                            continue;
                        if (!g.get(x - 1, y, z))
                            cpu.push_back(pack(i, 0, m));
                        if (!g.get(x + 1, y, z))
                            cpu.push_back(pack(i, 1, m));
                        if (!g.get(x, y - 1, z))
                            cpu.push_back(pack(i, 2, m));
                        if (!g.get(x, y + 1, z))
                            cpu.push_back(pack(i, 3, m));
                        if (!g.get(x, y, z - 1))
                            cpu.push_back(pack(i, 4, m));
                        if (!g.get(x, y, z + 1))
                            cpu.push_back(pack(i, 5, m));
                    }
            cmd.count = cpu.size() * 6;
            glNamedBufferSubData(output, 0, cpu.size() * 4, cpu.data());
            glNamedBufferSubData(args, 0, sizeof(cmd), &cmd);
        }
        pipe.start();
        glDrawArraysIndirect(GL_TRIANGLES, nullptr);
        glFinish();
    };
    capture(r, rebuild);
    r.cpu("Rebuild to finish", rebuild);
    r.metric("Upload payload", "B", expected.size() * 4 + sizeof(Command), g.cells.size() + sizeof(Command));
    std::sort(expected.begin(), expected.end());
    for (int i = 0; i < 2; i++) {
        Command cmd;
        glGetNamedBufferSubData(buffers[2 + i], 0, sizeof(cmd), &cmd);
        check(cmd.count == 6 * expected.size(), "mesher vertex count");
        Words actual(expected.size());
        glGetNamedBufferSubData(buffers[i], 0, actual.size() * 4, actual.data());
        std::sort(actual.begin(), actual.end());
        check(actual == expected, "mesher faces differ from reference");
    }
    r.metric("Verified faces", "faces", expected.size(), expected.size());
    glDeleteTextures(1, &texture);
    glDeleteProgram(kernel);
}

// Contiguous chunks of 4^3 cells. Keep empty chunks off both draw lists.
struct Chunks {
    Words words;
    std::vector<Command> draws;
    explicit Chunks(const Words &mesh) {
        std::vector<Words> bins(16 * 8 * 16);
        for (auto k : mesh) {
            int x = (k >> 2) & 15, y = (k >> 8) & 7, z = (k >> 13) & 15;
            bins[x + 16 * y + 128 * z].push_back(k);
        }
        for (auto &bin : bins)
            if (!bin.empty()) {
                draws.push_back({uint32_t(bin.size() * 6), 1, uint32_t(words.size() * 6), 0});
                words.insert(words.end(), bin.begin(), bin.end());
            }
    }
};
void indirect(Result &r, Pipeline &pipe, const Chunks &chunks) {
    Buffers buffers(2);
    glNamedBufferStorage(buffers[0], chunks.words.size() * 4, chunks.words.data(), 0);
    glNamedBufferStorage(buffers[1], chunks.draws.size() * sizeof(Command), chunks.draws.data(), 0);
    glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 0, buffers[0]);
    glBindBuffer(GL_DRAW_INDIRECT_BUFFER, buffers[1]);
    auto draw = [&](int side) {
        pipe.start();
        if (side)
            glMultiDrawArraysIndirect(GL_TRIANGLES, nullptr, chunks.draws.size(), 0);
        else
            for (auto &cmd : chunks.draws)
                glDrawArrays(GL_TRIANGLES, cmd.first, cmd.count);
    };
    capture(r, draw);
    r.metric("API draw calls", "calls", chunks.draws.size(), 1);
    r.cpu("CPU clear + submit", draw, 51, 5, true);
    glFinish();
    r.gpu("GPU clear + draw", draw);
    r.metric("Chunks drawn", "chunks", chunks.draws.size(), chunks.draws.size());
    r.metric("Command buffer", "B", 0, chunks.draws.size() * sizeof(Command));
}
void stream(Result &r, Pipeline &pipe, const Chunks &chunks) {
    Buffers buffers(2);
    size_t bytes = 4 * chunks.words.size();
    GLbitfield persistent = GL_MAP_WRITE_BIT | GL_MAP_PERSISTENT_BIT | GL_MAP_COHERENT_BIT;
    glNamedBufferStorage(buffers[0], bytes, nullptr, GL_MAP_WRITE_BIT);
    glNamedBufferStorage(buffers[1], bytes, nullptr, persistent);
    auto base = static_cast<uint32_t *>(glMapNamedBufferRange(buffers[1], 0, bytes, persistent));
    check(base != nullptr, "persistent mapping failed");
    auto update = [&](int side) {
        for (auto &c : chunks.draws) {
            size_t first = c.first / 6, size = c.count / 6 * 4;
            void *dst = side ? base + first
                             : glMapNamedBufferRange(buffers[0], first * 4, size,
                                                     GL_MAP_WRITE_BIT | GL_MAP_INVALIDATE_RANGE_BIT |
                                                         GL_MAP_UNSYNCHRONIZED_BIT);
            if (!dst)
                check(false, "chunk mapping failed");
            std::memcpy(dst, chunks.words.data() + first, size);
            if (!side && !glUnmapNamedBuffer(buffers[0]))
                check(false, "chunk data invalid");
        }
        glBindBufferBase(GL_SHADER_STORAGE_BUFFER, 0, buffers[side]);
        pipe.start();
        glDrawArrays(GL_TRIANGLES, 0, chunks.words.size() * 6);
        // One frame in flight. All writes touch disjoint ranges, and both
        // mappings can safely reuse the entire store on the next iteration.
        glFinish();
    };
    capture(r, update);
    r.cpu("Update to finish", update);
    r.metric("Maps per update", "maps", chunks.draws.size(), 0);
    r.metric("Copied per update", "B", bytes, bytes);
    check(glUnmapNamedBuffer(buffers[1]), "persistent mapping invalid");
}
void suballocate(Result &r, Pipeline &pipe, const Chunks &chunks) {
    GLint alignment;
    glGetIntegerv(GL_SHADER_STORAGE_BUFFER_OFFSET_ALIGNMENT, &alignment);
    size_t bytes = 0;
    std::vector<size_t> offsets;
    for (auto &c : chunks.draws) {
        bytes = (bytes + alignment - 1) / alignment * alignment;
        offsets.push_back(bytes);
        bytes += c.count / 6 * 4;
    }
    // Rebuild a complete set from a known layout. Both paths issue one
    // subdata copy and one range binding per chunk.
    auto load = [&](int side) {
        Buffers buffers(side ? 1 : chunks.draws.size());
        if (side)
            glNamedBufferStorage(buffers[0], bytes, nullptr, GL_DYNAMIC_STORAGE_BIT);
        for (size_t i = 0; i < chunks.draws.size(); ++i) {
            auto &c = chunks.draws[i];
            size_t size = c.count / 6 * 4;
            if (!side)
                glNamedBufferStorage(buffers[i], size, nullptr, GL_DYNAMIC_STORAGE_BIT);
            glNamedBufferSubData(buffers[side ? 0 : i], side ? offsets[i] : 0, size,
                                 chunks.words.data() + c.first / 6);
        }
        pipe.start();
        for (size_t i = 0; i < chunks.draws.size(); ++i) {
            auto &c = chunks.draws[i];
            glBindBufferRange(GL_SHADER_STORAGE_BUFFER, 0, buffers[side ? 0 : i], side ? offsets[i] : 0,
                              c.count / 6 * 4);
            glDrawArrays(GL_TRIANGLES, 0, c.count);
        }
        glFinish();
    };
    capture(r, load);
    r.cpu("Build, draw + free", load);
    r.metric("GL buffers", "buffers", chunks.draws.size(), 1);
    r.metric("Storage requested", "B", chunks.words.size() * 4, bytes);
    r.metric("Range alignment", "B", alignment, alignment);
}
} // namespace
void gpu_geometry(int id, Result &r) {
    Grid g = valley();
    check(g.nx == 64 && g.ny == 32 && g.nz == 64, "packed cell index requires 64 x 32 x 64");
    Words mesh;
    for (auto &q : faces(g))
        mesh.push_back(pack(g.index(q.x, q.y, q.z), 2 * q.axis + (q.sign > 0), q.material));
    canvas();
    glEnable(GL_DEPTH_TEST);
    glDepthFunc(GL_LESS);
    glDepthMask(GL_TRUE);
    glClearDepth(1);
    glDisable(GL_CULL_FACE);
    glDisable(GL_BLEND);
    glClearColor(.70f, .85f, .98f, 1.f);
    glFinish();
    if (id == 589)
        packed(r, view(1), mesh);
    else {
        Pipeline pipe(view(id == 597 ? 0 : id == 612 ? 2 : id == 613 ? 4 : 3));
        if (id == 597)
            meshing(r, pipe, g, mesh);
        else {
            Chunks chunks(mesh);
            if (id == 612)
                indirect(r, pipe, chunks);
            else if (id == 613)
                stream(r, pipe, chunks);
            else if (id == 614)
                suballocate(r, pipe, chunks);
            else
                check(false, "unknown geometry benchmark");
        }
    }
    glUseProgram(0);
    glBindVertexArray(0);
    glcheck("voxel geometry");
}
} // namespace vox
