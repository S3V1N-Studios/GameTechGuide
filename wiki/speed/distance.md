[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Draw large crowds and forests cheaply

**Try this.** Walk slowly toward a row of trees. Look for sudden shape changes and silhouettes that rotate with you. Compare the time spent drawing them.

## On this page

**Try first** · [Far objects have too much detail](#item-138) — Level of Detail (LOD)

**If the problem persists** · [Copies fill the scene tree](#item-144) — Instancing

**Go deeper** · [Simplify a whole group](#item-139) — HLOD (Hierarchical LOD)

[Level of Detail (LOD)](#item-138) · [HLOD (Hierarchical LOD)](#item-139) · [Virtual Geometry (Nanite-style)](#item-140) · [Meshlets / Cluster Culling](#item-141) · [Instancing](#item-144) · [Hierarchical Instanced Meshes](#item-145) · [Impostors](#item-146) · [Octahedral Impostors](#item-147) · [Billboards](#item-148) · [Dithered LOD Transition](#item-206)

<a name="item-138"></a>

## Level of Detail (LOD)

**In short** — Uses simpler models as objects get smaller on screen.

[![Level of Detail (LOD). A, left — The marked tree keeps its dense mesh for the whole approach. B, right — The marked tree switches to its detailed mesh as the camera approaches.](../../comparisons/previews/138.png)](../../comparisons/138.gif)

<!-- capture 138 -->
**Gameplay** · [Watch the GIF](../../comparisons/138.gif)

| A · Detailed trees throughout | B · Fewer triangles at a distance |
| --- | --- |
| The marked tree keeps its dense mesh for the whole approach. | The marked tree switches to its detailed mesh as the camera approaches. |

Watch the triangle count change when the marked tree comes within 13 metres. The counter reads the triangles in that tree’s active mesh and excludes all other trees.

`./capture --play 138` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

**Related choices**

- [HLOD (Hierarchical LOD)](../../wiki/speed/distance.md#item-139) — Replaces a distant group of objects with one simpler model, like a fleet of boats seen from shore.
- [Frustum Culling](../../wiki/speed/visibility.md#item-156) — Skips objects outside the camera’s field of view.
- [Dithered LOD Transition](../../wiki/speed/distance.md#item-206) — Swaps scattered pixels between two levels of detail so a tree changes shape gradually.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#level-of-detail-lod) · [↑ All options](#on-this-page)

<a name="item-139"></a>

## HLOD (Hierarchical LOD)

**In short** — Replaces a distant group of objects with one simpler model, like a fleet of boats seen from shore.

[![HLOD (Hierarchical LOD). A, left — The bracketed fleet keeps all 12 detailed meshes. B, right — One simpler mesh replaces all 12 when the group moves away.](../../comparisons/previews/139.png)](../../comparisons/139.gif)

<!-- capture 139 -->
**Gameplay** · [Watch the GIF](../../comparisons/139.gif)

| A · 12 separate boat meshes | B · One shared model at a distance |
| --- | --- |
| The bracketed fleet keeps all 12 detailed meshes. | One simpler mesh replaces all 12 when the group moves away. |

Watch the brackets as the boats approach and retreat, then compare the mesh and triangle counts. The counts cover the bracketed group alone, and all 12 boats switch detail together.

`./capture --play 139` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hlod-hierarchical-lod) · [↑ All options](#on-this-page)

<a name="item-140"></a>

## Virtual Geometry (Nanite-style)

**In short** — Breaks detailed models into chunks and streams just enough triangles for the current view.

[![Virtual Geometry (Nanite-style). A, left — The whole stone idol stays at full detail. B, right — Front patches gain triangles as they grow on screen.](../../comparisons/previews/140.png)](../../comparisons/140.gif)

<!-- capture 140 -->
**Gameplay** · [Watch the GIF](../../comparisons/140.gif)

| A · Every patch at full detail | B · Stream by projected size |
| --- | --- |
| The whole stone idol stays at full detail. | Front patches gain triangles as they grow on screen. |

Follow the colored outlines during the zoom and compare the resident grids. This software implementation streams three mesh resolutions from a generated file and illustrates the principle without running Nanite.

`./capture --play 140` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#virtual-geometry-nanite-style) · [↑ All options](#on-this-page)

<a name="item-141"></a>

## Meshlets / Cluster Culling

**In short** — Split a model into small triangle groups so invisible pieces can be skipped.

[![Meshlets / Cluster Culling. A, left — All groups enter the drawing step. B, right — The facing test drops groups that face entirely away.](../../comparisons/previews/141.png)](../../comparisons/141.gif)

<!-- capture 141 -->
**Gameplay** · [Watch the GIF](../../comparisons/141.gif)

| A · Submit every group | B · Skip back-facing groups |
| --- | --- |
| All groups enter the drawing step. | The facing test drops groups that face entirely away. |

Match the colored faces as the gem turns and check the number of submitted groups. Whole groups facing away are skipped in software while groups on the silhouette still need individual face tests.

`./capture --play 141` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#meshlets-cluster-culling) · [↑ All options](#on-this-page)

<a name="item-144"></a>

## Instancing

**In short** — Draws many copies of one model together while letting each copy have its own position, size or color.

![Instancing. A, left — 28 boxes use 28 mesh nodes. B, right — The same 28 boxes share one mesh node.](../../comparisons/144.png)

<!-- capture 144 -->
**Measured in this scene**

| A · Separate boxes | B · One instanced group |
| --- | --- |
| 28 boxes use 28 mesh nodes. | The same 28 boxes share one mesh node. |

Compare the boxes first, then the number of objects the scene manages. Godot Forward+ can already group identical meshes, so the draw counts can match. Fewer nodes alone do not prove a speedup.

`./capture --play 144` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/work.gd)
<!-- /capture -->

**Related choices**

- [Draw Call Batching](../../wiki/speed/rendering.md#item-228) — Groups objects into fewer drawing requests so the main processor can spend less time sending instructions to the graphics chip.
- [Hierarchical Instanced Meshes](../../wiki/speed/distance.md#item-145) — Organize repeated objects into groups within larger groups so the game can skip a whole hidden section of forest at once.

[Godot automatic instancing](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html#use-automatic-instancing) · [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#instancing) · [↑ All options](#on-this-page)

<a name="item-145"></a>

## Hierarchical Instanced Meshes

**In short** — Organize repeated objects into groups within larger groups so the game can skip a whole hidden section of forest at once.

[![Hierarchical Instanced Meshes. A, left — The forest submits every group of trees. B, right — The ridge lets whole groups stay out of the draw list.](../../comparisons/previews/145.png)](../../comparisons/145.gif)

<!-- capture 145 -->
**Gameplay** · [Watch the GIF](../../comparisons/145.gif)

| A · Keep the whole forest | B · Cull behind the ridge |
| --- | --- |
| The forest submits every group of trees. | The ridge lets whole groups stay out of the draw list. |

Check that the tree line matches while dark neighborhoods move on the overhead map. The hierarchy skips a group only when the solid ridge covers its whole bounding box.

`./capture --play 145` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hierarchical-instanced-meshes) · [↑ All options](#on-this-page)

<a name="item-146"></a>

## Impostors

**In short** — Replace a distant 3D model with a picture of it.

![Impostors. A, left — The tree uses a mesh of branches and crowns. B, right — A two-triangle picture preserves its front outline.](../../comparisons/146.png)

<!-- capture 146 -->
**Gameplay**

| A · Full tree mesh | B · Baked tree card |
| --- | --- |
| The tree uses a mesh of branches and crowns. | A two-triangle picture preserves its front outline. |

Compare the gold branch and then look down on the tree in the inset. The picture is baked from the same software-projected mesh and only matches this viewing direction.

`./capture --play 146` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#impostors) · [↑ All options](#on-this-page)

<a name="item-147"></a>

## Octahedral Impostors

**In short** — Store pictures from many directions on one sheet and blend between them as you circle the object.

[![Octahedral Impostors. A, left — The gold branch stays put as the camera circles. B, right — The branch changes sides as nearby views blend.](../../comparisons/previews/147.png)](../../comparisons/147.gif)

<!-- capture 147 -->
**Gameplay** · [Watch the GIF](../../comparisons/147.gif)

| A · One fixed picture | B · Blend nearby pictures |
| --- | --- |
| The gold branch stays put as the camera circles. | The branch changes sides as nearby views blend. |

Follow the highlighted tiles and the gold branch as the view circles and tilts. Three nearby tiles blend as the camera turns and tilts above the tree, which can soften leaf outlines.

`./capture --play 147` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#octahedral-impostors) · [↑ All options](#on-this-page)

<a name="item-148"></a>

## Billboards

**In short** — Turn a flat picture toward the camera so a sign stays readable as you walk around it.

[![Billboards. A, left — The diamond nearly disappears when the camera passes the edge of the sign. B, right — The diamond stays visible as the sign turns toward the camera.](../../comparisons/previews/148.png)](../../comparisons/148.gif)

<!-- capture 148 -->
**Gameplay** · [Watch the GIF](../../comparisons/148.gif)

| A · Fixed flat sign | B · Sign faces the camera |
| --- | --- |
| The diamond nearly disappears when the camera passes the edge of the sign. | The diamond stays visible as the sign turns toward the camera. |

Compare the diamond halfway through the turn and use the pole as a fixed reference. The picture uses one flat surface so turning it cannot reveal a solid backside.

`./capture --play 148` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#billboards) · [↑ All options](#on-this-page)

<a name="item-206"></a>

## Dithered LOD Transition

**In short** — Swaps scattered pixels between two levels of detail so a tree changes shape gradually.

[![Dithered LOD Transition. A, left — The entire crown changes at the threshold. B, right — A repeating pattern replaces a few pixels at a time.](../../comparisons/previews/206.png)](../../comparisons/206.gif)

<!-- capture 206 -->
**Gameplay** · [Watch the GIF](../../comparisons/206.gif)

| A · Swap shape in one frame | B · Exchange scattered pixels |
| --- | --- |
| The entire crown changes at the threshold. | A repeating pattern replaces a few pixels at a time. |

Watch the enlarged leaves during the pause halfway along the bar. A four-by-four threshold pattern mixes two views of the tree and can leave a visible grain.

`./capture --play 206` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#dithered-lod-transition) · [↑ All options](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Smooth motion without adding control lag](display.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Skip work the player cannot see →](visibility.md)
