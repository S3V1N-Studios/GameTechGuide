#pragma once
// Native replay API. Coordinates are right-handed, with +Y up and +Z toward the camera.
#define GL_GLEXT_PROTOTYPES 1
#include <GL/glcorearb.h>
#include <array>
#include <cstdint>
#include <functional>
#include <string>
#include <vector>

namespace vox {
constexpr int W = 576, H = 324;
using Image = std::vector<uint8_t>; // top row first, tightly packed RGBA8
struct Grid {
    int nx, ny, nz;
    std::vector<uint8_t> cells;
    Grid(int x, int y, int z) : nx(x), ny(y), nz(z), cells(size_t(x) * y * z) {}
    int index(int x, int y, int z) const { return x + nx * (y + ny * z); }
    bool inside(int x, int y, int z) const {
        return x >= 0 && x < nx && y >= 0 && y < ny && z >= 0 && z < nz;
    }
    uint8_t get(int x, int y, int z) const { return inside(x, y, z) ? cells[index(x, y, z)] : 0; }
    void set(int x, int y, int z, uint8_t m) {
        if (inside(x, y, z))
            cells[index(x, y, z)] = m;
    }
};
enum Material : uint8_t { Air, Grass, Rock, Soil, Sand, Water, Wood, Leaf, Brick, Roof, Glass, Lamp, Snow };
using V3 = std::array<float, 3>;
struct Camera {
    V3 eye, target;
    float fov = 46;
};
struct Quad {
    int x, y, z;       // minimum SOLID cell, not face plane
    int axis, sign;    // 0=X 1=Y 2=Z, -1 or +1
    int width, height; // spans along (axis+1)%3 and (axis+2)%3 respectively
    int material;
};
using Quads = std::vector<Quad>;
using Color = std::array<float, 3>; // sRGB 0..1
struct Vertex {
    V3 p;
    Color color;
};
using Triangles = std::vector<Vertex>; // independent triangles, both windings visible
Grid valley(uint32_t seed = 73);       // 64 x 32 x 64
Camera view(int index = 0);            // valley views 0 panorama, 1 village, 2 forest, 3 cave, 4 lake
Quads faces(const Grid &g);            // all exposed unit faces, any nonair occludes any nonair
Quads valley_mesh(const Grid &g, bool merged);
void verify_surface(const Grid &g, const Quads &mesh);
Color color(int material);
Triangles triangles(const Quads &qs);               // directional shading + cell variation
Image render(const Triangles &mesh, Camera camera); // offscreen GL sky, fog, depth
Image render(const Grid &g, Camera camera);
Image read_pixels(); // read current framebuffer W x H, convert to top-first
void canvas();       // bind shared W x H single-sample RGBA8 + depth FBO, set viewport
GLuint program(const char *vs, const char *fs); // throw with shader log
GLuint compute(const char *cs);
void check(bool ok, const std::string &why);
void glcheck(const char *where);
struct Result {
    std::vector<Image> frames[2]; // equal nonzero sizes, 1 for stills
    struct Metric {
        std::string name, unit;
        double a, b;
    };
    std::vector<Metric> metrics; // concise labels and units, first two shown under image
    void metric(std::string name, std::string unit, double a, double b) {
        metrics.push_back({name, unit, a, b});
    }
    struct Series {
        std::string name, unit;
        std::vector<double> a, b;
    };
    std::vector<Series> series;
    // Adds raw paired samples, median summary metric, and raw samples in downloadable results.
    void samples(std::string name, std::string unit, std::vector<double> a, std::vector<double> b);
    // Interleaved A/B trials. Callbacks take 0 or 1. GL timers cover commands only.
    void cpu(std::string name, const std::function<void(int)> &fn, int repeats = 51, int warmups = 5,
             bool drain = false);
    void gpu(std::string name, const std::function<void(int)> &fn, int repeats = 51, int warmups = 5,
             int batch = 1);
};
void terrain(int id, Result &r);      // 584-588,591
void storage(int id, Result &r);      // 590,592-596,615
void gpu_geometry(int id, Result &r); // 589,597,612-614
void lighting(int id, Result &r);     // 598-601
void materials(int id, Result &r);    // 602-607
void smooth(int id, Result &r);       // 608-611
void effects(int id, Result &r);      // 618-620
void profiling(int id, Result &r);    // 616-617,621-623
} // namespace vox
