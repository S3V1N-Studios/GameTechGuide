// Isolated graph created by runner.py. Do not connect to a desktop, device or session manager.
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <pipewire/filter.h>
#include <pipewire/pipewire.h>
#include <string>
#include <unistd.h>
#include <vector>

namespace {
constexpr int rate = 48000, frames = 4 * rate;
using Clock = std::chrono::steady_clock;
struct Block {
    Clock::time_point start;
    uint64_t position;
    int64_t duration_ns;
    int returned = -1;
    bool xrun, sent;
    unsigned differences = 0;
};
struct Probe {
    void *out[2], *monitor[2];
    std::atomic<bool> armed{false}, finished{false}, failed{false};
    int q, cycle = 0;
    std::vector<Block> blocks;
    std::array<int16_t, 2 * frames> pcm;
    float sample(int id, int ch, int offset) const {
        // One unmistakable stereo calibration pulse per packet. The rest is
        // the actual valley PCM, with room above its peak for this marker.
        if (!offset)
            return (ch ? -1.f : 1.f) * (.5f + id / 4096.f);
        return pcm[2 * (id * q + offset) + ch] / 131072.f;
    }
};

void callback(void *data, spa_io_position *pos) {
    auto &p = *static_cast<Probe *>(data);
    auto now = Clock::now();
    const auto &clock = pos->clock;
    if (clock.duration != unsigned(p.q) || clock.rate.num != 1 || clock.rate.denom != rate ||
        clock.flags & SPA_IO_CLOCK_FLAG_FREEWHEEL) {
        p.failed = true;
        return;
    }
    float *in[2], *out[2];
    for (int ch : {0, 1}) {
        in[ch] = static_cast<float *>(pw_filter_get_dsp_buffer(p.monitor[ch], p.q));
        out[ch] = static_cast<float *>(pw_filter_get_dsp_buffer(p.out[ch], p.q));
    }
    bool active = p.armed && !p.finished;
    if (active) {
        auto &b = p.blocks[p.cycle];
        b.start = now;
        b.position = clock.position;
        b.xrun = clock.flags & SPA_IO_CLOCK_FLAG_XRUN_RECOVER;
        b.sent = out[0] && out[1];
        if (in[0] && in[1] && in[0][0] >= .5f && in[0][0] < 1.f) {
            int id = std::lround((in[0][0] - .5f) * 4096);
            if (id < frames / p.q) {
                b.returned = id;
                for (int ch : {0, 1})
                    for (int i = 0; i < p.q; ++i)
                        b.differences += in[ch][i] != p.sample(id, ch, i);
            }
        }
    }
    for (int ch : {0, 1})
        if (out[ch]) {
            if (active && p.cycle < frames / p.q) {
                for (int i = 0; i < p.q; ++i)
                    out[ch][i] = p.sample(p.cycle, ch, i);
            } else
                std::fill_n(out[ch], p.q, 0.f);
        }
    if (active) {
        p.blocks[p.cycle].duration_ns =
            std::chrono::duration_cast<std::chrono::nanoseconds>(Clock::now() - now).count();
        if (++p.cycle == int(p.blocks.size()))
            p.finished = true;
    }
}

void *port(pw_filter *filter, pw_direction direction, const char *name) {
    return pw_filter_add_port(
        filter, direction, PW_FILTER_PORT_FLAG_MAP_BUFFERS, 1,
        pw_properties_new(PW_KEY_FORMAT_DSP, "32 bit float mono audio", PW_KEY_PORT_NAME, name, nullptr),
        nullptr, 0);
}
} // namespace

int main(int argc, char **argv) {
    if (argc != 2 || !getenv("PIPEWIRE_REMOTE") || std::string(getenv("PIPEWIRE_REMOTE")) != "voxel-private")
        return 1;
    Probe p{};
    p.q = std::atoi(argv[1]);
    if ((p.q != 128 && p.q != 512) || !std::ifstream("valley.pcm", std::ios::binary)
                                           .read(reinterpret_cast<char *>(p.pcm.data()), sizeof(p.pcm)))
        return 1;
    p.blocks.resize(frames / p.q + rate / p.q / 2); // drain for half a second
    pw_init(nullptr, nullptr);
    auto loop = pw_main_loop_new(nullptr);
    pw_filter_events events{};
    events.version = PW_VERSION_FILTER_EVENTS;
    events.process = callback;
    auto filter = pw_filter_new_simple(pw_main_loop_get_loop(loop), "Echo",
                                       pw_properties_new(PW_KEY_NODE_NAME, "Echo", PW_KEY_NODE_AUTOCONNECT,
                                                         "false", PW_KEY_NODE_WANT_DRIVER, "true", nullptr),
                                       &events, &p);
    if (!filter)
        return 1;
    for (int ch : {0, 1}) {
        p.out[ch] = port(filter, PW_DIRECTION_OUTPUT, ch ? "right" : "left");
        p.monitor[ch] = port(filter, PW_DIRECTION_INPUT, ch ? "return_right" : "return_left");
        if (!p.out[ch] || !p.monitor[ch])
            return 1;
    }
    if (pw_filter_connect(filter, PW_FILTER_FLAG_RT_PROCESS, nullptr, 0) < 0)
        return 1;
    while (!p.finished && !p.failed) {
        pw_loop_iterate(pw_main_loop_get_loop(loop), 20);
        if (!p.armed && access("ready", F_OK) == 0)
            p.armed = true;
    }
    pw_filter_destroy(filter);
    pw_main_loop_destroy(loop);
    pw_deinit();
    if (p.failed)
        return 1;
    for (auto &b : p.blocks) {
        auto ns = std::chrono::duration_cast<std::chrono::nanoseconds>(b.start - p.blocks.front().start);
        std::cout << ns.count() << '\t' << b.position - p.blocks.front().position << '\t' << b.sent << '\t'
                  << b.returned << '\t' << b.xrun << '\t' << b.differences << '\t' << b.duration_ns << '\n';
    }
}
