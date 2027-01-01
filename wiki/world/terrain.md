[Home](../../README.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make hills, cliffs and caves

**Try this.** Choose a hill, an overhang and a tunnel. A single height per ground point can describe the hill. A cave needs an extra surface.

## On this page

**Try first** · [Build hills from a height map](#item-391) — Heightfield terrain

**If the problem persists** · [Make caves and overhangs](#item-392) — Marching cubes

**Go deeper** · [Carve channels with water](#item-390) — Hydraulic erosion

[Landscape Sculpting](#item-549) · [Heightfield terrain](#item-391) · [Marching cubes](#item-392) · [Greedy voxel meshing](#item-393) · [Geometry clipmaps](#item-395) · [Hydraulic erosion](#item-390) · [3D Gaussian splatting](#item-394) · [Photogrammetry Realism](#item-476)

<a name="item-549"></a>

## Landscape Sculpting

**In short** — Raises, lowers and smooths ground to form hills, riverbeds and valleys.

[![Landscape Sculpting. A, left — The brush follows the ridge crossing without changing the slope. B, right — The same stroke cuts a low path across the ridge.](../../comparisons/previews/549.png)](../../comparisons/549.gif)

<!-- capture 549 -->
**Teaching model** · [Watch the GIF](../../comparisons/549.gif)

| A · Brush preview | B · Carve a pass |
| --- | --- |
| The brush follows the ridge crossing without changing the slope. | The same stroke cuts a low path across the ridge. |

Watch the contour lines bend around the brush while the white marker on the left stays put. Arrow keys move the brush and holding Space lowers the ground under it on the right.

`./capture --play 549` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#landscape-sculpting) · [↑ All options](#on-this-page)

<a name="item-391"></a>

## Heightfield terrain

**In short** — Stores one ground height per map point. Simple for hills, but caves need another method.

![Heightfield terrain. A, left — All three marked columns start at zero. B, right — The front row rises to one, six and three meters at the marked columns.](../../comparisons/391.png)

<!-- capture 391 -->
**Teaching model**

| A · Flat sample grid | B · One height per point |
| --- | --- |
| All three marked columns start at zero. | The front row rises to one, six and three meters at the marked columns. |

Read the three gold heights along the front edge of the grid. Storing just one height per location leaves no way to draw a cave under that surface.

`./capture --play 391` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/layout.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-392"></a>

## Marching cubes

**In short** — Checks the eight corners of each cube in a 3D grid. It builds triangles where the values cross a boundary, such as the wall between rock and air.

![Marching cubes. A, left — Dots mark solid samples around the tunnel. B, right — Joined triangles follow the boundary between rock and air.](../../comparisons/392.png)

<!-- capture 392 -->
**Gameplay**

| A · Solid samples in a cave grid | B · Triangles along the cave wall |
| --- | --- |
| Dots mark solid samples around the tunnel. | Joined triangles follow the boundary between rock and air. |

Look inside the gold circle, then compare the eight corners with the two triangles in the enlarged cube. The cutaway interpolates crossings along cube edges and joins them into triangles.

`./capture --play 392` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-393"></a>

## Greedy voxel meshing

**In short** — Combines neighboring block faces into larger rectangles so a flat wall needs fewer triangles.

![Greedy voxel meshing. A, left — The wall front uses 108 separate quads. B, right — Five rectangles cover the same wall front.](../../comparisons/393.png)

<!-- capture 393 -->
**Gameplay**

| A · One quad per block | B · Merge matching faces |
| --- | --- |
| The wall front uses 108 separate quads. | Five rectangles cover the same wall front. |

Follow the gold strip across the wall and compare the wireframe around the doorway. The count includes only the front faces and each quad splits into two triangles.

`./capture --play 393` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-395"></a>

## Geometry clipmaps

**In short** — Keep detailed terrain near the camera and use coarser rings farther away as the player moves.

[![Geometry clipmaps. A, left — The ground uses one spacing across the whole view. B, right — Closely spaced samples follow the moving camera.](../../comparisons/previews/395.png)](../../comparisons/395.gif)

<!-- capture 395 -->
**Teaching model** · [Watch the GIF](../../comparisons/395.gif)

| A · One coarse terrain grid | B · Finer rings near the camera |
| --- | --- |
| The ground uses one spacing across the whole view. | Closely spaced samples follow the moving camera. |

Watch the small wireframe around the gold camera marker as the white landmarks slide past. The nested grids snap to the terrain lattice and omit blending between levels.

`./capture --play 395` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-390"></a>

## Hydraulic erosion

**In short** — Simulates water washing soil downhill to carve riverbeds and soften slopes.

[![Hydraulic erosion. A, left — The starting hill keeps its shape under the rain. B, right — Runoff cuts dark channels and leaves pale deposits below.](../../comparisons/previews/390.png)](../../comparisons/390.gif)

<!-- capture 390 -->
**Teaching model** · [Watch the GIF](../../comparisons/390.gif)

| A · Rain on fixed soil | B · Rain moves soil |
| --- | --- |
| The starting hill keeps its shape under the rain. | Runoff cuts dark channels and leaves pale deposits below. |

Watch for pale sediment downhill from the marked channel as the rain stops. Water packets pick a downhill neighbor and release soil as the slope becomes gentler.

`./capture --play 390` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-394"></a>

## 3D Gaussian splatting

**In short** — Builds a view from many soft, overlapping spots of color placed in 3D. Looking from another angle changes how the spots overlap.

[![3D Gaussian splatting. A, left — The stone jumps to the closest available view. B, right — Soft overlapping samples reveal angles between the three views.](../../comparisons/previews/394.png)](../../comparisons/394.gif)

<!-- capture 394 -->
**Teaching model** · [Watch the GIF](../../comparisons/394.gif)

| A · Three fixed source views | B · Orbit through Gaussian splats |
| --- | --- |
| The stone jumps to the closest available view. | Soft overlapping samples reveal angles between the three views. |

Watch the pale veins move between 0 and 45 degrees and inspect the soft outer edge. This model projects Gaussian samples from three synthetic color and depth views of an original prop and omits training and collision.

`./capture --play 394` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-476"></a>

## Photogrammetry Realism

**In short** — Reconstructs real objects or terrain from overlapping photos taken from different angles.

[![Photogrammetry Realism. A, left — A plain mesh turns beside its wireframe. B, right — A denser shape carries veins sampled from several views.](../../comparisons/previews/476.png)](../../comparisons/476.gif)

<!-- capture 476 -->
**Teaching model** · [Watch the GIF](../../comparisons/476.gif)

| A · Modeled stone | B · Stone from synthetic views |
| --- | --- |
| A plain mesh turns beside its wireframe. | A denser shape carries veins sampled from several views. |

Compare the turning outline and pale veins against the source angles along the bottom. This teaching model combines eight calibrated synthetic silhouettes and their colors, so it omits real photography and camera estimation.

`./capture --play 476` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/land.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#photogrammetry-realism) · [↑ All options](#on-this-page)

## Further reading

[Noise functions](https://docs.godotengine.org/en/stable/classes/class_fastnoiselite.html) · [Wave Function Collapse](https://github.com/mxgmn/WaveFunctionCollapse) · [Voxel surfaces](https://0fps.net/2012/06/30/meshing-in-a-minecraft-game/) · [Terrain detail](https://developer.nvidia.com/gpugems/gpugems2/part-i-geometric-complexity/chapter-2-terrain-rendering-using-gpu-based-geometry) · [Gaussian splatting](https://repo-sam.inria.fr/fungraph/3d-gaussian-splatting/)

---

[← Build places quickly and tell a story](building.md) · [Worlds, sky and water](README.md) · [A–Z](../../INDEX.md) · [Create varied maps with rules →](generation.md)
