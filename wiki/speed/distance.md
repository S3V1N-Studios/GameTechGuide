[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Draw large crowds and forests cheaply

**Try this.** Walk slowly toward a row of trees. Look for sudden shape changes and silhouettes that rotate with you. Compare the time spent drawing them.

## On this page

[Level of Detail (LOD)](#item-138) · [HLOD (Hierarchical LOD)](#item-139) · [Virtual Geometry (Nanite-style)](#item-140) · [Meshlets / Cluster Culling](#item-141) · [Instancing](#item-144) · [Hierarchical Instanced Meshes](#item-145) · [Impostors](#item-146) · [Octahedral Impostors](#item-147) · [Billboards](#item-148) · [Dithered LOD Transition](#item-206)

<a name="item-138"></a>

## Level of Detail (LOD)

**In short** — Uses simpler models as objects get smaller on screen.

![Level of Detail (LOD) GIF. Without on the left, with on the right.](../../comparisons/138.gif)

<!-- capture 138 -->
**Game capture** · [Replay 138](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Simplify the firs and compare visible primitive counts.
<!-- /capture -->

Compare [HLOD (Hierarchical LOD)](../../wiki/speed/distance.md#item-139) · [Frustum Culling](../../wiki/speed/visibility.md#item-156) · [Dithered LOD Transition](../../wiki/speed/distance.md#item-206) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#level-of-detail-lod) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-139"></a>

## HLOD (Hierarchical LOD)

**In short** — Replaces a distant group of objects with one simplified model, like a whole city block.

![HLOD (Hierarchical LOD) GIF. Without on the left, with on the right.](../../comparisons/139.gif)

<!-- capture 139 -->
**Game capture** · [Replay 139](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hlod-hierarchical-lod) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-140"></a>

## Virtual Geometry (Nanite-style)

**In short** — Breaks detailed models into chunks and streams just enough triangles for the current view.

![Virtual Geometry (Nanite-style). Without — Full detail at every size. With — Choose small pieces by size.](../../comparisons/140.png)

<!-- capture 140 -->
*Illustration* · [Contribute footage for 140](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#virtual-geometry-nanite-style) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-141"></a>

## Meshlets / Cluster Culling

**In short** — Split a model into small triangle groups so invisible pieces can be skipped.

![Meshlets / Cluster Culling. Without — Send every triangle. With — Skip hidden groups in gray.](../../comparisons/141.png)

<!-- capture 141 -->
*Illustration* · [Contribute footage for 141](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#meshlets-cluster-culling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-144"></a>

## Instancing

**In short** — Draws many copies of one model together, giving each tree its own position, size or color.

![Instancing. Without — One request beneath each tree. With — One request per stand.](../../comparisons/144.png)

<!-- capture 144 -->
*Illustration* · [Play example 144](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Draw Call Batching](../../wiki/speed/rendering.md#item-228) · [Hierarchical Instanced Meshes](../../wiki/speed/distance.md#item-145) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#instancing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-145"></a>

## Hierarchical Instanced Meshes

**In short** — Group repeated objects into smaller neighborhoods so a hidden part of a forest can be skipped at once.

![Hierarchical Instanced Meshes. Without — All tree groups active. With — Skip a hidden group.](../../comparisons/145.png)

<!-- capture 145 -->
*Illustration* · [Contribute footage for 145](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hierarchical-instanced-meshes) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-146"></a>

## Impostors

**In short** — Replace a distant 3D model with a picture of it.

![Impostors. Without — Many faces in a distant tree. With — A flat picture takes its place.](../../comparisons/146.png)

<!-- capture 146 -->
*Illustration* · [Contribute footage for 146](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#impostors) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-147"></a>

## Octahedral Impostors

**In short** — Store pictures from many directions on one sheet and blend between them as you circle the object.

![Octahedral Impostors. Without — Rotate a full 3D tree. With — Choose the closest angle.](../../comparisons/147.png)

<!-- capture 147 -->
*Illustration* · [Contribute footage for 147](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#octahedral-impostors) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-148"></a>

## Billboards

**In short** — Turn a flat picture toward the camera, useful for smoke, distant trees or name tags.

![Billboards GIF. Without on the left, with on the right.](../../comparisons/148.gif)

<!-- capture 148 -->
**Game capture** · [Replay 148](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

The flat banner turns toward the moving camera.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#billboards) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-206"></a>

## Dithered LOD Transition

**In short** — Swaps scattered pixels between two levels of detail so a tree changes shape gradually.

![Dithered LOD Transition. Without — A sudden change in tree detail. With — Scattered pixels ease the swap.](../../comparisons/206.png)

<!-- capture 206 -->
*Illustration* · [Contribute footage for 206](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#dithered-lod-transition) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Smooth motion without adding control lag](display.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Skip work the player cannot see →](visibility.md)
