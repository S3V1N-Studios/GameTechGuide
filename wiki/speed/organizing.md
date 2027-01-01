[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Update more objects each frame

**Try this.** Create a busy scene with repeating objects. Measure the cost of creating, updating and removing them separately. Change one part at a time.

## On this page

**Try first** · [Spawning creates too many objects](#item-335) — Object pooling

**If the problem persists** · [Reduce nearby object checks](#item-339) — Spatial partitioning (grid, quadtree, octree)

**Go deeper** · [Keep frequently used data together](#item-337) — Data-oriented design

[Object pooling](#item-335) · [Job system / task graph](#item-336) · [Data-oriented design](#item-337) · [Entity component system (ECS)](#item-338) · [Spatial partitioning (grid, quadtree, octree)](#item-339)

<a name="item-335"></a>

## Object pooling

**In short** — Reuses things like bullets and sparks instead of constantly creating them and throwing them away.

[![Object pooling. A, left — Each shot creates a fresh projectile and discards it after use. B, right — Spent projectiles return to a pool for later shots.](../../comparisons/previews/335.png)](../../comparisons/335.gif)

<!-- capture 335 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/335.gif)

| A · Create a node for every shot | B · Reuse spent projectiles |
| --- | --- |
| Each shot creates a fresh projectile and discards it after use. | Spent projectiles return to a pool for later shots. |

At 22 shots fired, compare the two counts of projectile nodes created. The pool keeps idle nodes in memory so they can be used again.

`./capture --play 335` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-336"></a>

## Job system / task graph

**In short** — Breaks work into jobs that can run on different processor cores when they don’t depend on one another.

[![Job system / task graph. A, left — One worker tests three routes in sequence before choosing the shortest. B, right — Three workers search concurrently and the final choice waits for all of them.](../../comparisons/previews/336.png)](../../comparisons/336.gif)

<!-- capture 336 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/336.gif)

| A · One worker at a time | B · Three workers together |
| --- | --- |
| One worker tests three routes in sequence before choosing the shortest. | Three workers search concurrently and the final choice waits for all of them. |

Compare the colored worker spans and the white line where the route is chosen. Each timeline scales its own measured thread intervals to fit and scheduling can vary between runs.

`./capture --play 336` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-337"></a>

## Data-oriented design

**In short** — Keeps things that are processed together close in memory so the processor spends less time waiting for data.

[![Data-oriented design. A, left — The four position pairs sit among appearance fields and their reads span 200 bytes. B, right — The same four position pairs occupy 32 consecutive bytes in a separate array.](../../comparisons/previews/337.png)](../../comparisons/337.gif)

<!-- capture 337 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/337.gif)

| A · Positions in separate records | B · Positions packed together |
| --- | --- |
| The four position pairs sit among appearance fields and their reads span 200 bytes. | The same four position pairs occupy 32 consecutive bytes in a separate array. |

Follow the white outline from each courier to its x and y fields. The span measures the distance from the first byte read to the last inclusive and says nothing about cache misses or speed.

`./capture --play 337` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-338"></a>

## Entity component system (ECS)

**In short** — Builds objects from pieces of data like position and health. Shared routines update everything with the relevant pieces.

[![Entity component system (ECS). A, left — Separate courier and drone loops update Pip and Zip. B, right — One loop moves every entity with both position and velocity.](../../comparisons/previews/338.png)](../../comparisons/338.gif)

<!-- capture 338 -->
**Gameplay** · [Watch the GIF](../../comparisons/338.gif)

| A · Movement loops by type | B · One movement system |
| --- | --- |
| Separate courier and drone loops update Pip and Zip. | One loop moves every entity with both position and velocity. |

Look for the missing velocity beside Crate and watch it stay put. This small component system uses a dictionary per entity and scans for matching fields.

`./capture --play 338` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-339"></a>

## Spatial partitioning (grid, quadtree, octree)

**In short** — Divides space into neighborhoods so a nearby-object search can skip most of the world.

[![Spatial partitioning (grid, quadtree, octree). A, left — Each projectile searches the fleet until it hits a boat or runs out of candidates. B, right — Each projectile searches its own grid cell and the eight cells around it.](../../comparisons/previews/339.png)](../../comparisons/339.gif)

<!-- capture 339 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/339.gif)

| A · Search the whole fleet | B · Search nine grid cells |
| --- | --- |
| Each projectile searches the fleet until it hits a boat or runs out of candidates. | Each projectile searches its own grid cell and the eight cells around it. |

Follow the white diamond around a projectile and compare the distance tests needed for the same 16 hits. The totals count distance tests and leave out the work of rebuilding the grid.

`./capture --play 339` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html)

---

[← Fit art into memory](storage.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Understand how the picture gets drawn →](drawing.md)
