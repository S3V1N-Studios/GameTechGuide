[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Enter a large world without a pause

**Try this.** Travel faster than normal across an area boundary, then immediately turn around. Watch for pauses, missing ground and textures that stay blurry.

## On this page

[Streaming](#item-160) · [World Partition / Streaming](#item-544) · [Open World Streaming](#item-545) · [Asynchronous loading](#item-327) · [Prefetching](#item-328) · [DirectStorage and GPU decompression](#item-329) · [Floating origin / origin rebasing](#item-340) · [Simulation LOD / update throttling](#item-342) · [Memory Streaming](#item-234)

<a name="item-160"></a>

## Streaming

**In short** — Loads and unloads world data as you travel so the entire game needn’t fit in memory at once.

![Streaming. Without — All areas loaded together. With — Load one area as you go.](../../comparisons/160.png)

<!-- capture 160 -->
*Illustration* · [Contribute footage for 160](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#streaming) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-544"></a>

## World Partition / Streaming

**In short** — Splits a world into cells that can load separately as the player travels.

![World Partition / Streaming. Without — Keep the whole map ready. With — Load cells around the player.](../../comparisons/544.png)

<!-- capture 544 -->
*Illustration* · [Contribute footage for 544](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#world-partition-streaming) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-545"></a>

## Open World Streaming

**In short** — Brings nearby areas into memory in time for the player to reach them, hiding loads during travel.

![Open World Streaming. Without — Pause at a region boundary. With — Prepare land while travelling.](../../comparisons/545.png)

<!-- capture 545 -->
*Illustration* · [Contribute footage for 545](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#open-world-streaming) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-327"></a>

## Asynchronous loading

**In short** — Reads assets in the background so opening a door doesn’t have to freeze the game.

![Asynchronous loading. Without — World pauses to load. With — Load while play continues.](../../comparisons/327.png)

<!-- capture 327 -->
*Illustration* · [Contribute footage for 327](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-328"></a>

## Prefetching

**In short** — Guesses what you’ll need soon, like the track beyond the next turn, and starts loading it early.

![Prefetching. Without — Read when you reach the door. With — Read before you arrive.](../../comparisons/328.png)

<!-- capture 328 -->
*Illustration* · [Contribute footage for 328](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-329"></a>

## DirectStorage and GPU decompression

**In short** — On supported systems, the game can request many asset reads efficiently and let the graphics chip unpack compressed data.

![DirectStorage and GPU decompression. Without — Main processor unpacks data. With — Graphics chip unpacks data.](../../comparisons/329.png)

<!-- capture 329 -->
*Illustration* · [Contribute footage for 329](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-340"></a>

## Floating origin / origin rebasing

**In short** — Recenters coordinates near the player so small movements stay accurate far from the starting point.

![Floating origin / origin rebasing. Without — Huge numbers lose tiny steps. With — Keep the player near zero.](../../comparisons/340.png)

<!-- capture 340 -->
*Illustration* · [Contribute footage for 340](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-342"></a>

## Simulation LOD / update throttling

**In short** — Updates distant people or machines less often, leaving more time for nearby action.

![Simulation LOD / update throttling GIF. Without on the left, with on the right.](../../comparisons/342.gif)

<!-- capture 342 -->
**Game capture** · [Replay 342](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-234"></a>

## Memory Streaming

**In short** — Moves assets in and out of limited memory so nearby scenery has room for its high-detail versions.

![Memory Streaming. Without — Every region takes memory. With — Swap old data for new.](../../comparisons/234.png)

<!-- capture 234 -->
*Illustration* · [Contribute footage for 234](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#memory-streaming) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html)

---

[← Skip work the player cannot see](visibility.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Fit art into memory →](storage.md)
