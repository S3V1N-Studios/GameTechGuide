[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# See what tracing rays can add

**Try this.** Compare a window, a shiny floor and a sunlit wall. Try one effect at a time. A ray is a line the game follows to see what it hits.

## On this page

[Hardware Ray Tracing](#item-79) · [Ray Queries / Inline Ray Tracing](#item-80) · [BVH (Bounding Volume Hierarchy)](#item-81) · [TLAS / BLAS](#item-82) · [RT Global Illumination (RTGI)](#item-83) · [RT Reflections](#item-84) · [RT Shadows](#item-85) · [RT Translucency](#item-86) · [RT Caustics](#item-87) · [Path Tracing](#item-88)

<a name="item-79"></a>

## Hardware Ray Tracing

**In short** — Uses specialized graphics hardware to speed up finding what a ray hits.

![Hardware Ray Tracing. Without — General calculations. With — Dedicated hardware finds hits.](../../comparisons/079.png)

<!-- capture 079 -->
*Illustration* · [Contribute footage for 79](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hardware-ray-tracing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-80"></a>

## Ray Queries / Inline Ray Tracing

**In short** — Let an ordinary graphics program ask a question like “Is anything between this point and the lamp?”

![Ray Queries / Inline Ray Tracing. Without — Separate search through objects. With — Ask for a hit while drawing.](../../comparisons/080.png)

<!-- capture 080 -->
*Illustration* · [Contribute footage for 80](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-queries-inline-ray-tracing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-81"></a>

## BVH (Bounding Volume Hierarchy)

**In short** — Groups objects inside nested boxes so a ray can skip whole groups it misses.

![BVH (Bounding Volume Hierarchy). Without — Check each triangle. With — Skip entire boxes.](../../comparisons/081.png)

<!-- capture 081 -->
*Illustration* · [Contribute footage for 81](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bvh-bounding-volume-hierarchy) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-82"></a>

## TLAS / BLAS

**In short** — A bottom-level structure groups one model’s triangles. A top-level one organizes the copies placed around the world.

![TLAS / BLAS. Without — Search loose triangles. With — Group models, then their copies.](../../comparisons/082.png)

<!-- capture 082 -->
*Illustration* · [Contribute footage for 82](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tlas-blas) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-83"></a>

## RT Global Illumination (RTGI)

**In short** — Tracks rays that bounce off surfaces to find where indirect light should go.

![RT Global Illumination (RTGI) screenshot. Without on the left, with on the right.](../../comparisons/083.png)

<!-- capture 083 -->
**Game capture** · [Replay 83](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Inspect the spheres and floor. The analytic shader uses one indirect bounce for path sampling.
<!-- /capture -->

Compare [Global Illumination (GI)](../../wiki/lighting/bounce.md#item-1) · [Real-time GI](../../wiki/lighting/bounce.md#item-2) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-global-illumination-rtgi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-84"></a>

## RT Reflections

**In short** — Another name for ray-traced reflections. A shiny helmet can show what’s behind the camera.

![RT Reflections GIF. Without on the left, with on the right.](../../comparisons/084.gif)

<!-- capture 084 -->
**Game capture** · [Replay 84](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Watch light move across the spheres. A custom GPU shader intersects rays with geometry.
<!-- /capture -->

Compare [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) · [Screen-Space Reflections (SSR)](../../wiki/lighting/mirrors.md#item-66) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-reflections) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-85"></a>

## RT Shadows

**In short** — Another name for ray-traced shadows. A fence can block sunlight even when the fence is off screen.

![RT Shadows GIF. Without on the left, with on the right.](../../comparisons/085.gif)

<!-- capture 085 -->
**Game capture** · [Replay 85](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Watch light move across the spheres. A custom GPU shader intersects rays with geometry.
<!-- /capture -->

Compare [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) · [Shadow Maps](../../wiki/lighting/shadows.md#item-43) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-86"></a>

## RT Translucency

**In short** — Traces light through see-through materials so thick glass can bend the view behind it.

![RT Translucency GIF. Without on the left, with on the right.](../../comparisons/086.gif)

<!-- capture 086 -->
**Game capture** · [Replay 86](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Watch light move across the spheres. A custom GPU shader intersects rays with geometry.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-translucency) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-87"></a>

## RT Caustics

**In short** — Tracks light focused by glass or water to make bright shapes, like sunlight through a bottle.

![RT Caustics. Without — Plain pool floor. With — Rays focus into bright lines.](../../comparisons/087.png)

<!-- capture 087 -->
*Illustration* · [Contribute footage for 87](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Water Caustics](../../wiki/world/underwater.md#item-187) · [Refraction](../../wiki/world/underwater.md#item-189) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-caustics) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-88"></a>

## Path Tracing

**In short** — Follows many possible light paths through a scene. More paths reduce grain but take more time.

![Path Tracing screenshot. Without on the left, with on the right.](../../comparisons/088.png)

<!-- capture 088 -->
**Game capture** · [Replay 88](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Inspect the spheres and floor. The analytic shader uses one indirect bounce for path sampling.
<!-- /capture -->

Compare [Hardware Ray Tracing](../../wiki/lighting/rays.md#item-79) · [Denoising](../../wiki/lighting/noise.md#item-89) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#path-tracing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Ray queries](https://docs.vulkan.org/tutorial/latest/Building_a_Simple_Engine/Advanced_Topics/Ray_Query_Rendering.html) · [BLAS and TLAS](https://docs.vulkan.org/tutorial/latest/courses/18_Ray_tracing/02_Acceleration_structures.html)

---

[← Make water, glass and metal reflect the world](mirrors.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Clean up speckles in traced light →](noise.md)
