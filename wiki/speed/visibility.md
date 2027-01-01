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
**Gameplay** · [Watch the GIF](../../comparisons/157.gif)

| A · Draw every chair | B · Skip fully hidden chairs |
| --- | --- |
| The game sends all five chairs for drawing. | A chair enters the draw list when it peeks past the wall. |

Follow the left edge of the moving wall and count the bright seats on the map. This 2D test skips fully covered chairs and still draws any chair that sticks out past the wall.

`./capture --play 157` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

**Related choices**

- [Frustum Culling](../../wiki/speed/visibility.md#item-156) — Skips objects outside the camera’s field of view.
- [Hi-Z Occlusion](../../wiki/speed/visibility.md#item-158) — Groups nearby pixels and records the farthest visible surface in each group. One check can then show that an entire object lies hidden behind that group.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#occlusion-culling) · [↑ All options](#on-this-page)

<a name="item-158"></a>

## Hi-Z Occlusion

**In short** — Groups nearby pixels and records the farthest visible surface in each group. One check can then show that an entire object lies hidden behind that group.

![Hi-Z Occlusion. A, left — The square behind the pier needs 64 depth checks. B, right — One coarse tile rules out the same hidden square.](../../comparisons/158.png)

<!-- capture 158 -->
**Measured in this scene**

| A · Test individual depths | B · Test a coarse depth tile |
| --- | --- |
| The square behind the pier needs 64 depth checks. | One coarse tile rules out the same hidden square. |

Find the bright square and compare which depth map has a highlighted border. Each smaller depth map keeps the farthest sample from each group of four so an opening can keep an object visible.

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

![Depth prepass / Z-prepass. A, left — The GPU shades the hills before the castle covers them. B, right — An extra draw records the nearest depth so only the visible layer needs color.](../../comparisons/247.png)

<!-- capture 247 -->
**Measured in this scene**

| A · Draw color from far to near | B · Draw depth before color |
| --- | --- |
| The GPU shades the hills before the castle covers them. | An extra draw records the nearest depth so only the visible layer needs color. |

Compare the matching castle views and look for gold on the small map where the color shader ran more than once. The Vulkan counters measure color shader runs and leave out the cost of drawing the geometry twice.

`./capture --play 247` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkdepth.gd) · [Vulkan source](../../game/native/vkdepth/main.cpp)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-248"></a>

## Early Z

**In short** — Checks whether another surface already hides a pixel before spending time coloring it, when possible.

![Early Z. A, left — The shader runs even for layers behind the castle wall. B, right — The depth test rejects the hidden layers before they reach the shader.](../../comparisons/248.png)

<!-- capture 248 -->
**Measured in this scene**

| A · Shade before testing depth | B · Test depth before shading |
| --- | --- |
| The shader runs even for layers behind the castle wall. | The depth test rejects the hidden layers before they reach the shader. |

Check the white marker on the wall and compare five shader runs with one for the same pixel. Both Vulkan draws start with the nearest surfaces and use no separate depth pass.

`./capture --play 248` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkdepth.gd) · [Vulkan source](../../game/native/vkdepth/main.cpp)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-233"></a>

## Overdraw Reduction

**In short** — Reduces how often the game colors the same pixel, for example by skipping surfaces hidden behind a wall.

![Overdraw Reduction. A, left — The dust pixel gets shaded seven times. B, right — Only four layers need shading at the same spot.](../../comparisons/233.png)

<!-- capture 233 -->
**Measured in this scene**

| A · Shade every layer | B · Skip covered layers |
| --- | --- |
| The dust pixel gets shaded seven times. | Only four layers need shading at the same spot. |

Match the wall first and then check the outlined pixel on the shared heat scale. The software renderer counts actual shading calls for an 80 by 48 image, including three layers of transparent dust.

`./capture --play 233` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#overdraw-reduction) · [↑ All options](#on-this-page)

<a name="item-341"></a>

## Portal and room culling

**In short** — Uses doorways and room connections to skip whole areas the camera cannot see.

[![Portal and room culling. A, left — Even unseen rooms remain on the list. B, right — Opening the door brings two more rooms into consideration.](../../comparisons/previews/341.png)](../../comparisons/341.gif)

<!-- capture 341 -->
**Gameplay** · [Watch the GIF](../../comparisons/341.gif)

| A · Consider all rooms | B · Follow open doors |
| --- | --- |
| Even unseen rooms remain on the list. | Opening the door brings two more rooms into consideration. |

Watch the room outlines below the hall as the first door opens. This straight hallway uses the overlap between door openings to decide which rooms to visit.

`./capture --play 341` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html)

---

[← Draw large crowds and forests cheaply](distance.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Enter a large world without a pause →](loading.md)
