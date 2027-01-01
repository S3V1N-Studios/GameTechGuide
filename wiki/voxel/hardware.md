[Home](../../README.md) · [Voxel games](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Find what limits the frame rate

Start by separating CPU work from GPU work. Try one change and compare both clocks. Look for cases where doing less work at one stage costs more elsewhere.

## On this page

[Find the bottleneck](#item-623) · [Time the graphics chip](#item-616) · [Adapt quality to a budget](#item-617)

[CPU/GPU bottleneck identification](#item-623) · [GPU timestamp queries](#item-616) · [Multi-draw indirect](#item-612) · [Persistent mapped buffers](#item-613) · [GPU memory suballocation](#item-614) · [Adaptive quality scaling](#item-617) · [Temporal occlusion culling](#item-620) · [Shader divergence reduction](#item-621)

Each table reports the recorded run. [Read the timing method](../../game/README.md#voxel-benchmark) or open the TSV for individual trials and the test hardware.

<a name="item-623"></a>

## CPU/GPU bottleneck identification

**In short** — A bottleneck is the stage that limits performance. Removing mesh preparation while keeping the draw fixed tests how much the CPU side contributes.

![CPU/GPU bottleneck identification. A, left — The CPU extracts faces, builds triangles and uploads the valley before submitting each draw. B, right — The CPU submits the same draw using the mesh already in GPU memory.](../../comparisons/623.png)

<!-- capture 623 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/623.tsv)

| A · Rebuild and upload | B · Reuse resident mesh |
| --- | --- |
| The CPU extracts faces, builds triangles and uploads the valley before submitting each draw. | The CPU submits the same draw using the mesh already in GPU memory. |

Compare CPU work and GPU draw time below the panorama. The triangle count stays fixed. The GPU interval starts after upload commands. CPU time excludes the query wait. The separate wait-inclusive time includes synchronization. These are isolated passes.

| Measurement | A | B |
| --- | ---: | ---: |
| CPU work (µs) · median of 51 | 1,327.258 | 0.622 |
| GPU draw (µs) · median of 51 | 407.552 | 404.48 |
| Wait included (µs) · median of 51 | 2,032.308 | 707.64 |
| Triangles | 46,000 | 46,000 |
| Mesh uploads (bytes) | 3,312,000 | 0 |

`./capture --play 623` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/profiling.cpp) · [Further reading](https://developer.nvidia.com/gpugems/gpugems/part-v-performance-and-practicalities/chapter-28-graphics-pipeline-performance) · [↑ All options](#on-this-page)

<a name="item-616"></a>

## GPU timestamp queries

**In short** — GPU timestamps mark positions in a graphics command stream. A CPU timer around a draw call can stop while the GPU still has work queued.

![GPU timestamp queries. A, left — The CPU clock stops when the clear and draw calls return. B, right — The GPU records a timestamp before the clear and another after the draw completes.](../../comparisons/616.png)

<!-- capture 616 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/616.tsv)

| A · CPU submission | B · GPU timestamps |
| --- | --- |
| The CPU clock stops when the clear and draw calls return. | The GPU records a timestamp before the clear and another after the draw completes. |

Compare the intervals under the identical lake views. Both clocks observe the same draw. Each pair covers one pass with 12 possible sun directions per shaded fragment. Query retrieval and image readback sit outside both intervals.

| Measurement | A | B |
| --- | ---: | ---: |
| Interval (µs) · median of 51 | 1.172 | 388.096 |
| Triangles | 46,000 | 46,000 |
| Sun directions (/fragment) | 12 | 12 |

`./capture --play 616` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/profiling.cpp) · [Further reading](https://docs.gl/gl4/glQueryCounter) · [↑ All options](#on-this-page)

<a name="item-612"></a>

## Multi-draw indirect

**In short** — Multi-draw indirect lets the GPU read a list of draw commands from a buffer after a single request from the CPU.

![Multi-draw indirect. A, left — The CPU sends each nonempty chunk to the graphics driver separately. B, right — One call submits the same draw list from a GPU buffer. Both sides draw all chunks that contain faces.](../../comparisons/612.png)

<!-- capture 612 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/612.tsv)

| A · One draw call per chunk | B · One indirect batch |
| --- | --- |
| The CPU sends each nonempty chunk to the graphics driver separately. | One call submits the same draw list from a GPU buffer. Both sides draw all chunks that contain faces. |

Check the tree canopy across chunk boundaries. Compare the number of API calls with CPU submission time. The commands for 4 × 4 × 4 chunks are prepared before timing. Each CPU trial waits for earlier GPU work before starting the clock. The timer covers clearing and submitting draws. GPU time is measured separately.

| Measurement | A | B |
| --- | ---: | ---: |
| API draw calls (calls) | 1,007 | 1 |
| CPU clear + submit (µs) · median of 51 | 14.762 | 1.292 |
| GPU clear + draw (µs) · median of 51 | 11.264 | 11.264 |
| Chunks drawn (chunks) | 1,007 | 1,007 |
| Command buffer (bytes) | 0 | 16,112 |

`./capture --play 612` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/gpu_geometry.cpp) · [Further reading](https://docs.gl/gl4/glMultiDrawArraysIndirect) · [↑ All options](#on-this-page)

<a name="item-613"></a>

## Persistent mapped buffers

**In short** — A persistent mapping keeps GPU buffer memory accessible to the CPU. A coherent mapping makes the writes visible to subsequent draw commands.

![Persistent mapped buffers. A, left — The CPU maps a separate range for each chunk, copies the faces and unmaps it. B, right — The CPU copies the same bytes through one pointer kept between frames.](../../comparisons/613.png)

<!-- capture 613 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/613.tsv)

