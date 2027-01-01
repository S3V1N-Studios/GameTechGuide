#include "runtime.h"
#include <iostream>

namespace vox {
void tour(const std::filesystem::path &out, uint32_t seed, int laps, bool preview);

static void run(int id, Result &r) {
    check(id >= 584 && id <= 623, "Unknown voxel replay");
    if (id <= 588 || id == 591)
        terrain(id, r);
    else if (id == 589 || id == 597 || (id >= 612 && id <= 614))
        gpu_geometry(id, r);
    else if (id <= 596 || id == 615)
        storage(id, r);
    else if (id <= 601)
        lighting(id, r);
    else if (id <= 607)
        materials(id, r);
    else if (id <= 611)
        smooth(id, r);
    else if (id >= 618 && id <= 620)
        effects(id, r);
    else
        profiling(id, r);
}
} // namespace vox

int main(int argc, char **argv) {
    try {
        using namespace vox;
        check(argc == 3 || argc == 6, "Usage: demo OUTPUT ID or demo OUTPUT tour SEED LAPS PREVIEW");
        Device device;
        if (argc == 6) {
            check(std::string(argv[2]) == "tour", "Invalid operation");
            tour(argv[1], std::stoul(argv[3]), std::stoi(argv[4]), std::stoi(argv[5]) != 0);
        } else {
            int id = std::stoi(argv[2]);
            Result r;
            run(id, r);
            save(argv[1], id, r);
        }
        return 0;
    } catch (const std::exception &e) {
        std::cerr << "Voxel experiment failed: " << e.what() << '\n';
        return 1;
    }
}
