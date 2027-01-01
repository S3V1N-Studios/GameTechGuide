// KEMAR head-related impulse responses, Bill Gardner and Keith Martin,
// Copyright 1994 MIT Media Laboratory. https://sound.media.mit.edu/resources/KEMAR.html
// libmysofa reads the installed SOFA data and resamples both ears at 48 kHz.
#include "audio.h"
#include <cstdlib>
#include <fstream>
#include <memory>
#include <mysofa.h>
#include <numeric>

namespace acoustics {
namespace {
constexpr auto kemar = "/usr/share/libmysofa/MIT_KEMAR_normal_pinna.sofa";
constexpr float radians = tau / 360.f;
constexpr float soundSpeed = 343;

float sampleAt(const Mono &src, float index) {
    if (index < 0 || index >= float(src.size() - 1))
        return 0;
    int i = int(index);
    return src[i] + (index - i) * (src[i + 1] - src[i]);
}

struct Ears {
    Mono l, r;
};

// Warp a measured response in time to approximate a differently sized head.
// Keep FIR area constant. Fractional delay also supports minimum-phase SOFA files.
Mono resizeEar(const Mono &raw, float seconds, float scale) {
    require(std::isfinite(seconds) && seconds >= 0 && seconds < .25f, "Unsupported SOFA delay");
    if (seconds == 0 && scale == 1)
        return raw;
    float offset = seconds * SR;
    Mono result(int(std::ceil((offset + raw.size()) * scale)));
    for (int i = 0; i < int(result.size()); ++i) {
        float x = i / scale - offset;
        // Windowed sinc resampling. Lower the cutoff when compressing the FIR.
        float cutoff = std::min(1.f, scale);
        for (int k = std::max(0, int(std::floor(x)) - 9);
             k < std::min(int(raw.size()), int(std::floor(x)) + 11); ++k) {
            float d = x - k;
            float a = (tau * .5f) * d * cutoff;
            float kernel = (std::abs(a) < 1e-6f ? 1.f : std::sin(a) / a) * (.5f + .5f * std::cos(tau * d / 20));
            result[i] += raw[k] * kernel * cutoff / scale;
        }
    }
    return result;
}

class Profile {
    int length = 0;
    float scale;
    std::unique_ptr<MYSOFA_EASY, decltype(&mysofa_close)> file{nullptr, mysofa_close};

