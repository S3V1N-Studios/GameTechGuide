#include "valley.h"
#include <algorithm>
#include <cmath>
#include <map>
#include <utility>

namespace vox {
namespace {
#include "transvoxel_tables.inc"

V3 operator+(V3 a, V3 b) {
    for (int i = 0; i < 3; i++)
        a[i] += b[i];
    return a;
}
V3 operator-(V3 a, V3 b) {
    for (int i = 0; i < 3; i++)
        a[i] -= b[i];
    return a;
}
V3 operator*(V3 a, float s) {
    for (auto &x : a)
        x *= s;
    return a;
}
float dot(V3 a, V3 b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }
V3 unit(V3 a) { return a * (1 / std::sqrt(std::max(1e-20f, dot(a, a)))); }
V3 cross(V3 a, V3 b) {
    return {a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]};
}
constexpr V3 sun = {-.56f, .72f, .41f};
void facet(Triangles &m, V3 a, V3 b, V3 c, int id) {
    V3 p = (a + b + c) * (1.f / 3);
    V3 n = unit(cross(b - a, c - a));
    if (id == 610 && n[1] < 0)
        n = n * -1;
    Color tint;
    float y = p[1];
    for (V3 v : {a, b, c}) {
        if (id != 610) {
            y = v[1];
            p = v;
        }
        if (id == 608) {
            float band = y + .75f * std::sin(.34f * p[0]);
            tint = band > 13   ? Color{1, .79, .47}
                   : band > 10 ? Color{1, .55, .29}
                   : band > 8  ? Color{.89, .38, .23}
                   : band > 5  ? Color{1, .64, .37}
                   : band > 1  ? Color{.84, .37, .26}
                               : Color{1, .82, .52};
        } else if (id == 609) {
            tint = y < 0    ? Color{.22, .46, .49}
                   : y > 11 ? Color{1, .67, .26}
                   : y > 8  ? Color{.32, .72, .76}
                   : y > 2  ? Color{.27, .58, .69}
                            : Color{.2, .39, .51};
        } else {
            tint = y > 9       ? Color{.98, 1, 1}
                   : y > 6     ? Color{.49, .61, .74}
                   : n[1] < .6 ? Color{.28, .40, .54}
                   : y > 3     ? Color{.51, .74, .47}
                               : Color{.23, .58, .46};
        }
        Color col = tint * (.47f + .51f * dot(n, sun) + .085f * n[1]);
        for (auto &x : col)
            x = std::clamp(x, .065f, 1.f);
        m.push_back({v, col});
    }
}

// Signed fields for a sandstone arch and a stepped gatehouse.
float field(V3 p, bool gate) {
    auto [x, y, z] = p;
    if (gate) {
        float u = std::abs(x - .18f), v = std::abs(z - .24f);
        float tower = std::max({std::abs(u - 8.1f) - 3.2f, v - 3.33f, y - 11.31f});
        float crown = std::max({std::abs(u - 8.1f) - 3.6f, v - 3.73f, 10.27f - y, y - 12.38f});
        float tooth =
            std::max({std::abs(std::abs(u - 8.1f) - 2.4f) - .97f, std::abs(v - 2.57f) - .99f, y - 14.56f});
        float wall = std::max({u - 14.4f, v - 1.44f, y - 8.57f, std::min(3.24f - u, 6.57f - y)});
        return std::min({tower, crown, tooth, wall, y + .45f});
    }
    float rock = std::hypot(std::hypot(x * .82f, y - .6f), z * 2.14f) - 14.52f;
    float tunnel = 7.68f - std::hypot(x + .52f * std::sin(y), y * .84f);
    float pillar = std::hypot(std::hypot((x + 17) * 2.1f, y), (z + 4) * 2.1f) - 9.45f;
    float detail = .44f * std::sin(1.33f * y + .3f * x) + .36f * std::sin(x + .46f * z);
    return std::min(y + .42f, std::min(std::max(rock, tunnel), pillar) + detail);
}
V3 normal(V3 p) {
    V3 n{};
    for (int k = 0; k < 3; k++) {
        V3 e{};
        e[k] = .001f;
        n[k] = field(p + e, true) - field(p - e, true);
    }
    return unit(n);
}
// Minimize sum((n dot (x-p))^2) plus a small pull to the centroid.
// The regularizer keeps flat patches well conditioned.
V3 qef(V3 *hits, int count, V3 center, V3 lo) {
    double a[3][4] = {};
    for (int i = 0; i < 3; i++) {
        a[i][i] = .001;
        a[i][3] = .001 * center[i];
    }
    for (int k = 0; k < count; k++) {
        auto n = normal(hits[k]);
        for (int i = 0; i < 3; i++) {
            for (int j = 0; j < 3; j++)
                a[i][j] += n[i] * n[j];
            a[i][3] += n[i] * dot(n, hits[k]);
        }
    }
    for (int i = 0; i < 3; i++) {
        double d = a[i][i];
        for (int j = i; j < 4; j++)
            a[i][j] /= d;
        for (int k = 0; k < 3; k++)
            if (k != i) {
                double m = a[k][i];
                for (int j = i; j < 4; j++)
                    a[k][j] -= m * a[i][j];
            }
    }
    V3 out{};
    for (int i = 0; i < 3; i++)
        out[i] = std::clamp(float(a[i][3]), lo[i], lo[i] + 1);
    return out;
}

struct Geometry {
    Triangles mesh;
    double error = 0;
    int active = 0;
    int patch = 0;
};
Geometry dual(bool gate, bool improve, bool diagnose = false) {
    Geometry g;
    constexpr int nx = 57, ny = 20, nz = 33;
    int stride[] = {1, nx, nx * ny};
    auto index = [](int x, int y, int z) { return x + nx * (y + ny * z); };
    auto pos = [](int x, int y, int z) -> V3 { return {float(x - 28), float(y - 2), float(z - 16)}; };
    std::vector<float> values(nx * ny * nz);
    std::vector<V3> verts(values.size());
    for (int z = 0; z < nz; z++)
        for (int y = 0; y < ny; y++)
            for (int x = 0; x < nx; x++)
                values[index(x, y, z)] = field(pos(x, y, z), gate);
    for (int z = 0; z < nz - 1; z++)
        for (int y = 0; y < ny - 1; y++)
            for (int x = 0; x < nx - 1; x++) {
                int base = index(x, y, z);
                V3 lo = pos(x, y, z), sum{}, hits[12];
                int count = 0;
                for (int k = 0; k < 3; k++) {
                    int u = (k + 1) % 3, v = (k + 2) % 3;
                    for (int i = 0; i < 2; i++)
                        for (int j = 0; j < 2; j++) {
                            int a = base + i * stride[u] + j * stride[v];
                            float f = values[a], h = values[a + stride[k]];
                            if ((f < 0) == (h < 0))
                                continue;
                            if (!gate && !improve) {
                                ++count;
                                continue;
                            }
                            V3 p = lo;
                            p[u] += i;
                            p[v] += j;
                            if (gate) {
                                float l = 0, r = 1;
                                for (int s = 0; s < 14; s++) {
                                    float t = (l + r) * .5f;
                                    p[k] = lo[k] + t;
                                    if ((field(p, true) < 0) == (f < 0))
                                        l = t;
                                    else
                                        r = t;
                                }
                                p[k] = lo[k] + (l + r) * .5f;
                            } else
                                p[k] += f / (f - h);
                            hits[count++] = p;
                            sum = sum + p;
                        }
                }
                if (!count)
                    continue;
                V3 mean = sum * (1.f / count);
                V3 p = gate ? (improve ? qef(hits, count, mean, lo) : mean)
                            : (improve ? mean : lo + V3{.5, .5, .5});
                verts[base] = p;
                g.active++;
                if (diagnose)
                    g.error += std::abs(field(p, gate));
                int coords[] = {x, y, z};
                // Each sign-changing primal edge owns a quad of four incident cells.
                for (int k = 0; k < 3; k++) {
                    int u = (k + 1) % 3, v = (k + 2) % 3;
                    if (!coords[u] || !coords[v] || (values[base] < 0) == (values[base + stride[k]] < 0))
                        continue;
                    if (values[base] >= 0)
                        std::swap(u, v);
                    V3 b = verts[base - stride[u]], c = verts[base - stride[u] - stride[v]],
                       d = verts[base - stride[v]];
                    facet(g.mesh, p, b, c, gate ? 609 : 608);
                    facet(g.mesh, p, c, d, gate ? 609 : 608);
                }
            }
    g.error /= g.active;
    return g;
}

struct Sample {
    V3 p;
    float d;
};
float heightAt(int x, int z) {
    float crest = std::max(0.f, -.37f * z);
    float height = 3.271f + 1.65f * std::sin(x * .49f + z * .26f) + .9f * std::cos(x * .71f - z * .63f) +
                   1.5f * std::cos(x * 3.14f + .35f * z) * std::exp(-std::abs(z) * 1.2f) +
                   crest * (.72f + .37f * std::cos(x * .53f) + .17f * std::cos(x * 1.1f)) -
                   .22f * std::max(z, 0);
    return height;
}

template <class Cell>
void triangulate(Geometry &g, const Sample *s, const Cell &cell, const unsigned short *edges,
                 bool invert = false) {
    V3 p[12];
    for (int i = 0; i < cell.GetVertexCount(); i++) {
        int a = (edges[i] >> 4) & 15, b = edges[i] & 15;
        // Canonical interpolation gives bit-identical shared endpoints.
        if (s[a].p > s[b].p)
            std::swap(a, b);
        p[i] = s[a].p + (s[b].p - s[a].p) * (s[a].d / (s[a].d - s[b].d));
    }
    for (int i = 0; i < cell.GetTriangleCount(); i++) {
        auto v = cell.vertexIndex + i * 3;
        facet(g.mesh, p[v[0]], p[v[1 + invert]], p[v[2 - invert]], 610);
    }
}
constexpr int span = 24;
Geometry transvoxel(bool stitch) {
    Geometry g;
    float heights[41][span * 2 + 1];
    for (int z = -24; z <= 16; z++)
        for (int x = -span; x <= span; x++)
            heights[z + 24][x + span] = heightAt(x, z);
    auto mountain = [&](int x, int y, int z) -> Sample {
        return {{float(x), float(y), float(z)}, y - heights[z + 24][x + span]};
    };
    // Fine cells toward the camera, coarse cells over the distant ridge.
    // Reserve half a unit on the coarse side only when inserting the patch.
    for (int step : {1, 2})
        for (int z = step == 1 ? 0 : -24; z < (step == 1 ? 16 : 0); z += step)
            for (int x = -span; x < span; x += step)
                for (int y = -6; y < 18; y += step) {
                    Sample s[8];
                    int code = 0;
                    for (int k = 0; k < 8; k++) {
                        s[k] = mountain(x + (k & 1) * step, y + ((k >> 1) & 1) * step,
                                        z + ((k >> 2) & 1) * step);
                        if (step == 2 && stitch && s[k].p[2] == 0)
                            s[k].p[2] = -.5f;
                        if (s[k].d < 0)
                            code |= 1 << k;
                    }
                    if (code && code != 255)
                        triangulate(g, s, regularCellData[regularCellClass[code]], regularVertexData[code]);
                }
    if (!stitch)
        return g;
    auto before = g.mesh.size();
    for (int x = -span; x < span; x += 2)
        for (int y = -6; y < 18; y += 2) {
            Sample s[13];
            int code = 0;
            // Row-major fine samples. Case bits walk the perimeter, then the center.
            constexpr int order[] = {0, 1, 2, 7, 8, 3, 6, 5, 4};
            for (int k = 0; k < 9; k++) {
                s[k] = mountain(x + k % 3, y + k / 3, 0);
                if (s[k].d < 0)
                    code |= 1 << order[k];
            }
            for (int k = 0; k < 4; k++) {
                s[9 + k] = s[(k & 1) * 2 + (k >> 1) * 6];
                s[9 + k].p[2] = -.5f;
            }
            int cls = transitionCellClass[code];
            triangulate(g, s, transitionCellData[cls & 127], transitionVertexData[code], cls & 128);
        }
    g.patch = (g.mesh.size() - before) / 3;
    return g;
}

int seam(const Triangles &mesh) {
    std::map<std::pair<V3, V3>, int> incidence;
    for (size_t i = 0; i < mesh.size(); i += 3)
        for (int j = 0; j < 3; j++) {
            V3 a = mesh[i + j].p, b = mesh[i + (j + 1) % 3].p;
            if (a[2] < -.5f || b[2] < -.5f || a[2] > 0 || b[2] > 0)
                continue;
            if (a[0] == b[0] && std::abs(a[0]) == span)
                continue;
            if (b < a)
                std::swap(a, b);
            incidence[{a, b}]++;
        }
    check(!incidence.empty(), "empty mountain seam");
    int bad = 0;
    for (auto &e : incidence)
        bad += e.second != 2;
    return bad;
}

Grid half(const Grid &full) {
    Grid g(full.nx / 2, full.ny / 2, full.nz / 2);
    for (int z = 0; z < g.nz; z++)
        for (int y = 0; y < g.ny; y++)
            for (int x = 0; x < g.nx; x++) {
                int hist[Snow + 1] = {};
                for (int i = 0; i < 8; i++)
                    hist[full.get(2 * x + (i & 1), 2 * y + ((i >> 1) & 1), 2 * z + (i >> 2))]++;
                if (hist[0] <= 4)
                    g.set(x, y, z, std::max_element(hist + 1, hist + Snow + 1) - hist);
            }
    return g;
}
Geometry blocks(const Grid &g, int scale) {
    Geometry result;
    result.mesh = triangles(faces(g));
    for (auto &v : result.mesh)
        v.p = v.p * scale;
    result.active = g.cells.size();
    return result;
}
} // namespace

