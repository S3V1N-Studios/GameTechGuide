[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Brighten dark rooms naturally

**Try this.** Put a red rug beside a white wall. Look for a faint pink tint, then open a door and see whether the light changes.

## On this page

[Global Illumination (GI)](#item-1) · [Color Bleeding](#item-14) · [Multi-Bounce Indirect Light](#item-13) · [Real-time GI](#item-2) · [Baked GI](#item-3) · [Lightmaps](#item-4) · [Light Probes](#item-5) · [Irradiance Volumes](#item-6) · [Skylight Occlusion](#item-16) · [Light Leaking Prevention](#item-39)

<a name="item-1"></a>

## Global Illumination (GI)

**In short** — Lets light bounce around a scene, like sunlight hitting the floor and lighting the ceiling.

![Global Illumination (GI) screenshot. Without on the left, with on the right.](../../comparisons/001.png)

<!-- capture 001 -->
**Game capture** · [Replay 1](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch the white sphere beside the red wall as Godot SDFGI adds reflected light.
<!-- /capture -->

Compare [Real-time GI](../../wiki/lighting/bounce.md#item-2) · [Baked GI](../../wiki/lighting/bounce.md#item-3) · [Color Bleeding](../../wiki/lighting/bounce.md#item-14) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#global-illumination-gi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-14"></a>

## Color Bleeding

**In short** — Lets a red carpet tint the underside of a white sofa pink.

![Color Bleeding screenshot. Without on the left, with on the right.](../../comparisons/014.png)

<!-- capture 014 -->
**Game capture** · [Replay 14](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch the white sphere beside the red wall as Godot SDFGI adds reflected light.
<!-- /capture -->

Compare [Global Illumination (GI)](../../wiki/lighting/bounce.md#item-1) · [Subsurface Scattering (SSS)](../../wiki/surfaces/coatings.md#item-114) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#color-bleeding) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-13"></a>

## Multi-Bounce Indirect Light

**In short** — Follows light through several bounces so daylight can reach farther down a hallway.

![Multi-Bounce Indirect Light screenshot. Without on the left, with on the right.](../../comparisons/013.png)

<!-- capture 013 -->
**Game capture** · [Replay 13](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare SDFGI bounce feedback of zero and one in the same room.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#multi-bounce-indirect-light) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-2"></a>

## Real-time GI

**In short** — Updates bounced light as you play, so opening a door can brighten the room.

![Real-time GI GIF. Without on the left, with on the right.](../../comparisons/002.gif)

<!-- capture 002 -->
**Game capture** · [Replay 2](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

The light switches on. Watch the shaded side of the sphere with dynamic SDFGI.
<!-- /capture -->

Compare [Baked GI](../../wiki/lighting/bounce.md#item-3) · [Screen-Space GI (SSGI)](../../wiki/lighting/indirect.md#item-11) · [Lumen-style Hybrid GI](../../wiki/lighting/indirect.md#item-12) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#real-time-gi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-3"></a>

## Baked GI

**In short** — Works out the bounce light ahead of time. Cheap to show, harder to change.

![Baked GI. Without — No stored bounce light. With — Soft light calculated earlier.](../../comparisons/003.png)

<!-- capture 003 -->
*Illustration* · [Contribute footage for 3](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#baked-gi) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-4"></a>

## Lightmaps

**In short** — Store lighting calculated ahead of time in pictures wrapped around walls, floors and other scenery.

![Lightmaps. Without — Bare walls and floor. With — Lighting painted onto surfaces.](../../comparisons/004.png)

<!-- capture 004 -->
*Illustration* · [Contribute footage for 4](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Baked GI](../../wiki/lighting/bounce.md#item-3) · [Light Probes](../../wiki/lighting/bounce.md#item-5) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#lightmaps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-5"></a>

## Light Probes

**In short** — Sample the light at points in the air so a moving character picks up the room’s colors.

![Light Probes. Without — Ball ignores the room. With — Ball picks up nearby light.](../../comparisons/005.png)

<!-- capture 005 -->
*Illustration* · [Contribute footage for 5](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Lightmaps](../../wiki/lighting/bounce.md#item-4) · [Irradiance Volumes](../../wiki/lighting/bounce.md#item-6) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#light-probes) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-6"></a>

## Irradiance Volumes

**In short** — Fill a region with light samples so objects between them can blend nearby readings.

![Irradiance Volumes. Without — Same light everywhere. With — Mix light from a 3D grid.](../../comparisons/006.png)

<!-- capture 006 -->
*Illustration* · [Contribute footage for 6](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#irradiance-volumes) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-16"></a>

## Skylight Occlusion

**In short** — Checks how much sky a spot can see so a cave stays darker than a field.

![Skylight Occlusion screenshot. Without on the left, with on the right.](../../comparisons/016.png)

<!-- capture 016 -->
**Game capture** · [Replay 16](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare SDFGI occlusion on either side of the wall.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#skylight-occlusion) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-39"></a>

## Light Leaking Prevention

**In short** — Keeps light from slipping through solid walls, for example by rejecting light samples from the next room.

![Light Leaking Prevention screenshot. Without on the left, with on the right.](../../comparisons/039.png)

<!-- capture 039 -->
**Game capture** · [Replay 39](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare SDFGI occlusion on either side of the wall.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#light-leaking-prevention) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine)

---

[← Draw attention to a character](direction.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Compare ways to bounce light →](indirect.md)
