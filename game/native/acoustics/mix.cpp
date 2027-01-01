#include "audio.h"
#include <condition_variable>
#include <mutex>
#include <thread>

namespace acoustics {
namespace {
using Clock = std::chrono::steady_clock;
constexpr int block = 256, blocks = N / block;
static_assert(N % block == 0);
double elapsed(Clock::time_point a, Clock::time_point b) {
    return std::chrono::duration<double, std::micro>(b - a).count();
}

// The intervals below cover the actual kernels that wrote the two recordings.
// A sample is one matching block (or one matching edit) in the four-second run.
struct Times {
    std::vector<double> us[2];
    explicit Times(int n = blocks) : us{std::vector<double>(n), std::vector<double>(n)} {}
    void report(Lab &lab, const char *name) { lab.samples(name, "us", std::move(us[0]), std::move(us[1])); }
};
template <class Kernel> void paired(Lab &lab, const char *name, Kernel fn, int count = blocks) {
    Times times(count);
    for (int k = 0; k < count; ++k) {
        for (int pass = 0; pass < 2; ++pass) {
            int s = (k & 1) ^ pass;
            auto start = Clock::now();
            fn(s, k);
            times.us[s][k] = elapsed(start, Clock::now());
        }
    }
    times.report(lab, name);
}

float sq(float x) {
    return x * x;
}
float ramp(float x) {
    return std::clamp(x, 0.f, 1.f);
}

// A mechanical drone, with a slow rotor and an air valve.
Mono pump(uint32_t seed) {
    Mono m(N);
    Noise noise(seed);
    float low = 0, mid = 0, high = 0;
    for (int i = 0; i < N; ++i) {
        float t = i / float(SR), a = 83.f * tau * t + 1.1f * std::sin(tau * 1.7f * t);
        float w = noise.next();
        low += .02f * (w - low);
        mid += .32f * (w - mid);
        high += .09f * (mid - high);
        float flutter = .78f + .21f * std::sin(.08f * a);
        m[i] = flutter * (.15f * std::sin(a) + .06f * std::sin(2 * a) + .24f * low +
                          (.29f + .11f * std::sin(4 * t)) * (mid - high));
    }
    return m;
}

// Short, double-pulsed warning transducer.
Mono alert(float hz) {
    Mono m(SR / 2);
    for (int i = 0; i < (int)m.size(); ++i) {
        float t = (i % (SR / 4)) / float(SR), a = hz * tau * t;
        m[i] = ramp(t * 250) * ramp((.15f - t) * 28) * (.46f * std::sin(a) + .07f * std::sin(2 * a));
    }
    return m;
}

void priority(Lab &lab) {
    Mono machinery = pump(lab.seed), beacon = alert(1200);
    double risk[2] = {}, other[2] = {};
    // Two carts sound their horns at the same distance. Their relative
    // velocities, not their pan or loudness, determine closest approach.
    for (int s : {0, 1}) {
        add(lab.audio[s], machinery);
        for (int k = 0; k < 4; ++k) {
            for (int direction : {-1, 1}) {
                float x = 6.f * direction, z = 4.f;
                float vx = k < 2 ? 9.f : -9.f, vz = -6.f;
                float hit = -(x * vx + z * vz) / (sq(vx) + sq(vz));
                bool hazard = hit > 0 && hit < 1 && sq(x + vx * hit) + sq(z + vz * hit) < 1;
                float gain = .56f * (s && !hazard ? .095f : 1.f);
                add(lab.audio[s], beacon, .38f + k * .9f, gain, direction * .91f);
                double &energy = hazard ? risk[s] : other[s];
                for (float sample : beacon)
                    energy += sq(gain * sample);
            }
        }
    }
    require(risk[0] == risk[1] && other[0] == risk[0] && other[1] < risk[1] * .02, "Cart warning priority");
    lab.stat("Threat power share", "%", 100 * risk[0] / (risk[0] + other[0]),
             100 * risk[1] / (risk[1] + other[1]));
}

// Unity at the alarm frequency. Subtracting this band from the pump leaves
// a notch whose depth follows the same detector as the broad-band version.
void duck(Lab &lab) {
    Mono motor = pump(lab.seed), horn = alert(1200);
    const float omega = tau * 1200 / SR, alpha = std::sin(omega) / (2 * 1.1f);
    const float b = alpha / (1 + alpha), p = 2 * std::cos(omega) / (1 + alpha), q = (1 - alpha) / (1 + alpha);
    double retained[2] = {};
    for (int side : {0, 1}) {
        float env = 0, y1 = 0, y2 = 0, bass = 0, kept = 0;
        double input = 0, output = 0;
        for (int i = 0; i < N; ++i) {
            int phase = i % SR - SR / 3;
            float key = phase >= 0 && phase < (int)horn.size() ? horn[phase] : 0;
            float detector = std::abs(key);
            env += (detector > env ? .029f : .00022f) * (detector - env);
            float band = b * (motor[i] - (i >= 2 ? motor[i - 2] : 0.f)) + p * y1 - q * y2;
            y2 = y1;
            y1 = band;
            float reduction = .88f * ramp(env * 3);
            float bed = motor[i] - reduction * (side ? band : motor[i]);
            lab.audio[side].l[i] = lab.audio[side].r[i] = bed + .39f * key;
            bass += .015f * (motor[i] - bass);
            kept += .015f * (bed - kept);
            if (reduction > .8f) {
                input += sq(bass);
                output += sq(kept);
            }
        }
        retained[side] = 100 * std::sqrt(output / input);
    }
    require(retained[0] < 25 && retained[1] > 80, "Narrow duck should preserve the bass");
    lab.stat("Bass retained", "%", retained[0], retained[1]);
}

// Source tape shared across both sides. A falling-stone bed, with one dry
// strike repeated from different parts of the excavation.
Mono quarry(uint32_t seed) {
    Mono source(N + 2 * SR);
    Noise rng(seed);
    float low = 0;
    for (float &v : source) {
        float w = rng.next();
        low += .16f * (w - low);
        v = .028f * w + .085f * low;
    }
    for (int start = 0; start < (int)source.size() - SR / 2; start += 1900 + int(1700 * rng.next())) {
        float pitch = 900 + rng.next() * 630;
        float length = .08f + .056f * rng.next();
        auto hit = knock(pitch, length, rng.state);
        float gain = .32f + .29f * rng.next();
        for (int i = 0; i < (int)hit.size(); ++i)
            source[start + i] += gain * hit[i];
    }
    return source;
}

void lod(Lab &lab) {
    Mono source = quarry(lab.seed), coarse(source.size() / 4);
    // Bake one quarter-rate representation per source before playback.
    // A 33-tap windowed sinc limits aliasing at the lower sample rate.
    std::array<float, 33> taps{};
    for (int j = -16; j <= 16; ++j) {
        float tap = j ? std::sin(.1f * tau * j) / (.5f * tau * j) : .2f;
        taps[j + 16] = tap * (.5f + .5f * std::cos(tau * j / 32));
    }
    for (int i = 4; i < (int)coarse.size() - 4; ++i)
        for (int j = -16; j <= 16; ++j)
            coarse[i] += source[i * 4 + j] * taps[j + 16];
    int voices[2] = {};
    paired(lab, "Mix block", [&](int s, int k) {
        std::array<float, block / 4 + 1> farL{}, farR{};
        for (int v = 0; v < 32; ++v) {
            float distance = v < 4 ? 4.f + v : 18.f + v * .64f;
            float gain = 1.f / (1 + distance * .065f);
            float pan = (v * 11 % 31) / 30.f;
            float gl = gain * std::sqrt(1 - pan), gr = gain * std::sqrt(pan);
            int pos = k * block + 4096 + v * 2716;
            if (s && distance > 15) {
                for (int j = 0; j <= block / 4; ++j) {
                    farL[j] += gl * coarse[pos / 4 + j];
                    farR[j] += gr * coarse[pos / 4 + j];
                }
                continue;
            }
            if (!k)
                ++voices[s];
            for (int j = 0; j < block; ++j) {
                int i = pos + j;
                float value = source[i] + .45f * source[i - 587 - v] + .31f * source[i - 1541 - 5 * v] -
                              .22f * source[i - 3557 - v];
                lab.audio[s].l[k * block + j] += gl * value;
                lab.audio[s].r[k * block + j] += gr * value;
            }
        }
        // Interpolate the sum once, taking the next block's first sample
        // as the right endpoint. This also avoids a seam at every boundary.
        if (s)
            for (int j = 0; j < block; ++j) {
                int i = j / 4;
                float frac = .25f * (j % 4);
                lab.audio[s].l[k * block + j] += farL[i] + frac * (farL[i + 1] - farL[i]);
                lab.audio[s].r[k * block + j] += farR[i] + frac * (farR[i + 1] - farR[i]);
            }
    });
    require(voices[0] == 32 && voices[1] == 4 && lab.audio[0].l != lab.audio[1].l, "Audio LOD distance");
    lab.match = true;
    lab.stat("Full rate voices", "count", voices[0], voices[1]);
}

// A two-cell masonry wall straddles a chunk seam. Air transmits 1 and a
// solid cell transmits 0.33. Straight paths here isolate propagation cost.
struct Wall {
    static constexpr int width = 48, height = 24, depth = 32;
    uint8_t cells[depth][height][width]{};
    Wall() {
        for (auto &plane : cells)
            for (auto &row : plane)
                row[23] = row[24] = 1;
    }
    void cut(int y, int z, int solid) { cells[z][y][23] = cells[z][y][24] = solid; }
    // 144 sight lines from a moving listener to a distributed source.
    float aperture(int k) const {
        float start = 16 + 12 * std::cos(tau * k / blocks), result = 0;
        for (int dz = -6; dz < 6; ++dz)
            for (int dy = -6; dy < 6; ++dy) {
                int count = 0;
                for (int x = 0; x < width; ++x) {
                    float f = x / float(width - 1);
                    int y = int(12.5f + f * dy), z = int(start + (16 + dz - start) * f);
                    count += cells[z][y][x];
                }
                result += count == 0 ? 1.f : count == 1 ? .33f : .1089f;
            }
        return result / 144;
    }
};

struct Opening {
    float pressure = .1089f, low = 0;
    void render(Stereo &out, const Mono &source, int first, int count, float target) {
        float gain = pressure, increment = (target - pressure) / count;
        for (int i = first; i < first + count; ++i) {
            gain += increment;
            low += (.03f + .97f * gain) * (source[i] - low);
            out.l[i] = out.r[i] = gain * low;
        }
        pressure = target;
    }
};

class Worker {
    const Wall &wall;
    std::mutex lock;
    std::condition_variable changed;
    int job = -1;
    float value = 0;
    bool exit = false;
    std::thread thread;

