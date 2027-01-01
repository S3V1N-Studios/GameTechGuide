#include "audio.h"

namespace acoustics {
namespace {
constexpr float speed = 343.f; // metres/second, one metre per cell
struct Point {
    int x, y, z;
};
float distance(Point a, Point b) { return std::hypot(float(a.x - b.x), float(a.y - b.y), float(a.z - b.z)); }
float bearing(Point ear, Point p) {
    return (p.x - ear.x) / distance(ear, p); // facing +Z
}
enum Block : uint8_t { Air, Wood, Glass, Steel, Stone };
using Bands = std::array<float, 3>;

// Illustrative amplitude losses in dB / metre. Two complementary splits
// leave unity gain exactly transparent when all three controls equal one.
constexpr Bands loss[] = {{0, 0, 0}, {2, 4, 8}, {5, 8, 4}, {3, 12, 19}, {5, 8, 14}};
struct Ray {
    float solid = 0;
    Bands db{};
    Bands gains() const {
        Bands g{};
        for (int b = 0; b < 3; ++b)
            g[b] = std::pow(10.f, -db[b] / 20);
        return g;
    }
};

// The outer shell is solid. Each air cell connects to its six face neighbors,
// so diagonal contacts and separate shafts inside one chunk cannot join.
struct Field {
    static constexpr int X = 44, Y = 11, Z = 21;
    std::array<Block, X * Y * Z> block{};
    static int index(Point p) { return (p.y * Z + p.z) * X + p.x; }
    Block &at(Point p) { return block[index(p)]; }
    Field() {
        for (int y = 0; y < Y; ++y)
            for (int z = 0; z < Z; ++z)
                for (int x = 0; x < X; ++x)
                    if (!x || !y || !z || x == X - 1 || y == Y - 1 || z == Z - 1 || z == 10)
                        at({x, y, z}) = Stone;
    }
    // Apertures are squares in the partition halfway between the rooms.
    void aperture(int x, int y, int radius, Block material = Air) {
        for (int i = x - radius; i <= x + radius; ++i)
            for (int j = y - radius; j <= y + radius; ++j)
                at({i, j, 10}) = material;
    }
    // Distances in metres along cell centers, from the listener toward the source.
    int path(Point ear, Point src, Point *portal = nullptr) const {
        int begin = index(ear), end = index(src);
        require(!block[begin] && !block[end], "Endpoint embedded in wall");
        std::array<int, X * Y * Z> queue, previous{};
        int in = 1, out = 0;
        previous[begin] = queue[0] = begin;
        while (out < in && !previous[end]) {
            int i = queue[out++];
            for (int delta : {1, -1, X, -X, X * Z, -X * Z}) {
                int j = i + delta;
                if (!block[j] && !previous[j]) {
                    queue[in++] = j;
                    previous[j] = i;
                }
            }
        }
        if (!previous[end])
            return -1;
        int length = 0;
        for (int i = end; i != begin; i = previous[i]) {
            if (portal && (i / X) % Z == 10)
                *portal = {i % X, i / (X * Z), 10};
            ++length;
        }
        return length;
    }
    // Voxel DDA over the center-to-center segment. Accumulate each material
    // by the true length inside its cell, advancing tied axes together.
    Ray trace(Point ear, Point src) const {
        float length = distance(ear, src);
        int step[3]{1, X * Z, X}, d[3]{src.x - ear.x, src.y - ear.y, src.z - ear.z};
        float next[3], delta[3];
        for (int a = 0; a < 3; ++a) {
            if (d[a] < 0)
                step[a] = -step[a];
            delta[a] = d[a] ? 1.f / std::abs(d[a]) : 4.f;
            next[a] = delta[a] * .5f;
        }
        Ray ray;
        int i = index(ear);
        for (float t = 0; t < 1;) {
            float hit = std::min({next[0], next[1], next[2], 1.f});
            float metres = (hit - t) * length;
            if (block[i]) {
                ray.solid += metres;
                for (int b = 0; b < 3; ++b)
                    ray.db[b] += metres * loss[block[i]][b];
            }
            for (int a = 0; a < 3; ++a)
                if (next[a] <= hit + 1e-6f) {
                    i += step[a];
                    next[a] += delta[a];
                }
            t = hit;
        }
        return ray;
    }
};

Mono filter(Mono wave, Bands gain) {
    float bass = 0, body = 0;
    for (auto &v : wave) {
        bass += .038f * (v - bass);
        body += .25f * (v - body);
        v = bass * gain[0] + (body - bass) * gain[1] + (v - body) * gain[2];
    }
    return wave;
}

// A rock drill strike followed by a few grains skittering down the tunnel.
Mono chisel(uint32_t seed) {
    Mono m = knock(282.f, .58f, seed);
    Noise n(seed);
    for (int k = 0; k < 10; ++k) {
        int start = k == 0 ? 0 : int((.019f * k + .012f * n.next()) * SR);
        float hz = 2050.f + 1000.f * n.next();
        for (int i = 0; i < SR / 4; ++i) {
            float t = float(i) / SR;
            m[start + i] += std::min(1.f, t * 2300) * (.34f * std::sin(tau * hz * t) + .2f * n.next()) *
                            std::exp(-t * (k ? 46 : 30)) / (1 + k * .62f);
        }
    }
    return m;
}

Mono spill(uint32_t seed) {
    Noise n(seed);
    Mono m(N);
    float body = 0, wet = 0, grit = 0;
    for (int i = 0; i < N; ++i) {
        float t = float(i) / SR, x = n.next();
        body += .016f * (x - body);
        wet += .28f * (x - wet);
        grit += .00045f * (x - grit);
        float fade = std::min({1.f, 12 * t, 12 * (4 - t)});
        m[i] = fade * (.6f + .12f * std::sin(6 * t) + .14f * std::sin(2.8f * t) + 4 * grit) *
               (1.7f * body + .62f * wet + .045f * x);
    }
    return m;
}

void tunnels(Lab &lab) {
    Field f;
    for (int z = 11; z < Field::Z - 1; ++z)
        for (int y = 1; y < Field::Y - 1; ++y)
            f.at({12, y, z}) = Stone;
    f.aperture(18, 7, 0);
    Point ear{12, 2, 4}, src[] = {{18, 2, 16}, {6, 2, 16}};
    int paths[2] = {};
    for (int j = 0; j < 2; ++j) {
        Ray ray = f.trace(ear, src[j]);
        int walk = f.path(ear, src[j]);
        require(ray.solid > 0 && (j ? walk < 0 : walk > distance(ear, src[j])), "Shaft connectivity");
        for (int s = 0; s < 2; ++s) {
            bool open = s ? walk >= 0 : ray.solid == 0;
            paths[s] += open;
            float d = open ? walk : distance(ear, src[j]);
            for (int k = 0; k < 4; ++k) {
                auto hit = chisel(lab.seed + k);
                if (!open)
                    hit = filter(std::move(hit), {.18f, .055f, .015f});
                add(lab.audio[s], hit, .1f + j * .48f + k * .96f + d / speed, open ? 15.f / d : 1,
                    bearing(ear, src[j]));
            }
        }
    }
    lab.stat("Reachable sources", "count", paths[0], paths[1]);
}

// Sample an extended source over a 15 by 9 grid. The binary comparison
// checks one center ray. All rays travel through the same edited wall.
float coverage(const Field &f, Point ear) {
    int open = 0;
    for (int x = 5; x <= 19; ++x)
        for (int y = 1; y <= 9; ++y)
            open += f.trace(ear, {x, y, 16}).solid == 0;
    return open / 135.f;
}

void opening(Lab &lab) {
    bool partial = lab.id == 629;
    Point ear{12, 5, 4}, src{12, 5, 16};
    Mono dry = spill(lab.seed), buried = filter(dry, {.31f, .065f, .01f});
    int rays[2]{};
    for (int s = 0; s < 2; ++s) {
        Field f;
        Mono m(N);
        float mix = 0, target = 0, first = 0;
        for (int i = 0; i < N; ++i) {
            if (partial) {
                if (i == SR / 2 || i == 3 * SR / 2 || i == 5 * SR / 2) {
                    f.aperture(12, 5, i / SR == 2 ? 4 : i / SR);
                    float visible = s ? coverage(f, ear) : float(!f.trace(ear, src).solid);
                    rays[s] = s ? 135 : 1;
                    if (i == SR / 2)
                        first = visible;
                    require(s ? visible > target : visible == 1, "Window width");
                    target = visible;
                }
            } else if (!i || i == SR || i == 3 * SR) {
                if (i)
                    f.aperture(12, 5, 1, i == SR ? Air : Stone);
                // A retains the initial connectivity map. The wall edits and
                // their impact sounds are otherwise identical on the two sides.
                if (!i || s) {
                    target = float(f.path(ear, src) >= 0);
                    ++rays[s];
                }
                require(target == float(s && i == SR), "Opening refresh");
            }
            mix += (target - mix) * .002f;
            m[i] = buried[i] + mix * (dry[i] - buried[i]);
        }
        add(lab.audio[s], m, 0, 1, .14f);
        if (!partial) {
            add(lab.audio[s], chisel(lab.seed), .97f, .38f, -.14f);
            add(lab.audio[s], knock(115, .5f, lab.seed), 2.985f, .44f, -.14f);
        }
        if (partial) {
            require(s ? first > 0 && first < .1f && target > .65f : first == 1, "Aperture coverage");
            if (s)
                lab.stat("First opening", "%", 100, first * 100);
        }
    }
    lab.stat(partial ? "Rays per opening" : "Searches", "count", rays[0], rays[1]);
}

void barriers(Lab &lab) {
    bool depth = lab.id == 627;
    Point ear{12, 5, 4}, src{12, 5, 16};
    const Block materials[] = {Wood, Glass, Steel, Stone};
    auto hit = depth ? knock(166, .72f, lab.seed) : chisel(lab.seed);
    float first[2]{}, last[2]{};
    for (int j = 0; j < 4; ++j)
        for (int s = 0; s < 2; ++s) {
            Field f;
            if (depth) {
                for (int z = 10; z <= 10 + j * s; ++z)
                    f.at({12, 5, z}) = Stone;
            } else if (s)
                f.at({12, 5, 10}) = materials[j];
            Ray ray = f.trace(ear, src);
            require(std::abs(ray.solid - (depth ? 1 + s * j : 1)) < 1e-4, "Cell traversal");
            if (!j)
                first[s] = ray.db[2];
            last[s] = ray.db[2];
            add(lab.audio[s], filter(hit, ray.gains()), .18f + j * .91f);
        }
    if (depth)
        lab.stat("Final high loss", "dB", last[0], last[1]);
    else
        lab.stat("First high loss", "dB", first[0], first[1]);
}

void edge(Lab &lab) {
    Field f;
    for (int x = 19; x < Field::X - 1; ++x)
        for (int y = 1; y < Field::Y - 1; ++y)
            f.aperture(x, y, 0);
    Point src{17, 5, 17};
    auto hit = chisel(lab.seed);
    float previous = 0;
    for (int k = 0; k < 4; ++k) {
        Point ear{17 - 3 * k, 5, 3};
        require(f.trace(ear, src).solid > 0, "Missing corner obstruction");
        float d = distance(ear, src), shortest = 1e9f;
        for (int x = 1; x < Field::X - 1; ++x) {
            Point p{x, 5, 10};
            if (!f.at(p) && !f.trace(ear, p).solid && !f.trace(p, src).solid)
                shortest = std::min(shortest, distance(ear, p) + distance(p, src));
        }
        float excess = shortest - d;
        require(excess > previous && excess < 20, "Missing edge path");
        previous = excess;
        // Maekawa single-screen approximation. The Fresnel number is
        // twice the detour in wavelengths. Discretize to three bands.
        Bands g{180, 950, 4900};
        for (auto &freq : g)
            freq = 1 / std::sqrt(3 + 40 * excess * freq / speed);
        require(g[0] > g[1] && g[1] > g[2], "Edge spectrum");
        float t = .1f + .92f * k;
        add(lab.audio[0], hit, t + d / speed, .33f);
        add(lab.audio[1], filter(hit, g), t + shortest / speed);
    }
    lab.stat("Final detour", "m", 0, previous);
}

void portal(Lab &lab) {
    Field f;
    f.aperture(5, 4, 0);
    Point ear{12, 4, 5}, src{21, 4, 15}, opening{};
    int metres = f.path(ear, src, &opening);
    require(metres > 0 && f.trace(ear, src).solid > 0 && opening.x == 5, "Portal projection");
    for (int s = 0; s < 2; ++s) {
        float pan = bearing(ear, s ? opening : src);
        for (int j = 0; j < 5; ++j)
            add(lab.audio[s], knock(690, .65f, lab.seed + j), .17f + j * .73f, 1, pan);
    }
    lab.stat("Left power", "%", 50 * (1 - bearing(ear, src)), 50 * (1 - bearing(ear, opening)));
}

void branches(Lab &lab) {
    Field f;
    f.block.fill(Stone);
    Point ear{10, 4, 3}, src{10, 4, 17};
    for (int x = 6; x <= 40; ++x)
        for (int z : {ear.z, src.z})
            f.at({x, 4, z}) = Air;
    for (int x : {6, 40})
        for (int z = ear.z; z <= src.z; ++z)
            f.at({x, 4, z}) = Air;
    int shortest = f.path(ear, src);
    int count[2]{};
    float gap = 0;
    for (int gate : {6, 40}) {
        // Resolve one arrival per disjoint branch by closing the other gate.
        Field branch = f;
        branch.at({46 - gate, 4, 10}) = Stone;
        Point arrival{};
        int metres = branch.path(ear, src, &arrival);
        require(metres >= shortest && arrival.x == gate, "Duplicate tunnel");
        gap = std::max(gap, (metres - shortest) / speed);
        for (int s = 0; s < 2; ++s) {
            if (!s && metres != shortest)
                continue;
            ++count[s];
            for (int k = 0; k < 4; ++k)
                add(lab.audio[s], chisel(lab.seed + k), .10f + .91f * k + metres / speed,
                    std::sqrt(float(shortest) / metres), gate < ear.x ? -.78f : .78f);
        }
    }
    require(count[0] == 1 && count[1] == 2 && gap > .1f, "Tunnel separation");
    lab.stat("Arrivals per hit", "count", count[0], count[1]);
    lab.stat("Second arrival gap", "ms", 0, gap * 1000);
}

void smoothing(Lab &lab) {
    Field f;
    f.aperture(8, 4, 0);
    f.aperture(16, 4, 0);
    Point src{12, 4, 15};
    // Seven listener steps over the bisector between two openings.
    float step[2]{};
    Mono m = spill(lab.seed);
    float pan[2]{}, target = 0;
    int changes = 0;
    for (int i = 0; i < N; ++i) {
        if (i % (SR / 2) == 0) {
            Point ear{11 + 2 * ((i / (SR / 2)) % 2), 4, 9}, entry{};
            require(f.path(ear, src, &entry) > 0, "No route for moving listener");
            float p = bearing(ear, entry);
            changes += p * target < 0;
            target = p;
            if (i == 0)
                pan[0] = pan[1] = p;
        }
        for (int s = 0; s < 2; ++s) {
            float old = pan[s];
            pan[s] = s ? old + .00024f * (target - old) : target;
            step[s] = std::max(step[s], std::abs(pan[s] - old));
            lab.audio[s].l[i] = m[i] * std::sqrt(.5f - .5f * pan[s]);
            lab.audio[s].r[i] = m[i] * std::sqrt(.5f + .5f * pan[s]);
        }
    }
    require(changes == 7 && step[0] > 1 && step[1] < .001, "Pan discontinuity");
    lab.stat("Largest pan step", "% of span", 50 * step[0], 50 * step[1]);
}

Mono thunder(uint32_t seed) {
    Mono m(int(SR * .82f));
    Noise n(seed);
    float body = 0, bass = 0;
    for (int i = 0; i < (int)m.size(); ++i) {
        float t = float(i) / SR, x = n.next();
        body += .136f * (x - body);
        bass += .017f * (body - bass);
        float crack = (.5f * x + body) * std::exp(-42 * t);
        float roll = std::exp(-6 * t) * (.76f + .24f * std::sin(48 * t)) * (.8f * body + 5 * bass);
        m[i] = std::min({1.f, t * 1100, (.82f - t) * 18}) * (crack + roll);
    }
    return m;
}

void travel(Lab &lab) {
    constexpr int distances[] = {70, 176, 343};
    int last[2]{};
    for (int k = 0; k < 3; ++k) {
        auto boom = thunder(lab.seed + k);
        auto tick = knock(1450, .072f, lab.seed);
        float t = .12f + .98f * k;
        for (int s = 0; s < 2; ++s) {
            add(lab.audio[s], tick, t, .43f);
            int delay = std::lround(s * distances[k] / speed * SR);
            int start = std::lround(t * SR) + delay;
            require(start + (int)boom.size() < N, "Thunder tail outside clip");
            add(lab.audio[s], boom, float(start) / SR, .74f);
            last[s] = delay;
        }
    }
    require(last[1] - last[0] == SR, "Speed of sound");
    lab.stat("Final delay", "ms", last[0] * 1000. / SR, last[1] * 1000. / SR);
}
} // namespace

// The route computes its own obstruction from the edited scene.
Mono moving_water(uint32_t seed) { return spill(seed); }

void paths(Lab &lab) {
    switch (lab.id) {
    case 624:
        tunnels(lab);
        break;
    case 625:
    case 629:
        opening(lab);
        break;
    case 626:
    case 627:
        barriers(lab);
        break;
    case 628:
        edge(lab);
        break;
    case 630:
        portal(lab);
        break;
    case 631:
        branches(lab);
        break;
    case 632:
        smoothing(lab);
        break;
    case 633:
        travel(lab);
        break;
    default:
        require(false, "Unknown acoustic path");
    }
}
} // namespace acoustics
