[Home](../../README.md) · [A–Z](../../INDEX.md) · [Benchmark instructions](../../game/README.md#voxel-benchmark)

# Voxel games

[Hear how edits change sound](../acoustics/README.md) · [Compare audio cost and frame time](../acoustics/README.md#what-can-we-skip-without-changing-the-sound)

**What happens when you break a bridge?** The game updates the blocks, rebuilds the mesh and sends new triangles to the GPU. Try [a single edit at the chunk boundary](updates.md#item-586) or [a queue of 32 chunks](updates.md#item-588).

| I want to… | Try first | Examples |
| --- | --- | ---: |
| [Draw a block world with fewer triangles](meshing.md) | [Remove buried faces](meshing.md#item-584) | 5 |
| [Prevent stutter while digging and exploring](updates.md) | [Rebuild only affected chunks](updates.md#item-586) | 7 |
| [Fit more terrain into memory](storage.md) | [Pack a small material palette](storage.md#item-592) | 5 |
| [Give block worlds light and depth](lighting.md) | [Shade recessed corners](lighting.md#item-598) | 5 |
| [Make blocks, water and grass look natural](materials.md) | [Vary the color of each brick](materials.md#item-602) | 7 |
| [Shape smooth caves and sharp ridges](surfaces.md) | [Round off a rocky arch](surfaces.md#item-608) | 3 |
| [Find what limits the frame rate](hardware.md) | [Find the bottleneck](hardware.md#item-623) | 8 |

## Can fewer triangles take longer to build?

![Binary greedy meshing. A, left — Each visible block face has its own outline. B, right — Long rectangles span matching faces on flat surfaces.](../../comparisons/585.png)

<!-- capture 585 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/585.tsv)

| A · Exposed unit faces | B · Bit masks and merged faces |
| --- | --- |
| Each visible block face has its own outline. | Long rectangles span matching faces on flat surfaces. |

Follow the dark outlines on the roofs and bridge. Each rectangle is one quad. CPU time includes building occupancy masks on the right. Both meshes cover the same faces and materials. Outlines are added afterward. GPU time covers the intact landscape without the diagnostic graphics.

| Measurement | A | B |
| --- | ---: | ---: |
| Quads | 23,000 | 8,108 |
| Build mesh (ms) · median of 51 | 0.371 | 0.663 |
| GPU draw (µs) · median of 51 | 27.648 | 13.312 |
| Vertex payload (bytes) | 3,312,000 | 1,167,552 |

`./capture --play 585` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

Both meshes cover the same blocks. Merging rectangles costs extra work when the mesh changes. Once built, the smaller mesh can save work every time it appears on screen.

## Follow the benchmark route

[Watch a five-second pass through the valley](../../comparisons/valley.gif). The camera moves over the ridge and forest, through the mine and village, then down to the bridge. The middle of the bridge disappears and returns before the lap ends.

The [recorded run](../../comparisons/measurements/valley/summary.tsv) used an Intel Core Ultra 5 245KF and a GeForce RTX 4060 Ti. Each side followed the same four laps at 576 × 324, with 960 timed frames per side. The two tests below differ in how they build the visible surfaces.

| Seed 73 | A · Unit faces | B · Merged rectangles |
| --- | ---: | ---: |
| Initial triangles | 46,000 | 16,216 |
| Initial vertex buffer | 3,312,000 bytes | 1,167,552 bytes |
| Median GPU draw | 34.816 µs | 20.480 µs |
| Median frame including the GPU wait | 45.452 µs | 31.418 µs |
| 99th percentile frame | 3.789 ms | 3.461 ms |
| Median frame with a bridge edit | 4.229 ms | 1.810 ms |

The renderer waits for each frame to finish. The measurements include drawing and rebuilding the valley, with no display, game simulation or frame overlap. Each lap has just two edits, so **check edit times separately**. At fewer than one edit in a hundred frames, even the 99th percentile can miss a hitch.

**Did the result repeat?** We ran the same four laps three more times. Merging faces cut median GPU draw time by 39–41% and median time for a frame with a bridge edit by 56–60% across the four runs. The 99th percentile varied. In the last run it was slightly higher with merged faces, 0.415 ms against 0.409 ms.

| Seed 73 | Raw frames | Median GPU draw, A → B | Median edit frame, A → B |
| --- | --- | ---: | ---: |
| [Run 1](../../comparisons/measurements/valley/summary.tsv) | [Frames](../../comparisons/measurements/valley/frames.tsv) | 34.816 → 20.480 µs | 4.229 → 1.810 ms |
| [Run 2](../../comparisons/measurements/valley/run-2/summary.tsv) | [Frames](../../comparisons/measurements/valley/run-2/frames.tsv) | 37.888 → 22.528 µs | 3.191 → 1.289 ms |
| [Run 3](../../comparisons/measurements/valley/run-3/summary.tsv) | [Frames](../../comparisons/measurements/valley/run-3/frames.tsv) | 36.864 → 22.528 µs | 3.392 → 1.362 ms |
| [Run 4](../../comparisons/measurements/valley/run-4/summary.tsv) | [Frames](../../comparisons/measurements/valley/run-4/frames.tsv) | 34.816 → 20.480 µs | 3.095 → 1.376 ms |

[Run another seed](../../game/README.md#voxel-benchmark) · [Tour code](../../game/native/voxel/tour.cpp)

## All 40 comparisons

**[Draw a block world with fewer triangles](meshing.md)**

[Hidden face elimination](meshing.md#item-584) · [Binary greedy meshing](meshing.md#item-585) · [Packed quads and vertex pulling](meshing.md#item-589) · [GPU voxel meshing](meshing.md#item-597) · [Block-preserving voxel LOD](meshing.md#item-611)

**[Prevent stutter while digging and exploring](updates.md)**

[Dirty chunk remeshing](updates.md#item-586) · [Asynchronous chunk generation](updates.md#item-587) · [Chunk update budgeting](updates.md#item-588) · [Chunk size optimization](updates.md#item-591) · [Cave visibility culling](updates.md#item-590) · [Specialized voxel collision](updates.md#item-594) · [Empty-space skipping](updates.md#item-596)

**[Fit more terrain into memory](storage.md)**

[Palette-based voxel storage](storage.md#item-592) · [Run-length encoding](storage.md#item-593) · [Sparse voxel octrees](storage.md#item-595) · [SIMD vectorization](storage.md#item-615) · [Memory bandwidth profiling](storage.md#item-622)

**[Give block worlds light and depth](lighting.md)**

[Vertex-based voxel ambient occlusion](lighting.md#item-598) · [Flood-fill voxel lighting](lighting.md#item-599) · [Colored block lighting](lighting.md#item-600) · [Directional voxel skylighting](lighting.md#item-601) · [Stabilized shadow cascades](lighting.md#item-618)

**[Make blocks, water and grass look natural](materials.md)**

[Procedural per-block color variation](materials.md#item-602) · [Shader-based edge bevels](materials.md#item-603) · [Connected block textures](materials.md#item-604) · [Voxel material transitions](materials.md#item-605) · [Greedy mesh texture repetition](materials.md#item-606) · [Voxel water surface meshing](materials.md#item-607) · [Alpha-coverage-preserving mipmaps](materials.md#item-619)

**[Shape smooth caves and sharp ridges](surfaces.md)**

[Surface nets](surfaces.md#item-608) · [Dual contouring](surfaces.md#item-609) · [Transvoxel](surfaces.md#item-610)

**[Find what limits the frame rate](hardware.md)**

[CPU/GPU bottleneck identification](hardware.md#item-623) · [GPU timestamp queries](hardware.md#item-616) · [Multi-draw indirect](hardware.md#item-612) · [Persistent mapped buffers](hardware.md#item-613) · [GPU memory suballocation](hardware.md#item-614) · [Adaptive quality scaling](hardware.md#item-617) · [Temporal occlusion culling](hardware.md#item-620) · [Shader divergence reduction](hardware.md#item-621)
