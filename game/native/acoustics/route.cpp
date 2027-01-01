#include "route.h"
#include "../voxel/runtime.h"
#include <algorithm>
#include <cmath>
#include <fstream>
#include <memory>
#include <stdexcept>

namespace acoustics {
namespace {
using namespace vox;

// Scene geometry lives on the same lattice as the acoustic queries. The valley
// surrounding each set is seeded, while the stages and walkways remain fixed.
void box(Grid &g, int x, int y, int z, int xmax, int ymax, int zmax, Material m) {
    for (int k = z; k <= zmax; k++)
        for (int j = y; j <= ymax; j++)
            for (int i = x; i <= xmax; i++)
                g.set(i, j, k, m);
}

void lantern(Grid &g, int x, int y, int z) {
    box(g, x, y, z, x, y + 1, z, Wood);
    g.set(x, y + 2, z, Lamp);
    g.set(x, y + 3, z, Roof);
}

void forest(Grid &g) {
    box(g, 5, 0, 37, 15, 6, 55, Soil);
    box(g, 5, 7, 37, 15, 7, 55, Grass);
    box(g, 5, 8, 37, 15, 31, 55, Air);
    for (int z = 37; z <= 55; z++) {
        int x = 10 + (z < 45 ? (45 - z) / 3 : 0);
        box(g, x - 1, 7, z, x + 1, 7, z, Sand);
        if (z % 4 == 0)
            g.set(x - 1, 7, z, Soil);
        if (z % 3 == 0)
            g.set(x + 2, 8, z, z % 2 ? Roof : Snow);
    }
    for (int x : {6, 15})
        for (int z : {38, 43, 48, 53}) {
            int h = 15 + (z + x) % 4;
            box(g, x, 8, z, x, h, z, Wood);
            for (int y = h - 4; y <= h + 1; y++) {
                int r = y == h + 1 ? 0 : y >= h - 1 ? 1 : 2;
                for (int i = -r; i <= r; i++)
                    for (int k = -r; k <= r; k++)
                        if (std::abs(i) + std::abs(k) <= r + 1)
                            g.set(x + i, y, z + k, Leaf);
            }
        }
    lantern(g, 8, 8, 45);
    box(g, 12, 8, 46, 14, 8, 46, Wood);
    g.set(14, 9, 46, Leaf);
}

void cabin(Grid &g) {
    box(g, 38, 7, 17, 52, 28, 33, Air);
    box(g, 39, 7, 18, 51, 7, 31, Wood);
    for (int y = 8; y <= 17; y++) {
        int r = 6 - std::max(0, y - 12);
        for (int x = 45 - r; x <= 45 + r; x++) {
            for (int z = 18; z <= 31; z++) {
                if (std::abs(x - 45) != r && z != 18 && z != 31)
                    continue;
                g.set(x, y, z, y < 12 ? Wood : Brick);
            }
        }
    }
    for (int x = 38; x <= 52; x++)
        box(g, x, 19 - std::abs(x - 45), 17, x, 19 - std::abs(x - 45), 32, Roof);
    for (int z : {21, 26, 30}) {
        box(g, 40, 13, z, 50, 13, z, Wood);
        for (int x : {40, 50})
            box(g, x, 8, z, x, 12, z, Wood);
    }
    for (int x : {40, 48}) {
        box(g, x, 9, 31, x + 2, 11, 31, Glass);
        box(g, x, 8, 30, x + 2, 8, 30, Wood);
    }
    box(g, 44, 8, 31, 46, 11, 31, Air);
    box(g, 43, 7, 32, 47, 7, 34, Sand);
    box(g, 44, 8, 32, 46, 16, 34, Air);
    box(g, 41, 8, 22, 42, 8, 28, Brick);
    box(g, 41, 9, 25, 42, 9, 28, Wood);
    g.set(42, 10, 28, Lamp);
    box(g, 48, 8, 25, 50, 11, 28, Rock);
    box(g, 48, 12, 26, 49, 20, 27, Rock);
    box(g, 48, 9, 26, 48, 9, 27, Lamp);
    box(g, 44, 7, 24, 46, 7, 29, Roof);
    box(g, 43, 7, 35, 47, 17, 42, Air);
    box(g, 40, 9, 31, 42, 11, 31, Air);
    box(g, 48, 9, 31, 50, 11, 31, Air);
    for (int x : {41, 49})
        box(g, x, 9, 31, x, 11, 31, Wood);
    for (int x : {43, 47})
        box(g, x, 8, 31, x, 13, 31, Brick);
    for (int x : {43, 47})
        g.set(x, 12, 30, Lamp);
    g.set(45, 14, 31, Glass);
}

void rails(Grid &g) {
    for (int z = 10; z <= 26; z++) {
        for (int x : {17, 19})
            g.set(x, 7, z, Wood);
        if (z % 3 == 0)
            g.set(18, 7, z, Soil);
        g.set(16, 7, z, Water);
        if (z % 4 == 0)
            g.set(21, 9, z, Lamp);
    }
    for (int z : {14, 21}) {
        box(g, 20, 8, z, 21, 8, z + 1, Brick);
        g.set(21, 9, z, Wood);
    }
}

// The central panel is the only connection between the two chambers.
void mineDoor(Grid &g, bool open) {
    box(g, 30, 8, 25, 34, 12, 25, open ? Air : Wood);
    if (!open)
        for (int y : {8, 11})
            box(g, 30, y, 25, 34, y, 25, Rock);
}

void breach(Grid &g) {
    box(g, 21, 7, 8, 43, 19, 42, Rock);
    box(g, 26, 8, 10, 38, 14, 24, Air);
    box(g, 23, 8, 26, 41, 17, 40, Air);
    for (int z : {12, 18, 24}) {
        for (int x : {27, 37}) {
            box(g, x, 8, z, x, 13, z, Wood);
            g.set(x, 10, z - 1, Lamp);
        }
        box(g, 27, 14, z, 37, 14, z, Wood);
    }
    for (int x : {29, 35}) {
        box(g, x, 8, 24, x, 12, 24, Brick);
        g.set(x, 11, 23, Lamp);
    }
    box(g, 29, 13, 24, 35, 13, 24, Brick);
    for (int x = 26; x <= 38; x++) {
        g.set(x, 7, 23, Brick);
        if (x % 2 != 0)
            g.set(x, 7, 24, Wood);
    }
    box(g, 27, 7, 27, 37, 7, 40, Water);
    box(g, 30, 8, 39, 34, 17, 40, Water);
    for (int x : {29, 35}) {
        box(g, x, 8, 36, x, 11, 39, Leaf);
        g.set(x, 10, 36, Lamp);
    }
    mineDoor(g, false);
}

void ridge(Grid &g) {
    box(g, 23, 0, 1, 35, 26, 11, Rock);
    box(g, 23, 27, 1, 35, 31, 15, Air);
    box(g, 23, 26, 1, 35, 26, 11, Snow);
    for (int x : {23, 35}) {
        box(g, x, 27, 11, x, 28, 11, Wood);
        g.set(x, 29, 11, Lamp);
    }
    for (int x : {23, 34})
        box(g, x, 27, 9, x + 1, 27, 10, Snow);
}

void stall(Grid &g, int x) {
    for (int i = 0; i < 4; i++)
        box(g, x + i, 11, 27, x + i, 11, 31, i % 2 ? Snow : Roof);
    box(g, x, 8, 28, x + 3, 8, 30, Wood);
    for (int i : {0, 3})
        box(g, x + i, 8, 31, x + i, 10, 31, Wood);
    g.set(x + 1, 9, 30, Leaf);
    g.set(x + 2, 9, 30, Lamp);
}

void village(Grid &g) {
    box(g, 38, 0, 12, 61, 6, 44, Soil);
    box(g, 38, 7, 12, 61, 7, 44, Grass);
    box(g, 38, 8, 12, 61, 31, 44, Air);
    box(g, 42, 7, 23, 57, 7, 41, Sand);
    for (int x : {43, 49, 56}) {
        int z = x == 49 ? 19 : 21;
        box(g, x - 3, 8, z - 3, x + 3, 14, z + 3, Brick);
        for (int i : {-3, 0, 3})
            box(g, x + i, 8, z + 3, x + i, 14, z + 3, Wood);
        for (int i : {-2, 2})
            for (int y : {9, 12})
                box(g, x + i, y, z + 3, x + i, y + 1, z + 3, Glass);
        for (int i = -4; i <= 4; i++) {
            int top = 18 - std::abs(i);
            if (top > 14)
                box(g, x + i, 14, z + 3, x + i, top - 1, z + 3, Wood);
            box(g, x + i, top, z - 4, x + i, top, z + 4, x == 49 ? Rock : Roof);
        }
        box(g, x - 2, 15, z - 1, x - 2, 19, z, Rock);
        box(g, x - 2, 11, z + 3, x + 2, 11, z + 3, Wood);
        g.set(x, 11, z + 4, Lamp);
    }
    for (int x : {41, 54})
        stall(g, x);
    box(g, 46, 8, 28, 50, 8, 32, Rock);
    box(g, 47, 8, 29, 49, 8, 31, Water);
    box(g, 48, 9, 30, 48, 11, 30, Water);
    for (int z = 23; z <= 41; z++)
        for (int x = 42; x <= 57; x++)
            if ((x * 9 + z * 13) % 7 == 0)
                g.set(x, 7, z, Brick);
    for (int x : {43, 54})
        lantern(g, x, 8, 34);
}

void market(Grid &g) {
    box(g, 39, 7, 31, 57, 7, 35, Sand);
    for (int x : {40, 54})
        stall(g, x);
    lantern(g, 51, 8, 31);
    for (int z = 31; z <= 35; z++)
        for (int x = 39; x <= 57; x++)
            if ((x + z) % 5 == 0)
                g.set(x, 7, z, Brick);
}

// The lake surface is drawn separately. The swimmer and sound sources
// navigate its free volume without intersecting opaque stacks of water.
void lake(Grid &g) {
    box(g, 23, 3, 40, 40, 6, 56, Air);
    box(g, 23, 2, 40, 40, 2, 56, Sand);
    for (int x : {27, 35})
        for (int z : {42, 47, 52}) {
            box(g, x, 3, z, x, 7, z, Wood);
            g.set(x, 8, z, Lamp);
            for (int i = 1; i <= 3; i++)
                g.set(x + 1, 3, z + i - 2, Rock);
        }
    for (int x = 24; x <= 39; x++)
        for (int z = 40; z <= 55; z++) {
            if ((x * 13 + z * 5) % 17 == 2)
                g.set(x, 3, z, Leaf);
            if ((x * 7 + z) % 19 == 1)
                g.set(x, 3, z, Rock);
        }
}

// The central decking, railings and supports are the editable span.
void centerSpan(Grid &g, bool open) {
    box(g, 31, 7, 32, 35, 7, 34, open ? Air : Wood);
    for (int z : {31, 35}) {
        box(g, 31, 8, z, 35, 8, z, open ? Air : Wood);
        box(g, 33, 6, z, 33, 7, z, open ? Air : Wood);
    }
}

void tower(Grid &g) {
    box(g, 22, 7, 18, 42, 31, 44, Air);
    box(g, 22, 0, 18, 42, 7, 44, Rock);
    for (int y = 8; y <= 29; y++) {
        for (int x = 22; x <= 42; x++)
            for (int z : {18, 44})
                g.set(x, y, z, Brick);
        for (int x : {22, 42})
            for (int z = 18; z <= 44; z++)
                g.set(x, y, z, Brick);
    }
    for (int y : {8, 15, 22}) {
        for (int x : {25, 32, 39})
            box(g, x - 1, y + 1, 18, x + 1, y + 4, 18, Glass);
        for (int x : {23, 40})
            for (int z : {22, 29, 36}) {
                box(g, x, y, z, x + 1, y + 6, z, Rock);
                g.set(x < 32 ? x + 2 : x - 1, y + 3, z, Lamp);
            }
        box(g, 23, y + 6, 19, 41, y + 6, 42, Wood);
        box(g, 28, y + 6, 26, 36, y + 6, 40, Air);
        for (int x : {27, 37})
            box(g, x, y + 7, 26, x, y + 7, 40, Wood);
        box(g, 29, y, 19, 29, y + 4, 19, Roof);
        box(g, 35, y, 19, 35, y + 4, 19, Roof);
    }
    for (int i = 0; i < 7; i++)
        box(g, 30, 8, 32 - i, 34, 8 + i, 32 - i, Wood);
    for (int x : {29, 35}) {
        box(g, x, 8, 32, x, 10, 32, Rock);
        g.set(x, 11, 32, Lamp);
        g.set(x, 15, 25, Lamp);
    }
    box(g, 31, 7, 33, 33, 7, 43, Roof);
    for (int y : {15, 22}) {
        box(g, 28, y + 1, 23, 36, y + 5, 23, Brick);
        box(g, 31, y + 1, 23, 33, y + 4, 23, Air);
        for (int x : {29, 35}) {
            box(g, x, y + 1, 24, x, y + 3, 24, Roof);
            g.set(x, y + 4, 24, Lamp);
        }
        for (int x : {28, 30, 34, 36})
            box(g, x, y, 25, x, y + 1, 25, Wood);
    }
}
} // namespace

vox::Grid location(int site, uint32_t seed) {
    vox::Grid g = vox::valley(seed);
    switch (site) {
    case 0:
        forest(g);
        break;
    case 1:
        cabin(g);
        break;
    case 2:
        rails(g);
        break;
    case 3:
        breach(g);
        break;
    case 4:
        ridge(g);
        break;
    case 5:
        village(g);
        break;
    case 6:
        lake(g);
        break;
    case 7:
        box(g, 29, 0, 31, 37, 5, 35, Water);
        box(g, 29, 6, 31, 37, 6, 35, Air);
        g.set(38, 9, 35, Air);
        box(g, 39, 0, 34, 42, 9, 40, Rock);
        box(g, 39, 10, 34, 42, 17, 40, Air);
        centerSpan(g, false);
        break;
    case 8:
        market(g);
        box(g, 39, 7, 31, 47, 7, 36, Sand);
        box(g, 39, 8, 31, 47, 14, 36, Air);
        box(g, 43, 11, 31, 45, 14, 31, Wood);
        break;
    case 9:
        tower(g);
        break;
    default:
        throw std::out_of_range("Unknown listening site");
    }
    return g;
}

vox::V3 emitter(int site) {
    static const std::array<vox::V3, site_count> points = {{{11.5f, 10.5f, 39.5f},
                                                            {45.5f, 9.5f, 33.5f},
                                                            {18.5f, 10.5f, 25.5f},
                                                            {32.5f, 9.5f, 35.5f},
                                                            {32.5f, 19.5f, 29.5f},
                                                            {45.5f, 9.5f, 31.5f},
                                                            {30.5f, 4.5f, 44.5f},
                                                            {31.5f, 6.5f, 32.5f},
                                                            {40.5f, 10.5f, 33.5f},
                                                            {32.5f, 16.5f, 22.5f}}};
    return points.at(site);
}

vox::Camera listener(int site, float seconds) {
    const float t = seconds * .25f;
    const float bob = .038f * std::sin(10.f * seconds), sway = .09f * std::sin(5.f * seconds);
    const float y = 9.67f + bob;
    switch (site) {
    case 0:
        return {{10.25f + .6f * t + sway, y, 54 - 5 * t}, {11 + 3 * t, 10.f, 40}, 69};
    case 1:
        return {{44.6f + .85f * t + sway, y, 20 + 3 * t}, {46 - 2 * t, 10.1f, 30}, 70};
    case 2:
        return {{18.5f + sway, y, 12.8f + 5 * t}, {18.7f - .6f * t, 10.5f, 25}, 68};
    case 3:
        return {{32.45f + sway, y, 15.5f + 2.6f * t}, {32.5f, 10.f, 25}, 67};
    case 4:
        return {{28.f + 3.f * t + sway, y + 19, 11.44f + bob}, {50 - 23 * t, 6.f, 37}, 60};
    case 5:
        return {{50.6f - 2 * t + sway, y, 41.f - 3 * t}, {52 - 7 * t, 12, 23}, 64};
    case 6:
        return {{31.5f + .35f * std::sin(seconds), 6.f + 1.49f * std::cos(seconds * 1.5707963f), 54 - 5 * t},
                {32, 6.2f, 33},
                64};
    case 7:
        return {{40.85f - 1.5f * t, y + 2, 39.8f - 2.8f * t + sway}, {33, 7.65f - .45f * t, 33.5f}, 62};
    case 8:
        return {{44.6f - 3 * t, y, 35.4f + sway}, {20, 11, 43 - 23 * t}, 62};
    case 9:
        return {{32.5f + sway, y, 40 - 3 * t}, {30 + 4 * t, 16.3f + 6 * t, 23}, 72};
    default:
        throw std::out_of_range("Unknown listening site");
    }
}

int edit(vox::Grid &g, int site, int tick) {
    if (tick != 60 && tick != 180)
        return 0;
    if (site == 3) {
        mineDoor(g, tick == 60);
        return 25;
    }
    if (site == 7) {
        centerSpan(g, tick == 60);
        return 29;
    }
    return 0;
}
namespace {
using namespace vox;

// Vertex contact shading uses the three blocks behind each visible corner.
// Lamp tint stays unchanged for the valley renderer's point-light extraction.
Triangles scenery(const Grid &grid) {
    auto quads = faces(grid);
    auto mesh = triangles(quads);
    for (size_t i = 0; i < quads.size(); ++i) {
        const auto q = quads[i];
        // Small raised panels are visual detail only. They do not subdivide a cell acoustically.
        auto panel = [&](float x, float y, float w, float h, float lift, Color tint) {
            for (int k = 0; k < 6; k++) {
                auto v = mesh[6 * i + k];
                int a = q.axis == 0 ? 2 : 0, b = q.axis == 1 ? 2 : 1;
                const int origin[] = {q.x, q.y, q.z};
                v.p[a] = origin[a] + x + w * (v.p[a] - origin[a]);
                v.p[b] = origin[b] + y + h * (v.p[b] - origin[b]);
                v.p[q.axis] += lift * q.sign;
                v.color = tint;
                mesh.push_back(v);
            }
        };
        if (q.material == Lamp || q.material == Glass) {
            Color frame = {.21f, .12f, .07f};
            if (q.axis == 1)
                panel(0, 0, 1, 1, .016f, frame);
            else {
                for (float edge : {0.f, .87f}) {
                    panel(edge, 0, .13f, 1, .012f, frame);
                    panel(0, edge, 1, .13f, .012f, frame);
                }
                panel(.47f, .13f, .06f, .74f, .012f, frame);
                panel(.13f, .47f, .74f, .06f, .012f, frame);
            }
            continue;
        }
        if (q.material == Water)
            continue;
        float shade = (q.x * 73 + q.y * 149 + q.z * 31) % 11 / 10.f;
        for (int k = 0; k < 6; k++) {
            auto &v = mesh[6 * i + k];
            std::array<int, 3> cell = {q.x, q.y, q.z};
            cell[q.axis] += q.sign;
            int b = (q.axis + 1) % 3, c = (q.axis + 2) % 3;
            auto blocked = [&](int i, int j) {
                auto p = cell;
                p[b] += i;
                p[c] += j;
                return grid.get(p[0], p[1], p[2]) > 0;
            };
            int u = v.p[b] == cell[b] ? -1 : 1, w = v.p[c] == cell[c] ? -1 : 1;
            bool left = blocked(u, 0), right = blocked(0, w);
            int coverage = left && right ? 3 : int(left) + int(right) + int(blocked(u, w));
            float contact = 1.f - .13f * coverage;
            for (float &ch : v.color)
                ch *= contact;
            if (q.material == Wood || q.material == Brick) {
                // Preserve a thin line of shadow at the ends of each timber.
                for (float &ch : v.color)
                    ch *= .72f;
            }
            if (q.material == Leaf) {
                v.color[0] += .18f * shade;
                v.color[1] += .11f * shade;
                v.color[2] -= .09f * shade;
            }
        }
        if (q.material == Wood || q.material == Brick) {
            int bands = q.material == Wood ? 3 : 2;
            auto tint = mesh[6 * i].color;
            for (int j = 0; j < bands; j++) {
                auto sample = tint;
                for (float &ch : sample)
                    ch *= 1.33f + .09f * std::sin(7 * shade + j * 6.9f);
                panel(.015f, float(j) / bands + .015f, .97f, 1.f / bands - .03f, .008f, sample);
            }
        }
    }
    return mesh;
}

// Preview weather is applied after the depth pass. Water tint begins at
// the surface crossing. Rain streaks are deterministic in camera space.
void weather(Image &pixels, int site, float seconds, uint32_t seed) {
    if (site == 6) {
        // Reconstruct the vertical component of each view ray. Compare the
        // surface crossing with the scene depth so the posts occlude water.
        std::vector<float> depth(W * H);
        glReadPixels(0, 0, W, H, GL_DEPTH_COMPONENT, GL_FLOAT, depth.data());
        auto c = listener(site, seconds);
        // Use the upper side of the interface at the two crossing instants.
        float h = c.eye[1] - 6;
        if (std::abs(h) < .00001f)
            h = .00001f;
        float pitch =
            std::atan2(c.target[1] - c.eye[1], std::hypot(c.target[0] - c.eye[0], c.target[2] - c.eye[2]));
        float spread = std::tan(c.fov * .00872664626f);
        for (int y = 0; y < H; y++) {
            float slope = std::sin(pitch) + std::cos(pitch) * spread * (1 - (2.f * y + 1) / H);
            float crossing = std::abs(slope) < .0001f ? 1e4f : -h / slope;
            for (int x = 0; x < W; x++) {
                auto p = &pixels[4 * (x + y * W)];
                float distance = .05001f / (1.0002f - depth[x + (H - y - 1) * W]);
                bool surface = crossing > 0 && crossing < distance;
                float immersed =
                    h < 0 ? (surface ? crossing : distance) : (surface ? distance - crossing : 0);
                if (immersed == 0)
                    continue;
                float opacity = 1 - std::exp(-immersed * .16f);
                if (surface)
                    opacity = .47f + .4f * opacity;
                float glint = std::max(0.f, std::sin(.114f * x + .029f * y + seconds * 2) +
                                                std::cos(.082f * y - .018f * x + seconds) - 1.25f);
                const float tint[] = {12 + glint * 8, 145 + glint * 40, 181 + glint * 50};
                for (int j = 0; j < 3; j++)
                    p[j] = uint8_t(p[j] + opacity * (tint[j] - p[j]));
            }
        }
    }
    if (site == 8) {
        float flash = std::max(0.f, 1.f - std::abs(seconds - 2) * 7);
        for (size_t i = 0; i < pixels.size(); i += 4) {
            for (int j = 0; j < 3; j++) {
                float light = pixels[i + j] * (.53f + .09f * j) + 8 + 7 * j + flash * 88;
                pixels[i + j] = uint8_t(std::min(255.f, light));
            }
        }
        for (int n = 0; n < 1350; n++) {
            seed = seed * 1664525u + 1013904223u;
            float depth = .4f + (seed & 255) / 300.f;
            int x = ((seed >> 16) + W - int(93 * depth * seconds)) % W;
            int y = (int(seed >> 8) + int(570 * depth * seconds)) % H;
            for (int j = 0; j < int(11 * depth) && y + j < H && x - j / 6 >= 0; j++) {
                auto p = &pixels[4 * (x - j / 6 + W * (y + j))];
                float a = .32f * depth;
                for (int c = 0; c < 3; c++)
                    p[c] = uint8_t((1 - a) * p[c] + a * (198 + 24 * c));
            }
        }
    }
}
} // namespace

void film(const std::string &folder, uint32_t seed, bool stills) {
    using namespace vox;
    Device gpu;
    std::vector<char> rgb(W * H * 3);
    for (int site = 0; site < site_count; site++) {
        auto g = location(site, seed);
        std::ofstream out(folder + "/" + std::to_string(site) + ".rgb", std::ios::binary);
        check(out.good(), "Could not open first-person view");
        std::unique_ptr<Landscape> mesh;

        for (int frame = stills ? 12 : 0; frame < (stills ? 13 : 48); frame++) {
            bool changed = edit(g, site, frame * 5) > 0;
            auto camera = listener(site, frame / 12.f);
            if (changed || !mesh)
                mesh = std::make_unique<Landscape>(scenery(g));
            mesh->draw(camera, true, site == 8 ? 1.7f : 1.f);
            auto pixels = read_pixels();
            weather(pixels, site, frame / 12.f, seed);
            for (int i = 0; i < W * H; i++)
                std::copy_n(pixels.data() + i * 4, 3, rgb.data() + i * 3);
            out.write(rgb.data(), rgb.size());
        }
        glcheck("first-person route preview");
        out.close();
        check(out.good(), "Could not save first-person view");
    }
}
} // namespace acoustics