| A · Map each chunk | B · Keep the buffer mapped |
| --- | --- |
| The CPU maps a separate range for each chunk, copies the faces and unmaps it. | The CPU copies the same bytes through one pointer kept between frames. |

Check the waterline for missing blocks while comparing the number of mappings per update. Each trial rewrites every 4 × 4 × 4 chunk with faces, draws once and waits before reusing the buffer. The initial persistent mapping is outside the timer.

| Measurement | A | B |
| --- | ---: | ---: |
| Update to finish (ms) · median of 51 | 1.28 | 1.242 |
| Maps per update (maps) | 1,007 | 0 |
| Copied per update (bytes) | 92,000 | 92,000 |

`./capture --play 613` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/gpu_geometry.cpp) · [Further reading](https://docs.gl/gl4/glBufferStorage) · [↑ All options](#on-this-page)

<a name="item-614"></a>

## GPU memory suballocation

**In short** — Suballocation gives many small meshes their own sections of a larger allocation. Each draw binds just the section that holds its chunk.

![GPU memory suballocation. A, left — Each nonempty chunk gets its own buffer sized to its mesh. B, right — Each chunk gets a range of one large buffer. Alignment can add padding between chunks.](../../comparisons/614.png)

<!-- capture 614 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/614.tsv)

| A · One buffer per chunk | B · One shared buffer |
| --- | --- |
| Each nonempty chunk gets its own buffer sized to its mesh. | Each chunk gets a range of one large buffer. Alignment can add padding between chunks. |

Compare the rock faces and the number of buffers needed to draw the same chunks. Wall time covers buffer creation, upload, drawing, waiting and deletion calls. The layout of 4 × 4 × 4 chunks is precomputed. Requested bytes exclude driver overhead.

| Measurement | A | B |
| --- | ---: | ---: |
| Build, draw + free (ms) · median of 51 | 6.714 | 1.334 |
| GL buffers (buffers) | 1,007 | 1 |
| Storage requested (bytes) | 92,000 | 95,636 |
| Range alignment (bytes) | 16 | 16 |

`./capture --play 614` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/gpu_geometry.cpp) · [Further reading](https://docs.gl/gl4/glBindBufferRange) · [↑ All options](#on-this-page)

<a name="item-617"></a>

## Adaptive quality scaling

**In short** — Adaptive quality uses recent rendering time to choose how much detail to calculate. Fewer rays can leave steps along shadow edges.

![Adaptive quality scaling. A, left — The shader considers 24 directions toward the sun for each shaded fragment, skipping rays that point behind the face. B, right — After a slow pass the shader considers fewer directions. It adds one when the pass finishes under 80% of the budget.](../../comparisons/617.png)

<!-- capture 617 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/617.tsv)

