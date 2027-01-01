[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Improve the outlines of 3D models

**Try this.** Rotate a crate in a beam of light. Check whether the corners catch a glint and the broad faces still look flat.

## On this page

**Try first** · [A distant object loses its shape](#item-153) — Silhouette Detail

**If the problem persists** · [Sharp corners need highlights](#item-150) — Bevel / Chamfer Edges

**Go deeper** · [Preserve broad flat faces](#item-151) — Weighted Normals

[Mesh Simplification](#item-149) · [Bevel / Chamfer Edges](#item-150) · [Weighted Normals](#item-151) · [Smoothing Groups](#item-152) · [Silhouette Detail](#item-153)

<a name="item-149"></a>

## Mesh Simplification

**In short** — Removes triangles while trying to keep the shape recognizable.

![Mesh Simplification. A, left — The sphere has a nearly round outline. B, right — Flat stretches appear between corners.](../../comparisons/149.png)

<!-- capture 149 -->
**Gameplay**

| A · 64 radial segments | B · 8 radial segments |
| --- | --- |
| The sphere has a nearly round outline. | Flat stretches appear between corners. |

Follow the arrow to the upper right rim and compare the triangle counts. The segment count runs around the equator of the sphere and the triangle count covers the whole mesh.

`./capture --play 149` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#mesh-simplification) · [↑ All options](#on-this-page)

<a name="item-150"></a>

## Bevel / Chamfer Edges

**In short** — Soften sharp corners with a narrow slope or curve that catches a line of light.

[![Bevel / Chamfer Edges. A, left — Two painted sides meet at a sharp edge. B, right — A sloping strip catches the studio light.](../../comparisons/previews/150.png)](../../comparisons/150.gif)

<!-- capture 150 -->
**Gameplay** · [Watch the GIF](../../comparisons/150.gif)

| A · Sharp corners | B · Beveled corners |
| --- | --- |
| Two painted sides meet at a sharp edge. | A sloping strip catches the studio light. |

Look for a thin glint on the near corner as the box turns and compare the top views. The bevel adds a narrow face along each upright corner of the box.

`./capture --play 150` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bevel-chamfer-edges) · [↑ All options](#on-this-page)

<a name="item-151"></a>

## Weighted Normals

**In short** — Give larger or more prominent faces more say in shading so broad panels look flat beside rounded edges.

[![Weighted Normals. A, left — The reflected stripe bends across the panel. B, right — The stripe stays nearly straight.](../../comparisons/previews/151.png)](../../comparisons/151.gif)

<!-- capture 151 -->
**Gameplay** · [Watch the GIF](../../comparisons/151.gif)

| A · Equal face weights | B · Area-weighted normals |
| --- | --- |
| The reflected stripe bends across the panel. | The stripe stays nearly straight. |

Follow the two white lines across the front and compare the arrows at the corner. The mesh stays fixed while the larger face gets more influence over the lighting direction at each shared vertex.

`./capture --play 151` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#weighted-normals) · [↑ All options](#on-this-page)

<a name="item-152"></a>

## Smoothing Groups

**In short** — Tell the renderer which neighboring faces should look smoothly joined and which should meet at a crease.

[![Smoothing Groups. A, left — A reflection jumps from face to face. B, right — The reflection slides around the wall.](../../comparisons/previews/152.png)](../../comparisons/152.gif)

<!-- capture 152 -->
**Gameplay** · [Watch the GIF](../../comparisons/152.gif)

| A · Separate side faces | B · Smooth sides and a hard rim |
| --- | --- |
| A reflection jumps from face to face. | The reflection slides around the wall. |

Follow the light around the cylinder and check the sharp edge at the top. B shares lighting directions between wall faces and keeps the top face separate.

`./capture --play 152` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#smoothing-groups) · [↑ All options](#on-this-page)

<a name="item-153"></a>

## Silhouette Detail

**In short** — Puts detail on the outer edge of a shape, where even a shadow would show it.

![Silhouette Detail. A, left — The lighthouse has a smooth roof outline. B, right — A mast, flag and railing break up the outline.](../../comparisons/153.png)

<!-- capture 153 -->
**Gameplay**

| A · Plain lighthouse roof | B · Mast, flag and railing |
| --- | --- |
| The lighthouse has a smooth roof outline. | A mast, flag and railing break up the outline. |

Compare the shape of the roof against the open sky. These details add geometry to the lighthouse.

`./capture --play 153` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#silhouette-detail) · [↑ All options](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Choose a look for your game](style.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [Make sparks, smoke and trails →](effects.md)
