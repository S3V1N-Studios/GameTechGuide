#include "valley.h"
#include <algorithm>
#include <cmath>

namespace vox {
namespace {
using Cell = std::array<int, 3>;
using Sources = std::vector<std::pair<Cell, Cell>>;

struct Arcade {
    Grid g{49, 20, 35};
    Sources sources;
    void box(int x, int y, int z, int w, int h, int d, int m) {
        for (int k = z; k < z + d; k++)
            for (int j = y; j < y + h; j++)
                for (int i = x; i < x + w; i++)
                    g.set(i, j, k, m);
    }
    void brazier(int x, int z, Cell rgb) {
        box(x - 1, 1, z - 1, 3, 1, 3, Rock);
        box(x, 2, z, 1, 2, 1, Wood);
        box(x - 1, 4, z, 3, 1, 1, Roof);
        box(x, 4, z - 1, 1, 1, 3, Roof);
        g.set(x, 5, z, Lamp);
        sources.push_back({{x, 5, z}, rgb});
    }
    Arcade(int id) {
        box(0, 0, 0, 49, 1, 35, Sand);
        for (int x = 0; x < 49; x++)
            for (int z = 0; z < 35; z++) {
                if ((x + 2) % 10 == 0 || z == 14 || z == 23)
                    g.set(x, 0, z, Rock);
                if ((x + z) % 10 == 0 && (x - z + 40) % 10 == 0)
                    g.set(x, 0, z, Roof);
            }
        box(0, 1, 0, 49, 16, 1, Rock);
        box(0, 1, 0, 1, 16, 35, Rock);
        box(48, 1, 0, 1, 16, 35, Rock);
        for (int x = 4; x < 49; x += 10) {
            box(x - 2, 2, 1, 5, 10, 1, Roof);
            box(x, 4, 2, 1, 6, 1, Brick);
            box(x - 1, 6, 2, 3, 2, 1, Brick);
        }
        // Stone arches and projecting voussoirs.
        box(0, 1, 9, 49, 12, 3, Rock);
        for (int x = 4; x < 49; x += 10) {
            for (int u = -4; u <= 4; u++) {
                int h = std::array<int, 5>{10, 10, 9, 8, 6}[std::abs(u)];
                box(x + u, 1, 9, 1, h, 3, Air);
                box(x + u, h + 1, 12, 1, 2, 1, u == 0 ? Brick : Sand);
            }
        }
        for (int x = 9; x < 49; x += 10) {
            box(x - 1, 1, 8, 3, 2, 5, Sand);
            box(x, 3, 8, 1, 3, 5, Sand);
            box(x - 1, 6, 8, 3, 1, 5, Sand);
            box(x, 7, 12, 1, 4, 1, Brick);
            box(x - 1, 11, 12, 3, 1, 1, Brick);
            box(x - 1, 13, 9, 3, 2, 3, Sand);
        }
        box(0, 12, 12, 49, 1, 1, Roof);
        for (int x = 1; x < 49; x += 3) {
            box(x, 13, 10, 1, 1, 2, Rock);
            if (x % 2 == 0) {
                box(x - 1, 14, 9, 3, 1, 3, Leaf);
                box(x, 11 - x % 3, 13, 1, 4 + x % 3, 1, Leaf);
            }
        }
        for (int x : {9, 19, 29, 39}) {
            box(x - 1, 1, 15, 3, 1, 3, Rock);
            box(x, 2, 16, 1, 1, 1, Grass);
            box(x, 3, 16, 1, 1 + x % 3, 1, Leaf);
            g.set(x + 1, 2, 16, Leaf);
            g.set(x - 1, 2, 16, Leaf);
        }
        if (id == 599) {
            for (int x : {14, 24, 34}) {
                brazier(x, 10, {15, 15, 15});
                box(x - 3, 1, 14, 7, 8, 1, Sand);
                box(x - 3, 8, 14, 7, 1, 1, Rock);
                box(x - 3, 1, 14, 1, 8, 1, Brick);
                box(x + 3, 1, 14, 1, 8, 1, Brick);
                box(x - 2, 7, 14, 5, 2, 1, Air);
            }
        } else {
            brazier(14, 19, {15, 11, 2});
            brazier(24, 10, {13, 4, 15});
            brazier(34, 19, {3, 13, 15});
        }
        if (id == 601) {
            for (int x : {9, 19, 29, 39}) {
                box(x, 1, 21, 1, 6, 1, Sand);
                box(x - 1, 1, 20, 3, 2, 3, Rock);
                box(x - 1, 6, 20, 3, 1, 3, Rock);
                box(x, 7, 12, 1, 1, 11, Wood);
            }
        }
    }
};

using Field = std::vector<uint8_t>;
void spread(const Arcade &a, Field &f, int channel, bool block) {
    auto &g = a.g;
    f.assign(g.cells.size(), 0);
    std::vector<Cell> queue;
    queue.reserve(g.cells.size());
    for (auto &[p, rgb] : a.sources) {
        f[g.index(p[0], p[1], p[2])] = channel < 0 ? 15 : rgb[channel];
        queue.push_back(p);
    }
    for (size_t i = 0; i < queue.size(); i++) {
        auto p = queue[i];
        int next = f[g.index(p[0], p[1], p[2])] - 1;
        if (next <= 0)
            continue;
        for (int axis = 0; axis < 3; axis++)
            for (int sign : {-1, 1}) {
                auto q = p;
                q[axis] += sign;
                auto [x, y, z] = q;
                if (!g.inside(x, y, z))
                    continue;
                int j = g.index(x, y, z);
                if ((block && g.cells[j]) || f[j] >= next)
                    continue;
                f[j] = next;
                queue.push_back(q);
            }
    }
}

// Trace parallel sky rays in a top-down sweep. Outside the arcade is open sky.
void sky(const Grid &g, Field &f, int dx) {
    f.resize(g.cells.size());
    for (int z = 0; z < g.nz; z++)
        for (int y = g.ny - 1; y >= 0; y--)
            for (int x = 0; x < g.nx; x++) {
                int i = g.index(x, y, z);
                f[i] = g.cells[i] ? 0 : !g.inside(x + dx, y + 1, z) ? 15 : f[g.index(x + dx, y + 1, z)];
            }
}

int cornerShade(const Grid &g, Cell p, int u, int v, int du, int dv) {
    auto full = [&]() { return int(g.get(p[0], p[1], p[2]) != Air); };
    p[u] += du;
    int first = full();
    p[v] += dv;
    int diagonal = full();
    p[u] -= du;
    int second = full();
    return first && second ? 3 : first + second + diagonal;
}

Color surface(const Quad &q) {
    Color c;
    switch (q.material) {
    case Rock:
        c = {.55f, .59f, .66f};
        break;
    case Sand:
        c = {.95f, .86f, .69f};
        break;
    case Brick:
        c = {.92f, .43f, .24f};
        break;
    case Roof:
        c = {.18f, .35f, .43f};
        break;
    case Leaf:
        c = {.3f, .67f, .38f};
        break;
    default:
        c = color(q.material);
    }
    float tint = .91f + .018f * ((q.x * 739 + q.y * 137 + q.z * 103 + q.x * q.z * 23) % 10);
    float diffuse = q.axis == 1 ? (q.sign > 0 ? 1.f : .58f) : q.axis == 2 ? .86f : .71f;
    for (auto &k : c)
        k *= tint * diffuse;
    return c;
}

int bake(const Arcade &a, const Quads &qs, Triangles &mesh, bool ao, int id, int b, const Field *fields) {
    mesh.clear();
    mesh.reserve(6 * qs.size());
    int shaded = 0;
    for (auto &q : qs) {
        int u = (q.axis + 1) % 3, v = (q.axis + 2) % 3;
        Cell p{q.x, q.y, q.z};
        Cell air = p;
        air[q.axis] += q.sign;
        auto [x, y, z] = air;
        int index = a.g.inside(x, y, z) ? a.g.index(x, y, z) : -1;
        auto level = [&](int ch) { return index < 0 ? (id == 601 ? 1.f : 0.f) : fields[ch][index] / 15.f; };
        Color c = surface(q);
        if (id == 599 || id == 600) {
            for (int k = 0; k < 3; k++) {
                float light = level(id == 600 && b ? k : 0);
                c[k] *= (.13f + .07f * k) + light * light * (id == 599 ? 2.9f - 1.f * k : 2.85f);
            }
        } else if (id == 601) {
            float light = b ? .2f * level(0) + .8f * level(1) : level(0);
            for (int k = 0; k < 3; k++)
                c[k] *= .34f + .075f * k + light * (.83f - .14f * k);
        }
        if (q.material == Lamp) {
            c = {1.f, .92f, .6f};
            if (id == 600)
                for (auto &[pos, rgb] : a.sources)
                    if (p == pos)
                        for (int k = 0; k < 3; k++)
                            c[k] = .24f + .76f * rgb[k] / 15.f;
        }
        p[q.axis] += q.sign > 0;
        Vertex corners[4];
        int occ[4]{};
        for (int i = 0; i < 4; i++) {
            int du = i == 1 || i == 2, dv = i >= 2;
            auto pos = p;
            pos[u] += du;
            pos[v] += dv;
            if (ao && q.material != Lamp)
                occ[i] = cornerShade(a.g, air, u, v, 2 * du - 1, 2 * dv - 1);
            shaded += occ[i] > 0;
            for (int k = 0; k < 3; k++) {
                corners[i].p[k] = float(pos[k]);
                corners[i].color[k] = std::min(1.f, c[k] * (1.f - .23f * occ[i]));
            }
        }
        int flip = occ[0] + occ[2] < occ[1] + occ[3];
        for (int i : {0, 1, 2, 0, 2, 3})
            mesh.push_back(corners[(i + flip) % 4]);
    }
    return shaded;
}
} // namespace

void lighting(int id, Result &r) {
    Arcade scene(id);
    auto qs = faces(scene.g);
    Camera camera{{28, 14, 39}, {24, 5.4f, 13}, 36};
    if (id == 599)
        camera = {{24, 22, 37}, {24, 4, 14}, 31};
    if (id == 600)
        camera = {{25, 15, 39}, {24, 4, 15}, 37};
    if (id == 601)
        camera = {{30, 23, 38}, {25, 4, 17}, 35};
    Field fields[2][3];
    Triangles mesh[2];
    int count[2]{};
    auto run = [&](int b) {
        auto f = fields[b];
        if (id == 598)
            count[b] = bake(scene, qs, mesh[b], b, id, b, f);
        if (id == 599)
            spread(scene, f[0], -1, b);
        if (id == 600) {
            if (!b)
                spread(scene, f[0], -1, true);
            else
                for (int k = 0; k < 3; k++)
                    spread(scene, f[k], k, true);
        }
        if (id == 601) {
            sky(scene.g, f[0], 0);
            if (b)
                sky(scene.g, f[1], -1);
        }
    };
    r.cpu(id == 598 ? "Mesh shading" : id == 601 ? "Sky sweep" : "Light spread", run);
    for (int b : {0, 1}) {
        run(b);
        if (id != 598) {
            bake(scene, qs, mesh[b], true, id, b, fields[b]);
            for (size_t i = 0; i < scene.g.cells.size(); i++)
                if (!scene.g.cells[i]) {
                    auto f = fields[b];
                    if (id == 599)
                        count[b] += f[0][i] != 0;
                    if (id == 600)
                        count[b] += b && (f[0][i] != f[1][i] || f[1][i] != f[2][i]);
                    if (id == 601)
                        count[b] += !f[b][i];
                }
        }
        check(mesh[b].size() == 6 * qs.size(), "Arcade triangle count");
        r.frames[b].push_back(render(mesh[b], camera, false, 0.f));
    }
    if (id == 598)
        check(!count[0] && count[1] > 0 && count[1] < int(qs.size() * 4), "AO range");
    if (id == 599) {
        check(count[1] < count[0] && count[1] > 0, "Light occlusion");
        for (size_t i = 0; i < scene.g.cells.size(); i++) {
            check(fields[1][0][i] <= fields[0][0][i], "Obstacles cannot amplify light");
            if (scene.g.cells[i] && scene.g.cells[i] != Lamp)
                check(!fields[1][0][i], "Solid leaked light");
        }
    }
    if (id == 600) {
        check(count[1] > 0, "RGB field is monochrome");
        for (size_t i = 0; i < scene.g.cells.size(); i++)
            check(std::max({fields[1][0][i], fields[1][1][i], fields[1][2][i]}) == fields[0][0][i],
                  "RGB peak mismatch");
    }
    if (id == 601)
        check(fields[0][0] == fields[1][0] && fields[1][0] != fields[1][1], "Sky directions");
    r.metric(id == 598   ? "Shaded corners"
             : id == 599 ? "Lit air"
             : id == 600 ? "Tinted air"
                         : "Blocked rays",
             id == 598 ? "corners" : "cells", count[0], count[1]);
    check(r.frames[0][0] != r.frames[1][0], "Lighting renders identical");
}
} // namespace vox
