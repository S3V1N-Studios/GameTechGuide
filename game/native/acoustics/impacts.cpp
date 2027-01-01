#include "audio.h"
#include <queue>
#include <set>

namespace acoustics {
namespace {
// Inharmonic modes of a reference block. Frequencies and amplitude time
// constants are sound-design parameters, not measured material constants.
enum Material { Wood, Rock, Steel, Glass };
struct Voice {
    float hardness, decay;
    std::array<float, 6> modes;
};
constexpr Voice bank[] = {{.34f, .046f, {173, 406, 724, 1227, 2016, 2590}},
                          {.70f, .025f, {124, 359, 832, 1790, 3107, 4730}},
                          {.94f, .148f, {548, 913, 1526, 2210, 3714, 6280}},
                          {1.f, .113f, {888, 1437, 2076, 3422, 5314, 7757}}};
int sample(float t) { return int(std::lround(t * SR)); }
// Complex rotation keeps the damped mode stable down to low frequencies.
void ring(Mono &out, float freq, float decay, float strength, float delay = 0) {
    if (freq >= .45f * SR)
        return;
    float radius = std::exp(-1.f / (decay * SR));
    float c = radius * std::cos(tau * freq / SR), s = radius * std::sin(tau * freq / SR);
    float x = strength, y = 0;
    int start = sample(delay);
    int end = std::min(int(out.size()), start + sample(6 * decay));
    for (int i = start; i < end; ++i) {
        float rise = std::min(1.f, (i - start) / 12.f), fall = std::min(1.f, (end - i) / 96.f);
        out[i] += rise * fall * y;
        float prev = x;
        x = c * x - s * y;
        y = s * prev + c * y;
    }
}

void grit(Mono &out, Noise &noise, float hard, float amp, float decay, float delay = 0) {
    int start = sample(delay), end = std::min(int(out.size()), start + sample(7 * decay));
    float low = 0, env = amp, mult = std::exp(-1.f / (decay * SR));
    for (int i = start; i < end; ++i) {
        low += (.072f + .71f * hard * hard) * (noise.next() - low);
        out[i] += low * env * std::min(1.f, (i - start) / 22.f) * std::min(1.f, (end - i) / 48.f);
        env *= mult;
    }
}
// Each participant radiates its own modes. The contacting pair controls the
// contact bandwidth and the proportion of high modes excited by the blow.
Mono hit(Material tool, Material surface, uint32_t seed, float length = 1, float stiffness = 1,
         float damping = 1) {
    const auto &a = bank[tool], &b = bank[surface];
    float hardness = std::sqrt(a.hardness * b.hardness);
    Noise noise(seed);
    float ringTime = b.decay * std::sqrt(length) / damping;
    Mono m(sample(std::min(.84f, .01f + 5.9f * std::max(a.decay, ringTime))));
    grit(m, noise, hardness, .64f, .003f + .009f * (1 - hardness));
    grit(m, noise, .43f, .19f, .011f, .003f + .002f * noise.next());
    auto excite = [&](const Voice &v, float pitch, float decay, float gain) {
        for (int j = 0; j < 6; j++) {
            float weight = (.94f + .18f * noise.next()) / (1.f + j * (.75f - .51f * hardness));
            ring(m, v.modes[j] * pitch, decay / (1 + .21f * j), gain * weight, .00028f);
        }
    };
    excite(a, 1.14f, a.decay, .155f);
    excite(b, std::sqrt(stiffness) / length, ringTime, .39f);
    return m;
}
double energy(const Stereo &sound, float begin, float end) {
    double sum = 0;
    for (int i = sample(begin); i < sample(end); i++)
        sum += sound.l.at(i) * sound.l.at(i) + sound.r.at(i) * sound.r.at(i);
    return sum;
}
void pairings(Lab &lab) {
    // Alternate mallet and hammer on the same support before changing support.
    int palettes[2] = {};
    for (int s : {0, 1}) {
        std::set<std::pair<Material, Material>> pairs;
        for (int i = 0; i < 4; ++i) {
            Material tool = (s && i % 2) ? Steel : Wood, object = i < 2 ? Rock : Glass;
            pairs.emplace(tool, object);
            add(lab.audio[s], hit(tool, object, lab.seed), .20f + .9f * i, 1.f, i < 2 ? -.32f : .32f);
        }
        palettes[s] = int(pairs.size());
    }
    require(palettes[1] == 4 && energy(lab.audio[1], 1.2f, 1.6f) > energy(lab.audio[0], 1.2f, 1.6f),
            "hammer ring");
    lab.stat("Distinct pairs", "count", palettes[0], palettes[1]);
    lab.match = true;
}

void force(Lab &lab) {
    constexpr float mass[] = {.25f, .60f, .96f, 1.36f}, velocity[] = {1.4f, 2.f, 2.94f, 3.76f};
    auto clip = hit(Steel, Wood, lab.seed);
    double span[2] = {};
    for (int s : {0, 1}) {
        for (int i = 0; i < 4; ++i) {
            float joules = .5f * mass[i] * velocity[i] * velocity[i];
            float gain = std::sqrt((s ? joules : 1.2f) / 9.62f);
            add(lab.audio[s], clip, .20f + .9f * i, gain);
        }
        span[s] =
            std::abs(10 * std::log10(energy(lab.audio[s], 2.9f, 3.7f) / energy(lab.audio[s], .2f, 1.f)));
    }
    require(span[0] < .01 && span[1] > 15, "kinetic energy transfer");
    lab.stat("Hit level span", "dB", span[0], span[1]);
}

Mono split(uint32_t seed, float size) {
    Noise rng(seed);
    Mono m(sample(.29f));
    grit(m, rng, .65f, .82f, .012f);
    ring(m, 181.f / size, .035f, .49f);
    float onset = .002f;
    for (int i = 0; i < 9; i++) {
        onset += .006f + .0055f * rng.next();
        float pitch = (1640.f + 810.f * rng.next()) / size;
        ring(m, pitch, .006f + .004f * rng.next(), .24f, onset);
        grit(m, rng, .84f, .52f, .003f, onset);
        ring(m, .33f * pitch, .013f, .16f, onset);
    }
    return m;
}
void damage(Lab &lab) {
    int cracks[2] = {};
    constexpr float work[] = {.09f, .13f, .17f, .21f, .26f, .24f};
    for (int s : {0, 1}) {
        float damage = 0;
        for (int i = 0; i < 6; i++) {
            float time = .21f + i * .575f;
            float state = s ? damage : 0;
            auto thud = hit(Wood, Wood, lab.seed, 1, 1 - .72f * state, 1 + 3 * state);
            add(lab.audio[s], thud, time);
            damage += work[i];
            if (damage >= 1) {
                add(lab.audio[s], split(lab.seed + 11, 1.46f), time + .029f, 1.35f);
                break;
            }
            if (s && damage > .20f) {
                add(lab.audio[s], split(lab.seed + i, .18f + .57f * damage), time + .037f,
                    .12f + .8f * damage);
                ++cracks[s];
            }
        }
        require(damage >= 1, "no final break");
    }
    require(cracks[1] == 4 && energy(lab.audio[1], 2.575f, 2.75f) > energy(lab.audio[0], 2.575f, 2.75f),
            "damage stages");
    lab.stat("Pre-break cracks", "count", cracks[0], cracks[1]);
}

// A one-cell thick pane. Release each shard on the earliest crack front,
// with variable travel time through each of its four in-plane bonds.
Mono pane(uint32_t seed) {
    constexpr int width = 7, height = 4, count = width * height;
    Noise rng(seed);
    using Arrival = std::pair<int, int>;
    std::priority_queue<Arrival, std::vector<Arrival>, std::greater<Arrival>> queue;
    queue.push({0, width * (seed % height) + int((seed / 19) % width)});
    std::array<bool, count> released{};
    Mono m(sample(.93f));
    grit(m, rng, .91f, .85f, .016f);
    ring(m, 202, .034f, .46f);
    ring(m, 1174, .028f, .25f);
    int total = 0;
    while (!queue.empty()) {
        auto [at, id] = queue.top();
        queue.pop();
        if (released[id])
            continue;
        released[id] = true;
        ++total;
        float t = at / float(SR);
        float hz = 2920 + 2070 * rng.next();
        grit(m, rng, .91f, .29f, .003f, t);
        ring(m, hz, .008f, .095f, t);
        int y = id / width;
        float fall = std::sqrt(2.f * (.055f + .105f * y) / 9.81f);
        float land = t + fall + .042f * rng.next();
        ring(m, hz, .042f + .02f * rng.next(), .098f, land);
        ring(m, 2.41f * hz, .018f, .058f, land);
        grit(m, rng, 1, .15f, .003f, land);
        for (int offset : {-width, -1, 1, width}) {
            int next = id + offset;
            if (next < 0 || next >= count || released[next])
                continue;
            if (std::abs(id % width - next % width) > 1)
                continue;
            int cost = sample(.020f + .018f * rng.next());
            queue.push({at + cost, next});
        }
    }
    require(total == count, "disconnected pane");
    return m;
}
void fracture(Lab &lab) {
    int unique[2] = {};
    for (int s : {0, 1}) {
        std::set<Mono> clips;
        for (int i = 0; i < 3; ++i) {
            auto m = pane(lab.seed + uint32_t(s * i) * 11939u);
            add(lab.audio[s], m, .20f + i * 1.24f);
            clips.insert(std::move(m));
        }
        unique[s] = int(clips.size());
    }
    require(unique[0] == 1 && unique[1] == 3, "crack reseeding");
    lab.stat("Distinct shatters", "count", unique[0], unique[1]);
    lab.match = true;
}

void sizeResponse(Lab &lab) {
    constexpr float lengths[] = {.34f, .63f, 1.07f, 1.88f};
    float last[2] = {};
    for (int s : {0, 1})
        for (int i = 0; i < 4; i++) {
            float length = s ? lengths[i] : 1;
            auto m = hit(Wood, Wood, lab.seed, length);
            add(lab.audio[s], m, .23f + .91f * i);
            last[s] = bank[Wood].modes[0] / length;
        }
    require(last[1] < .6f * last[0], "length scaling");
    lab.stat("Last body mode", "Hz", last[0], last[1]);
    lab.match = true;
}

void cavity(Lab &lab) {
    // A sealed cubic box. Count its hollowed cells and excite axial and
    // tangential air modes together with the panel at the strike point.
    constexpr int edge = 10;
    int air[2] = {};
    double tails[2] = {};
    for (int s : {0, 1}) {
        for (int z = 0; z < edge; z++)
            for (int y = 0; y < edge; y++)
                for (int x = 0; x < edge; x++)
                    if (s && x && y && z && x < edge - 1 && y < edge - 1 && z < edge - 1)
                        ++air[s];
        for (int i = 0; i < 3; i++) {
            auto m = hit(Wood, Wood, lab.seed + i, 1.f, 1.f, 1.65f);
            if (air[s]) {
                float diameter = .125f * std::cbrt(float(air[s]));
                float fundamental = 343.f / (2 * diameter);
                m.resize(sample(.87f));
                ring(m, .55f * fundamental, .108f, .29f, .001f);
                ring(m, fundamental, .137f, .37f, .002f);
                ring(m, 1.414214f * fundamental, .083f, .21f, .003f);
                ring(m, 2 * fundamental, .076f, .14f, .001f);
            }
            add(lab.audio[s], m, .21f + i * 1.17f, .85f, (i - 1) * .31f);
        }
        tails[s] = 100 * energy(lab.audio[s], .31f, 1.15f) / energy(lab.audio[s], .21f, 1.15f);
    }
    require(air[1] == 512 && tails[1] > 10 * tails[0], "box tail");
    lab.stat("Interior air", "cells", air[0], air[1]);
    lab.stat("After 100 ms", "%", tails[0], tails[1]);
    lab.match = true;
}

void debris(Lab &lab) {
    int collisions = 0;
    double last = 0;
    Noise rng(lab.seed);
    for (int i = 0; i < 2; ++i) {
        float time = .16f + 1.91f * i;
        auto strike = split(lab.seed + i, 1.68f);
        for (auto &a : lab.audio)
            add(a, strike, time);
        for (int j = 0; j < 11; j++) {
            float radius = .37f + .2f * rng.next();
            float vx = 1.55f * rng.next(), x = .16f * rng.next(), y = .78f + .6f * rng.next();
            float vy = .66f + 1.64f * rng.next(), bounce = .41f + .12f * rng.next();
            auto chip = hit(Rock, Rock, lab.seed + 777 * i + j, radius, 1.f, 1.72f);
            float t = time;
            while (true) {
                // Positive root of y+vy*t-g*t^2/2. Stop when an impact is
                // slower than the rolling threshold or the recording ends.
                float speed = std::sqrt(vy * vy + 2 * 9.81f * y);
                if (speed < .52f)
                    break;
                float flight = (vy + speed) / 9.81f;
                t += flight;
                if (t > time + 1.72f)
                    break;
                x += vx * flight;
                add(lab.audio[1], chip, t, .24f * speed * std::pow(radius, 1.5f), std::tanh(x));
                ++collisions;
                last = std::max(last, double(t - time));
                vy = bounce * speed;
                y = 0;
                vx *= .71f;
            }
        }
    }
    require(collisions >= 44 && last > .5, "secondary contacts");
    lab.stat("Debris contacts", "count", 0, collisions);
    lab.stat("Last bounce", "ms", 0, last * 1000);
}

// Constant travel over a sampled roughness profile in A. In B advance with
// the actual speed and use the same profile for sliding, cutting and rolling.
void friction(Lab &lab) {
    constexpr float duration = 1.03f;
    Mono profile(30000);
    Noise noise(lab.seed);
    for (auto &v : profile)
        v = noise.next();
    int slips = 0, seams = 0;
    for (int s : {0, 1})
        for (int j = 0; j < 3; ++j) {
            auto tap = hit(Wood, Rock, lab.seed + j);
            float time = .15f + 1.25f * j;
            float pan = (j - 1) * .38f;
            add(lab.audio[s], tap, time, .45f, pan);
            Mono m(sample(duration));
            float x = 0, low = 0, mid = 0, old = 0, stretch = 0;
            Noise rng(lab.seed + 119 * j);
            float limit = .018f, seam = .092f;
            for (int i = 0; i < int(m.size()); ++i) {
                float u = i / float(m.size());
                float v = s ? (j == 2 ? 1.92f - 1.8f * u : .12f + 1.38f * std::sin(.5f * tau * u)) : .8f;
                x += v / SR;
                float pos = x * 9600;
                int p = int(pos);
                float h = profile.at(p) + (pos - p) * (profile.at(p + 1) - profile.at(p));
                low += .049f * (h - low);
                mid += .31f * (h - mid);
                float rumble = .19f * low;
                if (!s || j == 0)
                    m[i] += v * (rumble + .15f * (mid - low));
                if (s && j == 1) {
                    // The point sticks until spring extension exceeds a varying
                    // static friction limit, then slips forward to release it.
                    stretch += v / SR;
                    m[i] += v * (.092f * (h - old) + .045f * (mid - low));
                    if (stretch >= limit) {
                        float delay = i / float(SR);
                        ring(m, 1660 + 157 * rng.next(), .0045f, .094f * v, delay);
                        ring(m, 3280 + 723 * rng.next(), .0028f, .06f * v, delay);
                        stretch -= limit;
                        limit = .017f + .007f * rng.next();
                        ++slips;
                    }
                } else if (s && j == 2) {
                    m[i] += .61f * v * rumble;
                    if (x >= seam) {
                        ring(m, 127, .021f, .15f * v, i / float(SR));
                        ring(m, 420, .006f, .10f * v, i / float(SR));
                        seam += .092f;
                        ++seams;
                    }
                }
                old = h;
                m[i] *= std::min({1.f, 45 * u, 26 * (1 - u)});
            }
            add(lab.audio[s], m, time + .015f, 1, pan);
        }
    require(slips > 30 && seams > 8, "friction impulses");
    lab.stat("Stick-slip events", "count", 0, slips);
    lab.stat("Seam crossings", "count", 0, seams);
}

void placing(Lab &lab) {
    constexpr Material mats[] = {Wood, Rock, Steel};
    int contacts = 0;
    for (int i = 0; i < 3; i++) {
        float t = .24f + 1.20f * i, pan = (i - 1) * .36f;
        auto block = hit(Wood, mats[i], lab.seed + i, 1.44f);
        for (auto &a : lab.audio)
            add(a, block, t, .81f, pan);
        // Two edges seat, then a peg, packed mortar or a spring latch engages.
        for (int edge = 0; edge < 2; ++edge) {
            auto seat = hit(mats[i], mats[i], lab.seed + 249 * i + edge, .83f, 1, 1.9f);
            add(lab.audio[1], seat, t + .081f + edge * .053f, .4f - .16f * edge, pan + .36f * (2 * edge - 1));
            ++contacts;
        }
        if (i == 0) {
            for (int j = 0; j < 2; j++) {
                add(lab.audio[1], hit(Steel, Wood, lab.seed + j, .59f), t + .36f + .215f * j, .58f, pan);
                ++contacts;
            }
        } else if (i == 1) {
            Noise noise(lab.seed);
            Mono crush(sample(.35f));
            for (int j = 0; j < 14; ++j) {
                float at = .014f * j + .006f * noise.next() + .008f;
                grit(crush, noise, .67f, .39f, .009f, at);
                ring(crush, 980 + 466 * noise.next(), .012f, .07f, at);
            }
            add(lab.audio[1], crush, t + .16f, .81f, pan);
            ++contacts;
        } else {
            add(lab.audio[1], hit(Steel, Steel, lab.seed, .46f, 1, 2.2f), t + .24f, .55f, pan);
            add(lab.audio[1], hit(Steel, Rock, lab.seed, .61f), t + .288f, .57f, pan);
            contacts += 2;
        }
    }
    require(contacts == 11, "placement sequence");
    lab.stat("Extra cues", "count", 0, contacts);
}

Mono creak(float load, uint32_t seed) {
    Noise noise(seed);
    Mono m(sample(.29f));
    float frequency = 38 + 73 * load;
    // Short trains of slips excite the bending beam. Grain and loading
    // affect both the interval between slips and the strength of each one.
    float start = 0;
    while (start < .22f) {
        float f = start / .22f;
        float amp = .17f * load * std::sin(.5f * tau * f);
        ring(m, 773 - 230 * load + 42 * noise.next(), .008f, amp, start);
        ring(m, 1713 - 480 * load, .004f, .74f * amp, start);
        grit(m, noise, .5f, amp, .003f, start);
        start += (1 + .26f * noise.next()) / (frequency * (.66f + f));
    }
    return m;
}
void stress(Lab &lab) {
    // Static bending moment for point loads on a cantilever. The last weight
    // exceeds the failure moment, releasing the same beam in both mixes.
    constexpr float failure = 184.f;
    float moment = 0, warning = -1, failed = -1;
    int slips = 0;
    for (int i = 0; i < 10; i++) {
        float t = .18f + .36f * i, distance = .42f + .12f * i;
        auto weight = hit(Rock, Wood, lab.seed + 7 * i, 1.6f);
        for (auto &a : lab.audio)
            add(a, weight, t, .49f, distance - .86f);
        moment += 2.8f * 9.81f * distance;
        float load = moment / failure;
        if (load >= 1) {
            failed = t + .05f;
            auto crack = split(lab.seed + 222, 1.68f);
            for (auto &a : lab.audio)
                add(a, crack, failed, 1.13f);
            for (int j = 0; j < 6; j++) {
                auto beam = hit(Wood, Rock, lab.seed + j, 2 - .16f * j);
                for (auto &a : lab.audio)
                    add(a, beam, failed + .13f + .075f * j, .77f - .07f * j, .59f * (j % 2 ? 1 : -1));
            }
            break;
        }
        if (load > .24f) {
            float onset = t + .047f;
            if (warning < 0)
                warning = onset;
            add(lab.audio[1], creak(load, lab.seed + 3 * i), onset, 1.32f, -.45f);
            ++slips;
            if (load > .65f)
                add(lab.audio[1], split(lab.seed + i, .37f), onset + .22f, .30f, -.45f);
        }
    }
    require(warning > 0 && failed - warning > 1 && failed < 3.3f, "beam warning");
    lab.stat("Warning lead", "ms", 0, 1000 * (failed - warning));
    lab.stat("Creaks", "count", 0, slips);
}
} // namespace

void impacts(Lab &lab) {
    switch (lab.id) {
    case 650:
        pairings(lab);
        break;
    case 651:
        force(lab);
        break;
    case 652:
        damage(lab);
        break;
    case 653:
        fracture(lab);
        break;
    case 654:
        sizeResponse(lab);
        break;
    case 655:
        cavity(lab);
        break;
    case 656:
        debris(lab);
        break;
    case 657:
        friction(lab);
        break;
    case 658:
        placing(lab);
        break;
    case 659:
        stress(lab);
        break;
    default:
        throw std::runtime_error("Unknown impact test");
    }
}
} // namespace acoustics
