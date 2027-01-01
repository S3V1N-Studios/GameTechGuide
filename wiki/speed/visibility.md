[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Skip work the player cannot see

**Try this.** Face a crowded street, then a solid wall. Compare the drawing work. Move around the corner slowly to catch objects appearing too late.

## On this page

**Try first** · [Skip objects outside the camera](#item-156) — Frustum Culling

**If the problem persists** · [Skip objects behind a wall](#item-157) — Occlusion Culling

**Go deeper** · [Test visibility at several scales](#item-158) — Hi-Z Occlusion

[Frustum Culling](#item-156) · [Occlusion Culling](#item-157) · [Hi-Z Occlusion](#item-158) · [Distance Culling](#item-159) · [Back-face culling](#item-246) · [Depth prepass / Z-prepass](#item-247) · [Early Z](#item-248) · [Overdraw Reduction](#item-233) · [Portal and room culling](#item-341)

<a name="item-156"></a>

## Frustum Culling

**In short** — Skips objects outside the camera’s field of view.

[![Frustum Culling. A, left — The game submits all 65 boats, including those outside the view. B, right — The game skips boats whose bounds fall completely outside the camera view.](../../comparisons/previews/156.png)](../../comparisons/156.gif)

<!-- capture 156 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/156.gif)

| A · Submit every boat | B · Manual camera bounds check |
| --- | --- |
| The game submits all 65 boats, including those outside the view. | The game skips boats whose bounds fall completely outside the camera view. |

Follow the filled dots in the overhead wedge and compare the submission totals while the main views stay alike. The counter tracks the game's list before Godot does its own visibility checks.

`./capture --play 156` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

**Related choices**

- [Occlusion Culling](../../wiki/speed/visibility.md#item-157) — Skips objects hidden behind other objects, like furniture behind a solid wall.
- [Distance Culling](../../wiki/speed/visibility.md#item-159) — Stops drawing an object when it passes a chosen distance from the camera.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#frustum-culling) · [↑ All options](#on-this-page)

<a name="item-157"></a>

## Occlusion Culling

**In short** — Skips objects hidden behind other objects, like furniture behind a solid wall.

[![Occlusion Culling. A, left — The game sends all five chairs for drawing. B, right — A chair enters the draw list when it peeks past the wall.](../../comparisons/previews/157.png)](../../comparisons/157.gif)

<!-- capture 157 -->
**Teaching model** · [Watch the GIF](../../comparisons/157.gif)

| A · Draw every chair | B · Skip fully hidden chairs |
| --- | --- |
| The game sends all five chairs for drawing. | A chair enters the draw list when it peeks past the wall. |

Follow the left edge of the moving wall and count the bright seats on the map. The model tests the full width of each chair against a solid rectangular wall.

`./capture --play 157` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

**Related choices**

- [Frustum Culling](../../wiki/speed/visibility.md#item-156) — Skips objects outside the camera’s field of view.
- [Hi-Z Occlusion](../../wiki/speed/visibility.md#item-158) — Groups nearby pixels and records the farthest visible surface in each group. One check can then show that an entire object lies hidden behind that group.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#occlusion-culling) · [↑ All options](#on-this-page)

<a name="item-158"></a>

## Hi-Z Occlusion

**In short** — Groups nearby pixels and records the farthest visible surface in each group. One check can then show that an entire object lies hidden behind that group.

![Hi-Z Occlusion. A, left — The small square needs 64 depth checks. B, right — One conservative tile covers the same square.](../../comparisons/158.png)

<!-- capture 158 -->
**Teaching model**

| A · Test individual depths | B · Test a coarse depth tile |
| --- | --- |
| The small square needs 64 depth checks. | One conservative tile covers the same square. |

Find the bright square and compare which depth map has a highlighted border. Each smaller map keeps the farthest depth from each group of four samples so gaps remain visible.

`./capture --play 158` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hi-z-occlusion) · [↑ All options](#on-this-page)

<a name="item-159"></a>

## Distance Culling

**In short** — Stops drawing an object when it passes a chosen distance from the camera.

[![Distance Culling. A, left — The marked boat stays visible on both sides of the white arc. B, right — The boat appears inside the arc and vanishes as it passes back out.](../../comparisons/previews/159.png)](../../comparisons/159.gif)

<!-- capture 159 -->
**Gameplay** · [Watch the GIF](../../comparisons/159.gif)

| A · Keep distant boats visible | B · Hide boats beyond 8 m |
| --- | --- |
| The marked boat stays visible on both sides of the white arc. | The boat appears inside the arc and vanishes as it passes back out. |

Follow the gold pointer as the distance to the boat crosses 8 metres twice. A hard distance cutoff can make a whole boat appear at once.

`./capture --play 159` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#distance-culling) · [↑ All options](#on-this-page)

<a name="item-246"></a>

## Back-face culling

**In short** — Skips triangles that face away from the camera. This saves work on solid objects but can leave an open shell looking empty.

[![Back-face culling. A, left — Amber interior faces show through the rotating opening. B, right — The opening reveals the workshop behind it.](../../comparisons/previews/246.png)](../../comparisons/246.gif)

<!-- capture 246 -->
**Gameplay** · [Watch the GIF](../../comparisons/246.gif)

| A · Both sides of the shell | B · Back faces culled |
| --- | --- |
| Amber interior faces show through the rotating opening. | The opening reveals the workshop behind it. |

Watch inside the teal rim as the shell turns. Open objects sometimes need both sides drawn so that their interiors stay visible.

`./capture --play 246` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-247"></a>

## Depth prepass / Z-prepass

**In short** — Draws just the nearest depths first so hidden surfaces can skip expensive coloring work.

![Depth prepass / Z-prepass. A, left — Hidden fragments run through shading behind the wall. B, right — An extra pass finds visible depths and cuts the shading count.](../../comparisons/247.png)

<!-- capture 247 -->
**Teaching model**

| A · Color first | B · Find nearest depths first |
| --- | --- |
| Hidden fragments run through shading behind the wall. | An extra pass finds visible depths and cuts the shading count. |

Match the final wall and compare extra depth checks with saved shading work. The counters track a software rasterizer drawing from far to near and do not predict GPU time.

`./capture --play 247` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-248"></a>

## Early Z

**In short** — Checks whether another surface already hides a pixel before spending time coloring it, when possible.

[![Early Z. A, left — The far surface gets colored before its result is discarded. B, right — The wall depth rejects the far surface before coloring.](../../comparisons/previews/248.png)](../../comparisons/248.gif)

<!-- capture 248 -->
**Teaching model** · [Watch the GIF](../../comparisons/248.gif)

| A · Shade before testing depth | B · Test depth before shading |
| --- | --- |
| The far surface gets colored before its result is discarded. | The wall depth rejects the far surface before coloring. |

Follow the steps below the enlarged pixel where depth 3 hides depth 7. This front-to-back model uses depth already written by the wall and adds no separate depth pass.

`./capture --play 248` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-233"></a>

## Overdraw Reduction

**In short** — Reduces how often the game colors the same pixel, for example by skipping surfaces hidden behind a wall.

![Overdraw Reduction. A, left — The dust pixel gets shaded seven times. B, right — Only four layers need shading at the same spot.](../../comparisons/233.png)

<!-- capture 233 -->
**Teaching model**

| A · Shade every layer | B · Skip covered layers |
| --- | --- |
| The dust pixel gets shaded seven times. | Only four layers need shading at the same spot. |

Match the wall first and then check the outlined pixel on the shared heat scale. This software rasterizer counts shading operations on an 80 by 48 image including three transparent dust layers.

`./capture --play 233` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#overdraw-reduction) · [↑ All options](#on-this-page)

<a name="item-341"></a>

## Portal and room culling

**In short** — Uses doorways and room connections to skip whole areas the camera cannot see.

[![Portal and room culling. A, left — Even unseen rooms remain on the list. B, right — Opening the door brings two more rooms into consideration.](../../comparisons/previews/341.png)](../../comparisons/341.gif)

<!-- capture 341 -->
**Teaching model** · [Watch the GIF](../../comparisons/341.gif)

| A · Consider all rooms | B · Follow open doors |
| --- | --- |
| Even unseen rooms remain on the list. | Opening the door brings two more rooms into consideration. |

Watch the room outlines below the hall as the first door opens. This straight hallway model tests door connectivity without angled sight lines.

`./capture --play 341` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html)

---

[← Draw large crowds and forests cheaply](distance.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Enter a large world without a pause →](loading.md)
