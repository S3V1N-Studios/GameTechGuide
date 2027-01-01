#include "audio.h"

namespace acoustics {
namespace {
float smooth(float a, float b, float x) {
    float u = std::clamp((x - a) / (b - a), 0.f, 1.f);
    return u * u * (3 - 2 * u);
}

// A two-pole band-pass normalized to keep the noise power similar across bands.
struct Band {
    float b, a1, a2, z1 = 0, z2 = 0;
    Band(float hz, float q) {
        float w = tau * hz / SR, s = std::sin(w) / (2 * q);
        b = std::sqrt(s / (1 + s));
        a1 = 2 * std::cos(w) / (1 + s);
        a2 = (s - 1) / (1 + s);
    }
    float run(float x) {
        float y = b * x + z1;
        z1 = a1 * y + z2;
        z2 = a2 * y - b * x;
        return y;
    }
};

struct Air {
    Band low{108, .92f}, rush{548, 1.42f}, foliage{3550, 1.2f}, flutter{7, .75f};
    Noise noise;
    explicit Air(uint32_t seed) : noise(seed) {}
    float run(float exposure, float leaves) {
        float x = noise.next();
        float drift = std::clamp(1 + .44f * flutter.run(noise.next()), .25f, 1.9f);
        return exposure *
               (.092f * low.run(x) + .036f * rush.run(x) + .022f * leaves * drift * foliage.run(x));
    }
};

enum Habitat { Woods, Ridge, Marsh };
// Sample a local patch of surface cells at each listener position. Interpolate
// the habitat weights between cells so the crossing has no mixer steps.
struct Terrain {
    using Weights = std::array<float, 3>;
    std::array<Weights, 48> weight{};
    Terrain(uint32_t seed) {
        Noise rng(seed);
        Habitat surface[54][7];
        for (int z = 0; z < 7; ++z) {
            float treeLine = 19 + 2 * rng.next(), shore = 35 + 2 * rng.next();
            for (int x = 0; x < 54; ++x)
                surface[x][z] = x < treeLine ? Woods : x < shore ? Ridge : Marsh;
        }
        for (int x = 0; x < 48; ++x)
            for (int dz = 0; dz < 7; ++dz)
                for (int dx = 0; dx < 7; ++dx)
                    weight[x][surface[x + dx][dz]] += 1.f / 49;
    }
    Weights at(float x) const {
        x = std::clamp(x, 0.f, 47.f);
        int i = std::min(46, int(x));
        Weights result{};
        for (int j = 0; j < 3; ++j)
            result[j] = weight[i][j] + (x - i) * (weight[i + 1][j] - weight[i][j]);
        return result;
    }
};

enum Species { Finch, Frog, Cricket };
// One short, non-looping call. The bird sweeps through several registers,
// the frog has a pulsed throat resonance, and the insect stridulates in bursts.
Mono call(Species kind, uint32_t seed) {
    Noise n(seed * 0x9e3779b9u);
    float pitch = 1 + .125f * n.next(), rate = 1 + .14f * n.next();
    float length = (kind == Finch ? .33f : kind == Frog ? .46f : .39f) / rate;
    Mono m(int(SR * length));
    Band throat(740 * pitch, 3.2f), grit(5300, 4);
    float phase = 0;
    for (int i = 0; i < (int)m.size(); ++i) {
        float t = rate * i / SR, env = 0, v = 0;
        if (kind == Finch) {
            float w = (t < .17f ? t : t - .17f) / .15f;
            env = smooth(0, .08f, w) * (1 - smooth(.48f, 1, w));
            float f = 1990 + (t < .17f ? 1050 * w : 660 - 780 * w) + 135 * std::sin(tau * 18 * t);
            phase += tau * pitch * f / SR;
            v = .67f * std::sin(phase) + .10f * std::sin(2 * phase) + .045f * grit.run(n.next());
        } else if (kind == Frog) {
            float pulse = .5f + .5f * std::cos(tau * (21 * t + 9 * t * t));
            env = smooth(0, .055f, t) * (1 - smooth(.21f, .46f, t)) * (.15f + .85f * pulse);
            phase += tau * pitch * (173 + 86 * t + 5 * n.next()) / SR;
            v = .6f * std::sin(phase) + .32f * std::sin(3 * phase) +
                .17f * throat.run(n.next() + .6f * std::sin(4 * phase));
        } else {
            float w = std::fmod(t, .079f);
            env = smooth(0, .01f, w) * (1 - smooth(.022f, .058f, w));
            phase += tau * pitch * (4560 + 240 * std::sin(tau * 78 * t)) / SR;
            v = .47f * std::sin(phase) + .22f * grit.run(n.next());
        }
        m[i] = v * env * (1 - smooth(length - .03f, length, float(i) / SR));
    }
    return m;
}

void animal(Stereo &out, Species kind, uint32_t seed, float start, float gain, float pan) {
    auto m = call(kind, seed);
    add(out, m, start, gain, pan);
    add(out, m, start + .031f, gain * .22f, -pan * .5f);
    add(out, m, start + .076f, gain * .13f, pan * .7f);
}

enum RainSurface { Plain, Leaf, Tin, Water };
// The same impulse drives each surface. Plate modes ring out for longer,
// leaves scatter it, and a trapped bubble chirps as it rises.
Mono drop(RainSurface target, uint32_t seed) {
    Noise n(seed * 0x9e3779b9u);
    float pitch = 1 + .25f * n.next(), phase = 0;
    Mono m(int(SR * (target == Tin ? .115f : .054f)));
    float last = 0;
    for (int i = 0; i < (int)m.size(); ++i) {
        float t = float(i) / SR, x = n.next(), f = tau * pitch * t;
        float impact = .88f * (x - last) * std::exp(-1250 * t);
        last = x;
        if (target == Tin) {
            impact += .31f * std::exp(-51 * t) * std::sin(581 * f) +
                      .36f * std::exp(-73 * t) * std::sin(1223 * f) +
                      .20f * std::exp(-96 * t) * std::sin(3159 * f);
        } else if (target == Leaf) {
            impact += std::exp(-225 * t) * (.78f * x + .49f * std::sin(257 * f)) +
                      .36f * x * std::exp(-400 * std::abs(t - .009f));
        } else if (target == Water) {
            phase += tau * pitch * (774 + 21100 * t) / SR;
            impact += .89f * std::sin(phase) * std::exp(-136 * t);
        } else {
            impact += .5f * x * std::exp(-415 * t);
        }
        m[i] = impact * std::min(1.f, (m.size() - i) / 70.f);
    }
    return m;
}

void biomes(Lab &lab) {
    Terrain ground(lab.seed);
    // Generate the same source layers once, then sample them along two routes.
    Stereo beds[3];
    for (int ch = 0; ch < 2; ++ch) {
        Air trees(lab.seed + 71u * ch), mountain(lab.seed + 37u + ch);
        Band water(1400, .7f), bank(253, 1.5f), howl(370 + ch * 15, 12);
        Noise n(lab.seed + 211u + ch);
        for (int i = 0; i < N; ++i) {
            float t = float(i) / SR, x = n.next();
            float breeze = .58f + .21f * std::sin(tau * (.54f * t + .11f * ch));
            (ch ? beds[Woods].r : beds[Woods].l)[i] = trees.run(.54f * breeze, 3);
            (ch ? beds[Ridge].r : beds[Ridge].l)[i] =
                mountain.run(.74f + breeze * .55f, .1f) + .054f * breeze * howl.run(x);
            (ch ? beds[Marsh].r : beds[Marsh].l)[i] = .031f * water.run(x) + .032f * bank.run(x);
        }
    }
    for (int k = 0; k < 5; ++k) {
        animal(beds[Woods], Finch, lab.seed + 7 * k, .21f + .78f * k, .116f, k % 2 ? .47f : -.62f);
        animal(beds[Marsh], Frog, lab.seed + 41 * k, .36f + .76f * k, .186f, k % 2 ? -.31f : .75f);
    }
    Noise water(lab.seed + 33);
    for (int k = 0; k < 48; ++k) {
        float start = k / 12.f + .03f * water.next();
        add(beds[Marsh], drop(Water, lab.seed + k * 927), start, .086f, water.next());
    }
    int count[2] = {};
    for (int s : {0, 1}) {
        int prior = -1;
        for (int i = 0; i < N; ++i) {
            auto w = ground.at(s ? 47.f * i / (N - 1) : 0);
            int active = int(std::max_element(w.begin(), w.end()) - w.begin());
            if (active != prior) {
                ++count[s];
                prior = active;
            }
            for (int b = 0; b < 3; ++b) {
                lab.audio[s].l[i] += w[b] * beds[b].l[i];
                lab.audio[s].r[i] += w[b] * beds[b].r[i];
            }
        }
    }
    require(count[0] == 1 && count[1] == 3, "Biome crossing lost");
    lab.stat("Dominant habitats", "count", count[0], count[1]);
}

void weather(Lab &lab) {
    auto rain = [](float t) { return smooth(.48f, 1.75f, t) * (1 - smooth(2.6f, 3.92f, t)); };
    for (int ch = 0; ch < 2; ++ch) {
        Air trees(lab.seed + 89 * ch);
        Noise n(lab.seed + 53 + ch);
        Band sheets(2340, .58f), rumble(89, .85f), thunder(181, 1.4f);
        for (int i = 0; i < N; ++i) {
            float t = float(i) / SR, wet = rain(t);
            float breeze = trees.run(.38f + .10f * std::sin(4 * t), 1.94f);
            float strike = t - 2.12f - .015f * ch;
            float roll = strike < 0 ? 0
                                    : smooth(0, .026f, strike) * std::exp(-2.4f * strike) *
                                          (.35f + .65f * std::abs(std::sin(13 * strike)));
            float shower = .052f * wet * sheets.run(n.next());
            float bass = rumble.run(n.next()), snap = thunder.run(n.next());
            float crack = roll * (.24f * bass + .107f * snap);
            (ch ? lab.audio[0].r : lab.audio[0].l)[i] = breeze;
            (ch ? lab.audio[1].r : lab.audio[1].l)[i] = breeze * (1 + 1.45f * wet) + shower + crack;
        }
    }
    Noise hits(lab.seed + 98);
    int active = 0;
    for (int k = 0; k < 450; ++k) {
        float t = (k + .5f + .47f * hits.next()) * (4.f / 450);
        if ((1 + hits.next()) * .5f >= rain(t))
            continue;
        float pan = hits.next(), gain = .079f + .042f * hits.next();
        add(lab.audio[1], drop(Leaf, lab.seed + 5129u * k), t, gain, pan);
        ++active;
    }
    require(active > 75 && active < 430, "Squall missing rain variation");
    lab.stat("Leaf impacts", "count", 0, active);
}

void rainfall(Lab &lab) {
    Noise hits(lab.seed + 17u);
    // Distant rain has the same spectrum on both sides. Close individual
    // impacts move into focus as the listener walks past each surface.
    for (int ch = 0; ch < 2; ++ch) {
        Noise rng(lab.seed + 19 + ch);
        Band drizzle(3450, .78f), far(884, 1.11f);
        for (int i = 0; i < N; ++i) {
            float x = rng.next(), bed = .012f * drizzle.run(x) + .01f * far.run(x);
            for (auto &track : lab.audio)
                (ch ? track.r : track.l)[i] = bed;
        }
    }
    std::array<int, 3> perPatch{};
    for (int k = 0; k < 360; ++k) {
        int patch = k % 3;
        float t = (k + .5f + .48f * hits.next()) / 90.f;
        float pan = std::clamp((patch - 1) * .76f + .18f * hits.next(), -1.f, 1.f);
        float dist = patch - (t * .75f - .5f);
        float gain = (.126f + .09f * hits.next()) / (1.f + 8 * dist * dist);
        auto material = std::array<RainSurface, 3>{Leaf, Tin, Water}[patch];
        for (int s : {0, 1})
            add(lab.audio[s], drop(s ? material : Plain, lab.seed + 16381u * k), t, gain, pan);
        ++perPatch[patch];
    }
    require(perPatch[0] == 120 && perPatch[1] == 120 && perPatch[2] == 120, "Unbalanced rain");
    lab.match = true;
    lab.stat("Surface responses", "count", 1, perPatch.size());
    int total = perPatch[0] + perPatch[1] + perPatch[2];
    lab.stat("Drop impacts", "count", total, total);
}

// Wind crosses the two courses of the wall only where both voxel faces
// are open. A narrowing increases local speed at the lip of the opening.
void wind(Lab &lab) {
    bool blocked[2][3]{};
    int vent[3] = {};
    for (int step = 0; step < 3; ++step) {
        if (step == 1)
            blocked[0][0] = blocked[1][2] = true;
        if (step == 2)
            blocked[1][1] = true;
        for (int y = 0; y < 3; ++y)
            vent[step] += !blocked[0][y] && !blocked[1][y];
    }
    require(vent[0] == 3 && vent[1] == 1 && vent[2] == 0, "Wall edit did not change exposed area");
    Air left(lab.seed + 97), right(lab.seed + 438);
    Band buffeting(114, 2);
    Noise gust(lab.seed + 749);
    float area = 1, carrier = 0, low[2] = {};
    int whistling = 0;
    for (int i = 0; i < N; ++i) {
        float t = float(i) / SR;
        area += .0018f * (vent[(3 * i) / N] / 3.f - area);
        float speed = 10.6f + 2.9f * std::sin(tau * .72f * t) + 1.15f * std::sin(tau * 2.22f * t);
        float noise = buffeting.run(gust.next());
        float constriction = 4 * area * (1 - area);
        float jet = speed * (1 + 1.25f * (1 - area));
        // Approximate edge tone with Strouhal number 0.2 and a 9 mm lip.
        float hz = .2f * jet / .009f;
        carrier += tau * hz / SR;
        if (carrier > tau)
            carrier -= tau;
        float whistle = constriction * jet *
                        (.0048f * std::sin(carrier) + .0015f * std::sin(carrier * 2) + .0017f * noise);
        if (constriction > .5f)
            ++whistling;
        for (int ch = 0; ch < 2; ++ch) {
            float base = (ch ? right : left).run(speed * .074f, 1.24f);
            low[ch] += .021f * (base - low[ch]);
            (ch ? lab.audio[0].r : lab.audio[0].l)[i] = base;
            (ch ? lab.audio[1].r : lab.audio[1].l)[i] =
                area * base + (1 - area) * .37f * low[ch] + (ch ? .89f : .68f) * whistle;
        }
    }
    require(whistling > SR && whistling < 2 * SR, "Wind constriction failed");
    lab.stat("Strong edge tone", "ms", 0, 1000. * whistling / SR);
}

Mono crunch(uint32_t seed) {
    Noise rng(seed);
    Band foot(110, 1), grit(2750, .85f);
    Mono out(SR / 3);
    for (int i = 0; i < (int)out.size(); ++i) {
        float t = float(i) / SR, x = rng.next();
        float body = .4f * foot.run(x) * std::exp(-26 * t);
        float scratch =
            .18f * grit.run(x) * std::exp(-13 * t) * (.55f + .45f * std::sin(tau * (32 * t + 119 * t * t)));
        out[i] = smooth(0, .005f, t) * (1 - smooth(.2f, .33f, t)) * (body + scratch);
    }
    return out;
}

void wildlife(Lab &lab) {
    Terrain site(lab.seed);
    struct Nest {
        Species kind;
        float x, pan, period, first;
    };
    const Nest nests[] = {{Finch, 4, -.62f, .85f, .08f},
                          {Finch, 9, .43f, 1.16f, .55f},
                          {Cricket, 43, -.32f, .47f, .51f},
                          {Frog, 45, .69f, .64f, .31f}};
    int bird[2] = {}, dusk[2] = {};
    for (int s : {0, 1}) {
        Stereo &out = lab.audio[s];
        Air left(lab.seed + 917), right(lab.seed + 23);
        for (int i = 0; i < N; ++i) {
            out.l[i] = left.run(.22f, 2);
            out.r[i] = right.run(.22f, 2);
        }
        add(out, crunch(lab.seed + 41), 1.4f, .67f, 0);
        for (auto nest : nests) {
            auto habitat = site.at(nest.x);
            float weight = habitat[nest.kind == Finch ? Woods : Marsh];
            bool scared = s && std::abs(nest.x - 6) < 7;
            for (float t = nest.first; t < 3.73f; t += nest.period) {
                bool night = s && t >= 2.65f;
                if (nest.kind == Finch) {
                    if (night || (scared && t >= 1.4f))
                        continue;
                    ++bird[s];
                } else {
                    if (!night)
                        continue;
                    ++dusk[s];
                }
                float gain = nest.kind == Finch ? .14f : nest.kind == Frog ? .175f : .099f;
                animal(out, nest.kind, lab.seed + int(t * SR), t, weight * gain, nest.pan);
            }
        }
    }
    require(bird[0] > bird[1] && bird[1] > 0 && dusk[0] == 0 && dusk[1] > 0,
            "Wildlife clock or alarm failed");
    lab.stat("Bird calls", "count", bird[0], bird[1]);
    lab.stat("Dusk calls", "count", dusk[0], dusk[1]);
}

void underwater(Lab &lab) {
    Stereo &surface = lab.audio[0], &dive = lab.audio[1];
    for (int ch = 0; ch < 2; ++ch) {
        Noise n(lab.seed + 531 * ch);
        Band water(1700, .7f), shore(410, .83f);
        for (int i = 0; i < N; ++i) {
            float t = float(i) / SR, x = n.next();
            float lap = .59f + .29f * std::sin(tau * (1.21f * t - .08f * ch));
            float splash = 0;
            for (float onset : {.9f, 2.92f}) {
                float age = t - onset;
                if (age > 0)
                    splash += smooth(0, .024f, age) * 2.25f * std::exp(-6 * age);
            }
            (ch ? surface.r : surface.l)[i] = (lap + splash) * (.038f * water.run(x) + .047f * shore.run(x));
        }
    }
    for (float t : {.24f, 1.33f, 2.29f, 3.43f})
        animal(surface, Finch, lab.seed + 153, t, .168f, -.45f);
    double high[2] = {};
    for (int ch = 0; ch < 2; ++ch) {
        Noise n(lab.seed + 283 + ch);
        Band current(89, .93f), breath(219, 2.1f);
        float p = 0, q = 0, filtered = 0;
        auto &src = ch ? surface.r : surface.l;
        auto &dst = ch ? dive.r : dive.l;
        for (int i = 0; i < N; ++i) {
            float t = float(i) / SR, depth = smooth(.95f, 1.14f, t) * (1 - smooth(2.93f, 3.11f, t));
            p += .055f * (src[i] - p);
            q += .055f * (p - q);
            float transmitted = src[i] + depth * (.7f * q - src[i]);
            filtered += .055f * (transmitted - filtered);
            if (t > 1.15f && t < 2.9f) {
                high[0] += std::pow(src[i] - p, 2);
                high[1] += std::pow(transmitted - filtered, 2);
            }
            float x = n.next(), flow = .057f * current.run(x) + .018f * breath.run(x);
            dst[i] = transmitted + depth * flow * (.76f + .26f * std::sin(5 * t));
        }
    }
    // Rising bubble trails have their own submerged source.
    Noise n(lab.seed + 29);
    for (int k = 0; k < 92; ++k) {
        float t = k < 61 ? 1.01f + .78f * (1 + n.next()) * .5f : 2.57f + .38f * (1 + n.next()) * .5f;
        float pan = n.next() * .77f, gain = .092f + .075f * n.next();
        add(dive, drop(Water, lab.seed + 2399 * k), t, gain, pan);
    }
    require(high[0] > high[1] && high[1] > 0, "Air-to-water filtering lost");
    require(std::equal(surface.l.begin(), surface.l.begin() + SR / 2, dive.l.begin()) &&
                std::equal(surface.r.end() - SR / 2, surface.r.end(), dive.r.end() - SR / 2),
            "Surface mix changed");
    lab.stat("High band passed", "%", 100, 100 * std::sqrt(high[1] / high[0]));
}
} // namespace

void nature(Lab &lab) {
    switch (lab.id) {
    case 666:
        biomes(lab);
        break;
    case 667:
        weather(lab);
        break;
    case 668:
        rainfall(lab);
        break;
    case 669:
        wind(lab);
        break;
    case 670:
        wildlife(lab);
        break;
    case 671:
        underwater(lab);
        break;
    default:
        throw std::runtime_error("Unknown nature case");
    }
    for (auto &track : lab.audio) {
        for (int i = 0; i < SR / 32; ++i) {
            float gain = smooth(0, SR / 32, i);
            for (auto *channel : {&track.l, &track.r}) {
                (*channel)[i] *= gain;
                (*channel)[N - 1 - i] *= gain;
            }
        }
    }
}
} // namespace acoustics