void smooth(int id, Result &r) {
    Camera cam;
    Geometry g[2];
    Grid full(0, 0, 0);
    if (id == 611) {
        full = valley();
        cam = view(0);
    } else if (id == 608)
        cam = {{6, 7, 37}, {0, 7, 0}, 34};
    else if (id == 609)
        cam = {{14, 15, 34}, {0, 6, 0}, 34};
    else
        cam = {{0, 9, 18}, {0, 4, 0}, 47};
    auto build = [&](int b) {
        if (id == 611)
            return b ? blocks(half(full), 2) : blocks(full, 1);
        if (id == 610)
            return transvoxel(b);
        return dual(id == 609, b);
    };
    r.cpu("Mesh build", [&](int b) { g[b] = build(b); }, 31, 3);
    int a = g[0].mesh.size() / 3, b = g[1].mesh.size() / 3;
    check(a && b, "empty voxel mesh");
    r.metric("Triangles", "tris", a, b);
    if (id == 610) {
        int x = seam(g[0].mesh), y = seam(g[1].mesh);
        check(x > 0 && y == 0 && b - a == g[1].patch,
              "invalid transition edge incidence " + std::to_string(x) + " / " + std::to_string(y));
        r.metric("Unpaired seam edges", "edges", x, y);
        r.metric("Patch triangles", "tris", 0, b - a);
    } else if (id == 611) {
        check(a > b && g[0].active == g[1].active * 8, "LOD reduction");
        r.metric("Grid cells", "cells", g[0].active, g[1].active);
    } else {
        for (int side = 0; side < 2; ++side)
            g[side].error = dual(id == 609, side, true).error;
        check(a == b && g[0].active == g[1].active && g[1].error < g[0].error, "dual vertex placement");
        r.metric("Active cells", "cells", g[0].active, g[1].active);
        r.metric("Field residual", "units", g[0].error, g[1].error);
    }
    Landscape resident[] = {Landscape(g[0].mesh), Landscape(g[1].mesh)};
    auto draw = [&](int b) { resident[b].draw(cam); };
    r.gpu("GPU draw", draw);
    for (int i = 0; i < 2; i++) {
        draw(i);
        r.frames[i].push_back(read_pixels());
    }
}
} // namespace vox
