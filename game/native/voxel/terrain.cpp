#include "valley.h"
#include <algorithm>
#include <chrono>
#include <future>
#include <thread>
#include <utility>

namespace vox {
namespace {
using Clock = std::chrono::steady_clock;
double us(Clock::time_point start, Clock::time_point end) {
    return std::chrono::duration<double, std::micro>(end - start).count();
}
using Point = std::array<int, 3>;

void emit(const Grid &g, Quads &out, Point lo, Point hi, bool cull = true) {
    out.clear();
    const int strides[] = {1, g.nx, g.nx * g.ny}, bounds[] = {g.nx, g.ny, g.nz};
    for (int z = lo[2]; z < hi[2]; ++z)
        for (int y = lo[1]; y < hi[1]; ++y)
            for (int x = lo[0]; x < hi[0]; ++x) {
                int i = g.index(x, y, z), m = g.cells[i];
                if (!m)
                    continue;
                Point p{x, y, z};
                for (int d = 0; d < 3; ++d)
                    for (int s : {-1, 1}) {
                        int k = p[d] + s;
                        if (cull && k >= 0 && k < bounds[d] && g.cells[i + s * strides[d]])
                            continue;
                        out.push_back({x, y, z, d, s, 1, 1, m});
                    }
            }
}

// For each orientation, a word runs along the width axis of a quad.
// Adjacent slices share their occupancy words. Split visible bits by
// material before extracting rectangles so no merge crosses a color seam.
void greedy(const Grid &g, Quads &out) {
    check(g.nx > 0 && g.nx <= 64 && g.ny > 0 && g.ny <= 64 && g.nz > 0 && g.nz <= 64,
          "binary meshing supports 1 to 64 cells per axis");
    out.clear();
    Point size{g.nx, g.ny, g.nz};
    for (int d = 0; d < 3; ++d) {
        int u = (d + 1) % 3, v = (d + 2) % 3;
        uint64_t solid[66][64] = {};
        Point p{};
        for (int k = 0; k < size[d]; ++k)
            for (int j = 0; j < size[v]; ++j) {
                p[d] = k;
                p[v] = j;
                uint64_t row = 0;
                for (int i = 0; i < size[u]; ++i) {
                    p[u] = i;
                    if (g.cells[g.index(p[0], p[1], p[2])])
                        row |= uint64_t(1) << i;
                }
                solid[k + 1][j] = row;
            }
        // Consuming each rectangle clears its bits for reuse on the next plane.
        uint64_t rows[256][64] = {};
        for (int k = 0; k < size[d]; ++k)
            for (int s : {-1, 1}) {
                int last = 0;
                p[d] = k;
                for (int j = 0; j < size[v]; ++j) {
                    p[v] = j;
                    auto bits = solid[k + 1][j] & ~solid[k + 1 + s][j];
                    while (bits) {
                        p[u] = __builtin_ctzll(bits);
                        int mat = g.cells[g.index(p[0], p[1], p[2])];
                        last = std::max(last, mat);
                        rows[mat][j] |= bits & -bits;
                        bits &= bits - 1;
                    }
                }
                for (int m = 1; m <= last; ++m)
                    for (int j = 0; j < size[v]; ++j)
                        while (rows[m][j]) {
                            int i = __builtin_ctzll(rows[m][j]);
                            auto stop = ~(rows[m][j] >> i);
                            int w = stop ? __builtin_ctzll(stop) : 64;
                            uint64_t span = (UINT64_MAX >> (64 - w)) << i;
                            int h = 0;
                            do {
                                rows[m][j + h++] &= ~span;
                            } while (j + h < size[v] && (rows[m][j + h] & span) == span);
                            p[u] = i;
                            p[v] = j;
                            out.push_back({p[0], p[1], p[2], d, s, w, h, m});
                        }
            }
    }
}

// Canonical oriented unit faces catch duplicates, holes and material changes.
void verify(const Grid &g, const Quads &mesh) {
    std::vector<int> mask(6 * g.cells.size());
    auto index = [&](Point p, const Quad &q) {
        check(g.inside(p[0], p[1], p[2]), "quad outside grid");
        return 6 * g.index(p[0], p[1], p[2]) + q.axis * 2 + (q.sign > 0);
    };
    for (auto &q : faces(g))
        mask[index({q.x, q.y, q.z}, q)] = q.material;
    for (auto &q : mesh)
        for (int i = 0; i < q.width; ++i)
            for (int j = 0; j < q.height; ++j) {
                Point p{q.x, q.y, q.z};
                p[(q.axis + 1) % 3] += i;
                p[(q.axis + 2) % 3] += j;
                int &face = mask[index(p, q)];
                check(face == q.material, "unexpected terrain face");
                face = 0;
            }
    check(std::all_of(mask.begin(), mask.end(), [](int m) { return m == 0; }), "missing terrain face");
}

void tint(Triangles &t, Color c, float amount) {
    for (auto &v : t)
        for (int d = 0; d < 3; ++d)
            v.color[d] += amount * (c[d] - v.color[d]);
}
constexpr Color gold{1, .57f, .06f}, blue{.05f, .76f, 1};
Triangles outlined(const Quads &mesh) {
    auto t = triangles(mesh);
    for (auto &q : mesh) {
        int d = q.axis, u = (d + 1) % 3, v = (d + 2) % 3;
        V3 p{float(q.x), float(q.y), float(q.z)};
        p[d] += (q.sign > 0) + q.sign * .013f;
        auto strip = [&](float a, float b, float w, float h) {
            for (int corner : {0, 1, 3, 0, 3, 2}) {
                V3 x = p;
                x[u] += a + ((corner & 1) ? w : 0);
                x[v] += b + ((corner & 2) ? h : 0);
                t.push_back({x, {.08f, .10f, .13f}});
            }
        };
        constexpr float e = .032f;
        strip(0, 0, q.width, e);
        strip(0, q.height - e, q.width, e);
        strip(0, 0, e, q.height);
        strip(q.width - e, 0, e, q.height);
    }
    return t;
}

void geometry(int id, const Grid &g, Result &r) {
    Quads mesh[2];
    auto build = [&](int b) {
        if (id == 585 && b)
            greedy(g, mesh[b]);
        else
            emit(g, mesh[b], {0, 0, 0}, {g.nx, g.ny, g.nz}, id == 585 || b);
    };
    build(0);
    build(1);
    verify(g, mesh[1]);
    if (id == 585)
        verify(g, mesh[0]);
    else
        check(size_t(6 * std::count_if(g.cells.begin(), g.cells.end(), [](int m) { return m != 0; })) ==
                  mesh[0].size(),
              "missing cube faces");
    r.metric("Quads", "count", mesh[0].size(), mesh[1].size());
    r.cpu("Build mesh", build);
    // Time the original surface, without the illustrations drawn below.
    {
        Landscape model[] = {Landscape(triangles(mesh[0])), Landscape(triangles(mesh[1]))};
        auto camera = view(id == 585 ? 1 : 0);
        r.gpu("GPU draw", [&](int side) { model[side].draw(camera); });
        r.metric("Vertex payload", "bytes", 6 * mesh[0].size() * sizeof(Vertex),
                 6 * mesh[1].size() * sizeof(Vertex));
    }
    for (int b : {0, 1}) {
        if (id == 585)
            r.frames[b].push_back(render(outlined(mesh[b]), view(1)));
        else {
            // Pull the front rows down *after* meshing to reveal the interior.
            for (auto &q : mesh[b])
                if (q.z >= 32)
                    q.y -= 9;
            r.frames[b].push_back(render(triangles(mesh[b]), {{42, 18, 61}, {32, 4, 32}, 46}));
        }
    }
}

struct Chunks {
    int edge, nx, ny;
    std::vector<Quads> data;
    Chunks(const Grid &g, int n) : edge(n), nx(g.nx / n), ny(g.ny / n), data(nx * ny * (g.nz / n)) {}
    int id(Point p) const { return p[0] / edge + nx * (p[1] / edge + ny * (p[2] / edge)); }
    void build(const Grid &g, int i) {
        int x = i % nx * edge, y = i / nx % ny * edge, z = i / (nx * ny) * edge;
        emit(g, data[i], {x, y, z}, {x + edge, y + edge, z + edge});
    }
    void all(const Grid &g) {
        for (size_t i = 0; i < data.size(); ++i)
            build(g, i);
    }
    int dirty(const Grid &g, Point p, std::vector<bool> &changed) {
        std::fill(changed.begin(), changed.end(), false);
        changed[id(p)] = true;
        for (int d = 0; d < 3; ++d)
            for (int s : {-1, 1}) {
                Point next = p;
                next[d] += s;
                if (g.inside(next[0], next[1], next[2]))
                    changed[id(next)] = true;
            }
        int count = 0;
        for (size_t i = 0; i < data.size(); ++i)
            if (changed[i]) {
                build(g, i);
                ++count;
            }
        return count;
    }
    Quads join() const {
        Quads q;
        for (auto &a : data)
            q.insert(q.end(), a.begin(), a.end());
        return q;
    }
    Image highlight(const std::vector<bool> &active, Camera camera) const {
        Triangles scene;
        for (size_t i = 0; i < data.size(); ++i) {
            auto t = triangles(data[i]);
            tint(t, active[i] ? gold : blue, active[i] ? .48f : .18f);
            scene.insert(scene.end(), t.begin(), t.end());
        }
        return render(scene, camera);
    }
};

void edit(int id, const Grid &base, Result &r) {
    bool sizes = id == 591;
    Chunks chunks[] = {Chunks(base, sizes ? 32 : 16), Chunks(base, sizes ? 8 : 16)};
    Grid states[] = {base, base};
    Point p = sizes ? Point{43, 31, 26} : Point{31, 31, 34};
    while (p[1] > 0 && !base.get(p[0], p[1], p[2]))
        --p[1];
    int m = base.get(p[0], p[1], p[2]);
    check(m != Air, "missing edit location");
    std::vector<bool> changed[2];
    int count[2] = {}, occupied[2] = {};
    for (int b : {0, 1}) {
        chunks[b].all(base);
        changed[b].resize(chunks[b].data.size(), true);
        for (auto &q : chunks[b].data)
            occupied[b] += !q.empty();
    }
    auto toggle = [&](int b) {
        auto &g = states[b];
        auto &cell = g.cells[g.index(p[0], p[1], p[2])];
        cell = cell ? 0 : m;
        if (!sizes && !b) {
            chunks[b].all(g);
            count[b] = chunks[b].data.size();
        } else
            count[b] = chunks[b].dirty(g, p, changed[b]);
    };
    for (int b : {0, 1}) {
        toggle(b);
        verify(states[b], chunks[b].join());
        r.frames[b].push_back(chunks[b].highlight(changed[b], sizes ? Camera{{24, 34, 48}, {44, 9, 28}, 42}
                                                                    : Camera{{36, 33, 61}, {31, 6, 34}, 53}));
        toggle(b);
        verify(states[b], chunks[b].join());
    }
    std::vector<double> timings[2];
    for (int i = 0; i < 108; ++i)
        for (int b : {i % 2, 1 - i % 2}) {
            auto t = Clock::now();
            toggle(b);
            auto elapsed = us(t, Clock::now());
            if (i >= 6)
                timings[b].push_back(elapsed);
        }
    r.samples("Edit and rebuild", "us", std::move(timings[0]), std::move(timings[1]));
    if (sizes)
        r.metric("Nonempty meshes", "count", occupied[0], occupied[1]);
    r.metric("Rebuilt chunks", "count", count[0], count[1]);
    r.metric("Cells rescanned", "count", count[0] * chunks[0].edge * chunks[0].edge * chunks[0].edge,
             count[1] * chunks[1].edge * chunks[1].edge * chunks[1].edge);
}

struct Samples {
    std::vector<double> sides[2];
    void record(Result &r, const char *name) {
        r.samples(name, "us", std::move(sides[0]), std::move(sides[1]));
    }
};
template <class F> void trials(F run) {
    for (int i = 0; i < 36; ++i)
        for (int b : {i % 2, 1 - i % 2})
            run(b, i >= 4);
}
void budget(const Grid &g, Result &r) {
    Chunks chunks[] = {Chunks(g, 16), Chunks(g, 16)};
    Samples peak, total;
    int ticks[2] = {};
    constexpr int batch = 8;
    trials([&](int b, bool record) {
        auto &c = chunks[b];
        int pending = int(c.data.size()), limit = b ? batch : pending;
        double worst = 0;
        ticks[b] = 0;
        auto start = Clock::now();
        while (pending) {
            auto t = Clock::now();
            int stop = std::max(0, pending - limit);
            while (pending > stop)
                c.build(g, --pending);
            worst = std::max(worst, us(t, Clock::now()));
            ++ticks[b];
        }
        auto elapsed = us(start, Clock::now());
        if (record) {
            peak.sides[b].push_back(worst);
            total.sides[b].push_back(elapsed);
        }
    });
    peak.record(r, "Peak update");
    r.metric("Updates to finish", "count", ticks[0], ticks[1]);
    total.record(r, "Queue completion");
    for (int b : {0, 1}) {
        auto &c = chunks[b];
        verify(g, c.join());
        // Replay the actual build order, slowing each queue update down to
        // half a second. Show the complete mesh for context even when pending.
        std::vector<bool> ready(c.data.size(), false);
        int pending = int(c.data.size());
        for (int step = 0; step < ticks[1]; ++step) {
            int stop = b ? std::max(0, pending - batch) : 0;
            while (pending > stop)
                ready[--pending] = true;
            auto img = c.highlight(ready, {{34, 62, 71}, {32, 0, 44}, 58});
            for (int hold = 0; hold < 6; ++hold)
                r.frames[b].push_back(img);
        }
        check(pending == 0, "Budget queue did not finish");
    }
}

// Independent main-thread job on the previous region. Ray test each
// exposed face toward the sun and retain its binary shadow mask.
Image sunlight(const Grid &g, const Quads &surfaces) {
    Image lit(surfaces.size(), 1);
    for (size_t i = 0; i < surfaces.size(); ++i) {
        auto &q = surfaces[i];
        Point p{q.x, q.y, q.z};
        p[q.axis] += q.sign;
        for (int j = 0; p[1] + j < g.ny; ++j) {
            if (g.get(p[0] + j / 2, p[1] + j, p[2] + j / 3)) {
                lit[i] = 0;
                break;
            }
        }
    }
    return lit;
}
void generation(const Grid &old, Result &r) {
    auto surfaces = faces(old);
    auto expected = sunlight(old, surfaces);
    auto main = std::this_thread::get_id();
    Clock::time_point started, finished;
    auto generate = [&]() {
        started = Clock::now();
        auto g = valley(91);
        Chunks chunks(g, 16);
        chunks.all(g);
        finished = Clock::now();
        return std::make_pair(std::this_thread::get_id(), std::move(chunks));
    };
    Samples stall, complete, foreground, overlap;
    trials([&](int b, bool record) {
        Image lighting;
        auto start = Clock::now(), before = start, after = start;
        auto light = [&]() {
            before = Clock::now();
            lighting = sunlight(old, surfaces);
            after = Clock::now();
        };
        auto product = [&]() {
            if (!b) {
                auto value = generate();
                light();
                return value;
            }
            auto job = std::async(std::launch::async, generate);
            light();
            return job.get();
        }();
        auto done = Clock::now();
        if (record) {
            stall.sides[b].push_back(us(start, before) + us(after, done));
            complete.sides[b].push_back(us(start, done));
            foreground.sides[b].push_back(us(before, after));
            overlap.sides[b].push_back(
                std::max(0., us(std::max(started, before), std::min(finished, after))));
        }
        bool worker = product.first != main;
        check(worker == bool(b) && lighting == expected, "generation overlap check");
        if (r.frames[b].empty()) {
            auto mesh = product.second.join();
            verify(valley(91), mesh);
            auto t = triangles(mesh);
            tint(t, worker ? blue : gold, .27f);
            r.frames[b].push_back(render(t, view(4)));
        }
    });
    stall.record(r, "Main-thread stall");
    complete.record(r, "Both jobs done");
    foreground.record(r, "Sunlight");
    overlap.record(r, "Overlapping intervals");
}
} // namespace
Quads valley_mesh(const Grid &g, bool merged) {
    Quads q;
    if (merged)
        greedy(g, q);
    else
        emit(g, q, {0, 0, 0}, {g.nx, g.ny, g.nz});
    return q;
}
void verify_surface(const Grid &g, const Quads &mesh) { verify(g, mesh); }

void terrain(int id, Result &r) {
    auto g = valley();
    check(g.nx == 64 && g.ny == 32 && g.nz == 64, "unexpected valley dimensions");
    switch (id) {
    case 584:
    case 585:
        geometry(id, g, r);
        break;
    case 586:
    case 591:
        edit(id, g, r);
        break;
    case 587:
        generation(g, r);
        break;
    case 588:
        budget(g, r);
        break;
    default:
        check(false, "unknown terrain case");
    }
}
} // namespace vox
