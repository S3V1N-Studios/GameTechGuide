[Home](../../README.md) · [Voxel games](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Prevent stutter while digging and exploring

Remove one plank where two chunks meet. Both chunks need new faces. Now try a large batch of edits and compare the longest update with the time until all the work finishes.

## On this page

[Rebuild only affected chunks](#item-586) · [Limit work per update](#item-588) · [Skip disconnected caves](#item-590)

[Dirty chunk remeshing](#item-586) · [Asynchronous chunk generation](#item-587) · [Chunk update budgeting](#item-588) · [Chunk size optimization](#item-591) · [Cave visibility culling](#item-590) · [Specialized voxel collision](#item-594) · [Empty-space skipping](#item-596)

Each table reports the recorded run. [Read the timing method](../../game/README.md#voxel-benchmark) or open the TSV for individual trials and the test hardware.

<a name="item-586"></a>

## Dirty chunk remeshing

**In short** — Dirty chunk remeshing rebuilds only the regions whose surfaces an edit could change.

![Dirty chunk remeshing. A, left — The entire valley turns gold after one edit. B, right — Only the two chunks meeting at the edit turn gold.](../../comparisons/586.png)

<!-- capture 586 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/586.tsv)

| A · Rebuild all chunks | B · Rebuild affected chunks |
| --- | --- |
| The entire valley turns gold after one edit. | Only the two chunks meeting at the edit turn gold. |

Look around the edited bridge. Gold marks rebuilt regions and blue marks reused geometry. A plank on a chunk boundary alternates between removed and restored. Each chunk holds 16 × 16 × 16 cells.

| Measurement | A | B |
| --- | ---: | ---: |
| Edit and rebuild (µs) · median of 102 | 359.239 | 19.423 |
| Rebuilt chunks | 32 | 2 |
| Cells rescanned | 131,072 | 8,192 |

`./capture --play 586` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/terrain.cpp) · [Further reading](https://sites.google.com/site/letsmakeavoxelengine/home/chunk-management) · [↑ All options](#on-this-page)

<a name="item-587"></a>

## Asynchronous chunk generation

**In short** — Asynchronous generation lets another thread prepare terrain while the game continues other work.

![Asynchronous chunk generation. A, left — Gold marks terrain built before the main thread calculates sunlight. B, right — Blue marks terrain built by a worker. The main thread can calculate sunlight while that job runs.](../../comparisons/587.png)

<!-- capture 587 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/587.tsv)

| A · Main thread | B · One background worker |
| --- | --- |
| Gold marks terrain built before the main thread calculates sunlight. | Blue marks terrain built by a worker. The main thread can calculate sunlight while that job runs. |

Compare main-thread time with time to finish both jobs. The tint identifies who built the valley. Generation fills a second valley and meshes 32 chunks. Stall time includes launching the job and waiting for it. Total time includes sunlight on the previous valley. The table also records how long the two jobs overlap.

| Measurement | A | B |
| --- | ---: | ---: |
| Main-thread stall (µs) · median of 32 | 674.455 | 557.609 |
| Both jobs done (µs) · median of 32 | 1,058.428 | 945.305 |
| Sunlight (µs) · median of 32 | 384.691 | 377.608 |
| Overlapping intervals (µs) · median of 32 | 0 | 372.102 |

`./capture --play 587` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/terrain.cpp) · [Further reading](https://voxel-tools.readthedocs.io/en/latest/performance/) · [↑ All options](#on-this-page)

<a name="item-588"></a>

## Chunk update budgeting

**In short** — Chunk update budgeting caps how much terrain work the game performs in each update.

[![Chunk update budgeting. A, left — One update rebuilds the entire valley. B, right — Each update finishes another strip of terrain, starting at the near shore.](../../comparisons/previews/588.png)](../../comparisons/588.gif)

<!-- capture 588 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/588.gif) · [Measurements (TSV)](../../comparisons/measurements/588.tsv)

| A · All 32 in one update | B · Up to 8 per update |
| --- | --- |
| One update rebuilds the entire valley. | Each update finishes another strip of terrain, starting at the near shore. |

Watch gold replace blue as chunks finish. Each update is held for half a second. Each trial times the busiest CPU update and the full queue. The test runs updates back to back without drawing. Blue shows pending work on the finished landscape for orientation.

| Measurement | A | B |
| --- | ---: | ---: |
| Peak update (µs) · median of 32 | 358.574 | 122.614 |
| Updates to finish | 1 | 4 |
| Queue completion (µs) · median of 32 | 358.613 | 358.37 |

`./capture --play 588` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/terrain.cpp) · [Further reading](https://voxel-tools.readthedocs.io/en/latest/performance/) · [↑ All options](#on-this-page)

<a name="item-591"></a>

## Chunk size optimization

**In short** — Chunk size controls how much terrain is rebuilt together and how many separate meshes the engine manages.

![Chunk size optimization. A, left — A roof edit rebuilds a large section of the valley. B, right — The edit touches less terrain, but the world has more separate meshes.](../../comparisons/591.png)

<!-- capture 591 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/591.tsv)

