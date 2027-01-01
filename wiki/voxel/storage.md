[Home](../../README.md) · [Voxel games](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fit more terrain into memory

Air costs as much as stone in a plain byte grid. Compare how many bytes you save with how much extra work it takes to recover the original grid. Then see when smaller data helps a copy or a calculation.

## On this page

[Pack a small material palette](#item-592) · [Compress long runs of air](#item-593) · [Measure memory traffic](#item-622)

[Palette-based voxel storage](#item-592) · [Run-length encoding](#item-593) · [Sparse voxel octrees](#item-595) · [SIMD vectorization](#item-615) · [Memory bandwidth profiling](#item-622)

Each table reports the recorded run. [Read the timing method](../../game/README.md#voxel-benchmark) or open the TSV for individual trials and the test hardware.

<a name="item-592"></a>

## Palette-based voxel storage

**In short** — A palette lists the materials in use. Each voxel stores a small index into that list instead of a full material number.

![Palette-based voxel storage. A, left — The raw grid copies directly into a second grid. B, right — Two cells share a byte. Looking up their materials takes extra work.](../../comparisons/592.png)

<!-- capture 592 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/592.tsv)

| A · One byte per cell | B · Four-bit palette indices |
| --- | --- |
| The raw grid copies directly into a second grid. | Two cells share a byte. Looking up their materials takes extra work. |

Check the roofs and windows after decoding, then compare payload size and restore time. Payload includes the palette. CPU time covers restoring 131,072 cells into a reusable byte grid. Encoding and rendering are excluded.

| Measurement | A | B |
| --- | ---: | ---: |
| Payload (bytes) | 131,072 | 65,549 |
| Restore grid (µs) · median of 51 | 2.203 | 35.337 |
| Restored cells (cells) | 131,072 | 131,072 |

`./capture --play 592` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/storage.cpp) · [Further reading](https://graphics.tudelft.nl/Publications-new/2016/DKBTE16/voxel_compression.pdf#page=4) · [↑ All options](#on-this-page)

<a name="item-593"></a>

## Run-length encoding

**In short** — Run-length encoding replaces consecutive identical values with a count and one value. Frequent material changes can make this representation larger.

![Run-length encoding. A, left — The raw array reserves a byte even for every empty cell. B, right — Long stretches of air and rock take fewer bytes but require decoding.](../../comparisons/593.png)

<!-- capture 593 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/593.tsv)

| A · One byte per cell | B · Length and material pairs |
| --- | --- |
| The raw array reserves a byte even for every empty cell. | Long stretches of air and rock take fewer bytes but require decoding. |

Compare the forest canopy and ground after restoration. Check the payload and time below. The scan runs fastest along X. Runs hold up to 255 cells. CPU time covers copying or expanding into the same size grid and excludes encoding.

| Measurement | A | B |
| --- | ---: | ---: |
| Payload (bytes) | 131,072 | 18,292 |
| Restore grid (µs) · median of 51 | 1.916 | 46.501 |
| Restored cells (cells) | 131,072 | 131,072 |

`./capture --play 593` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/storage.cpp) · [Further reading](https://learn.microsoft.com/en-us/windows/win32/gdi/bitmap-compression) · [↑ All options](#on-this-page)

<a name="item-595"></a>

## Sparse voxel octrees

**In short** — An octree divides a cube into eight smaller cubes at each level. A sparse tree omits empty regions, which helps when most of the world is air.

![Sparse voxel octrees. A, left — Every location in the cube has its own byte. B, right — Only occupied branches have children. Rebuilding the dense grid requires a traversal.](../../comparisons/595.png)

<!-- capture 595 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/595.tsv)

| A · Dense cube | B · Packed sparse octree |
| --- | --- |
| Every location in the cube has its own byte. | Only occupied branches have children. Rebuilding the dense grid requires a traversal. |

Look at the sky between islands and compare the bytes needed to store this scene. Payload counts stored bytes in a 64 × 64 × 64 scene. CPU time covers a raw copy or clearing and expanding the tree. Tree construction is excluded.

| Measurement | A | B |
| --- | ---: | ---: |
| Payload (bytes) | 262,144 | 20,080 |
| Restore grid (µs) · median of 51 | 4.196 | 10.705 |
| Cells / tree nodes (entries) | 262,144 | 5,020 |

`./capture --play 595` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/storage.cpp) · [Further reading](https://research.nvidia.com/publication/2010-02_efficient-sparse-voxel-octrees) · [↑ All options](#on-this-page)

<a name="item-615"></a>

## SIMD vectorization

**In short** — Single instruction, multiple data (SIMD) lets one processor instruction apply the same operation to several values at once.

![SIMD vectorization. A, left — The loop checks one material and the air above it at a time. B, right — Packed comparisons select the same snow cover in groups of sixteen cells.](../../comparisons/615.png)

<!-- capture 615 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/615.tsv)

| A · Scalar cell loop | B · SSE2 groups of 16 |
| --- | --- |
| The loop checks one material and the air above it at a time. | Packed comparisons select the same snow cover in groups of sixteen cells. |

Compare snow on the roofs and trees. Check the time to update the same number of cells. CPU time covers updating grass, leaves and roofs with air immediately above. Both loops copy the top layer unchanged. Automatic vectorization is disabled for the scalar loop.

| Measurement | A | B |
| --- | ---: | ---: |
| Apply snow (µs) · median of 51 | 45.539 | 4.772 |
| New snow (cells) | 2,570 | 2,570 |
| SIMD width (cells) | 1 | 16 |

`./capture --play 615` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/storage.cpp) · [Further reading](https://www.intel.com/content/www/us/en/docs/intrinsics-guide/index.html) · [↑ All options](#on-this-page)

<a name="item-622"></a>

## Memory bandwidth profiling

**In short** — Effective bandwidth divides the data a task reads and writes by elapsed time. A smaller representation can reduce copy time even at similar throughput.

![Memory bandwidth profiling. A, left — The GPU reads and writes four bytes for each material ID in 256 valleys. B, right — One byte holds every material ID in this palette. The same copy moves a quarter as many bytes.](../../comparisons/622.png)

<!-- capture 622 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/622.tsv)

| A · 32-bit material IDs | B · 8-bit material IDs |
| --- | --- |
| The GPU reads and writes four bytes for each material ID in 256 valleys. | One byte holds every material ID in this palette. The same copy moves a quarter as many bytes. |

Compare copy time and throughput. The tunnel shows the first valley reconstructed from each destination buffer. Effective GB/s counts source reads plus destination writes. Caches can affect it. The timer excludes packing and the check of all 33,554,432 IDs.

| Measurement | A | B |
| --- | ---: | ---: |
| GPU copy (µs) · median of 51 | 2,283.52 | 584.704 |
| Read + write (GB/s) · median of 51 | 117.553 | 114.774 |
| Traffic (MiB) | 256 | 64 |
| Voxel IDs | 33,554,432 | 33,554,432 |
| Mismatched IDs | 0 | 0 |

`./capture --play 622` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/profiling.cpp) · [Further reading](https://docs.nvidia.com/cuda/cuda-c-best-practices-guide/index.html#effective-bandwidth-calculation) · [↑ All options](#on-this-page)

[Back to voxel games](README.md) · [Run the valley benchmark](../../game/README.md#voxel-benchmark)
