[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make hills, cliffs and caves

**Try this.** Choose a hill, an overhang and a tunnel. A single height per ground point can describe the hill. A cave needs an extra surface.

## On this page

[Landscape Sculpting](#item-549) · [Heightfield terrain](#item-391) · [Marching cubes](#item-392) · [Greedy voxel meshing](#item-393) · [Geometry clipmaps](#item-395) · [Hydraulic erosion](#item-390) · [3D Gaussian splatting](#item-394) · [Photogrammetry Realism](#item-476)

<a name="item-549"></a>

## Landscape Sculpting

**In short** — Raises, lowers and smooths ground to form hills, riverbeds and valleys.

![Landscape Sculpting screenshot. Without on the left, with on the right.](../../comparisons/549.png)

<!-- capture 549 -->
**Game capture** · [Replay 549](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look at the height of the terrain tiles along the shore.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#landscape-sculpting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-391"></a>

## Heightfield terrain

**In short** — Stores one ground height per map point. Simple for hills, but caves need another method.

![Heightfield terrain screenshot. Without on the left, with on the right.](../../comparisons/391.png)

<!-- capture 391 -->
**Game capture** · [Replay 391](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look at the height of the terrain tiles along the shore.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-392"></a>

## Marching cubes

**In short** — Turns a 3D grid of values into a smooth surface, useful for caves and terrain you can dig through.

![Marching cubes. Without — Solid ground only. With — A surface can wrap around caves.](../../comparisons/392.png)

<!-- capture 392 -->
*Illustration* · [Contribute footage for 392](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-393"></a>

## Greedy voxel meshing

**In short** — Combines neighboring block faces into larger rectangles so a flat wall needs fewer triangles.

![Greedy voxel meshing. Without — Many squares in a wall. With — Merge flat neighboring faces.](../../comparisons/393.png)

<!-- capture 393 -->
*Illustration* · [Contribute footage for 393](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-395"></a>

## Geometry clipmaps

**In short** — Keep detailed terrain near the camera and use coarser rings farther away as the player moves.

![Geometry clipmaps. Without — Uniform terrain detail. With — Smaller cells near the player.](../../comparisons/395.png)

<!-- capture 395 -->
*Illustration* · [Contribute footage for 395](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-390"></a>

## Hydraulic erosion

**In short** — Simulates water washing soil downhill to carve riverbeds and soften slopes.

![Hydraulic erosion. Without — Untouched slope. With — Water cuts a channel.](../../comparisons/390.png)

<!-- capture 390 -->
*Illustration* · [Contribute footage for 390](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-394"></a>

## 3D Gaussian splatting

**In short** — Recreates a photographed scene with many soft, overlapping colored shapes. A game still needs collision shapes for walking around it.

![3D Gaussian splatting. Without — Separate photos of a tree. With — Soft points form a 3D view.](../../comparisons/394.png)

<!-- capture 394 -->
*Illustration* · [Contribute footage for 394](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-476"></a>

## Photogrammetry Realism

**In short** — Reconstructs real objects or terrain from overlapping photos taken from different angles.

![Photogrammetry Realism. Without — Uniform surface. With — Fine irregular details.](../../comparisons/476.png)

<!-- capture 476 -->
*Illustration* · [Contribute footage for 476](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#photogrammetry-realism) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Noise functions](https://docs.godotengine.org/en/stable/classes/class_fastnoiselite.html) · [Wave Function Collapse](https://github.com/mxgmn/WaveFunctionCollapse) · [Voxel surfaces](https://0fps.net/2012/06/30/meshing-in-a-minecraft-game/) · [Terrain detail](https://developer.nvidia.com/gpugems/gpugems2/part-i-geometric-complexity/chapter-2-terrain-rendering-using-gpu-based-geometry) · [Gaussian splatting](https://repo-sam.inria.fr/fungraph/3d-gaussian-splatting/)

---

[← Build places quickly and tell a story](building.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Create varied maps with rules →](generation.md)
