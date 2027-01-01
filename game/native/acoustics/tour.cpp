#include "../voxel/runtime.h"
#include "audio.h"
#include "route.h"
#include <fstream>
#include <iomanip>
#include <iostream>
#include <memory>
#include <numeric>
namespace acoustics {
void experiment(Lab &);
Mono moving_water(uint32_t seed);
void raw(const std::string &, const Stereo &);
namespace {
using Clock = std::chrono::steady_clock;
using V = vox::V3;
constexpr int block = SR / 60, ticks = N / block;
constexpr double deadline = 1000000. / 60;
constexpr int cues[site_count] = {666, 668, 650, 624, 640, 672, 671, 656, 667, 643};
struct Voice {
    V pos;
    float l = 0, r = 0, low = 0;
    int offset;
    float low_right = 0;
};
struct Cost {
    int voices = 0, rays = 0, edits = 0;
    double edit_us = 0;
};
struct Frame {
    double us;
    Cost cost;
};
float length(const V &a) { return std::sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]); }
V between(V a, V b) { return {a[0] - b[0], a[1] - b[1], a[2] - b[2]}; }
// March a source ray in sub-cell steps. Each crossed cell contributes once.
float loss(const vox::Grid &g, V from, V delta, float distance) {
    const int steps = std::max(1, int(std::ceil(distance * 3)));
    float damp = 0;
    int previous = -1;
    for (int j = 0; j <= steps; ++j) {
        float t = j / float(steps);
        int x = int(from[0] + delta[0] * t), y = int(from[1] + delta[1] * t), z = int(from[2] + delta[2] * t);
        int at = g.index(x, y, z);
        if (at == previous)
            continue;
        previous = at;
        switch (g.get(x, y, z)) {
        case vox::Air:
            break;
        case vox::Leaf:
            damp += .045f;
            break;
        case vox::Water:
            damp += .2f;
            break;
        case vox::Glass:
            damp += .35f;
            break;
        case vox::Wood:
            damp += .9f;
            break;
        default:
            damp += 1.7f;
        }
    }
    return damp;
}
struct Scene {
    int site;
    vox::Grid grid;
    std::vector<Voice> sources;
    Stereo focus[2];
    Mono bed;
    Scene(int which, uint32_t seed, int capacity) : site(which), grid(location(site, seed)), bed(N) {
        Noise rng(seed + which * 97);
        // Source allocation and synthesis are never timed as mixer work.
        if (site == 3) {
            auto stream = moving_water(seed);
            for (auto &f : focus)
                f.l = f.r = stream;
        } else {
            Lab lab(cues[site], seed);
            experiment(lab);
            // The listening tour uses the corresponding A or B treatment. The
            // culling benchmark always mixes B, preserving its stereo cues.
            for (int side : {0, 1}) {
                if (site != 7) {
                    focus[side] = std::move(lab.audio[side]);
                    continue;
                }
                // Shift both fractures to the visible break and repair.
                for (int j = SR; j < N; ++j) {
                    int src = j - (j < 3 * SR ? 84 * SR / 100 : 93 * SR / 100);
                    if (j < 3 * SR && src >= 207 * SR / 100)
                        continue;
                    focus[side].l[j] = lab.audio[side].l[src];
                    focus[side].r[j] = lab.audio[side].r[src];
                }
            }
        }
        float pk = 0;
        for (const auto &f : focus)
            for (int j = 0; j < N; ++j)
                pk = std::max({pk, std::abs(f.l[j]), std::abs(f.r[j])});
        require(pk > 0, "Empty scene cue");
        float previous = 0;
        for (int j = 0; j < N; ++j) {
            for (auto &f : focus) {
                f.l[j] *= .75f / pk;
                f.r[j] *= .75f / pk;
            }
            previous += .15f * (rng.next() - previous);
            bed[j] = previous * .12f;
        }
        for (int k = 0; k < 9; ++k) {
            Mono click = knock(180 + 130 * (k % 5), .23f, seed + k);
            for (int j = 0; j < int(click.size()); ++j)
                bed[k * 19500 + j] += .35f * click[j];
        }
        V origin = listener(site, 2).eye;
        for (int i = 0; i < capacity; ++i) {
            V pos = emitter(site);
            if (i) {
                const float radius = (i % 5 == 0 ? 8.f : 34.f);
                for (int k = 0; k < 128; ++k) {
                    V p = {origin[0] + radius * rng.next(), origin[1] + radius * .3f * rng.next(),
                           origin[2] + radius * rng.next()};
                    if (p[0] >= 0 && p[1] >= 0 && p[2] >= 0 && grid.inside(int(p[0]), int(p[1]), int(p[2])) &&
                        grid.get(int(p[0]), int(p[1]), int(p[2])) == vox::Air) {
                        pos = p;
                        break;
                    }
                }
            }
            sources.push_back({pos, 0, 0, 0, i ? int((rng.next() + 1) * .49f * N) : 0});
        }
    }
    size_t payload() const {
        return (focus[0].l.capacity() + focus[0].r.capacity() + focus[1].l.capacity() +
                focus[1].r.capacity() + bed.capacity()) *
                   sizeof(float) +
               grid.cells.capacity() + sources.capacity() * sizeof(Voice);
    }
};
struct Mixer {
    const Scene &scene;
    vox::Grid geometry;
    std::vector<Voice> voices;
    Stereo out{block};
    explicit Mixer(const Scene &s) : scene(s), geometry(s.grid), voices(s.sources) {}
    void reset() {
        geometry.cells = scene.grid.cells;
        voices = scene.sources;
    }
    Cost render(int tick, bool cull, bool walls) {
        Cost cost;
        auto change = Clock::now();
        cost.edits = edit(geometry, scene.site, tick);
        const auto camera = listener(scene.site, tick / 60.f);
        V view = between(camera.target, camera.eye);
        float norm = std::max(.001f, std::hypot(view[0], view[2]));
        std::fill(out.l.begin(), out.l.end(), 0.f);
        std::fill(out.r.begin(), out.r.end(), 0.f);
        for (int i = 0; i < int(voices.size()); ++i) {
            auto &voice = voices[i];
            V d = between(voice.pos, camera.eye);
            float dist = length(d);
            float envelope = i ? std::max(0.f, 1 - dist / 12) : 1;
            // A zero-gain source has no residual filter state on re-entry. Its
            // playback position is absolute, independent of the number of visits.
            if (cull && !envelope && voice.l == 0 && voice.r == 0) {
                voice.low = 0;
                continue;
            }
            float barrier = walls ? loss(geometry, camera.eye, d, dist) : 0;
            cost.rays += walls;
            float pan =
                std::clamp((d[2] * view[0] - d[0] * view[2]) / (norm * std::max(dist, .01f)), -.97f, .97f);
            float k = 1 / (1 + barrier * 6.f + dist * .005f);
            float gain = (i ? .38f / std::sqrt(float(voices.size())) : 1.f) * envelope /
                         ((1 + .027f * dist) * (1 + .65f * barrier));
            float l = gain * std::sqrt(.5f - .5f * pan), r = gain * std::sqrt(.5f + .5f * pan);
            if (i == 0 && cost.edits)
                cost.edit_us = std::chrono::duration<double, std::micro>(Clock::now() - change).count();
            const auto &samples = i ? scene.bed : scene.focus[walls].l;
            int start = (voice.offset + tick * block) % N;
            // Gain ramps protect entry/exit transients when a wall changes.
            float dl = (l - voice.l) / block, dr = (r - voice.r) / block;
            for (int j = 0; j < block; ++j) {
                float sample = samples[start];
                if (++start == N)
                    start = 0;
                voice.low += k * (sample - voice.low);
                out.l[j] += voice.low * (voice.l + j * dl);
                float right = voice.low;
                if (i == 0) {
                    voice.low_right += k * (scene.focus[walls].r[tick * block + j] - voice.low_right);
                    right = voice.low_right;
                }
                out.r[j] += right * (voice.r + j * dr);
            }
            voice.l = l;
            voice.r = r;
            if (!envelope)
                voice.low = 0;
            ++cost.voices;
        }
        return cost;
    }
};
void put(const Stereo &from, Stereo &to, int base) {
    for (int j = 0; j < block; ++j) {
        int at = base + j;
        float gain = std::min({1.f, (at % N) / 480.f, (N - 1 - at % N) / 480.f});
        to.l[at] = from.l[j] * gain;
        to.r[at] = from.r[j] * gain;
    }
}
double rank(std::vector<double> a, int percent) {
    std::sort(a.begin(), a.end());
    return a.at((a.size() * percent + 99) / 100 - 1);
}
struct Player {
    Scene scene;
    Mixer mixer;
    volatile float last = 0;
    Player(int site, uint32_t seed, int count) : scene(site, seed, count), mixer(scene) {}
    void play(int tick) {
        if (!tick)
            mixer.reset();
        mixer.render(tick, true, true);
        // The frame test consumes the rendered block without playback.
        last = mixer.out.l[(tick * 37) % block] + mixer.out.r[(tick * 59) % block];
    }
};
} // namespace
std::function<void(int)> make_callback(int site, uint32_t seed, int count) {
    auto player = std::make_shared<Player>(site, seed, count);
    return [player](int tick) { player->play(tick); };
}
void tour(const std::string &dir, uint32_t seed, int laps, int voices) {
    std::ofstream log(dir + "/blocks.tsv"), summary(dir + "/summary.tsv"), sweep(dir + "/capacity.tsv");
    log << std::setprecision(12)
        << "side\tsite\tlap\ttick\tvoices_mixed\trays\tchanged_cells\tedit_to_"
           "filter_us\tblock_us\n";
    summary << std::setprecision(12)
            << "side\tseed\tlaps\tvoices\tblocks\tmedian_us\tp99_us\tmax_us\tover_"
               "budget\tmean_voices\tmean_rays\tmedian_edit_us\tworking_bytes\tcpu\n";
    sweep << std::setprecision(12) << "voices\tside\ttick\tvoices_mixed\tblock_us\n";
    std::vector<double> times[2], edits[2];
    long long mixed[2] = {}, rays[2] = {};
    size_t payload = 0;
    Stereo flat(N * site_count), immersive(N * site_count);
    for (int site = 0; site < site_count; ++site) {
        Scene scene(site, seed, voices);
        if (site == 3 || site == 7) {
            auto grid = scene.grid;
            for (int tick = 0; tick < ticks; ++tick) {
                edit(grid, site, tick);
                V origin = listener(site, tick / 60.f).eye;
                V ray = between(emitter(site), origin);
                require((loss(grid, origin, ray, length(ray)) == 0) == (tick >= 60 && tick < 180),
                        std::string("Unmatched line of sight at ") + sites[site] + " tick " +
                            std::to_string(tick));
            }
        }
        Mixer full(scene), culled(scene);
        Mixer *pair[] = {&full, &culled};
        payload = std::max(payload, scene.payload() + full.voices.capacity() * sizeof(Voice) +
                                        full.geometry.cells.capacity() + block * 2 * sizeof(float));
        // A separate baseline pass and block-for-block signal check precede timing.
        for (int tick = 0; tick < ticks; ++tick) {
            full.render(tick, false, false);
            put(full.out, flat, site * N + tick * block);
        }
        full.reset();
        for (int tick = 0; tick < ticks; ++tick) {
            auto a = full.render(tick, false, true), b = culled.render(tick, true, true);
            require(full.out.l == culled.out.l && full.out.r == culled.out.r && a.edits == b.edits,
                    "Culling changed the audio");
            put(culled.out, immersive, site * N + tick * block);
        }
        double energy = 0;
        for (int i = site * N; i < (site + 1) * N; ++i) {
            energy += std::abs(flat.l[i] - immersive.l[i]) + std::abs(flat.r[i] - immersive.r[i]);
        }
        require(energy > 1, std::string("Indistinguishable location ") + sites[site]);
        for (int lap = 1; lap <= laps; ++lap) {
            full.reset();
            culled.reset();
            for (int tick = 0; tick < ticks; ++tick) {
                Frame frames[2];
                for (int pass : {0, 1}) {
                    int s = (tick + lap + pass) % 2;
                    auto start = Clock::now();
                    Cost result = pair[s]->render(tick, s, true);
                    auto end = Clock::now();
                    frames[s] = {std::chrono::duration<double, std::micro>(end - start).count(), result};
                }
                require(full.out.l == culled.out.l && full.out.r == culled.out.r, "Timed buffers differ");
                for (int s : {0, 1}) {
                    auto f = frames[s];
                    times[s].push_back(f.us);
                    if (f.cost.edits)
                        edits[s].push_back(f.cost.edit_us);
                    mixed[s] += f.cost.voices;
                    rays[s] += f.cost.rays;
                    log << (s ? "culled" : "all") << '\t' << sites[site] << '\t' << lap << '\t' << tick
                        << '\t' << f.cost.voices << '\t' << f.cost.rays << '\t' << f.cost.edits << '\t'
                        << f.cost.edit_us << '\t' << f.us << '\n';
                }
            }
            require(full.geometry.cells == scene.grid.cells && culled.geometry.cells == scene.grid.cells,
                    "Edits not restored");
        }
    }
    for (int s : {0, 1}) {
        auto &t = times[s];
        auto missed = std::count_if(t.begin(), t.end(), [](double v) { return v > deadline; });
        require(edits[s].size() == size_t(4 * laps), "Unexpected edit schedule");
        summary << (s ? "culled" : "all") << '\t' << seed << '\t' << laps << '\t' << voices << '\t'
                << t.size() << '\t' << rank(t, 50) << '\t' << rank(t, 99) << '\t' << rank(t, 100) << '\t'
                << missed << '\t' << double(mixed[s]) / t.size() << '\t' << double(rays[s]) / t.size() << '\t'
                << rank(edits[s], 50) << '\t' << payload << '\t' << vox::cpu_name() << '\n';
        std::cout << (s ? "Culled" : "All") << "   " << rank(t, 50) << " us median  " << rank(t, 99)
                  << " us p99  " << missed << " blocks over budget\n";
    }
    for (int n : {32, 64, 128, 256, 512}) {
        Scene scene(5, seed, n);
        Mixer a(scene), b(scene);
        for (int tick = 0; tick < ticks; ++tick) {
            Frame frames[2];
            for (int pass : {0, 1}) {
                int s = (tick + pass) % 2;
                auto start = Clock::now();
                Cost c = (s ? b : a).render(tick, s, true);
                auto end = Clock::now();
                frames[s] = {std::chrono::duration<double, std::micro>(end - start).count(), c};
            }
            require(a.out.l == b.out.l && a.out.r == b.out.r, "Voice sweep mismatch");
            if (tick >= 20)
                for (int s : {0, 1})
                    sweep << n << '\t' << (s ? "culled" : "all") << '\t' << tick << '\t'
                          << frames[s].cost.voices << '\t' << frames[s].us << '\n';
        }
    }
    summary.close();
    log.close();
    sweep.close();
    require(summary.good() && log.good() && sweep.good(), "Cannot write timing logs");
    raw(dir + "/a.f32", flat);
    raw(dir + "/b.f32", immersive);
}
} // namespace acoustics