| A · 32 cells per edge | B · 8 cells per edge |
| --- | --- |
| A roof edit rebuilds a large section of the valley. | The edit touches less terrain, but the world has more separate meshes. |

Compare the gold area around the edited cabin roof and the total number of nonempty meshes. Each side toggles the same cell and rebuilds affected chunks. The mesh count covers the whole valley before the edit.

| Measurement | A | B |
| --- | ---: | ---: |
| Edit and rebuild (µs) · median of 102 | 78.837 | 1.21 |
| Nonempty meshes | 4 | 174 |
| Rebuilt chunks | 1 | 1 |
| Cells rescanned | 32,768 | 512 |

`./capture --play 591` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/terrain.cpp) · [Further reading](https://voxel-tools.readthedocs.io/en/latest/performance/) · [↑ All options](#on-this-page)

<a name="item-590"></a>

## Cave visibility culling

**In short** — Cave culling follows openings between chunks from the camera and retains their bordering walls. It can safely omit disconnected chambers.

![Cave visibility culling. A, left — The mesh includes all three underground galleries. B, right — The camera can see the same arches with fewer faces submitted.](../../comparisons/590.png)

<!-- capture 590 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/590.tsv)

| A · All cave chunks | B · Connected cave chunks |
| --- | --- |
| The mesh includes all three underground galleries. | The camera can see the same arches with fewer faces submitted. |

Follow the lamps to the far arch. Compare the face counts for the same view. CPU time covers collecting prebuilt interior faces, including the graph search on the right. Both sides exclude the exterior shell and sun shadows. Chunk links are precomputed. GPU time covers drawing the resident faces.

| Measurement | A | B |
| --- | ---: | ---: |
| Submitted faces (quads) | 13,814 | 5,144 |
| Gather mesh (µs) · median of 51 | 7.565 | 2.827 |
| GPU draw (µs) · median of 51 | 12.288 | 7.168 |

`./capture --play 590` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/storage.cpp) · [Further reading](https://tomcc.github.io/2014/08/31/visibility-1.html) · [↑ All options](#on-this-page)

<a name="item-594"></a>

## Specialized voxel collision

**In short** — A grid can locate the blocks that overlap a player directly from the corners of the player’s bounding box.

![Specialized voxel collision. A, left — Each player pose tests every solid block in a flat list. B, right — Only cells within the player box need testing. The contact counts match for every pose.](../../comparisons/594.png)

<!-- capture 594 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/594.tsv)

| A · Scan every solid box | B · Test nearby grid cells |
| --- | --- |
| Each player pose tests every solid block in a flat list. | Only cells within the player box need testing. The contact counts match for every pose. |

Trace the path through the cutaway. Pink marks blocked poses and green marks clear ones. CPU time covers 160 overlap queries, with water passable and touching faces allowed. The cutaway marks every fourth pose. The baseline uses no spatial index.

| Measurement | A | B |
| --- | ---: | ---: |
| Candidates (cells) | 7,931,680 | 1,034 |
| Box overlaps (µs) · median of 31 | 6,622.369 | 4.519 |
| Blocked poses (poses) | 66 | 66 |

`./capture --play 594` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/storage.cpp) · [Further reading](https://voxel-tools.readthedocs.io/en/latest/api/VoxelBoxMover/) · [↑ All options](#on-this-page)

<a name="item-596"></a>

## Empty-space skipping

**In short** — Empty-space skipping checks a coarse map before examining individual voxels. A completely empty region cannot contain a hit.

![Empty-space skipping. A, left — Each downward ray visits every cell above the surface. B, right — A map of occupied blocks lets a ray jump over empty spans without changing the first hit.](../../comparisons/596.png)

<!-- capture 596 -->
**Measured in this scene** · [Measurements (TSV)](../../comparisons/measurements/596.tsv)

| A · Step one cell at a time | B · Skip empty blocks |
| --- | --- |
| Each downward ray visits every cell above the surface. | A map of occupied blocks lets a ray jump over empty spans without changing the first hit. |

Compare treetops and roofs in the first-hit height map, then check voxel probes. CPU time covers 4,096 vertical rays including map reads. Voxel probes count only fine cells. The 2,048-byte map of four-cell cubes is built before timing.

| Measurement | A | B |
| --- | ---: | ---: |
| Voxel probes (cells) | 80,663 | 21,543 |
| Downward rays (µs) · median of 51 | 79.06 | 65.166 |
| Occupancy reads (blocks) | 0 | 21,698 |
| Occupancy map (bytes) | 0 | 2,048 |

`./capture --play 596` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/voxel.gd) · [Native runner](../../game/native/voxel/main.cpp) · [Test setup](../../game/README.md#voxel-benchmark)
<!-- /capture -->

[Experiment code](../../game/native/voxel/storage.cpp) · [Further reading](https://www.sciopen.com/article/10.1007/s41095-019-0155-y) · [↑ All options](#on-this-page)

[Back to voxel games](README.md) · [Run the valley benchmark](../../game/README.md#voxel-benchmark)
