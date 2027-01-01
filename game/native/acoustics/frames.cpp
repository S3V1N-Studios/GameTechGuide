#include "../voxel/runtime.h"
#include "route.h"
#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iomanip>
#include <iostream>
#include <memory>
#include <numeric>

namespace acoustics {
std::function<void(int)> make_callback(int site, uint32_t seed, int voices);

namespace {
constexpr int ticks = 4 * 60;
using Clock = std::chrono::steady_clock;

double ms(Clock::time_point begin, Clock::time_point end) {
    return std::chrono::duration<double, std::milli>(end - begin).count();
}

struct Frame {
    int changed;
    double edit, mix, submit, gpu, wall;
};

std::unique_ptr<vox::Landscape> build(const vox::Grid &grid) {
    return std::make_unique<vox::Landscape>(vox::triangles(vox::faces(grid)));
}

// Run serially to measure the frame budget needed to mix 800 stereo samples
// on this thread. The preview's color treatment, encoding and sound device are
// outside this test. Simulation advances by 1/60 s per frame with no rate cap.
void sweep(const vox::Grid &initial, int site, const std::function<void(int)> &mix, GLuint query,
           std::vector<Frame> &frames) {
    auto world = initial;
    auto mesh = build(world);
    glFinish();
    for (int tick = 0; tick < ticks; ++tick) {
        auto begin = Clock::now();
        int changed = edit(world, site, tick);
        if (changed)
            mesh = build(world);
        auto built = Clock::now();
        if (mix)
            mix(tick);
        auto mixed = Clock::now();
        // The query covers only the main render pass. Wall time includes
        // rebuilding the shadow map on edits and waiting for the draw to finish.
        glBeginQuery(GL_TIME_ELAPSED, query);
        mesh->draw(listener(site, tick / 60.f));
        glEndQuery(GL_TIME_ELAPSED);
        auto sent = Clock::now();
        GLuint64 ns = 0;
        glGetQueryObjectui64v(query, GL_QUERY_RESULT, &ns);
        auto end = Clock::now();

        bool expected = (site == 3 || site == 7) && (tick == 60 || tick == 180);
        vox::check((changed > 0) == expected && ns > 0, "Invalid edit or GL draw time on audio route");
        frames.push_back({changed, changed ? ms(begin, built) : 0, mix ? ms(built, mixed) : 0,
                          ms(mixed, sent), ns * 1e-6, ms(begin, end)});
    }
    vox::check(world.cells == initial.cells, "Frame benchmark did not restore the edited world");
    vox::glcheck("audio frame sweep");
}

double percentile(std::vector<double> &values, int pct) {
    std::sort(values.begin(), values.end());
    return values.at((values.size() * pct + 99) / 100 - 1);
}

void report(const std::filesystem::path &folder, uint32_t seed, int voices,
            const std::vector<Frame> (&runs)[2]) {
    std::ofstream log(folder / "frames.tsv"), summary(folder / "frames-summary.tsv");
    log << "side\tseed\tvoices\tlap\tsite\ttick\tchanged_cells\tedit_ms\tmix_ms\tsubmit_ms\tdraw_gpu_"
           "ms\twall_ms\n"
        << std::fixed << std::setprecision(6);
    summary
        << "side\tseed\tvoices\tframes\tmean_fps\tlow_1pct_fps\tmedian_wall_ms\tp99_wall_ms\tmedian_mix_ms\t"
           "median_gpu_ms\tp99_gpu_ms\tmedian_submit_ms\tmedian_edit_wall_"
           "ms\twidth\theight\tcpu\tgpu\tdriver\n"
        << std::setprecision(15);

    for (int side : {0, 1}) {
        const char *name = side ? "on" : "off";
        std::vector<double> wall, mix, submit, gpu, edits;
        for (size_t i = 0; i < runs[side].size(); ++i) {
            const auto &row = runs[side][i];
            vox::check(row.changed == runs[0][i].changed, "Mismatched frame benchmark edits");
            wall.push_back(row.wall);
            gpu.push_back(row.gpu);
            mix.push_back(row.mix);
            submit.push_back(row.submit);
            if (row.changed)
                edits.push_back(row.wall);
            log << name << '\t' << seed << '\t' << (side ? voices : 0) << '\t' << i / ticks / site_count + 1
                << '\t' << sites[i / ticks % site_count] << '\t' << i % ticks << '\t' << row.changed << '\t'
                << row.edit << '\t' << row.mix << '\t' << row.submit << '\t' << row.gpu << '\t' << row.wall
                << '\n';
        }
        // Report throughput as total frames divided by total time and 1% low
        // as the same ratio for the slowest 1% of complete steps.
        const double median = percentile(wall, 50);
        const auto slow = wall.size() / 100;
        const double fps = 1000.0 * wall.size() / std::accumulate(wall.begin(), wall.end(), 0.0);
        const double low = 1000.0 * slow / std::accumulate(wall.end() - slow, wall.end(), 0.0);
        summary << name << '\t' << seed << '\t' << (side ? voices : 0) << '\t' << wall.size() << '\t' << fps
                << '\t' << low << '\t' << median << '\t' << percentile(wall, 99) << '\t'
                << percentile(mix, 50) << '\t' << percentile(gpu, 50) << '\t' << percentile(gpu, 99) << '\t'
                << percentile(submit, 50) << '\t' << percentile(edits, 50) << '\t' << vox::W << '\t' << vox::H
                << '\t' << vox::cpu_name() << '\t' << glGetString(GL_RENDERER) << '\t'
                << glGetString(GL_VERSION) << '\n';
        std::cout << "Offscreen, serial mix " << name << "  " << wall.size() << " frames  " << median
                  << " ms median  " << fps << " frames/s  " << low << " frames/s (1% low)\n";
    }
    log.close();
    summary.close();
    vox::check(log.good() && summary.good(), "Cannot save audio frame traces");
}
} // namespace

void frame_cost(const std::string &folder, uint32_t seed, int laps, int voices) {
    vox::check(laps > 0 && voices > 0, "Expected positive lap and voice counts");
    vox::Device device;
    GLuint query;
    glGenQueries(1, &query);
    std::vector<Frame> runs[2];
    for (auto &run : runs)
        run.reserve(size_t(laps) * site_count * ticks);
    for (int lap = 0; lap < laps; ++lap) {
        for (int site = 0; site < site_count; ++site) {
            auto world = location(site, seed);
            // Prepare the audio once before either sweep so synthesis cannot
            // idle the GPU selectively on the audio-on side. Tick zero resets it.
            const std::function<void(int)> callbacks[] = {{}, make_callback(site, seed, voices)};
            vox::check(bool(callbacks[1]), "Missing frame benchmark mixer");
            if (lap == 0) {
                // Warm both full passes, including edits and the mixer, and
                // check the final rendered images before collecting samples.
                std::vector<Frame> warm;
                warm.reserve(2 * ticks);
                sweep(world, site, callbacks[0], query, warm);
                auto before = vox::read_pixels();
                sweep(world, site, callbacks[1], query, warm);
                vox::check(vox::read_pixels() == before, "Audio changed the rendered scene");
            }
            for (int pass : {0, 1}) {
                int side = ((site + lap) & 1) ^ pass;
                sweep(world, site, callbacks[side], query, runs[side]);
            }
        }
    }
    glDeleteQueries(1, &query);
    report(folder, seed, voices, runs);
}
} // namespace acoustics
