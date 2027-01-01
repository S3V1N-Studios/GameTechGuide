[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Update more objects each frame

**Try this.** Create a busy scene with repeating objects. Measure the cost of creating, updating and removing them separately. Change one part at a time.

## On this page

[Object pooling](#item-335) · [Job system / task graph](#item-336) · [Data-oriented design](#item-337) · [Entity component system (ECS)](#item-338) · [Spatial partitioning (grid, quadtree, octree)](#item-339)

<a name="item-335"></a>

## Object pooling

**In short** — Reuses things like bullets and sparks instead of constantly creating them and throwing them away.

![Object pooling GIF. Without on the left, with on the right.](../../comparisons/335.gif)

<!-- capture 335 -->
**Game capture** · [Replay 335](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-336"></a>

## Job system / task graph

**In short** — Breaks work into jobs that can run on different processor cores when they don’t depend on one another.

![Job system / task graph. Without — One job after another. With — Independent work runs together.](../../comparisons/336.png)

<!-- capture 336 -->
*Illustration* · [Contribute footage for 336](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-337"></a>

## Data-oriented design

**In short** — Keeps things that are processed together close in memory so the processor spends less time waiting for data.

![Data-oriented design. Without — Scattered data requires jumps. With — Related data sits together.](../../comparisons/337.png)

<!-- capture 337 -->
*Illustration* · [Contribute footage for 337](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-338"></a>

## Entity component system (ECS)

**In short** — Builds objects from pieces of data like position and health. Shared routines update everything with the relevant pieces.

![Entity component system (ECS). Without — Handle each type separately. With — Move everything with a position.](../../comparisons/338.png)

<!-- capture 338 -->
*Illustration* · [Contribute footage for 338](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-339"></a>

## Spatial partitioning (grid, quadtree, octree)

**In short** — Divides space into neighborhoods so a nearby-object search can skip most of the world.

![Spatial partitioning (grid, quadtree, octree) GIF. Without on the left, with on the right.](../../comparisons/339.gif)

<!-- capture 339 -->
**Game capture** · [Replay 339](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html)

---

[← Fit art into memory](storage.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Understand how the picture gets drawn →](drawing.md)
