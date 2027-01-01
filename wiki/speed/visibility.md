[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Skip work the player cannot see

**Try this.** Face a crowded street, then a solid wall. Compare the drawing work. Move around the corner slowly to catch objects appearing too late.

## On this page

[Frustum Culling](#item-156) · [Occlusion Culling](#item-157) · [Hi-Z Occlusion](#item-158) · [Distance Culling](#item-159) · [Back-face culling](#item-246) · [Depth prepass / Z-prepass](#item-247) · [Early Z](#item-248) · [Overdraw Reduction](#item-233) · [Portal and room culling](#item-341)

<a name="item-156"></a>

## Frustum Culling

**In short** — Skips objects outside the camera’s field of view.

![Frustum Culling GIF. Without on the left, with on the right.](../../comparisons/156.gif)

<!-- capture 156 -->
**Game capture** · [Replay 156](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

Compare [Occlusion Culling](../../wiki/speed/visibility.md#item-157) · [Distance Culling](../../wiki/speed/visibility.md#item-159) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#frustum-culling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-157"></a>

## Occlusion Culling

**In short** — Skips objects hidden behind other objects, like furniture behind a solid wall.

![Occlusion Culling. Without — Draw behind the wall. With — Skip the hidden trees.](../../comparisons/157.png)

<!-- capture 157 -->
*Illustration* · [Contribute footage for 157](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Frustum Culling](../../wiki/speed/visibility.md#item-156) · [Hi-Z Occlusion](../../wiki/speed/visibility.md#item-158) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#occlusion-culling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-158"></a>

## Hi-Z Occlusion

**In short** — Tests a whole object against rough copies of the scene’s depth map to see if anything hides it completely.

![Hi-Z Occlusion. Without — Test hidden trees one by one. With — Rule out a whole covered area.](../../comparisons/158.png)

<!-- capture 158 -->
*Illustration* · [Contribute footage for 158](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hi-z-occlusion) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-159"></a>

## Distance Culling

**In short** — Stops drawing small objects beyond a chosen distance.

![Distance Culling GIF. Without on the left, with on the right.](../../comparisons/159.gif)

<!-- capture 159 -->
**Game capture** · [Replay 159](../../game/README.md#play-a-comparison) · [Scene code](../../game/swarm.gd)

Watch the live counter while the same turret fires. Counts describe this scene, not a measured speedup.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#distance-culling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-246"></a>

## Back-face culling

**In short** — Skips the backs of triangles on closed objects, like the inside of a solid box.

![Back-face culling screenshot. Without on the left, with on the right.](../../comparisons/246.png)

<!-- capture 246 -->
**Game capture** · [Replay 246](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Inspect the visibility of the ball behind the plank or through the cutouts.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-247"></a>

## Depth prepass / Z-prepass

**In short** — Draws just the nearest depths first so hidden surfaces can skip expensive coloring work.

![Depth prepass / Z-prepass. Without — Color objects before hiding them. With — Check depth before coloring.](../../comparisons/247.png)

<!-- capture 247 -->
*Illustration* · [Contribute footage for 247](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-248"></a>

## Early Z

**In short** — Checks whether another surface already hides a pixel before spending time coloring it, when possible.

![Early Z. Without — Color a hidden point. With — Reject the point early.](../../comparisons/248.png)

<!-- capture 248 -->
*Illustration* · [Contribute footage for 248](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-233"></a>

## Overdraw Reduction

**In short** — Avoids painting the same pixel repeatedly, especially when most layers will be hidden.

![Overdraw Reduction. Without — Color the hidden furniture too. With — Paint the visible wall once.](../../comparisons/233.png)

<!-- capture 233 -->
*Illustration* · [Contribute footage for 233](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#overdraw-reduction) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-341"></a>

## Portal and room culling

**In short** — Uses doorways and room connections to skip whole areas the camera cannot see.

![Portal and room culling. Without — Other rooms still drawn. With — The wall hides the next room.](../../comparisons/341.png)

<!-- capture 341 -->
*Illustration* · [Contribute footage for 341](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html)

---

[← Draw large crowds and forests cheaply](distance.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Enter a large world without a pause →](loading.md)
