#include "../voxel/bench.h"
#include "audio.h"
#include <set>

namespace acoustics {
namespace {
using vox::Grid;
using vox::V3;
using Cell = std::array<int, 3>;
constexpr float soundSpeed = 343.f; // One metre per cell.

// A short dry pick strike. Seeded fracture noise excites several modes of the head.
Mono strike(uint32_t seed) {
    auto s = knock(341, .19f, seed);
    Noise n(seed + 1709);
    for (int i = 0; i < int(s.size()); ++i) {
        float t = i / float(SR);
        s[i] += .65f * n.next() * std::min(1.f, 4000 * t) * std::exp(-78 * t);
    }
    return s;
}

Grid chamber(int x, int y, int z, int material, bool open = false) {
    Grid g(x + 2, y + 2, z + 2);
    for (int k = 0; k < g.nz; k++)
        for (int j = 0; j < g.ny; j++)
            for (int i = 0; i < g.nx; i++)
                if (!i || i == x + 1 || (!open && (!j || j == y + 1 || !k || k == z + 1)))
                    g.set(i, j, k, material);
    return g;
}

V3 offset(V3 x, V3 d, float t) {
    for (int k = 0; k < 3; k++)
        x[k] += d[k] * t;
    return x;
}
float length(V3 x) {
    return std::sqrt(x[0] * x[0] + x[1] * x[1] + x[2] * x[2]);
}
using Plane = std::pair<int, int>; // Axis and grid coordinate.
struct Hit {
    Plane plane;
    float t;
};

// Traverse every crossed voxel up to the target. Exiting the grid means open sky.
Hit cast(const Grid &g, V3 x, V3 d, float limit) {
    Cell v = {}, step = {};
    V3 next = {}, stride = {};
    for (int k = 0; k < 3; k++) {
        v[k] = int(std::floor(x[k]));
        step[k] = d[k] > 0 ? 1 : -1;
        stride[k] = d[k] == 0 ? 1.e20f : 1.f / std::abs(d[k]);
        next[k] = d[k] == 0 ? 1.e20f : (v[k] + (d[k] > 0) - x[k]) / d[k];
    }
    while (true) {
        int a = int(std::min_element(next.begin(), next.end()) - next.begin());
        float t = next[a];
        if (t >= limit)
            break;
        v[a] += step[a];
        if (!g.inside(v[0], v[1], v[2]))
            break;
        if (g.get(v[0], v[1], v[2]))
            return {{a, v[a] + (step[a] < 0)}, t};
        next[a] += stride[a];
    }
    return {{-1, 0}, limit};
}

struct Tap {
    float seconds, gain, pan;
};
std::vector<Tap> trace(const Grid &g, V3 ear, V3 source, int order) {
    std::set<Plane> planes;
    for (int z = 0; z < g.nz; z++)
        for (int y = 0; y < g.ny; y++)
            for (int x = 0; x < g.nx; x++) {
                if (g.get(x, y, z))
                    continue;
                for (int a = 0; a < 3; a++)
                    for (int sign : {-1, 1}) {
                        Cell q{x, y, z};
                        q[a] += sign;
                        if (g.get(q[0], q[1], q[2]))
                            planes.emplace(a, q[a] + (sign < 0));
                    }
            }
    // Image sources aim rays at candidate planes. Only actual hits on the requested
    // faces count, including a final unobstructed segment to the source. An intervening
    // pillar or a hole in a wall can reject an otherwise plausible image source.
    float direct = length(offset(ear, source, -1));
    std::vector<Tap> taps;
    auto path = [&](std::initializer_list<Plane> route) {
        V3 image = source;
        for (auto it = route.end(); it != route.begin();) {
            auto [axis, wall] = *--it;
            image[axis] = 2 * wall - image[axis];
        }
        V3 d = offset(image, ear, -1), origin = ear;
        float range = length(d), left = range;
        if (range <= direct)
            return;
        for (float &v : d)
            v /= range;
        float pan = d[0];
        for (Plane p : route) {
            Hit h = cast(g, origin, d, left);
            if (h.plane != p || h.t <= 0.0001f)
                return;
            origin = offset(origin, d, h.t);
            d[p.first] *= -1;
            origin = offset(origin, d, .0001f);
            left -= h.t + .0001f;
        }
        if (left <= 0 || cast(g, origin, d, left).plane.first != -1)
            return;
        require(length(offset(offset(origin, d, left), source, -1)) < .001f, "reflection missed its source");
        // Compact attenuation curve keeps distant returns audible in the listening test.
        float gain = (route.size() == 1 ? .64f : .32f) / (1 + .018f * range);
        taps.push_back({(range - direct) / soundSpeed, gain, pan});
    };
    for (auto p : planes) {
        path({p});
        if (order == 2)
            for (auto q : planes)
                if (q != p)
                    path({p, q});
    }
    std::sort(taps.begin(), taps.end(), [](Tap a, Tap b) { return a.seconds < b.seconds; });
    return taps;
}

void specular(Lab &lab) {
    bool outside = lab.id == 640;
    auto g = outside ? chamber(155, 20, 18, vox::Rock, true) : chamber(27, 13, 30, vox::Rock);
    if (!outside)
        for (int y = 1; y <= 13; y++)
            for (int z = 12; z <= 19; z++)
                for (int x = 21; x <= 23; x++)
                    g.set(x, y, z, vox::Rock);
    V3 ear = outside ? V3{49, 5.3f, 8.3f} : V3{14.2f, 6.1f, 13.5f};
    V3 source = offset(ear, {.27f, .34f, 1.61f}, 1);
    auto taps = trace(g, ear, source, 2);
    require(outside ? taps.size() == 4 && taps[0].seconds > .26f && taps[0].pan < 0 && taps[1].pan > 0
                    : taps.size() > 6 && taps[0].seconds > .02f && taps.back().seconds < .3f,
            "missing traced paths");
    auto s = strike(lab.seed);
    for (float t : {.24f, 1.15f, 2.67f}) {
        for (auto &out : lab.audio)
            add(out, s, t);
        for (auto tap : taps)
            add(lab.audio[1], s, t + tap.seconds, tap.gain, tap.pan);
    }
    lab.stat("Returns per strike", "count", 0, taps.size());
    lab.stat("First return", "ms", 0, 1000 * taps[0].seconds);
}

void lateral(Lab &lab) {
    auto g = chamber(24, 7, 22, vox::Brick, true);
    auto s = strike(lab.seed);
    int lateralCount = 0;
    for (float t : {.31f, 1.05f, 2.15f, 2.89f}) {
        V3 ear{t < 2 ? 7.f : 19.f, 3.2f, 12.2f};
        auto rays = trace(g, ear, offset(ear, {0, 0, 1.4f}, 1), 1);
        require(rays.size() == 2 && ((t < 2 && rays[0].pan < -.9f) || (t > 2 && rays[0].pan > .9f)),
                "unexpected wall direction");
        auto first = rays.front();
        for (int j : {0, 1}) {
            add(lab.audio[j], s, t);
            add(lab.audio[j], s, t + first.seconds, first.gain, j ? first.pan : 0);
        }
        if (std::abs(first.pan) > .9f)
            ++lateralCount;
    }
    require(lab.audio[0].l == lab.audio[0].r && lab.audio[1].l != lab.audio[1].r, "centered returns");
    lab.stat("Lateral returns", "count", 0, lateralCount);
    lab.match = true;
}

// Count only listener-connected air. Each boundary contributes one square metre
// and its material-specific absorbed area in two frequency bands.
struct Room {
    int volume = 0, area = 0;
    double low = 0, high = 0;
    float meanPath() const { return 4.f * volume / area; }
    float decay(double absorbed) const { return float(.161 * volume / absorbed); }
};
Room measureRoom(const Grid &g) {
    std::vector<uint8_t> seen = g.cells;
    std::vector<Cell> queue{{1, 1, 1}};
    seen[g.index(1, 1, 1)] = 1;
    Room r;
    for (size_t i = 0; i < queue.size(); i++) {
        ++r.volume;
        for (int a = 0; a < 3; a++)
            for (int sign : {-1, 1}) {
                Cell p = queue[i];
                p[a] += sign;
                require(g.inside(p[0], p[1], p[2]), "open chamber");
                int j = g.index(p[0], p[1], p[2]);
                int m = g.cells[j];
                if (m) {
                    ++r.area;
                    // Authored energy absorption fractions for this fixture, not lab data.
                    r.low += m == vox::Snow ? .34 : .20;
                    r.high += m == vox::Snow ? .91 : .24;
                } else if (!seen[j]) {
                    seen[j] = 1;
                    queue.push_back(p);
                }
            }
    }
    return r;
}

// Eight independent delay lengths approximate diffuse travel in an enclosure.
// The Householder feedback transform preserves energy before damping. Each
// circuit through a delay takes dt seconds and loses 60*dt/T60 dB.
using Band = std::array<float, 8>;
struct Tail {
    struct Line {
        Mono ring;
        int cursor = 0;
        float bass = 0, low = 0, high = 0;
    };
    std::array<Line, 8> lanes;
    Tail(float path, float bassT, float trebleT) {
        constexpr Band spread{.61f, .74f, .89f, .94f, 1.06f, 1.12f, 1.24f, 1.40f};
        for (size_t i = 0; i < lanes.size(); i++) {
            int n = int(std::round(SR * path * spread[i] / soundSpeed)) | 1;
            // Odd prime lengths avoid echoes lining up at common multiples.
            for (int d = 3; d * d <= n; d += 2)
                if (n % d == 0) {
                    n += 2;
                    d = 1;
                }
            auto &l = lanes[i];
            l.ring.resize(n);
            l.low = std::pow(.001f, n / (SR * bassT));
            l.high = std::pow(.001f, n / (SR * trebleT));
        }
    }
    explicit Tail(Room r) : Tail(r.meanPath(), r.decay(r.low), r.decay(r.high)) {}
    Band read() {
        Band y;
        for (int i = 0; i < 8; i++) {
            auto &l = lanes[i];
            float z = l.ring[l.cursor];
            l.bass += .18f * (z - l.bass);
            y[i] = l.low * l.bass + l.high * (z - l.bass);
        }
        return y;
    }
    void push(const Band &y, float excitation) {
        float sum = 0;
        for (float v : y)
            sum += v;
        for (int i = 0; i < 8; i++) {
            auto &l = lanes[i];
            float injection = (i & 1 ? -.35355339f : .35355339f) * excitation;
            l.ring[l.cursor] = y[i] - .25f * sum + injection;
            if (++l.cursor == int(l.ring.size()))
                l.cursor = 0;
        }
    }
};

void diffuse(Stereo &dst, const Mono &s, float time, Tail near, Tail *far = nullptr, float coupling = 0) {
    float stay = std::sqrt(1 - coupling * coupling);
    int start = std::lround(time * SR);
    add(dst, s, time);
    for (int n = 0; n < N - start; n++) {
        auto a = near.read();
        if (far) {
            // Power-preserving exchange through the room connection. The second
            // room has its own delays, so its return cannot arrive instantly.
            auto b = far->read();
            for (int i = 0; i < 8; i++) {
                float x = a[i];
                a[i] = stay * x + coupling * b[i];
                b[i] = stay * b[i] - coupling * x;
            }
            far->push(b, 0);
        }
        near.push(a, n < int(s.size()) ? s[n] : 0);
        dst.l[start + n] += .46f * (a[0] + a[2] - a[5] - a[7]);
        dst.r[start + n] += .46f * (a[4] + a[6] - a[1] - a[3]);
    }
}

double energy(const Stereo &x, float start, float end) {
    double power = 0;
    for (int i = std::lround(start * SR); i < std::lround(end * SR); i++)
        power += x.l[i] * x.l[i] + x.r[i] * x.r[i];
    return power;
}

void rooms(Lab &lab) {
    auto s = strike(lab.seed);
    auto small = measureRoom(chamber(4, 3, 5, vox::Rock));
    auto bigGrid = chamber(18, 10, 12, vox::Rock);
    // A ledge excludes a corner of the cave from the volume estimate.
    for (int x = 1; x <= 6; x++)
        for (int z = 1; z <= 4; z++)
            for (int y = 8; y <= 10; y++)
                bigGrid.set(x, y, z, vox::Rock);
    auto cave = measureRoom(bigGrid);
    require(cave.volume == 2088 && small.volume == 60 && cave.area == 1032 && small.area == 94, "room scan");
    if (lab.id == 635) {
        for (int j : {0, 1}) {
            diffuse(lab.audio[j], s, .24f, Tail(small.meanPath(), .9f, .8f));
            diffuse(lab.audio[j], s, 1.92f, Tail(j ? cave.meanPath() : small.meanPath(), .9f, .8f));
        }
        lab.stat("Second room volume", "m3", small.volume, cave.volume);
        lab.stat("Mean free path", "m", small.meanPath(), cave.meanPath());
    } else if (lab.id == 636) {
        Room rock = measureRoom(chamber(12, 8, 10, vox::Rock));
        Room snow = measureRoom(chamber(12, 8, 10, vox::Snow));
        for (float t : {.27f, 1.17f, 2.35f}) {
            diffuse(lab.audio[0], s, t, Tail(rock));
            diffuse(lab.audio[1], s, t, Tail(snow));
        }
        require(energy(lab.audio[1], .52f, 1) < .2 * energy(lab.audio[0], .52f, 1),
                "lining did not damp tail");
        lab.stat("Treble absorption", "%", 100 * rock.high / rock.area, 100 * snow.high / snow.area);
        lab.stat("Treble decay", "ms", 1000 * rock.decay(rock.high), 1000 * snow.decay(snow.high));
    } else if (lab.id == 638) {
        for (auto &a : lab.audio)
            diffuse(a, s, .24f, Tail(small));
        diffuse(lab.audio[0], s, 1.92f,
                Tail(cave.meanPath(), small.decay(small.low), small.decay(small.high)));
        diffuse(lab.audio[1], s, 1.92f, Tail(cave));
        require(energy(lab.audio[1], 2.6f, 3.8f) > 100 * energy(lab.audio[0], 2.6f, 3.8f),
                "cave tail missing");
        lab.stat("Bass decay", "ms", 1000 * small.decay(small.low), 1000 * cave.decay(cave.low));
        lab.stat("Treble decay", "ms", 1000 * small.decay(small.high), 1000 * cave.decay(cave.high));
    } else {
        float doorway = 3 * 3; // square metres viewed from the small room
        Room hall = measureRoom(chamber(30, 20, 18, vox::Rock));
        for (int j : {0, 1}) {
            Tail far(hall);
            diffuse(lab.audio[j], s, .5f, Tail(small), &far, j ? std::sqrt(doorway / small.area) : 0);
        }
        double tail[2] = {};
        for (int j : {0, 1})
            tail[j] = 1.e6 * energy(lab.audio[j], 1, 4) / energy(lab.audio[j], 0, 4);
        require(tail[1] > 100 * tail[0], "missing adjacent chamber");
        lab.stat("Open area", "m2", 0, doorway);
        lab.stat("Late energy", "ppm", tail[0], tail[1]);
    }
    if (lab.id == 635 || lab.id == 638) {
        require(std::equal(lab.audio[0].l.begin(), lab.audio[0].l.begin() + SR, lab.audio[1].l.begin()),
                "entrance room changed");
    }
}

void absorption(Lab &lab) {
    auto s = strike(lab.seed);
    float lastRange = 500.f;
    for (float d : {5.f, 150.f, lastRange}) {
        // Three bands with authored dB/m slopes. Only spectral loss varies here.
        auto loss = [&](float perMetre) { return std::pow(10.f, -d * perMetre * .05f); };
        float a = loss(.001f), b = loss(.024f), c = loss(.09f);
        float lo = 0, mid = 0;
        double input = 0, output = 0;
        Mono y(s.size());
        for (size_t i = 0; i < s.size(); i++) {
            lo += .083f * (s[i] - lo);
            mid += .47f * (s[i] - mid);
            y[i] = a * lo + b * (mid - lo) + c * (s[i] - mid);
            input += s[i] * s[i];
            output += y[i] * y[i];
        }
        float t = d < 10 ? .29f : d < 200 ? 1.55f : 2.81f;
        add(lab.audio[0], s, t);
        add(lab.audio[1], y, t, float(std::sqrt(input / output)));
        require(input > output && output > 0, "invalid air attenuation");
    }
    // Fraction of power in the upper half of the spectrum, using a two-tap
    // complementary split. Its squared high-pass response reaches 0.5 at 12 kHz.
    auto highShare = [](const Mono &channel) {
        double total = 0, upper = 0;
        for (int i = 3 * SR - SR / 4; i < N; ++i) {
            double hp = .5 * (channel[i] - channel[i - 1]);
            upper += hp * hp;
            total += channel[i] * channel[i];
        }
        return 100 * upper / total;
    };
    double a = highShare(lab.audio[0].l), b = highShare(lab.audio[1].l);
    require(a > 5 * b, "lost air attenuation");
    lab.stat("Treble energy", "%", a, b);
    lab.stat("Treble band loss", "dB", 0, lastRange * .09f);
    lab.match = true;
}

} // namespace

void echoes(Lab &lab) {
    switch (lab.id) {
    case 634:
    case 640:
        specular(lab);
        break;
    case 637:
        lateral(lab);
        break;
    case 635:
    case 636:
    case 638:
    case 639:
        rooms(lab);
        break;
    case 641:
        absorption(lab);
        break;
    default:
        throw std::invalid_argument("Unknown reflection demo");
    }
}
} // namespace acoustics
