#pragma once
#include "../voxel/valley.h"
namespace acoustics {
constexpr int site_count = 10;
constexpr const char *sites[site_count] = {"forest",  "cabin", "mine",   "breach", "ridge",
                                           "village", "lake",  "bridge", "storm",  "tower"};
// Each stop is four seconds. Positions are in one-metre cells at this scene scale.
// Tick 0 is the initial scene. A cut to the next location resets all history.
vox::Grid location(int site, uint32_t seed);
vox::Camera listener(int site, float seconds); // same world coordinates as location()
vox::V3 emitter(int site);                     // point of interest, e.g. behind the breach
// Apply edits in order at 60 Hz. Return number of changed cells (0 if none).
int edit(vox::Grid &grid, int site, int tick);
// Offscreen rendering run separately from timing. Write 48 frames per site, 576 x 324
// RGB, top-first with no overlay, to SITE.rgb (SITE is 0-9), or one frame (at
// 1 second) per site when stills=true, for the playable comparison displays.
void film(const std::string &folder, uint32_t seed, bool stills);
} // namespace acoustics
