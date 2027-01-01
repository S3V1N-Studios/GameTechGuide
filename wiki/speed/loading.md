[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Enter a large world without a pause

**Try this.** Travel faster than normal across an area boundary, then immediately turn around. Watch for pauses, missing ground and textures that stay blurry.

## On this page

**Try first** · [Loading pauses exploration](#item-160) — Streaming

**If the problem persists** · [Keep playing while data loads](#item-327) — Asynchronous loading

**Go deeper** · [Request the next area early](#item-328) — Prefetching

[Streaming](#item-160) · [World Partition / Streaming](#item-544) · [Open World Streaming](#item-545) · [Asynchronous loading](#item-327) · [Prefetching](#item-328) · [DirectStorage and GPU decompression](#item-329) · [Floating origin / origin rebasing](#item-340) · [Simulation LOD / update throttling](#item-342) · [Memory Streaming](#item-234)

<a name="item-160"></a>

## Streaming

**In short** — Loads and unloads world data as you travel so the entire game needn’t fit in memory at once.

[![Streaming. A, left — All three zones occupy memory throughout the trip. B, right — Each zone replaces the previous one as the courier enters.](../../comparisons/previews/160.png)](../../comparisons/160.gif)

<!-- capture 160 -->
**Gameplay** · [Watch the GIF](../../comparisons/160.gif)

| A · Keep all three zones | B · Keep the current zone |
| --- | --- |
| All three zones occupy memory throughout the trip. | Each zone replaces the previous one as the courier enters. |

Check the occupied slots and byte total when the courier reaches Copper. Only the active scenery strips count toward the total and unloaded zones use simple fallback trees.

`./capture --play 160` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#streaming) · [↑ All options](#on-this-page)

<a name="item-544"></a>

## World Partition / Streaming

**In short** — Splits a world into cells that can load separately as the player travels.

[![World Partition / Streaming. A, left — All sixty cells stay loaded. B, right — A neighborhood follows the player and releases distant cells.](../../comparisons/previews/544.png)](../../comparisons/544.gif)

<!-- capture 544 -->
**Gameplay** · [Watch the GIF](../../comparisons/544.gif)

| A · Keep the full grid | B · Load cells near the player |
| --- | --- |
| All sixty cells stay loaded. | A neighborhood follows the player and releases distant cells. |

Match the player inset while gold cells enter and red outlines show departures. The grid loads a three-by-three neighborhood around the player and clips that area at the map edges.

`./capture --play 544` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#world-partition-streaming) · [↑ All options](#on-this-page)

<a name="item-545"></a>

## Open World Streaming

**In short** — Loads nearby areas as the player travels so they can enter the next area with less waiting.

[![Open World Streaming. A, left — The courier waits at the line for the area to decode. B, right — The worker gets a head start before the courier reaches the line.](../../comparisons/previews/545.png)](../../comparisons/545.gif)

<!-- capture 545 -->
**Gameplay** · [Watch the GIF](../../comparisons/545.gif)

| A · Read at the boundary | B · Read before crossing |
| --- | --- |
| The courier waits at the line for the area to decode. | The worker gets a head start before the courier reaches the line. |

Check when the worker is asked to load the area and how long the courier waits at the line. An empty area cache and a placement budget of five rows every five ticks make the wait depend on both the worker and the time available before crossing.

`./capture --play 545` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#open-world-streaming) · [↑ All options](#on-this-page)

<a name="item-327"></a>

## Asynchronous loading

**In short** — Reads assets in the background so opening a door doesn’t have to freeze the game.

[![Asynchronous loading. A, left — The main thread reads and decompresses every row before continuing. B, right — A worker reads the rows while the main thread keeps handling movement.](../../comparisons/previews/327.png)](../../comparisons/327.gif)

<!-- capture 327 -->
**Gameplay** · [Watch the GIF](../../comparisons/327.gif)

| A · Read on the main thread | B · Read on a worker thread |
| --- | --- |
| The main thread reads and decompresses every row before continuing. | A worker reads the rows while the main thread keeps handling movement. |

Follow the Main and Worker counters above the courier, then compare the room placement below. The main thread can stall during a read, and both paths place five rows every five ticks once ready, so a late read can delay entry.

`./capture --play 327` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-328"></a>

## Prefetching

**In short** — Starts loading something before the player needs it, such as the next room while the player approaches the door.

[![Prefetching. A, left — The room starts loading after the courier arrives. B, right — The room can finish loading before the courier reaches the door.](../../comparisons/previews/328.png)](../../comparisons/328.gif)

<!-- capture 328 -->
**Gameplay** · [Watch the GIF](../../comparisons/328.gif)

| A · Request at the door | B · Request on approach |
| --- | --- |
| The room starts loading after the courier arrives. | The room can finish loading before the courier reaches the door. |

Compare the request and ready markers against the arrival marker. Both runs start with an empty room cache and place five decoded rows every five ticks, so a slow read can still delay entry.

`./capture --play 328` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-329"></a>

## DirectStorage and GPU decompression

**In short** — Loads many pieces of a game together and can let the graphics chip unpack them while the main processor does other work.

[![DirectStorage and GPU decompression. A, left — The CPU expands each tile before the game sends it to the graphics card. B, right — The game sends the smaller compressed tile and the GPU expands it.](../../comparisons/previews/329.png)](../../comparisons/329.gif)

<!-- capture 329 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/329.gif) · [Measurements (TSV)](../../comparisons/measurements/329.tsv)

| A · DirectStorage · CPU unpack | B · DirectStorage · GPU unpack |
| --- | --- |
| The CPU expands each tile before the game sends it to the graphics card. | The game sends the smaller compressed tile and the GPU expands it. |

Compare the two “GPU input” sizes, then check the picture that comes out. Both runs decode the same 12 GDeflate tiles under Wine and return identical pixels. The tiles replay at equal speed. Times show the median of five warm runs from submission to completion. Sizes describe each stage’s data.

`./capture --play 329` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/windstorage.gd) · [Direct3D source](../../game/native/windstorage/main.cpp)

[SDK setup and credits](../../game/README.md#windows-sdk-examples)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-340"></a>

## Floating origin / origin rebasing

**In short** — Recenters coordinates near the player so small movements stay accurate far from the starting point.

[![Floating origin / origin rebasing. A, left — The faraway railing jumps as camera positions round off. B, right — Smaller local coordinates preserve the slow pan.](../../comparisons/previews/340.png)](../../comparisons/340.gif)

<!-- capture 340 -->
**Gameplay** · [Watch the GIF](../../comparisons/340.gif)

| A · Large world coordinates | B · Rebase near the player |
| --- | --- |
| The faraway railing jumps as camera positions round off. | Smaller local coordinates preserve the slow pan. |

Compare the moving flag and local readings under the same world position. Both cameras use the same world path and round their local positions to 32-bit floats before subtracting them.

`./capture --play 340` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-342"></a>

## Simulation LOD / update throttling

**In short** — Updates distant people or machines less often, leaving more time for nearby action.

[![Simulation LOD / update throttling. A, left — Both ringed boats move on every simulation tick. B, right — The near boat keeps moving while the far boat holds each position for eight ticks.](../../comparisons/previews/342.png)](../../comparisons/342.gif)

<!-- capture 342 -->
**Gameplay** · [Watch the GIF](../../comparisons/342.gif)

| A · Move every boat each tick | B · Move far boats every 8 ticks |
| --- | --- |
| Both ringed boats move on every simulation tick. | The near boat keeps moving while the far boat holds each position for eight ticks. |

Compare the pulses above the two ringed boats with the near and far update counts. Skipping updates makes the far boat move in visible steps.

`./capture --play 342` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-234"></a>

## Memory Streaming

**In short** — Moves assets in and out of limited memory so nearby scenery has room for its high-detail versions.

[![Memory Streaming. A, left — The first two areas fill the budget and block Frost. B, right — Frost replaces Pines while the total stays within the cap.](../../comparisons/previews/234.png)](../../comparisons/234.gif)

<!-- capture 234 -->
**Gameplay** · [Watch the GIF](../../comparisons/234.gif)

| A · Hold old allocations | B · Evict the oldest zone |
| --- | --- |
| The first two areas fill the budget and block Frost. | Frost replaces Pines while the total stays within the cap. |

Watch the colored bands and the list of zones at the last crossing. Two 32 KiB strips fit the budget and simple trees cover any region whose detailed strip cannot load.

`./capture --play 234` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#memory-streaming) · [↑ All options](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html)

---

[← Skip work the player cannot see](visibility.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Fit art into memory →](storage.md)
