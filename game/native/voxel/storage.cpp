#include "valley.h"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <emmintrin.h>

namespace vox {
namespace {
void show(Result &r, const Grid &a, const Grid &b, Camera camera) {
    check(a.cells == b.cells, "voxel output differs");
    r.frames[0].push_back(render(a, camera));
    r.frames[1].push_back(render(b, camera));
}

// Use one conservative graph node per chunk. Distinct tunnels within a chunk
// may connect spuriously, which costs extra draws but cannot delete a path.
void cave(Result &r) {
    Grid g(64, 32, 64);
    std::fill(g.cells.begin(), g.cells.end(), Rock);
    // Separate galleries, carved through several chunk boundaries.
    for (int cx : {10, 32, 54}) {
        for (int z = 3; z < 61; ++z)
            for (int x = cx - 7; x <= cx + 7; ++x) {
                int d = std::abs(x - cx), arch = z % 9 == 0;
                int top = 19 - d * d / 10 - (arch ? 2 : 0);
                for (int y = 7; y <= top; ++y) {
                    int m = Air;
                    if (y == 7)
                        m = d < 3 ? Water : d == 3 ? Wood : Soil;
                    else if (arch && (d >= 7 || y >= top - 1))
                        m = Brick;
                    else if (arch && d == 6 && y >= 9 && y <= 11)
                        m = y == 11 ? Lamp : Wood;
                    else if (d >= 6 && y < 9 + ((x * 17 + z * 23) % 4))
                        m = Rock;
                    else if (d == 0 && z % 9 == 4 && y == 8)
                        m = Wood;
                    g.set(x, y, z, m);
                }
            }
    }
    Camera cam{{33.5f, 10.5f, 56.5f}, {31, 11, 25}, 62};
    constexpr int n = 8 * 4 * 8;
    auto chunk = [](int x, int y, int z) { return x / 8 + 8 * (y / 8 + 4 * (z / 8)); };
    std::array<Quads, n> batches;
    // This camera never leaves the gallery. Ignore the outer box on both sides.
    for (auto q : faces(g)) {
        if (g.inside(q.x + (q.axis == 0) * q.sign, q.y + (q.axis == 1) * q.sign,
                     q.z + (q.axis == 2) * q.sign))
            batches[chunk(q.x, q.y, q.z)].push_back(q);
    }
    std::array<std::vector<int>, n> links;
    uint8_t adjacent[n][n] = {};
    for (int z = 1; z < 63; ++z)
        for (int y = 1; y < 31; ++y)
            for (int x = 1; x < 63; ++x) {
                if (g.get(x, y, z))
                    continue;
                int a = chunk(x, y, z);
                for (int axis = 0; axis < 3; ++axis)
                    for (int sign : {-1, 1}) {
                        int u = x + (axis == 0) * sign, v = y + (axis == 1) * sign,
                            w = z + (axis == 2) * sign;
                        int b = chunk(u, v, w);
                        // Also include chunks that own opaque walls along the boundary.
                        if (a != b) {
                            if (!g.get(u, v, w))
                                adjacent[a][b] = 2;
                            else if (!adjacent[a][b])
                                adjacent[a][b] = 1;
                        }
                    }
            }
    for (int a = 0; a < n; ++a)
        for (int b = 0; b < n; ++b) {
            if (adjacent[a][b] == 2)
                links[a].push_back(b);
            if (adjacent[a][b] == 1)
                links[a].push_back(~b); // wall, no traversal
        }
    Quads selected[2];
    size_t total = 0;
    for (auto &batch : batches)
        total += batch.size();
    for (auto &list : selected)
        list.reserve(total);
    auto gather = [&](int side) {
        bool include[n] = {}, queued[n] = {};
        if (side) {
            int queue[n], end = 1;
            queue[0] = chunk(int(cam.eye[0]), int(cam.eye[1]), int(cam.eye[2]));
            queued[queue[0]] = include[queue[0]] = true;
            for (int i = 0; i < end; ++i)
                for (int j : links[queue[i]]) {
                    include[j < 0 ? ~j : j] = true;
                    if (j >= 0 && !queued[j]) {
                        queue[end++] = j;
                        queued[j] = true;
                    }
                }
        }
        auto &out = selected[side];
        out.clear();
        for (int i = 0; i < n; ++i)
            if (!side || include[i])
                out.insert(out.end(), batches[i].begin(), batches[i].end());
    };
    gather(0);
    gather(1);
    check(selected[0].size() > selected[1].size(), "no hidden cave geometry");
    r.metric("Submitted faces", "quads", total, selected[1].size());
    r.cpu("Gather mesh", gather);
    // Only camera visibility is tested. Sun shadow casters need their own visibility pass.
    Landscape resident[] = {Landscape(triangles(selected[0])), Landscape(triangles(selected[1]))};
    auto draw = [&](int side) { resident[side].draw(cam, false); };
    r.gpu("GPU draw", draw);
    for (int i : {0, 1}) {
        draw(i);
        r.frames[i].push_back(read_pixels());
    }
    check(r.frames[0][0] == r.frames[1][0], "cave culling changed pixels");
}

// Decode to the same reusable byte grid, including a full copy on the raw side.
void decode(Result &r, bool palette) {
    Grid g = valley(), out[] = {g, g};
    for (auto &grid : out)
        std::fill(grid.cells.begin(), grid.cells.end(), 255);
    std::vector<uint8_t> bytes, table;
    if (palette) {
        for (size_t i = 0; i < g.cells.size(); ++i) {
            uint8_t m = g.cells[i];
            size_t id = std::find(table.begin(), table.end(), m) - table.begin();
            if (id == table.size())
                table.push_back(m);
            check(id < 16, "four-bit palette overflow");
            if (i % 2 == 0)
                bytes.push_back(id);
            else
                bytes.back() |= id << 4;
        }
    } else {
        for (size_t i = 0; i < g.cells.size();) {
            size_t j = i + 1;
            while (j < g.cells.size() && j - i < 255 && g.cells[j] == g.cells[i])
                ++j;
            bytes.push_back(j - i);
            bytes.push_back(g.cells[i]);
            i = j;
        }
    }
    r.metric("Payload", "bytes", g.cells.size(), table.size() + bytes.size());
    r.cpu("Restore grid", [&](int side) {
        auto dst = out[side].cells.data();
        if (!side)
            std::memcpy(dst, g.cells.data(), g.cells.size());
        else if (palette) {
            for (uint8_t pair : bytes) {
                *dst++ = table[pair & 15];
                *dst++ = table[pair >> 4];
            }
        } else {
            for (size_t i = 0; i < bytes.size(); i += 2) {
                std::memset(dst, bytes[i + 1], bytes[i]);
                dst += bytes[i];
            }
        }
    });
    check(out[0].cells == g.cells, "raw copy failed");
    r.metric("Restored cells", "cells", g.cells.size(), out[1].cells.size());
    show(r, out[0], out[1], view(palette ? 1 : 2));
}

// Half-open player boxes. Touching the floor at a face is allowed.
void collision(Result &r) {
    Grid g = valley();
    auto solid = [](uint8_t m) { return m != Air && m != Water; };
    struct Cell {
        int x, y, z;
    };
    std::vector<Cell> boxes;
    for (int z = 0; z < g.nz; ++z)
        for (int y = 0; y < g.ny; ++y)
            for (int x = 0; x < g.nx; ++x)
                if (solid(g.get(x, y, z)))
                    boxes.push_back({x, y, z});
    constexpr int count = 160;
    int hits[2][count] = {}, tests[2] = {};
    auto pose = [](int i) -> V3 { return {34.5f + i / 8.f, 7.f, 29.5f + std::sin(i * .065f) * 2}; };
    auto run = [&](int side) {
        int checked = 0;
        for (int i = 0; i < count; ++i) {
            auto [x, y, z] = pose(i);
            float xl = x - .4f, xh = x + .4f, zh = z + .4f, zl = z - .4f, yh = y + 1.8f;
            int overlaps = 0;
            if (!side) {
                for (auto b : boxes)
                    overlaps +=
                        b.x < xh && b.x + 1 > xl && b.z < zh && b.z + 1 > zl && b.y < yh && b.y + 1 > y;
                checked += boxes.size();
            } else {
                for (int v = int(std::floor(y)); v < yh; ++v)
                    for (int u = int(std::floor(xl)); u < xh; ++u)
                        for (int w = int(std::floor(zl)); w < zh; ++w) {
                            overlaps += solid(g.get(u, v, w));
                            ++checked;
                        }
            }
            hits[side][i] = overlaps;
        }
        tests[side] = checked;
    };
    run(0);
    run(1);
    r.metric("Candidates", "cells", tests[0], tests[1]);
    r.cpu("Box overlaps", run, 31, 3);
    int blocked = 0;
    for (int i = 0; i < count; ++i) {
        check(hits[0][i] == hits[1][i], "collision mismatch");
        blocked += hits[0][i] != 0;
    }
    check(blocked && blocked < count, "collision probes lack variety");
    r.metric("Blocked poses", "poses", blocked, blocked);
    // Roof cutaway with a marker above every fourth pose.
    for (int z = 0; z < g.nz; ++z)
        for (int y = 10; y < g.ny; ++y)
            for (int x = 0; x < g.nx; ++x)
                g.set(x, y, z, Air);
    Grid dot(1, 1, 1);
    dot.set(0, 0, 0, Lamp);
    const auto marker = triangles(faces(dot));
    for (int s : {0, 1}) {
        auto scene = triangles(faces(g));
        for (int i = 0; i < count; i += 4) {
            auto [x, y, z] = pose(i);
            for (auto v : marker) {
                v.p = {x + (v.p[0] - .5f) * .4f, y + 3.1f + v.p[1] * .2f, z + (v.p[2] - .5f) * .4f};
                v.color = hits[s][i] ? Color{1.f, .04f, .52f} : Color{.05f, 1.f, .45f};
                scene.push_back(v);
            }
        }
        r.frames[s].push_back(render(scene, {{44, 33, 35}, {44, 8, 29}, 33}));
    }
}

// Low byte is the valid-child mask. High 24 bits locate the packed children.
// At side length one, a word stores the material instead. Air has no node.
struct Octree {
    std::vector<uint32_t> words{0};
    void build(const Grid &g, size_t node, int x, int y, int z, int size) {
        if (size == 1) {
            words[node] = g.get(x, y, z);
            return;
        }
        int h = size / 2;
        unsigned mask = 0;
        for (int c = 0; c < 8; ++c) {
            int u = x + (c & 1) * h, v = y + ((c >> 1) & 1) * h, w = z + (c >> 2) * h;
            for (int k = w; k < w + h && !(mask & (1u << c)); ++k)
                for (int j = v; j < v + h && !(mask & (1u << c)); ++j)
                    for (int i = u; i < u + h; ++i)
                        if (g.get(i, j, k)) {
                            mask |= 1u << c;
                            break;
                        }
        }
        size_t first = words.size();
        check(first < (1u << 24), "octree offset overflow");
        words[node] = (first << 8) | mask;
        words.resize(first + __builtin_popcount(mask));
        for (int c = 0; c < 8; ++c)
            if (mask & (1u << c))
                build(g, first++, x + (c & 1) * h, y + ((c >> 1) & 1) * h, z + (c >> 2) * h, h);
    }
    void expand(Grid &g, size_t node, int x, int y, int z, int size) const {
        auto word = words[node];
        if (size == 1) {
            g.set(x, y, z, word);
            return;
        }
        int h = size / 2;
        size_t next = word >> 8;
        for (int c = 0; c < 8; ++c)
            if (word & (1u << c))
                expand(g, next++, x + (c & 1) * h, y + ((c >> 1) & 1) * h, z + (c >> 2) * h, h);
    }
};

void islands(Result &r) {
    Grid g(64, 64, 64);
    auto island = [&](int x, int y, int z, int radius) {
        for (int i = -radius; i <= radius; ++i)
            for (int j = -radius; j <= radius; ++j) {
                int d = radius - int(std::sqrt(i * i + j * j) + .5f);
                if (d < 0)
                    continue;
                for (int k = 0; k <= d + (i * j & 1); ++k)
                    g.set(x + i, y - k, z + j, !k ? Grass : k < 3 ? Soil : Rock);
            }
        for (int k = 1; k < 8; ++k)
            g.set(x, y + k, z, Wood);
        for (int k = 0; k <= 6; ++k)
            for (int i = -3; i <= 3; ++i)
                for (int j = -3; j <= 3; ++j)
                    if (std::abs(i) + std::abs(j) <= k / 2)
                        g.set(x + i, y + 10 - k, z + j, Leaf);
        g.set(x + 2, y + 1, z + 1, Lamp);
    };
    island(32, 26, 34, 10);
    island(15, 33, 17, 7);
    island(52, 21, 38, 6);
    island(45, 35, 9, 8);
    island(10, 22, 39, 5);
    Octree tree;
    tree.build(g, 0, 0, 0, 0, g.nx);
    Grid out[] = {Grid(64, 64, 64), Grid(64, 64, 64)};
    r.metric("Payload", "bytes", g.cells.size(), tree.words.size() * sizeof(uint32_t));
    r.cpu("Restore grid", [&](int side) {
        if (side) {
            std::fill(out[1].cells.begin(), out[1].cells.end(), Air);
            tree.expand(out[1], 0, 0, 0, 0, g.nx);
        } else
            std::memcpy(out[0].cells.data(), g.cells.data(), g.cells.size());
    });
    r.metric("Cells / tree nodes", "entries", g.cells.size(), tree.words.size());
    show(r, out[0], out[1], {{30, 37, 75}, {32, 27, 30}, 48});
}

void skip(Result &r) {
    Grid g = valley(), blocks(g.nx / 4, g.ny / 4, g.nz / 4);
    for (int z = 0; z < g.nz; ++z)
        for (int y = 0; y < g.ny; ++y)
            for (int x = 0; x < g.nx; ++x)
                if (g.get(x, y, z))
                    blocks.set(x / 4, y / 4, z / 4, 1);
    std::vector<int> hit[2];
    for (auto &list : hit)
        list.resize(g.nz * g.nx);
    int probes[2] = {}, lookups[2] = {};
    auto scan = [&](int side) {
        int cells = 0, bricks = 0;
        for (int z = 0; z < g.nz; ++z)
            for (int x = 0; x < g.nx; ++x) {
                int y = g.ny - 1;
                while (y >= 0) {
                    if (side && y % 4 == 3) {
                        ++bricks;
                        if (!blocks.get(x / 4, y / 4, z / 4)) {
                            y -= 4;
                            continue;
                        }
                    }
                    ++cells;
                    if (g.get(x, y, z))
                        break;
                    --y;
                }
                hit[side][x + z * g.nx] = y;
            }
        probes[side] = cells;
        lookups[side] = bricks;
    };
    scan(0);
    scan(1);
    r.metric("Voxel probes", "cells", probes[0], probes[1]);
    r.cpu("Downward rays", scan);
    r.metric("Occupancy reads", "blocks", lookups[0], lookups[1]);
    r.metric("Occupancy map", "bytes", 0, blocks.cells.size());
    check(hit[0] == hit[1], "first-hit mismatch");
    Grid out[] = {g, g};
    for (int side : {0, 1}) {
        std::fill(out[side].cells.begin(), out[side].cells.end(), Air);
        for (int z = 0; z < g.nz; ++z)
            for (int x = 0; x < g.nx; ++x) {
                int y = hit[side][x + z * g.nx];
                for (int k = 0; k <= y; ++k)
                    out[side].set(x, k, z, g.get(x, y, z));
            }
    }
    show(r, out[0], out[1], {{31, 73, 34}, {31, 5, 31}, 48});
}

// Keep the scalar reference scalar even in release builds.
#if defined(__GNUC__) && !defined(__clang__)
__attribute__((optimize("no-tree-vectorize")))
#endif
void frost_scalar(const uint8_t *src, uint8_t *dst, int n) {
#ifdef __clang__
#pragma clang loop vectorize(disable) interleave(disable)
#endif
    for (int i = 0; i < n; ++i) {
        uint8_t m = src[i];
        dst[i] = (m == Grass || m == Leaf || m == Roof) && !src[i + 64] ? uint8_t(Snow) : m;
    }
}

void frost(Result &r) {
    auto g = valley();
    Grid out[] = {g, g};
    check(g.nx == 64, "SSE2 row pitch");
    r.cpu("Apply snow", [&](int side) {
        for (int z = 0; z < g.nz; ++z) {
            auto src = g.cells.data() + g.index(0, 0, z);
            auto dst = out[side].cells.data() + g.index(0, 0, z);
            int n = g.nx * (g.ny - 1);
            if (!side)
                frost_scalar(src, dst, n);
            else
                for (int i = 0; i < n; i += 16) {
                    auto m = _mm_loadu_si128(reinterpret_cast<const __m128i *>(src + i));
                    auto above = _mm_loadu_si128(reinterpret_cast<const __m128i *>(src + i + 64));
                    auto eligible = _mm_or_si128(_mm_cmpeq_epi8(m, _mm_set1_epi8(Grass)),
                                                 _mm_or_si128(_mm_cmpeq_epi8(m, _mm_set1_epi8(Leaf)),
                                                              _mm_cmpeq_epi8(m, _mm_set1_epi8(Roof))));
                    auto mask = _mm_and_si128(eligible, _mm_cmpeq_epi8(above, _mm_setzero_si128()));
                    auto result =
                        _mm_or_si128(_mm_and_si128(mask, _mm_set1_epi8(Snow)), _mm_andnot_si128(mask, m));
                    _mm_storeu_si128(reinterpret_cast<__m128i *>(dst + i), result);
                }
            std::memcpy(dst + n, src + n, g.nx);
        }
    });
    int changed[2] = {};
    for (int s : {0, 1})
        for (size_t i = 0; i < g.cells.size(); ++i)
            changed[s] += out[s].cells[i] != g.cells[i];
    r.metric("New snow", "cells", changed[0], changed[1]);
    r.metric("SIMD width", "cells", 1, 16);
    show(r, out[0], out[1], {{61, 25, 49}, {35, 10, 28}, 51});
}
} // namespace

void storage(int id, Result &r) {
    switch (id) {
    case 590:
        cave(r);
        break;
    case 592:
        decode(r, true);
        break;
    case 593:
        decode(r, false);
        break;
    case 594:
        collision(r);
        break;
    case 595:
        islands(r);
        break;
    case 596:
        skip(r);
        break;
    case 615:
        frost(r);
        break;
    default:
        check(false, "invalid storage test");
    }
}
} // namespace vox