| A · Fixed 24 directions | B · Adaptive direction count |
| --- | --- |
| The shader considers 24 directions toward the sun for each shaded fragment, skipping rays that point behind the face. | After a slow pass the shader considers fewer directions. It adds one when the pass finishes under 80% of the budget. |

Inspect the soft shadows between the cottages and compare how many sun directions the shader samples. The target is 60% of the median GPU time at full quality during calibration. The pictures show median direction counts. The 51 paired samples include the initial adjustment.

| Measurement | A | B |
| --- | ---: | ---: |
| GPU pass (µs) · median of 51 | 750.592 | 388.096 |
| Sun directions (/fragment) · median of 51 | 24 | 12 |
| Budget (µs) | 450.97 | 450.97 |
| Over budget (/51) | 51 | 6 |
| Mean RGB error (/255) | 0 | 0.463 |

`./capture --play 617` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/profiling.cpp) · [Further reading](https://dev.epicgames.com/documentation/en-us/unreal-engine/dynamic-resolution-in-unreal-engine) · [↑ All options](#on-this-page)

<a name="item-620"></a>

## Temporal occlusion culling

**In short** — Temporal occlusion culling draws what was visible last frame first. It uses the new depth image to check whether anything else has come into view.

[![Temporal occlusion culling. A, left — The renderer draws chunks inside the camera bounds even when terrain hides them. B, right — The renderer draws fewer chunks and recovers newly exposed ones. The extra checks cost GPU time in this small valley.](../../comparisons/previews/620.png)](../../comparisons/620.gif)

<!-- capture 620 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/620.gif) · [Measurements (TSV)](../../comparisons/measurements/620.tsv)

| A · Camera bounds only | B · Reuse visibility and retest |
| --- | --- |
| The renderer draws chunks inside the camera bounds even when terrain hides them. | The renderer draws fewer chunks and recovers newly exposed ones. The extra checks cost GPU time in this small valley. |

Watch the houses emerge from behind the trees. Compare the chunk counts and GPU times below the matching views. Each chunk spans 4×4×4 cells. The second pass tests bounds against the farthest depth in each overlapping 8×8 tile. All 24 frame pairs must match pixel for pixel. Second-pass averages exclude the first frame.

| Measurement | A | B |
| --- | ---: | ---: |
| Chunks drawn (per frame) | 757.667 | 481.333 |
| GPU frame (ms) · median of 48 | 1.25 | 2.489 |
| Second pass draws (per frame) | 0 | 199.696 |

`./capture --play 620` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/effects.cpp) · [Further reading](https://advances.realtimerendering.com/s2021/Karis_Nanite_SIGGRAPH_Advances_2021_final.pdf#page=75) · [↑ All options](#on-this-page)

<a name="item-621"></a>

## Shader divergence reduction

**In short** — Shader divergence occurs when lanes executing together take different branches. Grouping similar jobs can leave fewer lanes idle.

![Shader divergence reduction. A, left — Some groups contain both empty cells and solids. Only solids run the skylight loop. B, right — The same shader visits solids together, then air. Each result goes back to its original cell.](../../comparisons/621.png)

<!-- capture 621 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/621.tsv)

| A · Grid order | B · Grouped by occupancy |
| --- | --- |
| Some groups contain both empty cells and solids. Only solids run the skylight loop. | The same shader visits solids together, then air. Each result goes back to its original cell. |

Compare mixed groups below the forest. Check that the light beneath the branches stays the same. The counter checks consecutive groups of 32 inputs. Each GPU sample averages 16 dispatches and excludes building the lists. Reordering also changes memory access. All 131,072 results are checked.

| Measurement | A | B |
| --- | ---: | ---: |
| Mixed groups (/4096) | 1,503 | 1 |
| GPU skylight (µs) · median of 51 | 6.208 | 4.928 |
| Cell visits | 131,072 | 131,072 |
| Mismatched cells | 0 | 0 |

`./capture --play 621` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/profiling.cpp) · [Further reading](https://docs.nvidia.com/cuda/cuda-c-best-practices-guide/index.html#branching-and-divergence) · [↑ All options](#on-this-page)

[Back to voxel games](README.md) · [Run the valley benchmark](../../game/README.md#voxel-benchmark)
