[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Improve the outlines of 3D models

**Try this.** Rotate a crate in a beam of light. Check whether the corners catch a glint and the broad faces still look flat.

## On this page

[Mesh Simplification](#item-149) · [Bevel / Chamfer Edges](#item-150) · [Weighted Normals](#item-151) · [Smoothing Groups](#item-152) · [Silhouette Detail](#item-153)

<a name="item-149"></a>

## Mesh Simplification

**In short** — Removes triangles while trying to keep the shape recognizable.

![Mesh Simplification screenshot. Without on the left, with on the right.](../../comparisons/149.png)

<!-- capture 149 -->
**Game capture** · [Replay 149](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the sphere with 64 radial segments and with eight.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#mesh-simplification) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-150"></a>

## Bevel / Chamfer Edges

**In short** — Soften sharp corners with a narrow slope or curve that catches a line of light.

![Bevel / Chamfer Edges. Without — Sharp corner. With — A narrow rim catches light.](../../comparisons/150.png)

<!-- capture 150 -->
*Illustration* · [Contribute footage for 150](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bevel-chamfer-edges) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-151"></a>

## Weighted Normals

**In short** — Give larger or more prominent faces more say in shading so broad panels look flat beside rounded edges.

![Weighted Normals. Without — Uneven edge lighting. With — Light favors broad panels.](../../comparisons/151.png)

<!-- capture 151 -->
*Illustration* · [Contribute footage for 151](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#weighted-normals) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-152"></a>

## Smoothing Groups

**In short** — Tell the renderer which neighboring faces should look smoothly joined and which should meet at a crease.

![Smoothing Groups. Without — A hard shading break. With — Neighbors share a smooth edge.](../../comparisons/152.png)

<!-- capture 152 -->
*Illustration* · [Contribute footage for 152](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#smoothing-groups) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-153"></a>

## Silhouette Detail

**In short** — Puts detail on the outer edge of a shape, where even a shadow would show it.

![Silhouette Detail. Without — Plain roofline. With — Teeth change the outline.](../../comparisons/153.png)

<!-- capture 153 -->
*Illustration* · [Play example 153](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#silhouette-detail) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Choose a look for your game](style.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [Make sparks, smoke and trails →](effects.md)