  public:
    explicit Profile(const char *path = kemar, float size = 1) : scale(size) {
        int error = 0;
        file.reset(mysofa_open(path, SR, &length, &error));
        require(file && error == MYSOFA_OK && length > 0 && length <= 8192 && file->hrtf->R == 2,
                "Need a readable two-ear SOFA file with up to 8192 taps. Check libmysofa and the KEMAR data.");
    }
    Ears at(float yaw, float elevation = 0) const {
        // SOFA Cartesian axes point forward, left, up. Angles are in degrees.
        float a = yaw * radians, e = elevation * radians, radius = file->lookup->radius_min;
        Mono l(length), r(length);
        float dl = 0, dr = 0;
        mysofa_getfilter_float(file.get(), radius * std::cos(a) * std::cos(e),
                               radius * std::sin(a) * std::cos(e), radius * std::sin(e), l.data(), r.data(),
                               &dl, &dr);
        // A common shift preserves the relative delay of files with a negative offset.
        float advance = std::min({0.f, dl, dr});
        return {resizeEar(l, dl - advance, scale), resizeEar(r, dr - advance, scale)};
    }
};

void filter(Mono &out, const Mono &in, const Mono &h, int start, float gain) {
    int first = 0, end = int(in.size());
    while (first < end && !in[first])
        ++first;
    while (end > first && !in[end - 1])
        --end;
    for (int k = 0; k < int(h.size()); ++k) {
        int t = start + k;
        int count = std::min(end, int(out.size()) - t);
        float tap = gain * h[k];
        for (int i = std::max(-t, first); i < count; ++i)
            out[t + i] += in[i] * tap;
    }
}
void binaural(Stereo &out, const Mono &in, const Ears &h, int start, float gain = 1) {
    filter(out.l, in, h.l, start, gain);
    filter(out.r, in, h.r, start, gain);
}

int peakIndex(const Mono &v) {
    return int(
        std::max_element(v.begin(), v.end(), [](float a, float b) { return std::abs(a) < std::abs(b); }) -
        v.begin());
}

double energy(const Mono &v, int from = 0, int length = N) {
    return std::inner_product(v.begin() + from, v.begin() + from + length, v.begin() + from, 0.);
}

// A loose stone snaps against a plank. The repeated broadband noise exposes
// elevation-dependent notches better than a single sine wave.
Mono rattle(uint32_t seed) {
    Mono src = knock(278, .47f, seed);
    Noise n(seed);
    float low = 0;
    for (int i = 0; i < int(src.size()); ++i) {
        float t = i / float(SR), x = n.next();
        low += .24f * (x - low);
        float envelope = std::exp(-9 * t);
        for (float tile : {.073f, .12f, .195f, .278f})
            if (t > tile)
                envelope += .47f * std::exp(-71 * (t - tile));
        src[i] = src[i] * .39f +
                 .49f * (x - low) * envelope * std::min(1.f, t * 4000) * std::min(1.f, (.47f - t) * 100);
    }
    return src;
}

void localization(Lab &lab) {
    Profile profile;
    std::unique_ptr<Profile> custom;
    if (lab.id == 644) {
        auto path = std::getenv("BEACON_HRTF"), value = std::getenv("BEACON_HEAD_SCALE");
        float size = path ? 1.f : .88f;
        if (value) {
            char *end = nullptr;
            size = std::strtof(value, &end);
            require(*end == '\0' && size >= .8f && size <= 1.2f && (path || size != 1.f),
                    "Choose BEACON_HEAD_SCALE from 0.8 to 1.2, different from 1 for the default SOFA");
        }
        custom = std::make_unique<Profile>(path ? path : kemar, size);
        lab.stat("Head time scale", "%", 100, 100 * size);
    }
    auto source = rattle(lab.seed);
    const float angles[] = {55, 125, -55, -125};
    int delays[2] = {}, lengths[2] = {};
    double elevations[2] = {};
    for (int j = 0; j < 4; ++j) {
        int t = SR / 4 + j * SR * 9 / 10;
        float angle = lab.id == 643 ? 0.f : angles[j];
        for (int s = 0; s < 2; ++s) {
            float el = s && lab.id == 643 ? (j % 2 ? 60.f : -40.f) : 0.f;
            elevations[s] = std::max(elevations[s], double(std::abs(el)));
            Ears ir;
            if (!s && lab.id == 642) {
                float left = std::sin(radians * angle);
                ir = {{std::sqrt(.5f + .5f * left)}, {std::sqrt(.5f - .5f * left)}};
            } else
                ir = (s && custom ? *custom : profile).at(angle, el);
            lengths[s] = std::max(lengths[s], int(std::max(ir.l.size(), ir.r.size())));
            delays[s] = std::max(delays[s], std::abs(peakIndex(ir.l) - peakIndex(ir.r)));
            binaural(lab.audio[s], source, ir, t);
        }
    }
    if (lab.id == 643) {
        double changes[2] = {};
        for (int s = 0; s < 2; ++s) {
            const auto &l = lab.audio[s].l;
            Mono diff(source.size());
            for (int i = 0; i < int(diff.size()); ++i)
                diff[i] = l[SR / 4 + i] - l[SR / 4 + SR * 9 / 10 + i];
            changes[s] =
                100 * std::sqrt(energy(diff, 0, int(diff.size())) / energy(l, SR / 4, int(diff.size())));
        }
        require(changes[0] == 0 && changes[1] > 1, "Elevation filters did not separate");
        lab.stat("Max elevation", "deg", elevations[0], elevations[1]);
        lab.stat("Tap difference", "%", changes[0], changes[1]);
    } else if (lab.id == 644) {
        lab.stat("Max filter length", "samples", lengths[0], lengths[1]);
    } else {
        lab.stat("Ear peak gap", "us", delays[0] * 1e6 / SR, delays[1] * 1e6 / SR);
        require(delays[0] == 0 && delays[1] > 0, "Missing measured interaural delays");
        const auto &b = lab.audio[1];
        require(energy(b.l, SR / 4, SR / 2) > energy(b.r, SR / 4, SR / 2) &&
                    energy(b.r, SR / 4 + SR * 18 / 10, SR / 2) > energy(b.l, SR / 4 + SR * 18 / 10, SR / 2),
                "SOFA azimuth reversed");
    }
    require(lab.audio[0].l != lab.audio[1].l, "Choose a SOFA or head scale different from A");
    lab.match = true;
}

void flyby(Lab &lab) {
    // Far-field plane wave and near-field sphere share the centre distance.
    // Sample fractional propagation delays independently at the two ear points.
    Mono wing(N);
    Noise noise(lab.seed);
    float low = 0, mid = 0;
    for (int i = 0; i < N; ++i) {
        float t = i / float(SR);
        low += .065f * (noise.next() - low);
        mid += .31f * (noise.next() - mid);
        float flap = .5f + .5f * std::sin(tau * 6.4f * t);
        wing[i] = (low + .27f * mid) * (.25f + flap * flap);
    }
    constexpr float ear = .0875f;
    float closest[2] = {10, 10}, maxRatio[2] = {};
    for (int s = 0; s < 2; ++s)
        for (int i = 0; i < N; ++i) {
            float dt = float(i % (2 * SR)) / SR - 1, front = -3.f * dt, left = (i < 2 * SR ? -.16f : .16f);
            float d = std::hypot(front, left), fade = std::min(1.f, 8 * (1 - std::abs(dt)));
            auto render = [&](float y, Mono &out) {
                float path = s ? std::hypot(front, left - y) : d - y * left / d;
                float spread = s ? path : d;
                closest[s] = std::min(closest[s], spread);
                out[i] = sampleAt(wing, i - path * SR / soundSpeed) * (.11f * fade / spread);
                return spread;
            };
            float a = render(ear, lab.audio[s].l), b = render(-ear, lab.audio[s].r);
            maxRatio[s] = std::max(maxRatio[s], std::max(a / b, b / a));
        }
    require(closest[0] > closest[1] && maxRatio[1] > 3, "Near-field geometry collapsed");
    lab.stat("Min spread radius", "cm", 100 * closest[0], 100 * closest[1]);
    lab.stat("Peak ear contrast", "dB", 20 * std::log10(maxRatio[0]), 20 * std::log10(maxRatio[1]));
    lab.match = true;
}

void perspective(Lab &lab) {
    Profile ears;
    Noise noise(lab.seed);
    Mono swish(SR / 3);
    float cloth = 0;
    for (int i = 0; i < int(swish.size()); ++i) {
        float t = i / float(swish.size());
        cloth += .13f * (noise.next() - cloth);
        swish[i] = cloth * std::pow(std::sin(.5f * tau * t), 2.f) * (.7f + .3f * std::cos(27 * t));
    }
    auto grip = knock(104, .21f, lab.seed + 1);
    float distance[] = {6, .72f};
    for (int j = 0; j < 4; ++j) {
        auto strike = knock(356, .46f, lab.seed + 13 * j);
        int t = SR / 2 + j * SR * 9 / 10;
        for (int s = 0; s < 2; ++s) {
            int delay = std::lround(distance[s] * SR / soundSpeed);
            binaural(lab.audio[s], strike, ears.at(s ? -23.f : 42.f, -15), t + delay, s ? .72f : .43f);
            binaural(lab.audio[s], strike, ears.at(125), t + int(.042f * SR), .105f);
            if (s) {
                add(lab.audio[s], swish, t / float(SR) - .29f, .77f, .25f);
                add(lab.audio[s], grip, t / float(SR), .6f, .13f);
            }
        }
    }
    require(energy(lab.audio[0].l, 0, SR / 2) == 0 && energy(lab.audio[1].l, 0, SR / 2) > 0,
            "Hand Foley onset");
    lab.stat("Local hand layers", "count", 0, 2);
    lab.stat("Impact travel", "ms", 1000 * distance[0] / soundSpeed, 1000 * distance[1] / soundSpeed);
}

void waterfall(Lab &lab) {
    // The same nine independent streams either coincide or span a twelve metre ledge.
    constexpr int voices = 9;
    for (int j = 0; j < voices; ++j) {
        Noise noise(lab.seed + uint32_t(0x9e3779b9u * (j + 1)));
        float low = 0, high = 0;
        for (int i = 0; i < N; ++i) {
            float t = i / float(SR);
            low += .021f * (noise.next() - low);
            high += .43f * (noise.next() - high);
            float flow =
                (low + .15f * high) * (.58f + .24f * std::sin(t * 4 + j) + .18f * std::cos(t * 7 - 3 * j));
            for (int s = 0; s < 2; ++s) {
                float dx = s * (j - 4) * 1.5f, pan = dx / std::hypot(2.f, dx);
                lab.audio[s].l[i] += flow * std::sqrt(.5f - .5f * pan);
                lab.audio[s].r[i] += flow * std::sqrt(.5f + .5f * pan);
            }
        }
    }
    double corr[2] = {};
    for (int s = 0; s < 2; ++s) {
        auto &x = lab.audio[s];
        corr[s] = std::abs(std::inner_product(x.l.begin(), x.l.end(), x.r.begin(), 0.)) /
                  std::sqrt(energy(x.l) * energy(x.r));
    }
    require(corr[0] > .999 && corr[1] < .85, "Emitter width did not change");
    lab.stat("Emitter span", "m", 0, 12);
    lab.stat("Channel correlation", "%", corr[0] * 100, corr[1] * 100);
    lab.match = true;
}

void turn(Lab &lab) {
    Profile ears;
    Noise noise(lab.seed);
    Mono mill(N);
    float low = 0;
    for (int i = 0; i < N; ++i) {
        low += .21f * (noise.next() - low);
        mill[i] = .3f * low * (1 + .36f * std::sin(tau * 2 * i / SR));
    }
    auto pawl = knock(417, .12f, lab.seed);
    for (int i = SR / 12; i < N - int(pawl.size()); i += SR / 6)
        for (int j = 0; j < int(pawl.size()); ++j)
            mill[i + j] += .5f * pawl[j];
    // Crossfade the input between successive filters. Carry every FIR tail
    // across frame boundaries as the player's aim sweeps left and right.
    constexpr int hop = SR / 50;
    for (int s = 0; s < 2; ++s) {
        Mono window(2 * hop);
        for (int t = 0; t <= N; t += hop) {
            float yaw = 100 * std::sin(tau * t / N);
            for (int i = -hop; i < hop; ++i) {
                float w = 1 - std::abs(i) / float(hop);
                window[hop + i] = (t + i >= 0 && t + i < N) ? mill[t + i] * w : 0;
            }
            binaural(lab.audio[s], window, ears.at(s ? -yaw : 0), t - hop);
        }
    }
    const auto &b = lab.audio[1];
    require(energy(b.r, SR / 2, SR) > energy(b.l, SR / 2, SR) &&
                energy(b.l, SR * 5 / 2, SR) > energy(b.r, SR * 5 / 2, SR),
            "Head turn direction");
    lab.stat("Yaw range", "deg", 0, 200);
    lab.stat("Pose update rate", "Hz", 0, SR / hop);
    lab.match = true;
}

enum Speaker { FL, FR, FC, LFE, BL, BR, Channels };
using Bed = std::array<Mono, Channels>;
Bed route(uint32_t seed) {
    // WAVEFORMATEXTENSIBLE order, full-range speakers plus a dedicated boom.
    Bed bed;
    for (auto &x : bed)
        x.resize(N);
    const Speaker order[] = {FL, FC, FR, BR, BL, FC};
    for (int j = 0; j < 6; ++j) {
        auto src = rattle(seed);
        int start = SR / 5 + j * SR * 3 / 5;
        for (int i = 0; i < int(src.size()); ++i)
            bed[order[j]][start + i] = src[i] * .58f;
        if (j == 5)
            for (int i = 0; i < SR * 7 / 10; ++i) {
                float t = i / float(SR);
                bed[LFE][start + i] =
                    .45f * std::sin(tau * 65 * t) * std::min(1.f, t * 130) * std::exp(-10 * t);
            }
        for (int c = 0; c < Channels; ++c)
            require((energy(bed[c], start, int(src.size())) > 0) == (c == order[j] || (j == 5 && c == LFE)),
                    "Unexpected 5.1 channel activity");
    }
    for (auto &ch : bed)
        for (float &v : ch) {
            require(std::abs(v) < 1, "5.1 clipping");
            v = std::round(v * 32767) / 32767;
        }
    return bed;
}
void outputs(Lab &lab) {
    auto bed = route(lab.seed);
    Profile profile;
    const float angles[] = {30, -30, 0, 0, 120, -120};
    const float trim = .70710678f;
    for (int i = 0; i < N; ++i) {
        lab.audio[0].l[i] = bed[FL][i] + trim * (bed[FC][i] + bed[BL][i]);
        lab.audio[0].r[i] = bed[FR][i] + trim * (bed[FC][i] + bed[BR][i]);
    }
    for (int c = 0; c < Channels; ++c)
        if (c != LFE)
            binaural(lab.audio[1], bed[c], profile.at(angles[c]), 0);
    for (auto &track : lab.audio)
        add(track, bed[LFE], 0, .64f);
    lab.stat("Speaker layout", "count", 2, Channels);
    lab.stat("Speaker filters", "count", 0, Channels - 1);
    lab.match = true;
}
} // namespace

void surround(const std::string &path, uint32_t seed) {
    auto bed = route(seed);
    std::ofstream file(path, std::ios::binary);
    auto u16 = [&](uint16_t x) {
        file.put(char(x & 255));
        file.put(char(x >> 8));
    };
    auto u32 = [&](uint32_t x) {
        u16(x & 65535);
        u16(x >> 16);
    };
    constexpr uint32_t bytes = N * Channels * 2;
    file.write("RIFF", 4);
    u32(bytes + 60);
    file.write("WAVEfmt ", 8);
    u32(40);
    u16(0xfffe);
    u16(Channels);
    u32(SR);
    u32(SR * Channels * 2);
    u16(Channels * 2);
    u16(16);
    u16(22);
    u16(16);
    u32(0x3f);
    // PCM GUID 00000001-0000-0010-8000-00aa00389b71
    u32(1);
    u16(0);
    u16(16);
    u32(0xaa000080);
    u32(0x719b3800);
    file.write("data", 4);
    u32(bytes);
    for (int i = 0; i < N; ++i)
        for (const auto &ch : bed)
            u16(uint16_t(std::lround(ch[i] * 32767)));
    file.close();
    require(file.good(), "Cannot save 5.1 output");
}
void spatial(Lab &lab) {
    switch (lab.id) {
    case 642:
    case 643:
    case 644:
        localization(lab);
        break;
    case 645:
        flyby(lab);
        break;
    case 646:
        perspective(lab);
        break;
    case 647:
        waterfall(lab);
        break;
    case 648:
        turn(lab);
        break;
    case 649:
        outputs(lab);
        break;
    default:
        throw std::runtime_error("Unexpected spatial test");
    }
}
} // namespace acoustics
