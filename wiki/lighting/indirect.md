[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Compare ways to bounce light

**Try this.** Turn slowly away from a bright window. Screen-based light can disappear with it. Try stored light for static rooms or a 3D method for moving lights.

## On this page

[Screen-Space GI (SSGI)](#item-11) · [Lumen-style Hybrid GI](#item-12) · [DDGI (Dynamic Diffuse Global Illumination)](#item-7) · [Radiance Cache](#item-8) · [Surfel GI](#item-9) · [Voxel GI (VXGI)](#item-10) · [Light propagation volumes (LPV)](#item-278) · [Signed distance field GI (SDFGI)](#item-279) · [Spherical Harmonics (SH) Lighting](#item-18) · [Bent Normals](#item-17) · [Light Portals](#item-33)

<a name="item-11"></a>

## Screen-Space GI (SSGI)

**In short** — Estimates bounce light from what the camera sees. A bright wall can stop helping when you turn away.

![Screen-Space GI (SSGI) screenshot. Without on the left, with on the right.](../../comparisons/011.png)

<!-- capture 011 -->
**Game capture** · [Replay 11](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Godot SSIL adds a screen-space bounce in the workshop.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-gi-ssgi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-12"></a>

## Lumen-style Hybrid GI

**In short** — Checks the current picture first, then traces through a 3D version of the scene to fill gaps.

![Lumen-style Hybrid GI. Without — Visible information runs out. With — Trace beyond the picture.](../../comparisons/012.png)

<!-- capture 012 -->
*Illustration* · [Contribute footage for 12](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#lumen-style-hybrid-gi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-7"></a>

## DDGI (Dynamic Diffuse Global Illumination)

**In short** — Sends rays out from scattered probes to keep soft, bounced light up to date.

![DDGI (Dynamic Diffuse Global Illumination). Without — Old lighting stays put. With — Rays update the light probes.](../../comparisons/007.png)

<!-- capture 007 -->
*Illustration* · [Contribute footage for 7](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ddgi-dynamic-diffuse-global-illumination) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-8"></a>

## Radiance Cache

**In short** — Saves recent light calculations so nearby pixels or later frames can reuse them.

![Radiance Cache. Without — Calculate the light again. With — Keep useful light samples.](../../comparisons/008.png)

<!-- capture 008 -->
*Illustration* · [Contribute footage for 8](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#radiance-cache) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-9"></a>

## Surfel GI

**In short** — Puts tiny light collectors on surfaces to track how light bounces between them.

![Surfel GI. Without — No light samples on surfaces. With — Collect light along surfaces.](../../comparisons/009.png)

<!-- capture 009 -->
*Illustration* · [Contribute footage for 9](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#surfel-gi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-10"></a>

## Voxel GI (VXGI)

**In short** — Divides the world into little cubes and uses their light to estimate the bounce.

![Voxel GI (VXGI). Without — Solid walls only. With — Track light in little cubes.](../../comparisons/010.png)

<!-- capture 010 -->
*Illustration* · [Contribute footage for 10](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#voxel-gi-vxgi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-278"></a>

## Light propagation volumes (LPV)

**In short** — Spread light between neighboring boxes in a 3D grid to approximate bounce light. Thin walls can leak.

![Light propagation volumes (LPV). Without — Light stays near the window. With — Nearby cells pass light along.](../../comparisons/278.png)

<!-- capture 278 -->
*Illustration* · [Contribute footage for 278](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-279"></a>

## Signed distance field GI (SDFGI)

**In short** — Uses a distance map of the scenery to estimate how changing lights bounce around buildings and landscapes.

![Signed distance field GI (SDFGI) screenshot. Without on the left, with on the right.](../../comparisons/279.png)

<!-- capture 279 -->
**Game capture** · [Replay 279](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch the white sphere beside the red wall as Godot SDFGI adds reflected light.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-18"></a>

## Spherical Harmonics (SH) Lighting

**In short** — Packs a smooth pattern of light from many directions into a handful of numbers.

![Spherical Harmonics (SH) Lighting. Without — One color for every direction. With — Keep the broad light directions.](../../comparisons/018.png)

<!-- capture 018 -->
*Illustration* · [Contribute footage for 18](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#spherical-harmonics-sh-lighting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-17"></a>

## Bent Normals

**In short** — Point toward the most open direction, helping a shaded spot pick up light from the right side.

![Bent Normals screenshot. Without on the left, with on the right.](../../comparisons/017.png)

<!-- capture 017 -->
**Game capture** · [Replay 17](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

A bent normal texture steers ambient lighting on the sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bent-normals) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-33"></a>

## Light Portals

**In short** — Tell a renderer where to look for incoming light, like sampling a window instead of the whole wall.

![Light Portals. Without — Search the whole room. With — Look through the window.](../../comparisons/033.png)

<!-- capture 033 -->
*Illustration* · [Contribute footage for 33](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#light-portals) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[← Brighten dark rooms naturally](bounce.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Keep many lamps running smoothly →](many.md)