    void run() {
        std::unique_lock<std::mutex> guard(lock);
        for (;;) {
            changed.wait(guard, [&] { return exit || job >= 0; });
            if (exit)
                return;
            int index = job;
            guard.unlock();
            float result = wall.aperture(index);
            guard.lock();
            value = result;
            job = -1;
            changed.notify_one();
        }
    }

  public:
    explicit Worker(const Wall &w) : wall(w), thread([this] { run(); }) {}
    ~Worker() {
        {
            std::lock_guard<std::mutex> guard(lock);
            exit = true;
            changed.notify_one();
        }
        thread.join();
    }
    void request(int k) {
        std::lock_guard<std::mutex> guard(lock);
        require(job < 0, "Overwriting a pending propagation request");
        job = k;
        changed.notify_one();
    }
    float wait() {
        std::unique_lock<std::mutex> guard(lock);
        changed.wait(guard, [&] { return job < 0; });
        return value;
    }
};

void async_update(Lab &lab) {
    Wall wall;
    for (int y = 8; y < 16; ++y)
        for (int z = 12; z < 20; ++z)
            wall.cut(y, z, 0);
    Worker worker(wall);
    Mono source = pump(lab.seed);
    Times callback, total;
    Opening states[2];
    std::array<float, blocks> gains[2]{};
    // Process runs of 25 blocks so the worker can overlap the current mix
    // without competing against the other side's timing pass.
    constexpr int span = 25;
    static_assert(blocks % span == 0);
    for (int i = 0; i < blocks; i += span) {
        for (int pass = 0; pass < 2; ++pass) {
            int s = pass ^ ((i / span) & 1);
            auto request = Clock::now();
            if (s)
                worker.request(i);
            for (int k = i; k < i + span; ++k) {
                auto submitted = request;
                float gain = 0;
                // Only the offline sequencer waits. Charge dispatch, overlap
                // and any stall to the separate request-to-output series.
                if (s) {
                    gain = worker.wait();
                    if (k + 1 < i + span) {
                        request = Clock::now();
                        worker.request(k + 1);
                    }
                }
                auto start = Clock::now();
                if (!s)
                    gain = wall.aperture(k);
                states[s].render(lab.audio[s], source, k * block, block, gain);
                auto stop = Clock::now();
                callback.us[s][k] = elapsed(start, stop);
                total.us[s][k] = elapsed(s ? submitted : start, stop);
                gains[s][k] = gain;
            }
        }
    }
    require(gains[0] == gains[1] && gains[1][0] < .5f && gains[1][blocks / 4] > .9f, "Worker aperture");
    lab.stat("Worker requests", "count", 0, gains[1].size());
    callback.report(lab, "Mixer block");
    total.report(lab, "Request to output");
}

// Per chunk, retain the number of solid cells along every parallel X ray.
// A hole spanning a seam changes two bricks. No derived value depends on
// a neighbor until the query sums the six contributions for a complete ray.
struct Columns {
    static constexpr int edge = 8, nx = Wall::width / edge, ny = Wall::height / edge, nz = Wall::depth / edge;
    using Brick = std::array<int, edge * edge>;
    std::array<Brick, nx * ny * nz> data{};
    static int key(int x, int y, int z) { return (z * ny + y) * nx + x; }
    void rebuild(const Wall &w, int x, int y, int z) {
        auto &b = data[key(x, y, z)];
        b.fill(0);
        for (int v = 0; v < edge; ++v)
            for (int u = 0; u < edge; ++u)
                for (int dx = 0; dx < edge; ++dx)
                    b[v * edge + u] += w.cells[z * edge + v][y * edge + u][x * edge + dx];
    }
    int full(const Wall &w) {
        for (int z = 0; z < nz; ++z)
            for (int y = 0; y < ny; ++y)
                for (int x = 0; x < nx; ++x)
                    rebuild(w, x, y, z);
        return int(data.size());
    }
    int edit(Wall &w, int y, int z, bool close, bool dirty) {
        w.cut(y, z, close);
        if (!dirty)
            return full(w);
        int count = 0;
        for (int x = 23 / edge; x <= 24 / edge; ++x) {
            rebuild(w, x, y / edge, z / edge);
            ++count;
        }
        return count;
    }
    float transmission() const {
        float pressure = 0;
        for (int z = 13; z < 19; ++z)
            for (int y = 7; y < 17; ++y) {
                int solid = 0;
                for (int x = 0; x < nx; ++x)
                    solid += data[key(x, y / edge, z / edge)][z % edge * edge + y % edge];
                pressure += std::pow(.33f, solid);
            }
        return pressure / 60;
    }
};

void incremental(Lab &lab) {
    Wall walls[2];
    Columns cache[2];
    Opening states[2];
    constexpr int edits = 120;
    float target[2][edits]{};
    int counts[2]{};
    for (int s : {0, 1})
        cache[s].full(walls[s]);
    Times time(edits);
    for (int k = 0; k < edits; ++k) {
        int cell = k % 60, y = 7 + cell % 10, z = 13 + cell / 10;
        for (int pass = 0; pass < 2; ++pass) {
            int s = pass ^ (k & 1);
            auto start = Clock::now();
            counts[s] += cache[s].edit(walls[s], y, z, k >= 60, s);
            time.us[s][k] = elapsed(start, Clock::now());
            target[s][k] = cache[s].transmission();
        }
        require(cache[0].data == cache[1].data, "Dirty aperture differs from full rebuild");
    }
    Mono source = quarry(lab.seed);
    for (int s : {0, 1}) {
        require(target[s][59] == 1 && target[s][119] < .12f, "Wall edit endpoints");
        for (int k = 0; k < edits; ++k)
            states[s].render(lab.audio[s], source, k * (N / edits), N / edits, target[s][k]);
    }
    lab.stat("Chunks per edit", "count", counts[0] / edits, counts[1] / edits);
    time.report(lab, "Edit and rebuild");
}

// A rockfall recorded from the center of a mine. Each emitter has a dry
// track. Sectors sum their members before applying a shared delay and pan.
struct Sector {
    std::vector<int> members;
    float left = 0, right = 0;
    int delay = 0;
    std::array<float, 2048> history{};
    void render(Stereo &out, const std::vector<Mono> &tape, int first) {
        std::array<float, block> sum{};
        for (int v : members)
            for (int i = 0; i < block; ++i)
                sum[i] += tape[v][first + i];
        for (int i = 0; i < block; ++i) {
            int j = first + i;
            history[j % 2048] = sum[i];
            float pressure = sum[i] + .56f * history[(j + 2048 - delay) % 2048];
            out.l[j] += left * pressure;
            out.r[j] += right * pressure;
        }
    }
};

void clusters(Lab &lab) {
    constexpr int voices = 48;
    Noise rng(lab.seed);
    std::vector<Mono> tracks(voices, Mono(N));
    std::vector<Sector> sectors[2] = {std::vector<Sector>(voices), std::vector<Sector>(4)};
    std::array<float, voices> x{}, z{};
    for (int v = 0; v < voices; ++v) {
        x[v] = (v % 2 ? -1.f : 1.f) * (.3f + 11.f * (v % 12) / 11.f);
        z[v] = 2 + int(v / 12) * 2.5f;
        float hz = 935.f + rng.next() * 630;
        auto clip = knock(hz, .19f, rng.state);
        // The first and last loose stones land near the center.
        int start = v == 0 ? SR / 4 : v == 1 ? (N - 25000) : int(SR * (1.8f + 1.06f * rng.next()));
        float gain = 1;
        for (int bounce = 0; bounce < 3; ++bounce) {
            for (int i = 0; i < (int)clip.size() && start + i < N; ++i)
                tracks[v][start + i] += gain * clip[i];
            start += 6900 / (bounce + 1);
            gain *= .44f;
        }
        sectors[0][v].members.push_back(v);
        sectors[1][(x[v] < 0) + 2 * (z[v] > 5)].members.push_back(v);
    }
    for (auto &list : sectors) {
        int sources = 0;
        for (auto &group : list) {
            float px = 0, pz = 0;
            require(!group.members.empty(), "Empty emitter sector");
            for (int v : group.members) {
                ++sources;
                px += x[v];
                pz += z[v];
            }
            px /= group.members.size();
            pz /= group.members.size();
            float distance = std::hypot(px, pz), pan = px / distance;
            float gain = 3.f / (distance + 3);
            group.left = gain * std::sqrt(.5f - .5f * pan);
            group.right = gain * std::sqrt(.5f + .5f * pan);
            group.delay = int((.039f - distance / 500) * SR);
            require(group.delay > 0 && group.delay < 2048, "Invalid echo path");
        }
        require(sources == voices, "Lost debris tracks");
    }
    paired(lab, "Mix block", [&](int s, int k) {
        for (auto &group : sectors[s])
            group.render(lab.audio[s], tracks, k * block);
    });
    lab.stat("Spatial voices", "count", sectors[0].size(), sectors[1].size());
    lab.match = true;
}

// A bounded trace buffer allocated before playback. Read it back only after
// the last block. Each sample records a real voice invocation, including its
// identity, start offset and cost on the thread doing the rendering.
struct Trace {
    int sample, voice;
    double us;
};
void profile(Lab &lab) {
    constexpr int steps = 5, stage = blocks / steps;
    static_assert(blocks % steps == 0);
    Mono data = quarry(lab.seed);
    std::vector<Trace> log;
    log.reserve(stage * (32 + 64 + 128 + 256 + 512));
    Times times;
    for (int k = 0; k < blocks; ++k) {
        int n = 32 << (k / stage);
        for (int pass = 0; pass < 2; ++pass) {
            int s = pass ^ (k & 1);
            auto &output = lab.audio[s];
            auto start = Clock::now();
            for (int v = 0; v < n; ++v) {
                auto t = s ? Clock::now() : start;
                int pos = (v * 7717) % (2 * SR);
                float pan = float((v * 47) % 128) / 128, scale = 1 / std::sqrt(float(n));
                float left = std::sqrt(1 - pan) * scale, right = std::sqrt(pan) * scale;
                for (int j = k * block; j < (k + 1) * block; ++j) {
                    float value = data[j + pos];
                    output.l[j] += value * left;
                    output.r[j] += value * right;
                }
                if (s)
                    log.push_back({k * block, v, elapsed(t, Clock::now())});
            }
            times.us[s][k] = elapsed(start, Clock::now());
        }
    }
    std::vector<int> counts(blocks);
    double cost = 0;
    for (auto entry : log) {
        require(entry.voice == counts[entry.sample / block]++ && entry.us >= 0, "Invalid voice trace");
        cost += entry.us;
    }
    int missed[2]{};
    for (int k = 0; k < blocks; ++k) {
        require(counts[k] == (32 << (k / stage)) && cost > 0, "Incomplete profiler trace");
        for (int s : {0, 1})
            if (times.us[s][k] > 1e6 * block / SR)
                ++missed[s];
    }
    lab.stat("Trace entries", "count", 0, log.size());
    lab.stat("Trace payload", "B", 0, log.size() * sizeof(Trace));
    lab.stat("Over budget", "blocks", missed[0], missed[1]);
    times.report(lab, "Mix block");
}

struct Output {
    float background, warning;
    bool mono;
    float left, right;

