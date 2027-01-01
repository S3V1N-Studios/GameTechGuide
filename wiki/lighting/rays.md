[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# See what tracing rays can add

**Try this.** Compare a window, a shiny floor and a sunlit wall. Try one effect at a time. A ray is a line the game follows to see what it hits.

## On this page

**Try first** · [Follow a ray to its first hit](#item-80) — Ray Queries / Inline Ray Tracing

**If the problem persists** · [Skip whole groups of objects](#item-81) — BVH (Bounding Volume Hierarchy)

**Go deeper** · [Trace several bounces](#item-88) — Path Tracing

[Hardware Ray Tracing](#item-79) · [Ray Queries / Inline Ray Tracing](#item-80) · [BVH (Bounding Volume Hierarchy)](#item-81) · [TLAS / BLAS](#item-82) · [RT Global Illumination (RTGI)](#item-83) · [RT Reflections](#item-84) · [RT Shadows](#item-85) · [RT Translucency](#item-86) · [RT Caustics](#item-87) · [Path Tracing](#item-88)

<a name="item-79"></a>

## Hardware Ray Tracing

**In short** — Uses specialized graphics hardware to speed up finding what a ray hits.

![Hardware Ray Tracing. A, left — The water reflects the color of the sky. B, right — The lighthouse and trees appear upside down in the ripples.](../../comparisons/079.png)

<!-- capture 079 -->
**Gameplay**

| A · Sky color alone | B · Trace water reflections |
| --- | --- |
| The water reflects the color of the sky. | The lighthouse and trees appear upside down in the ripples. |

Look below the red lighthouse for a second striped tower. The water sends a ray into a hardware acceleration structure for each reflection sample. The number counts rays that met the island.

`./capture --play 79` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkrays.gd) · [Vulkan source](../../game/native/vkrays/main.cpp)

[How Vulkan ray queries work](https://docs.vulkan.org/guide/latest/extensions/ray_tracing.html)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hardware-ray-tracing) · [↑ All options](#on-this-page)

<a name="item-80"></a>

## Ray Queries / Inline Ray Tracing

**In short** — Let a graphics program check what a ray hits while drawing a surface. It can ask whether anything blocks the path to a lamp.

![Ray Queries / Inline Ray Tracing. A, left — Every sun-facing surface gets direct light. B, right — Trees and buildings block sunlight on the ground.](../../comparisons/080.png)

<!-- capture 080 -->
**Gameplay**

| A · Unblocked sunlight | B · Inline visibility query |
| --- | --- |
| Every sun-facing surface gets direct light. | Trees and buildings block sunlight on the ground. |

Follow the dark shapes from the feet of the trees across the grass. The shading program asks whether anything lies between a surface and the sun. Each visible point needs at most one extra query.

`./capture --play 80` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkrays.gd) · [Vulkan source](../../game/native/vkrays/main.cpp)

[How Vulkan ray queries work](https://docs.vulkan.org/guide/latest/extensions/ray_tracing.html)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-queries-inline-ray-tracing) · [↑ All options](#on-this-page)

<a name="item-81"></a>

## BVH (Bounding Volume Hierarchy)

**In short** — Groups objects inside nested boxes so a ray can skip whole groups it misses.

[![BVH (Bounding Volume Hierarchy). A, left — The ray checks all 32 tree triangles. B, right — A missed parent box skips both trees inside it.](../../comparisons/previews/081.png)](../../comparisons/081.gif)

<!-- capture 081 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/081.gif)

| A · Check every triangle | B · Reject missed bounds |
| --- | --- |
| The ray checks all 32 tree triangles. | A missed parent box skips both trees inside it. |

Compare the gray branches and triangle counts while the white hit ring moves. Counts include actual ray tests against 2D triangles and exclude box tests.

`./capture --play 81` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bvh-bounding-volume-hierarchy) · [↑ All options](#on-this-page)

<a name="item-82"></a>

## TLAS / BLAS

**In short** — A bottom-level structure groups one model’s triangles. A top-level one organizes the copies placed around the world.

[![TLAS / BLAS. A, left — The moving tree changes all eight of its world triangles. B, right — One placement moves while the shared tree stays the same.](../../comparisons/previews/082.png)](../../comparisons/082.gif)

<!-- capture 082 -->
**Gameplay** · [Watch the GIF](../../comparisons/082.gif)

| A · World-space triangles | B · One tree and its placements |
| --- | --- |
| The moving tree changes all eight of its world triangles. | One placement moves while the shared tree stays the same. |

Watch the third tree pass the ray and compare where the white hit ring lands. The software tracer refits the moving instance and its parent boxes while keeping the shared triangle hierarchy unchanged.

`./capture --play 82` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tlas-blas) · [↑ All options](#on-this-page)

<a name="item-83"></a>

## RT Global Illumination (RTGI)

**In short** — Tracks rays that bounce off surfaces to find where indirect light should go.

![RT Global Illumination (RTGI). A, left — The shaded side of the white ball stays gray. B, right — Light bouncing off the wall adds a red tint.](../../comparisons/083.png)

<!-- capture 083 -->
**Gameplay**

| A · Direct light only | B · One bounce from the red wall |
| --- | --- |
| The shaded side of the white ball stays gray. | Light bouncing off the wall adds a red tint. |

Inspect the left side of the ball next to the red wall. This test averages 48 diffuse rays per point and keeps only the light returned by the red wall.

`./capture --play 83` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [Global Illumination (GI)](../../wiki/lighting/bounce.md#item-1) — Includes light that bounces off other surfaces. Light reflected from the floor can brighten the underside of a ball.
- [Real-time GI](../../wiki/lighting/bounce.md#item-2) — Updates bounced light as you play, so switching on a lamp can brighten a spot around a corner.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-global-illumination-rtgi) · [↑ All options](#on-this-page)

<a name="item-84"></a>

## RT Reflections

**In short** — Trace reflected rays from a shiny surface into the scene. The curve of a helmet visor can squeeze a wide reflection into a narrow strip.

[![RT Reflections. A, left — The curved helmet visor shows only sky. B, right — A striped red beacon moves across the visor.](../../comparisons/previews/084.png)](../../comparisons/084.gif)

<!-- capture 084 -->
**Gameplay** · [Watch the GIF](../../comparisons/084.gif)

| A · Sky on the visor | B · Beacon on the visor |
| --- | --- |
| The curved helmet visor shows only sky. | A striped red beacon moves across the visor. |

Track the compressed red reflection across the curved band of glass. This second ray-traced reflection example uses a curved visor and a moving object behind the camera.

`./capture --play 84` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) — Follow a reflected ray into the 3D scene so a mirror can show a beacon behind the camera.
- [Screen-Space Reflections (SSR)](../../wiki/lighting/mirrors.md#item-66) — Reuses visible pixels for reflections. A mirror can lose an object as soon as it leaves the screen.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-reflections) · [↑ All options](#on-this-page)

<a name="item-85"></a>

## RT Shadows

**In short** — Trace rays toward a light to find what blocks it. Even a fence behind the camera can cast shadows across the floor.

[![RT Shadows. A, left — Light reaches the floor through every fence bar. B, right — The unseen bars cast moving stripes across the floor.](../../comparisons/previews/085.png)](../../comparisons/085.gif)

<!-- capture 085 -->
**Gameplay** · [Watch the GIF](../../comparisons/085.gif)

| A · Fence ignored | B · Offscreen fence casts stripes |
| --- | --- |
| Light reaches the floor through every fence bar. | The unseen bars cast moving stripes across the floor. |

Follow the stripes across the gold ball and the tiles as the light moves. The shader checks the fence behind the camera on each shadow ray, adding a visibility test.

`./capture --play 85` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) — Follow lines from a surface toward a light to see what gets in the way.
- [Shadow Maps](../../wiki/lighting/shadows.md#item-43) — Store the distance to the first surface the light can see in each direction. A point farther along the same line falls in shadow.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-shadows) · [↑ All options](#on-this-page)

<a name="item-86"></a>

## RT Translucency

**In short** — Traces light through see-through materials so thick glass can bend the view behind it.

[![RT Translucency. A, left — You can see straight through the clear shell. B, right — The thick glass bends and enlarges parts of the checkerboard.](../../comparisons/previews/086.png)](../../comparisons/086.gif)

<!-- capture 086 -->
**Gameplay** · [Watch the GIF](../../comparisons/086.gif)

| A · Thin clear shell | B · Thick refracting glass |
| --- | --- |
| You can see straight through the clear shell. | The thick glass bends and enlarges parts of the checkerboard. |

Follow a tile edge across the glass rim as the camera moves. Both views keep the rim highlight while B bends the ray at entry and exit using a refractive index of 1.45.

`./capture --play 86` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-translucency) · [↑ All options](#on-this-page)

<a name="item-87"></a>

## RT Caustics

**In short** — Trace how glass or water bends and concentrates light, creating bright patterns like the moving bands on a pool floor.

[![RT Caustics. A, left — The submerged tiles keep their usual colors. B, right — Waves overhead focus bright moving bands onto the tiles.](../../comparisons/previews/087.png)](../../comparisons/087.gif)

<!-- capture 087 -->
**Gameplay** · [Watch the GIF](../../comparisons/087.gif)

| A · Even pool lighting | B · Refracted sunlight |
| --- | --- |
| The submerged tiles keep their usual colors. | Waves overhead focus bright moving bands onto the tiles. |

Watch the light cross the dark lane marking on the pool floor. The shader estimates brightness from the spacing of nearby refracted rays, so it can miss overlapping beams.

`./capture --play 87` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

**Related choices**

- [Water Caustics](../../wiki/world/underwater.md#item-187) — Make moving webs of light on a pool floor where ripples concentrate sunlight.
- [Refraction](../../wiki/world/underwater.md#item-189) — Light changes direction as it passes between materials. That can make a straight post look bent at the waterline.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rt-caustics) · [↑ All options](#on-this-page)

<a name="item-88"></a>

## Path Tracing

**In short** — Follows many possible light paths through a scene. More paths reduce grain but take more time.

[![Path Tracing. A, left — One random path per pixel leaves grain across the room. B, right — Averaging more paths smooths the same view.](../../comparisons/previews/088.png)](../../comparisons/088.gif)

<!-- capture 088 -->
**Gameplay** · [Watch the GIF](../../comparisons/088.gif)

| A · One path per pixel | B · Average up to 64 paths |
| --- | --- |
| One random path per pixel leaves grain across the room. | Averaging more paths smooths the same view. |

Watch the floor below the green ball as the count doubles. The shader recomputes the same growing set of paths with one diffuse bounce each.

`./capture --play 88` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [Hardware Ray Tracing](../../wiki/lighting/rays.md#item-79) — Uses specialized graphics hardware to speed up finding what a ray hits.
- [Denoising](../../wiki/lighting/noise.md#item-89) — Cleans up the grain left when there’s only time to trace a few rays.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#path-tracing) · [↑ All options](#on-this-page)

## Further reading

[Ray queries](https://docs.vulkan.org/tutorial/latest/Building_a_Simple_Engine/Advanced_Topics/Ray_Query_Rendering.html) · [BLAS and TLAS](https://docs.vulkan.org/tutorial/latest/courses/18_Ray_tracing/02_Acceleration_structures.html)

---

[← Make water, glass and metal reflect the world](mirrors.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Clean up speckles in traced light →](noise.md)
