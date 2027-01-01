[Home](../../README.md) · [Voxel games](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Draw a block world with fewer triangles

Start with a solid wall. Throw away the faces between blocks, then combine matching faces. Compare how long it takes to build the wall with how long it takes to draw it again.

## On this page

[Remove buried faces](#item-584) · [Join neighboring faces](#item-585) · [Build a mesh on the GPU](#item-597)

[Hidden face elimination](#item-584) · [Binary greedy meshing](#item-585) · [Packed quads and vertex pulling](#item-589) · [GPU voxel meshing](#item-597) · [Block-preserving voxel LOD](#item-611)

Each table reports the recorded run. [Read the timing method](../../game/README.md#voxel-benchmark) or open the TSV for individual trials and the test hardware.

<a name="item-584"></a>

## Hidden face elimination

**In short** — Hidden face elimination skips the shared faces between touching solid blocks.

![Hidden face elimination. A, left — The cut exposes a solid wall of internal faces. B, right — The cut opens a gap where adjacent cells hid each other.](../../comparisons/584.png)

<!-- capture 584 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/584.tsv)

| A · Six faces per solid cell | B · Only faces beside air |
| --- | --- |
| The cut exposes a solid wall of internal faces. | The cut opens a gap where adjacent cells hid each other. |

Look under the bridge. Lowering the front half after meshing reveals which faces survived. CPU mesh build for a 64 × 32 × 64 valley. Water and glass count as opaque. The cut is for display only. GPU time covers the intact landscape without the diagnostic graphics.

| Measurement | A | B |
| --- | ---: | ---: |
| Quads | 306,474 | 23,000 |
| Build mesh (ms) · median of 51 | 0.616 | 0.345 |
| GPU draw (µs) · median of 51 | 297.984 | 33.792 |
| Vertex payload (bytes) | 44,132,256 | 3,312,000 |

`./capture --play 584` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/terrain.cpp) · [Further reading](https://0fps.net/2012/06/30/meshing-in-a-minecraft-game/) · [↑ All options](#on-this-page)

<a name="item-585"></a>

## Binary greedy meshing

**In short** — Binary greedy meshing uses groups of bits to find exposed faces and merges matching neighbors into rectangles.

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

[Experiment code](../../game/native/voxel/terrain.cpp) · [Further reading](https://github.com/cgerikj/binary-greedy-meshing) · [↑ All options](#on-this-page)

<a name="item-589"></a>

## Packed quads and vertex pulling

**In short** — Vertex pulling lets the shader look up a face using the vertex number and calculate the position of each corner.

![Packed quads and vertex pulling. A, left — Each vertex stores three coordinates and a face key, totaling 96 bytes per face. B, right — The shader rebuilds the same six vertices from four bytes, a 24-fold reduction in mesh size.](../../comparisons/589.png)

<!-- capture 589 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/589.tsv)

| A · Six vertices per face | B · One word per face |
| --- | --- |
| Each vertex stores three coordinates and a face key, totaling 96 bytes per face. | The shader rebuilds the same six vertices from four bytes, a 24-fold reduction in mesh size. |

Check the roof edges for gaps, then compare mesh size and GPU time. Both meshes are already on the GPU. The timer covers clearing and drawing. The size comparison uses unindexed triangles and unit faces in a 64 × 32 × 64 grid.

| Measurement | A | B |
| --- | ---: | ---: |
| Mesh payload (bytes) | 2,208,000 | 92,000 |
| GPU clear + draw (µs) · median of 51 | 12.288 | 13.312 |
| Vertices submitted (vertices) | 138,000 | 138,000 |

`./capture --play 589` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/gpu_geometry.cpp) · [Further reading](https://github.com/cgerikj/binary-greedy-meshing) · [↑ All options](#on-this-page)

<a name="item-597"></a>

## GPU voxel meshing

**In short** — Meshing turns a grid of solid and empty cells into drawable surfaces. A compute shader can test many cells in parallel.

![GPU voxel meshing. A, left — The CPU tests each solid cell against its neighbors and uploads only exposed faces. B, right — The GPU receives the grid and writes the faces and draw count directly into buffers.](../../comparisons/597.png)

<!-- capture 597 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/597.tsv)

| A · CPU face scan | B · Compute shader |
| --- | --- |
| The CPU tests each solid cell against its neighbors and uploads only exposed faces. | The GPU receives the grid and writes the faces and draw count directly into buffers. |

Compare the skyline and tree outlines. The benchmark also checks faces hidden from view. Wall time includes rebuilding, uploads, drawing and waiting for completion. Both paths reuse buffers. Face sorting and pixel checks happen outside the timer.

| Measurement | A | B |
| --- | ---: | ---: |
| Rebuild to finish (ms) · median of 51 | 1.267 | 1.275 |
| Upload payload (bytes) | 92,016 | 131,088 |
| Verified faces (faces) | 23,000 | 23,000 |

`./capture --play 597` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/gpu_geometry.cpp) · [Further reading](https://docs.gl/gl4/glDispatchCompute) · [↑ All options](#on-this-page)

<a name="item-611"></a>

## Block-preserving voxel LOD

**In short** — Block-preserving level of detail groups eight cells into one cube. Here, at least four must be occupied and the most common solid material wins.

![Block-preserving voxel LOD. A, left — Small blocks keep thin supports, roof trim and patches of snow visible. B, right — Larger cubes retain the stepped skyline with far fewer triangles, but thin details can disappear.](../../comparisons/611.png)

<!-- capture 611 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/611.tsv)

| A · Unit blocks | B · Double-width blocks |
| --- | --- |
| Small blocks keep thin supports, roof trim and patches of snow visible. | Larger cubes retain the stepped skyline with far fewer triangles, but thin details can disappear. |

Compare the roof tiles, bridge posts and snowy ridgeline at the same camera distance. The whole 64 × 32 × 64 valley switches levels at once. CPU time includes reducing the grid on the coarse side. GPU time excludes upload and shadow map creation.

| Measurement | A | B |
| --- | ---: | ---: |
| Mesh build (ms) · median of 31 | 1.546 | 0.51 |
| Triangles (triangles) | 46,000 | 9,900 |
| Grid cells (cells) | 131,072 | 16,384 |
| GPU draw (µs) · median of 51 | 32.768 | 11.264 |

`./capture --play 611` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/smooth.cpp) · [Further reading](https://0fps.net/2012/08/20/simplifying-isosurfaces-part-2/) · [↑ All options](#on-this-page)

[Back to voxel games](README.md) · [Run the valley benchmark](../../game/README.md#voxel-benchmark)
