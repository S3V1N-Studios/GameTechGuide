[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Compare ways to bounce light

**Try this.** Turn slowly away from a bright window. Screen-based light can disappear with it. Try stored light for static rooms or a 3D method for moving lights.

## On this page

**Try first** · [Bounced light vanishes at the edge](#item-11) — Screen-Space GI (SSGI)

**If the problem persists** · [Light a moving character](#item-7) — DDGI (Dynamic Diffuse Global Illumination)

**Go deeper** · [Store light in a 3D grid](#item-10) — Voxel GI (VXGI)

[Screen-Space GI (SSGI)](#item-11) · [Lumen-style Hybrid GI](#item-12) · [DDGI (Dynamic Diffuse Global Illumination)](#item-7) · [Radiance Cache](#item-8) · [Surfel GI](#item-9) · [Voxel GI (VXGI)](#item-10) · [Light propagation volumes (LPV)](#item-278) · [Signed distance field GI (SDFGI)](#item-279) · [Spherical Harmonics (SH) Lighting](#item-18) · [Bent Normals](#item-17) · [Light Portals](#item-33)

<a name="item-11"></a>

## Screen-Space GI (SSGI)

**In short** — Estimates bounce light from what the camera sees. A bright wall can stop helping when you turn away.

[![Screen-Space GI (SSGI). A, left — The ball keeps its neutral shade. B, right — The orange wall tints the ball while the wall is in view.](../../comparisons/previews/011.png)](../../comparisons/011.gif)

<!-- capture 011 -->
**Gameplay** · [Watch the GIF](../../comparisons/011.gif)

| A · Screen bounce off | B · Screen bounce on |
| --- | --- |
| The ball keeps its neutral shade. | The orange wall tints the ball while the wall is in view. |

Follow the left edge of the ball as the camera turns away from the orange wall. Godot calls this screen-based indirect lighting effect SSIL.

`./capture --play 11` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-gi-ssgi) · [↑ All options](#on-this-page)

<a name="item-12"></a>

## Lumen-style Hybrid GI

**In short** — Looks for reflected light in the current picture first. If the source is missing, it can search the 3D scene beyond the screen.

[![Lumen-style Hybrid GI. A, left — The reflection vanishes when the lamp leaves the screen. B, right — A world ray finds the hidden lamp and keeps the reflection visible.](../../comparisons/previews/012.png)](../../comparisons/012.gif)

<!-- capture 012 -->
**Teaching model** · [Watch the GIF](../../comparisons/012.gif)

| A · Screen lookup only | B · World ray on a screen miss |
| --- | --- |
| The reflection vanishes when the lamp leaves the screen. | A world ray finds the hidden lamp and keeps the reflection visible. |

Watch the left edge as the gold dot exits the small frame and the mirror moves toward the center. This Godot model tests the lamp center on screen and traces a single mirror ray on a miss.

[What is missing from this test?](../../IMPLEMENTATIONS.md#model-12)

`./capture --play 12` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#lumen-style-hybrid-gi) · [↑ All options](#on-this-page)

<a name="item-7"></a>

## DDGI (Dynamic Diffuse Global Illumination)

**In short** — Uses points around a room to track light bouncing off nearby surfaces. Each point checks many directions as the lighting changes.

[![DDGI (Dynamic Diffuse Global Illumination). A, left — Stored light keeps the wall bright after the shutter closes. B, right — The probes dim as the shutter blocks the opening and the wall follows.](../../comparisons/previews/007.png)](../../comparisons/007.gif)

<!-- capture 007 -->
**Gameplay** · [Watch the GIF](../../comparisons/007.gif)

| A · Probe frozen at startup | B · Probe updates as door closes |
| --- | --- |
| Stored light keeps the wall bright after the shutter closes. | The probes dim as the shutter blocks the opening and the wall follows. |

Compare the large round probe with the wall behind the crate when the last strip of daylight disappears. This software DDGI pass traces 192 directions at each of 12 probes and stores the light and distance information needed by one wall.

`./capture --play 7` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ddgi-dynamic-diffuse-global-illumination) · [↑ All options](#on-this-page)

<a name="item-8"></a>

## Radiance Cache

**In short** — Saves recent light calculations so nearby pixels or later frames can reuse them.

[![Radiance Cache. A, left — The return journey repeats seven lighting calculations. B, right — The return journey retrieves seven saved colors.](../../comparisons/previews/008.png)](../../comparisons/008.gif)

<!-- capture 008 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/008.gif)

| A · Calculate every visit | B · Reuse saved light samples |
| --- | --- |
| The return journey repeats seven lighting calculations. | The return journey retrieves seven saved colors. |

Watch the stop markers on the return trip as gold means a fresh calculation and mint means reuse. The software stores one diffuse light reading per stop and assumes that the four windows remain unchanged.

`./capture --play 8` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#radiance-cache) · [↑ All options](#on-this-page)

<a name="item-9"></a>

## Surfel GI

**In short** — Puts tiny light collectors on surfaces to track how light bounces between them.

![Surfel GI. A, left — The red wall is lit but the desktop stays gray. B, right — Red surface samples pass light to the nearby end of the desk.](../../comparisons/009.png)

<!-- capture 009 -->
**Gameplay**

| A · Direct light on the wall | B · Wall samples light the desk |
| --- | --- |
| The red wall is lit but the desktop stays gray. | Red surface samples pass light to the nearby end of the desk. |

Follow a row of dots along the desktop away from the red wall. The software evaluates the desk lamp on 16 red wall patches and transfers one diffuse bounce to 28 desktop patches.

`./capture --play 9` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#surfel-gi) · [↑ All options](#on-this-page)

<a name="item-10"></a>

## Voxel GI (VXGI)

**In short** — Divides the world into little cubes and uses their light to estimate the bounce.

![Voxel GI (VXGI). A, left — The divider keeps direct window light off the ball. B, right — Lit ceiling cells carry warm light across the divider to the ball.](../../comparisons/010.png)

<!-- capture 010 -->
**Gameplay**

| A · Direct light blocked | B · Voxel bounce over partition |
| --- | --- |
| The divider keeps direct window light off the ball. | Lit ceiling cells carry warm light across the divider to the ball. |

Check that both ceiling grids receive the same light. Then compare the side of the ball facing the divider. This CPU implementation of voxel cone tracing uses a 14 by 6 by 8 grid and six cones per sphere sample, independent of the NVIDIA SDK.

`./capture --play 10` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#voxel-gi-vxgi) · [↑ All options](#on-this-page)

<a name="item-278"></a>

## Light propagation volumes (LPV)

**In short** — Pass light between neighboring cells in a 3D grid to estimate how light bounces through a room. Light can leak through walls thinner than a cell.

[![Light propagation volumes (LPV). A, left — Only cells beside the opening receive light. B, right — Successive updates carry the window color across the room.](../../comparisons/previews/278.png)](../../comparisons/278.gif)

<!-- capture 278 -->
**Gameplay** · [Watch the GIF](../../comparisons/278.gif)

| A · Light stays at the window | B · Spread light between cells |
| --- | --- |
| Only cells beside the opening receive light. | Successive updates carry the window color across the room. |

Compare the advancing front of warm cells at the start and after six and twelve steps. The software shows one slice of a 3D grid that passes directional light to six neighbors per cell and loses energy at every step.

`./capture --play 278` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-279"></a>

## Signed distance field GI (SDFGI)

**In short** — Uses a distance map of the scenery to estimate how changing lights bounce around buildings and landscapes.

![Signed distance field GI (SDFGI). A, left — The ball behind the partition gets little light. B, right — Godot estimates a bounce into the shaded alcove.](../../comparisons/279.png)

<!-- capture 279 -->
**Gameplay**

| A · Direct light only | B · SDFGI |
| --- | --- |
| The ball behind the partition gets little light. | Godot estimates a bounce into the shaded alcove. |

Compare the ball beside the divider and inspect the probe view above it. Godot uses a distance field and probes to estimate the indirect light shown in example 1.

`./capture --play 279` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-18"></a>

## Spherical Harmonics (SH) Lighting

**In short** — Packs a smooth pattern of light from many directions into a handful of numbers.

[![Spherical Harmonics (SH) Lighting. A, left — The rotating helmet has one flat base color. B, right — The top of the helmet stays blue while the underside stays warm.](../../comparisons/previews/018.png)](../../comparisons/018.gif)

<!-- capture 018 -->
**Gameplay** · [Watch the GIF](../../comparisons/018.gif)

| A · Mean ambient color | B · Directional SH lighting |
| --- | --- |
| The rotating helmet has one flat base color. | The top of the helmet stays blue while the underside stays warm. |

Follow the visor as it turns and compare the shell with the source directions in the inset. The software projects 768 incoming directions into four spherical harmonic coefficients that preserve broad color changes but lose sharp lighting details.

`./capture --play 18` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#spherical-harmonics-sh-lighting) · [↑ All options](#on-this-page)

<a name="item-17"></a>

## Bent Normals

**In short** — Point in the average direction of the open space around a surface. This helps a shaded spot pick up the color of light from a nearby opening.

![Bent Normals. A, left — The floor samples light from overhead. B, right — The floor samples blue light from the opening.](../../comparisons/017.png)

<!-- capture 017 -->
**Gameplay**

| A · Surface normal | B · Bent normal |
| --- | --- |
| The floor samples light from overhead. | The floor samples blue light from the opening. |

Look inside the long slot to the right of the blue opening. The CPU averages unblocked rays to choose where to sample blue ambient light while keeping the amount of visible sky fixed.

`./capture --play 17` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bent-normals) · [↑ All options](#on-this-page)

<a name="item-33"></a>

## Light Portals

**In short** — Tell a renderer where to look for incoming light, like sampling a window instead of the whole wall.

![Light Portals. A, left — Many rays miss the window and leave speckles in the shadows. B, right — All 24 rays per pixel reach the opening and the corner looks smoother.](../../comparisons/033.png)

<!-- capture 033 -->
**Gameplay**

| A · Sample the whole wall | B · Sample through the window |
| --- | --- |
| Many rays miss the window and leave speckles in the shadows. | All 24 rays per pixel reach the opening and the corner looks smoother. |

Compare the dark right corner at the same exposure and ray count. Both software estimates trace 24 rays per pixel and weight each accepted ray by the sampled area to preserve average brightness.

`./capture --play 33` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#light-portals) · [↑ All options](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[← Brighten dark rooms naturally](bounce.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Keep many lamps running smoothly →](many.md)
