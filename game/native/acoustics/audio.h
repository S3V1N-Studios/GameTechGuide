#pragma once
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <functional>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

namespace acoustics {
constexpr int SR = 48000, N = 4 * SR;
constexpr float tau = 6.283185307179586f;
using Mono = std::vector<float>;
struct Stereo {
    Mono l, r;
    explicit Stereo(int size = N) : l(size), r(size) {}
};
struct Noise {
    uint32_t state;
    explicit Noise(uint32_t seed) : state(seed ? seed : 1) {}
    float next() {
        state ^= state << 13;
        state ^= state >> 17;
        state ^= state << 5;
        return float(state >> 8) / 8388608.f - 1.f;
    }
};
inline void require(bool value, const std::string &why) {
    if (!value)
        throw std::runtime_error(why);
}
inline void add(Stereo &dest, const Mono &src, float seconds = 0, float gain = 1, float pan = 0) {
    int start = std::lround(seconds * SR);
    pan = std::clamp(pan, -1.f, 1.f);
    float l = gain * std::sqrt(.5f - .5f * pan), r = gain * std::sqrt(.5f + .5f * pan);
    for (int i = std::max(-start, 0); i < (int)src.size() && i + start < (int)dest.l.size(); ++i) {
        dest.l[start + i] += l * src[i];
        dest.r[start + i] += r * src[i];
    }
}
// Dry excitation with inharmonic resonances and a short grit transient.
inline Mono knock(float hz = 430, float seconds = .42f, uint32_t seed = 73) {
    Mono m(int(seconds * SR));
    Noise noise(seed);
    float low = 0;
    for (int i = 0; i < (int)m.size(); ++i) {
        float t = i / float(SR), a = t * hz * tau;
        low += .52f * (noise.next() - low);
        m[i] = std::min(1.f, t * 2500) * std::min(1.f, (m.size() - i) / 128.f) *
               ((.42f * std::sin(a) + .19f * std::sin(2.74f * a) + .11f * std::sin(4.33f * a)) *
                    std::exp(-6 * t / seconds) +
                .85f * low * std::exp(-95 * t));
    }
    return m;
}
struct Metric {
    std::string label, unit;
    double a, b;
};
struct Trials {
    std::string label, unit;
    std::vector<double> a, b;
};
struct Lab {
    int id;
    uint32_t seed;
    Stereo audio[2];
    std::vector<Metric> metrics;
    std::vector<Trials> trials;
    bool match = false; // match integrated loudness externally for timbre-only comparisons
    explicit Lab(int number, uint32_t s = 73) : id(number), seed(s) {}
    void stat(std::string name, std::string unit, double a, double b) {
        metrics.push_back({name, unit, a, b});
    }
    void samples(std::string name, std::string unit, std::vector<double> a, std::vector<double> b) {
        require(a.size() == b.size() && a.size() >= 20, "Too few trials");
        trials.push_back({name, unit, std::move(a), std::move(b)});
    }
    void time(std::string name, const std::function<void(int)> &fn, int pairs = 31, int warm = 3) {
        using Clock = std::chrono::steady_clock;
        std::vector<double> v[2];
        for (int i = -warm; i < pairs; ++i)
            for (int pass = 0; pass < 2; pass++) {
                int side = (i & 1) ^ pass;
                auto t = Clock::now();
                fn(side);
                auto stop = Clock::now();
                if (i >= 0)
                    v[side].push_back(std::chrono::duration<double, std::micro>(stop - t).count());
            }
        samples(name, "us", std::move(v[0]), std::move(v[1]));
    }
};
void paths(Lab &);   // 624-633
void echoes(Lab &);  // 634-641
void spatial(Lab &); // 642-649
void impacts(Lab &); // 650-659
void motion(Lab &);  // 660-665
void nature(Lab &);  // 666-671
void mix(Lab &);     // 672-679
} // namespace acoustics
