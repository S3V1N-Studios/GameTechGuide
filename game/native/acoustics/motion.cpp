#include "audio.h"

namespace acoustics {
namespace {
// Rotating pole pair fed by contact or airflow noise. Bandwidth in Hz
// controls the decay. Normalize drive so wide bands don't dominate the mix.
struct Band {
    float a, b, drive, x = 0, y = 0;
    Band(float hz, float width) {
        float radius = std::exp(-.5f * tau * width / SR);
        a = radius * std::cos(tau * hz / SR);
        b = radius * std::sin(tau * hz / SR);
        drive = std::sqrt(2 * (1 - radius * radius));
    }
    float tick(float sample) {
        float old = x;
        x = a * x - b * y + drive * sample;
        y = b * old + a * y;
        return y;
    }
};

struct Foley {
    Stereo &out;
    Noise noise;
    int voices = 0;
    Foley(Stereo &s, uint32_t seed) : out(s), noise(seed) {}
    float uniform() { return .5f * (1 + noise.next()); }
    template <class F> void emit(float at, float seconds, float pan, float level, F sample) {
        int start = std::lround(at * SR), n = std::lround(seconds * SR);
        float left = level * std::sqrt(.5f - .5f * pan), right = level * std::sqrt(.5f + .5f * pan);
        ++voices;
        for (int i = 0; i < n && start + i < N; ++i) {
            float value = sample(i / float(SR), i / float(n)) * std::min({1.f, i / 18.f, (n - i) / 90.f});
            if (start + i >= 0) {
                out.l[start + i] += left * value;
                out.r[start + i] += right * value;
            }
        }
    }
    // Short modal impact. A small upward sweep gives individual water bubbles
    // a distinct attack, whereas a loaded boot sole pitches down under load.
    void mode(float at, float seconds, float pan, float level, float hz, float shift = 0) {
        emit(at, seconds, pan, level, [&](float t, float u) {
            return std::sin(tau * t * hz * (1 + .5f * shift * u)) * std::exp(-6 * u);
        });
    }
    void friction(float at, float seconds, float pan, float level, float hz, float rise = .06f) {
        Band band(hz, hz * .62f);
        emit(at, seconds, pan, level, [&](float, float u) {
            float envelope = std::min(1.f, u / rise) * std::exp(-5 * std::max(0.f, u - rise));
            return band.tick(noise.next()) * envelope;
        });
    }
    // Heel, then toe. Quieter steps roll over longer and flex the sole less.
    void boot(float t, float pan, float weight, float roll = .085f) {
        float pitch = .91f + .16f * uniform(), load = weight * (.90f + .19f * uniform());
        mode(t, .146f, pan, load * .35f, 109 * pitch, -.64f);
        friction(t, .152f, pan, .43f * load, 254 * pitch);
        friction(t, .054f, pan, .25f * load, 970 * pitch);
        mode(t + roll, .095f, pan, .14f * load, 167 * pitch, -.3f);
        friction(t + roll, .082f, pan, .27f * load, 482 * pitch);
    }
    void gravel(float t, float pan, float gain) {
        // A stone response, then the scuff and free particles. Spread some
        // grains beyond the sole position as they skitter across the floor.
        mode(t, .116f, pan, .13f * gain, 636);
        mode(t, .055f, pan, .075f * gain, 1437);
        friction(t + .018f, .225f, pan, .17f * gain, 1660, .28f);
        for (int j = 0; j < 22; ++j) {
            float u = uniform();
            float onset = t + .003f + .202f * u * u;
            float az = pan + .24f * noise.next();
            float hz = 1730 + 4700 * uniform();
            friction(onset, .012f + .027f * u, az, .32f * gain * (1 - .8f * u), hz);
        }
    }
    // Wet contacts scatter liquid on the way down and release suction as
    // the foot lifts. Deeper water displaces more droplets over a wider arc.
    int water(float t, float pan, float depth, float mud) {
        float wet = std::min(depth / 6, 1.f);
        friction(t, .103f + .11f * wet, pan, (.19f + .15f * wet) * (1 - .55f * mud), 3910, .14f);
        friction(t + .018f, .214f, pan, .12f + .23f * wet, 800, .18f);
        if (mud > 0) {
            friction(t + .18f, .134f, pan, .34f * mud, 470, .58f);
            mode(t + .259f, .081f, pan, .27f * mud, 216, 2.6f);
        }
        int drops = int(6 + depth * (1.7f - mud));
        for (int j = 0; j < drops; ++j) {
            float u = uniform(), hz = (705 + 3570 * uniform()) * (1 - .58f * mud);
            float at = t + .008f + (.107f + .145f * wet) * u * u;
            float az = pan + (.08f + .43f * wet) * noise.next();
            float level = (.033f + .112f * uniform()) * (1 - .53f * u);
            mode(at, .022f + 21 / hz, az, level, hz, .46f);
            friction(at, .017f, az, .52f * level, 5650);
        }
        return drops;
    }
};

float foot(int i) {
    return (i % 2 ? .22f : -.22f);
}

void textures(Lab &lab) {
    int voices[2] = {}, wetSteps[2] = {}, splashes[2] = {};
    for (int s : {0, 1})
        for (int j = 0; j < 8; ++j) {
            uint32_t seed = lab.seed + 3733u * j;
            float at = .18f + j * .5f, pan = foot(j);
            Foley sole(lab.audio[s], seed), surface(lab.audio[s], seed ^ 0xce17b562u);
            int stage = lab.id == 661 && s ? j / 2 : 0;
            float depth = std::array<float, 4>{0, 1, 6, 21}[stage]; // mm
            sole.boot(at, pan, stage < 2 ? 1.f : .74f);
            if (lab.id == 661 || s)
                surface.gravel(at, pan, std::exp(-.63f * depth));
            if (depth > 0) {
                ++wetSteps[s];
                splashes[s] += surface.water(at, pan, depth, stage == 2 ? 1.f : 0.f);
            }
            voices[s] += surface.voices;
        }
    if (lab.id == 660) {
        require(voices[0] == 0 && voices[1] > 8, "Loose surface layers");
        lab.stat("Ground voices", "count", voices[0], voices[1]);
        lab.match = true;
    } else {
        require(std::equal(lab.audio[0].l.begin(), lab.audio[0].l.begin() + SR, lab.audio[1].l.begin()) &&
                    std::equal(lab.audio[0].r.begin(), lab.audio[0].r.begin() + SR, lab.audio[1].r.begin()),
                "Dry control");
        require(wetSteps[1] == 6 && splashes[1] > wetSteps[1], "Depth response");
        lab.stat("Wet contacts", "count", wetSteps[0], wetSteps[1]);
        lab.stat("Droplets", "count", splashes[0], splashes[1]);
    }
}

void gaits(Lab &lab) {
    int contacts[2] = {}, slide[2] = {};
    double shortest[2] = {N, N};
    for (int s : {0, 1}) {
        // Integrate horizontal travel in steps. Carry the phase between
        // locomotion states so a change of speed cannot duplicate a step.
        double phase = .64;
        int prev = -1;
        for (int i = 0; i < N; ++i) {
            int gait = s ? i / SR : 1;
            if (gait == 3) {
                Foley skid(lab.audio[s], lab.seed ^ 0xd18d671du);
                slide[s] = 3 * SR / 4;
                for (int j = 0; j < 46; ++j) {
                    float u = j / 46.f;
                    float speed = 4.2f * (1 - u);
                    float at = (i + slide[s] * u) / SR;
                    skid.friction(at, .095f, -.2f + .43f * u, .084f * speed, 420 + 340 * speed);
                }
                break;
            }
            float speed = std::array<float, 3>{.94f, 1.6f, 4.2f}[gait];
            float stepLength = std::array<float, 3>{.56f, .80f, 1.08f}[gait];
            phase += speed / (stepLength * SR);
            if (phase < 1)
                continue;
            phase -= 1;
            int j = contacts[s]++;
            float at = i / float(SR), pan = foot(j);
            float pressure = std::array<float, 3>{.34f, .87f, 1.43f}[gait];
            Foley step(lab.audio[s], lab.seed + 5107u * j);
            step.boot(at, pan, pressure, .13f / (.58f + .54f * speed));
            step.gravel(at, pan, .47f * pressure);
            if (prev >= 0)
                shortest[s] = std::min(shortest[s], double(i - prev));
            prev = i;
        }
    }
    require(shortest[1] < .63 * shortest[0] && contacts[0] == 8 && contacts[1] >= 6, "Stride timing");
    lab.stat("Shortest step gap", "ms", 1000 * shortest[0] / SR, 1000 * shortest[1] / SR);
    lab.stat("Braking interval", "ms", 1000. * slide[0] / SR, 1000. * slide[1] / SR);
}

void equipment(Lab &lab) {
    int collisions[2] = {};
    double peakSpeed[2] = {};
    for (int s : {0, 1}) {
        float kg = s ? 22 : 0;
        Foley gear(lab.audio[s], lab.seed ^ 0x867c3dcdu);
        for (int j = 0; j < 8; ++j) {
            float t = .18f + .5f * j;
            Foley boot(lab.audio[s], lab.seed + 313u * j);
            boot.boot(t, foot(j), std::sqrt((70 + kg) / 70));
            if (!kg)
                continue;
            gear.friction(t - .138f, .265f, -foot(j), .11f, 2670, .42f);
            gear.friction(t + .012f, .231f, foot(j), .143f, 910, .42f);
        }
        // Vertical motion relative to the wearer. A pack on a damped strap
        // strikes the stop as each stride imparts an impulse. Strike speed
        // drives the leather bump and the staggered ringing of two buckles.
        if (!kg)
            continue;
        float pos = 0, v = 0;
        for (int tick = 0; tick < 4000; ++tick) {
            if (tick % 500 == 180)
                v += .78f + .23f * gear.uniform();
            v -= (6900 * pos + 365 * v) / kg * .001f;
            pos += v * .001f;
            if (pos < .024f)
                continue;
            peakSpeed[s] = std::max(peakSpeed[s], double(v));
            ++collisions[s];
            float t = tick * .001f;
            gear.friction(t, .132f, .32f, .59f * v, 297);
            for (int j = 0; j < 3; ++j) {
                float at = t + .013f * j + .007f * gear.uniform();
                float pan = j == 0 ? .48f : -.34f;
                float pitch = j == 0 ? 2053 : 1410;
                float strength = v * (.20f - .034f * j);
                gear.mode(at, .172f, pan, strength, pitch);
                gear.mode(at, .109f, pan, .76f * strength, 2.31f * pitch);
                gear.friction(at, .029f, pan, 1.45f * strength, 4950);
            }
            pos = .024f;
            v *= -.29f;
        }
    }
    require(collisions[1] == 8 && peakSpeed[1] > 0, "Gear collisions");
    lab.stat("Pack strikes", "count", collisions[0], collisions[1]);
    lab.stat("Peak strike speed", "m/s", peakSpeed[0], peakSpeed[1]);
}

void respiration(Lab &lab) {
    double peakRate[2] = {};
    int inhalations[2] = {};
    for (int s : {0, 1}) {
        Noise air(lab.seed);
        Band low(385, 212), middle(1020, 460), high(2260, 730), hiss(4320, 1760);
        double phase = 0;
        float stamina = 1, strain = 0, flutter = 0;
        for (int i = 0; i < N; ++i) {
            float t = i / float(SR);
            float running = (s && t >= 1.35f && t < 3.36f) ? 1 : 0;
            stamina = std::clamp(stamina + (.13f - .62f * running) / SR, 0.f, 1.f);
            float injury = (s && t >= 2.56f) ? 1 : 0;
            strain += (1 - std::exp(-1.f / (SR * .17f))) *
                      (.42f * running + .45f * (1 - stamina) + .13f * injury - strain);
            double rate = 28 + 47 * strain;
            peakRate[s] = std::max(peakRate[s], rate);
            if (i == 0 || phase >= 1)
                ++inhalations[s];
            if (phase >= 1)
                phase -= 1;
            bool in = phase < .409;
            float u = in ? phase / .409 : (phase - .409) / .591;
            float flow = std::sin(.5f * tau * u);
            flow *= flow * (1.2f - .42f * u);
            if (in && injury)
                flow *= 1 - .77f * std::exp(-140 * (u - .35f) * (u - .35f));
            float w = air.next();
            flutter += .002f * (air.next() - flutter);
            float chest = low.tick(w), throat = middle.tick(w), breath = high.tick(w), teeth = hiss.tick(w);
            float pressure = (in ? .12f * chest + .55f * throat + .38f * breath + .06f * teeth
                                 : .69f * chest + .37f * throat + .135f * breath + .04f * teeth);
            float gain = flow * (.19f + .39f * strain) * (1 + 6 * flutter) * std::min(1.f, (N - i) / 5200.f);
            float mono = gain * pressure;
            float side = gain * breath * .065f;
            lab.audio[s].l[i] = mono + side;
            lab.audio[s].r[i] = mono - side;
            phase += rate / (60 * SR);
        }
    }
    require(inhalations[1] > inhalations[0] && peakRate[1] > 2 * peakRate[0], "Breath rate");
    lab.stat("Peak breathing rate", "breaths/min", peakRate[0], peakRate[1]);
    lab.stat("Inhales", "count", inhalations[0], inhalations[1]);
}

void landings(Lab &lab) {
    double peakSpeed[2] = {}, peakEnergy[2] = {};
    for (int s : {0, 1})
        for (int j = 0; j < 4; ++j) {
            // Ballistic impact of the same 75 kg body. Amplitude follows the
            // square root of kinetic energy, split across staggered contacts.
            float height = s ? std::array<float, 4>{.12f, .43f, 1.16f, 2.31f}[j] : .43f;
            float speed = std::sqrt(2 * 9.81f * height);
            float joules = 75 * .5f * speed * speed;
            peakSpeed[s] = std::max(peakSpeed[s], double(speed));
            peakEnergy[s] = std::max(peakEnergy[s], double(joules));
            float load = std::sqrt(joules / 316.f);
            float at = .26f + j * 1.01f;
            int ground = s ? j : 1;
            Foley f(lab.audio[s], lab.seed + 119u * j);
            float compliance = std::array<float, 4>{.63f, .86f, 1, .98f}[ground];
            f.boot(at, -.138f, load * compliance, .05f);
            f.boot(at + .024f + .047f / speed, .138f, load * .77f * compliance, .071f);
            f.mode(at, .294f, 0, .24f * load, 79, -.5f);
            switch (ground) {
            case 0: // Snow compressing
                f.friction(at, .31f, 0, .50f * load, 2190, .25f);
                break;
            case 1: // Soil
                f.friction(at, .23f, 0, .31f * load, 550, .20f);
                break;
            case 2: // Floorboards
                f.mode(at, .41f, .13f, .32f * load, 197);
                f.mode(at, .26f, -.1f, .14f * load, 507);
                f.mode(at + .11f, .32f, .1f, .042f * load, 860, -.42f);
                break;
            case 3: // Loose rock
                f.gravel(at, -.11f, load);
                f.gravel(at + .068f, .11f, load * .8f);
                break;
            }
        }
    require(peakEnergy[1] > 5 * peakEnergy[0] && peakSpeed[1] > peakSpeed[0], "Impact response");
    lab.stat("Peak descent speed", "m/s", peakSpeed[0], peakSpeed[1]);
    lab.stat("Peak impact energy", "J", peakEnergy[0], peakEnergy[1]);
}
} // namespace

void motion(Lab &lab) {
    switch (lab.id) {
    case 660:
    case 661:
        textures(lab);
        break;
    case 662:
        gaits(lab);
        break;
    case 663:
        equipment(lab);
        break;
    case 664:
        respiration(lab);
        break;
    case 665:
        landings(lab);
        break;
    default:
        throw std::invalid_argument("Unknown movement case");
    }
}
} // namespace acoustics