    void render(Stereo &dest, const Mono &room, const Stereo &calls) const {
        for (int i = 0; i < N; ++i) {
            float l = room[i] * background + calls.l[i] * warning;
            float r = room[i] * background + calls.r[i] * warning;
            if (mono)
                l = r = .5f * (l + r);
            dest.l[i] = left * l;
            dest.r[i] = right * r;
        }
    }
};

void access(Lab &lab) {
    Mono room = pump(lab.seed);
    Stereo calls;
    Mono cue = alert(980);
    for (int n = 0; n < 4; ++n)
        add(calls, cue, .35f + n * .9f, .4f, n % 2 ? -1 : 1);
    // Use known playback sensitivities to match both modeled channels to
    // the quieter side. This is an example preset, not a hardware test.
    const std::array<float, 2> sensitivity{1, .7f};
    float reference = std::min(sensitivity[0], sensitivity[1]);
    const Output configs[2] = {{1, 1, false, 1, 1},
                               {.24f, 2, true, reference / sensitivity[0], reference / sensitivity[1]}};
    double heard[2]{};
    for (int s : {0, 1}) {
        auto &out = lab.audio[s];
        configs[s].render(out, room, calls);
        double all = 0, inLeft = 0;
        for (int i = 0; i < N; ++i) {
            out.l[i] *= sensitivity[0];
            out.r[i] *= sensitivity[1];
            if (calls.r[i] != 0) {
                float alertOnly =
                    out.l[i] - configs[s].background * room[i] * configs[s].left * sensitivity[0];
                inLeft += sq(alertOnly);
                all += sq(calls.r[i]);
            }
        }
        heard[s] = 100 * std::sqrt(inLeft / all);
    }
    require(heard[0] == 0 && std::abs(heard[1] - 70) < .1 && lab.audio[1].l == lab.audio[1].r,
            "Mono cue routing");
    lab.stat("R cue in left ear", "%", heard[0], heard[1]);
}

} // namespace

void mix(Lab &lab) {
    switch (lab.id) {
    case 672:
        priority(lab);
        break;
    case 673:
        duck(lab);
        break;
    case 674:
        lod(lab);
        break;
    case 675:
        async_update(lab);
        break;
    case 676:
        incremental(lab);
        break;
    case 677:
        clusters(lab);
        break;
    case 678:
        profile(lab);
        break;
    case 679:
        access(lab);
        break;
    default:
        require(false, "Unknown audio mix test");
    }
    bool same = lab.audio[0].l == lab.audio[1].l && lab.audio[0].r == lab.audio[1].r;
    require(same == (lab.id == 675 || lab.id == 676 || lab.id == 678), "Audio equivalence check failed");
}
} // namespace acoustics
