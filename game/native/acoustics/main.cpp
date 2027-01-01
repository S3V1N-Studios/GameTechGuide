#include "../voxel/runtime.h"
#include "audio.h"
#include "route.h"
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <set>
namespace acoustics {
using Path = std::filesystem::path;
void surround(const std::string &, uint32_t);
void tour(const std::string &, uint32_t, int, int);
void frame_cost(const std::string &, uint32_t, int, int);
void experiment(Lab &lab) {
    require(lab.id >= 624 && lab.id <= 679, "Expected a sound ID from 624 to 679");
    if (lab.id <= 633)
        paths(lab);
    else if (lab.id <= 641)
        echoes(lab);
    else if (lab.id <= 649)
        spatial(lab);
    else if (lab.id <= 659)
        impacts(lab);
    else if (lab.id <= 665)
        motion(lab);
    else if (lab.id <= 671)
        nature(lab);
    else
        mix(lab);
}
void raw(const std::string &path, const Stereo &track) {
    require(track.l.size() == track.r.size() && !track.l.empty(), "Mismatched channel lengths");
    std::ofstream file(path, std::ios::binary);
    double power = 0;
    for (int i = 0; i < int(track.l.size()); ++i) {
        float edge = std::min({1.f, i / 144.f, (track.l.size() - 1 - i) / 144.f});
        float pair[2] = {track.l[i] * edge, track.r[i] * edge};
        power += pair[0] * pair[0] + pair[1] * pair[1];
        file.write(reinterpret_cast<const char *>(pair), sizeof(pair));
    }
    file.close();
    require(file.good() && std::isfinite(power) && power > 0, "Silent, invalid or incomplete audio");
}
static void capture(const Path &folder, Lab &lab) {
    using Clock = std::chrono::steady_clock;
    auto start = Clock::now();
    experiment(lab);
    auto stop = Clock::now();
    for (int side : {0, 1}) {
        require(lab.audio[side].l.size() == N, "A case must last four seconds");
        raw((folder / (side ? "b.f32" : "a.f32")).string(), lab.audio[side]);
    }
    if (lab.id == 649)
        surround((folder / "surround.wav").string(), lab.seed);
    std::ofstream report(folder / "native.tsv");
    report << std::setprecision(15);
    std::set<std::string> seen;
    for (auto &m : lab.metrics) {
        require(seen.insert(m.label).second, "Duplicate metric " + m.label);
        report << "value\t" << m.label << '\t' << m.unit << '\t' << m.a << '\t' << m.b << '\n';
    }
    for (auto &t : lab.trials) {
        require(seen.insert(t.label).second, "Duplicate series " + t.label);
        for (size_t i = 0; i < t.a.size(); ++i)
            report << i + 1 << '\t' << t.label << '\t' << t.unit << '\t' << t.a[i] << '\t' << t.b.at(i)
                   << '\n';
    }
    report << "device\tCPU\t-\t" << vox::cpu_name() << '\t' << vox::cpu_name() << '\n';
    report.close();
    require(report.good() && !seen.empty(), "Missing or incomplete sound metrics");
    std::cout << (lab.match ? "MATCH" : "LINKED") << "  " << lab.id << "   "
              << std::chrono::duration<double, std::milli>(stop - start).count()
              << " ms to generate both sides and run checks\n";
}
} // namespace acoustics
int main(int argc, char **argv) {
    using namespace acoustics;
    try {
        require(argc == 4 || argc == 6, "Expected FOLDER CASE_OR_OPERATION SEED [LAPS VOICES]");
        auto seed = uint32_t(std::stoul(argv[3]));
        std::string op = argv[2];
        if (op == "film" || op == "stills")
            film(argv[1], seed, op == "stills");
        else if (op == "tour" || op == "frames") {
            require(argc == 6, "Expected laps and voices");
            int laps = std::stoi(argv[4]), voices = std::stoi(argv[5]);
            require(laps >= 1 && laps <= 12 &&
                        (voices == 32 || voices == 64 || voices == 128 || voices == 256 || voices == 512),
                    "Unsupported workload");
            if (op == "tour")
                tour(argv[1], seed, laps, voices);
            else
                frame_cost(argv[1], seed, laps, voices);
        } else {
            Lab lab(std::stoi(op), seed);
            capture(argv[1], lab);
        }
        return 0;
    } catch (const std::exception &e) {
        std::cerr << "Audio experiment failed: " << e.what() << "\n";
        return 1;
    }
}
