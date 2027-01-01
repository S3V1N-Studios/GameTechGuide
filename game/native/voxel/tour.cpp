#include "runtime.h"
#include "valley.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <memory>

namespace vox {
namespace {
using Clock = std::chrono::steady_clock;
double ms(Clock::time_point a, Clock::time_point b) {
    return std::chrono::duration<double, std::milli>(b - a).count();
}
constexpr int length = 240;
const char *places[] = {"ridge", "forest", "mine", "village", "bridge", "lake"};
Camera route(int tick) {
    // Hard cuts stress a rapid view change without flying through solid rock.
    int shot = tick / 40;
    float t = (tick % 40) / 39.f;
    Camera c = view(std::array<int, 6>{0, 2, 3, 1, 4, 4}[shot]);
    switch (shot) {
    case 0:
        c.eye[0] += 26 * t - 10;
        c.eye[1] -= 8 * t;
        c.eye[2] -= 8 * t;
        break;
    case 1:
        c.eye[1] += 8 * t;
        c.target[0] += 16 * t;
        c.target[1] += 3 * t;
        break;
    case 2:
        c.eye[2] += 14 * t;
        c.target[2] += 14 * t;
        break;
    case 3:
        c.eye[1] += 4 * t;
        c.eye[0] += 10 * t;
        c.target[0] += 7 * t;
        break;
    case 4:
        c = {{29 + 9 * t, 13, 46 - 3 * t}, {33, 7, 33}, 51};
        break;
    case 5:
        c.eye[0] += 13 * t;
        c.eye[1] += 5 * t;
        c.target[0] -= 12 * t;
        break;
    }
    return c;
}
struct Frame {
    double mesh, submit, gpu, wall;
    size_t triangles;
    int edited;
};
struct Scene {
    Grid original, world;
    bool merged;
    size_t triangles_count = 0;
    std::unique_ptr<Landscape> mesh;
    explicit Scene(const Grid &base, bool b) : original(base), world(base), merged(b) { rebuild(true); }
    void rebuild(bool verify) {
        auto surface = valley_mesh(world, merged);
        if (verify)
            verify_surface(world, surface);
        auto v = triangles(surface);
        triangles_count = v.size() / 3;
        mesh = std::make_unique<Landscape>(v);
    }
    int update(int tick, bool verify = false) {
        if (tick != 180 && tick != 220)
            return 0;
        int changed = 0;
        for (int z = 31; z <= 35; ++z)
            for (int y = 6; y <= 9; ++y)
                for (int x = 31; x <= 35; ++x) {
                    auto before = world.get(x, y, z);
                    auto after = tick == 180 ? uint8_t(Air) : original.get(x, y, z);
                    if (before != after)
                        ++changed;
                    world.set(x, y, z, after);
                }
        check(changed > 0, "Bridge edit changed no blocks");
        rebuild(verify);
        return changed;
    }
};
double quantile(std::vector<double> values, int p) {
    std::sort(values.begin(), values.end());
    return values[(values.size() * p + 99) / 100 - 1];
}

void lap(Scene &scene, std::vector<Frame> &frames) {
    GLuint query;
    glGenQueries(1, &query);
    glFinish();
    for (int t = 0; t < length; ++t) {
        auto start = Clock::now();
        int edit = scene.update(t);
        auto built = Clock::now();
        // Draw-only query. The wall clock also charges replacement of the
        // vertex buffer, shadow map refresh, and the GPU completion wait.
        glBeginQuery(GL_TIME_ELAPSED, query);
        scene.mesh->draw(route(t));
        glEndQuery(GL_TIME_ELAPSED);
        auto submitted = Clock::now();
        GLuint64 elapsed = 0;
        glGetQueryObjectui64v(query, GL_QUERY_RESULT, &elapsed);
        auto end = Clock::now();
        frames.push_back({edit ? ms(start, built) : 0, ms(built, submitted), elapsed / 1e6, ms(start, end),
                          scene.triangles_count, edit});
    }
    glDeleteQueries(1, &query);
    check(scene.world.cells == scene.original.cells, "Lap ended with uncommitted edits");
    glcheck("timed route");
}
} // namespace

void tour(const std::filesystem::path &out, uint32_t seed, int laps, bool preview) {
    check(laps >= 1 && laps <= 50, "Choose 1 to 50 laps");
    auto base = valley(seed);
    Scene a(base, false), b(base, true);
    Scene *scenes[] = {&a, &b};
    // Validate the two surface sets, warm the driver and capture an optional
    // preview in a separate, untimed lap. Readback never enters frame times.
    std::ofstream raw;
    if (preview)
        raw.open(out / "valley.rgb", std::ios::binary);
    double max_rgb_error = 0;
    for (int t = 0; t < length; ++t) {
        Image front;
        for (auto *s : scenes) {
            s->update(t, true);
            s->mesh->draw(route(t));
            if (t % 4 == 0) {
                auto image = read_pixels();
                if (s == &a)
                    front = std::move(image);
                else {
                    double err = 0;
                    for (size_t i = 0; i < image.size(); i += 4)
                        for (int c = 0; c < 3; ++c)
                            err += std::abs(int(front[i + c]) - int(image[i + c]));
                    max_rgb_error = std::max(max_rgb_error, err / (W * H * 3));
                    if (preview) {
                        std::vector<char> rgb;
                        rgb.reserve(W * H * 3);
                        for (size_t i = 0; i < image.size(); i += 4)
                            rgb.insert(rgb.end(), image.begin() + i, image.begin() + i + 3);
                        raw.write(rgb.data(), rgb.size());
                    }
                }
            }
        }
    }
    if (preview) {
        raw.close();
        check(raw.good(), "Cannot write preview");
    }
    check(max_rgb_error < 1.0, "Unexpected shading difference between meshers");
    std::vector<Frame> data[2];
    for (auto &v : data)
        v.reserve(laps * length);
    for (int l = 0; l < laps; ++l)
        for (int j = 0; j < 2; ++j) {
            int s = (l & 1) ^ j;
            lap(*scenes[s], data[s]);
        }
    std::ofstream log(out / "frames.tsv"), summary(out / "summary.tsv");
    log << "side\tseed\tlap\tframe\tsegment\tchanged_cells\ttriangles\tvertex_bytes\tmesh_host_ms\tdraw_host_"
           "ms\tdraw_gpu_ms\tframe_wall_ms\n";
    summary << "side\tseed\tframes\tcells_bytes\tinitial_triangles\tinitial_vertex_bytes\tmedian_host_submit_"
               "ms\tmedian_gpu_draw_ms\tmedian_wall_ms\tp99_wall_ms\tmax_wall_ms\tmedian_edit_wall_ms\tmax_"
               "mean_rgb_error_255\twidth\theight\tcpu\tgpu\tdriver\n";
    for (int s : {0, 1}) {
        std::vector<double> wall, gpu, host, edits;
        std::string side = s ? "greedy" : "unit";
        for (size_t i = 0; i < data[s].size(); ++i) {
            const auto &f = data[s][i];
            wall.push_back(f.wall);
            gpu.push_back(f.gpu);
            host.push_back(f.submit);
            if (f.edited)
                edits.push_back(f.wall);
            log << side << '\t' << seed << '\t' << 1 + i / length << '\t' << i % length << '\t'
                << places[(i % length) / 40] << '\t' << f.edited << '\t' << f.triangles << '\t'
                << f.triangles * 3 * sizeof(Vertex) << '\t' << std::setprecision(12) << f.mesh << '\t'
                << f.submit << '\t' << f.gpu << '\t' << f.wall << '\n';
        }
        auto n = data[s].front().triangles;
        summary << side << '\t' << seed << '\t' << wall.size() << '\t' << base.cells.size() << '\t' << n
                << '\t' << n * 3 * sizeof(Vertex) << '\t' << std::setprecision(12) << quantile(host, 50)
                << '\t' << quantile(gpu, 50) << '\t' << quantile(wall, 50) << '\t' << quantile(wall, 99)
                << '\t' << quantile(wall, 100) << '\t' << quantile(edits, 50) << '\t' << max_rgb_error << '\t'
                << W << '\t' << H << '\t' << cpu_name() << '\t' << glGetString(GL_RENDERER) << '\t'
                << glGetString(GL_VERSION) << '\n';
        std::cout << side << "  " << n << " triangles  " << quantile(gpu, 50) << " ms GPU draw  "
                  << quantile(wall, 50) << " ms wall  " << quantile(wall, 99) << " ms p99  "
                  << quantile(edits, 50) << " ms on edits\n";
    }
    log.close();
    summary.close();
    check(log.good() && summary.good(), "Could not save benchmark tables");
}
} // namespace vox
