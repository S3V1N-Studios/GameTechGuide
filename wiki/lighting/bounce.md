[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Brighten dark rooms naturally

**Try this.** Put a red rug beside a white wall. Look for a faint pink tint, then open a door and see whether the light changes.

## On this page

**Try first** · [Shadows are pitch black](#item-1) — Global Illumination (GI)

**If the problem persists** · [The shaded side lacks nearby color](#item-14) — Color Bleeding

**Go deeper** · [Reuse lighting in a fixed room](#item-3) — Baked GI

[Global Illumination (GI)](#item-1) · [Color Bleeding](#item-14) · [Multi-Bounce Indirect Light](#item-13) · [Real-time GI](#item-2) · [Baked GI](#item-3) · [Lightmaps](#item-4) · [Light Probes](#item-5) · [Irradiance Volumes](#item-6) · [Skylight Occlusion](#item-16) · [Light Leaking Prevention](#item-39)

<a name="item-1"></a>

## Global Illumination (GI)

**In short** — Includes light that bounces off other surfaces. Light reflected from the floor can brighten the underside of a ball.

![Global Illumination (GI). A, left — The lower half of the ball stays gray. B, right — Light reflected by the floor brightens the ball from below.](../../comparisons/001.png)

<!-- capture 001 -->
**Gameplay**

| A · Direct light | B · Direct + bounced light |
| --- | --- |
| The lower half of the ball stays gray. | Light reflected by the floor brightens the ball from below. |

Compare the underside of the white ball against the neutral floor. Godot estimates the bounce with SDFGI and both views keep the same soft fill.

`./capture --play 1` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Real-time GI](../../wiki/lighting/bounce.md#item-2) — Updates bounced light as you play, so switching on a lamp can brighten a spot around a corner.
- [Baked GI](../../wiki/lighting/bounce.md#item-3) — Calculates bounced light ahead of time and saves the result. This saves work during play but makes lighting changes harder.
- [Color Bleeding](../../wiki/lighting/bounce.md#item-14) — Happens when light bouncing off a colored surface tints nearby objects. A red wall can make one side of a white ball look pink.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#global-illumination-gi) · [↑ All options](#on-this-page)

<a name="item-14"></a>

## Color Bleeding

**In short** — Happens when light bouncing off a colored surface tints nearby objects. A red wall can make one side of a white ball look pink.

![Color Bleeding. A, left — The gray wall reflects a neutral tone. B, right — The red wall lends the white ball a rosy tint.](../../comparisons/014.png)

<!-- capture 014 -->
**Gameplay**

| A · Gray wall | B · Red wall |
| --- | --- |
| The gray wall reflects a neutral tone. | The red wall lends the white ball a rosy tint. |

Compare the side of the ball facing the wall. Both walls have the same linear luminance and both views keep bounced light on.

`./capture --play 14` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Global Illumination (GI)](../../wiki/lighting/bounce.md#item-1) — Includes light that bounces off other surfaces. Light reflected from the floor can brighten the underside of a ball.
- [Multi-Bounce Indirect Light](../../wiki/lighting/bounce.md#item-13) — Follows light through several bounces so daylight can reach farther down a hallway.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#color-bleeding) · [↑ All options](#on-this-page)

<a name="item-13"></a>

## Multi-Bounce Indirect Light

**In short** — Follows light through several bounces so daylight can reach farther down a hallway.

![Multi-Bounce Indirect Light. A, left — Light reaches the first turn in the corridor. B, right — Some of that light bounces toward the far turn.](../../comparisons/013.png)

<!-- capture 013 -->
**Gameplay**

| A · First bounce | B · Repeated bounces |
| --- | --- |
| Light reaches the first turn in the corridor. | Some of that light bounces toward the far turn. |

Compare the floor beyond the second divider at the bottom right. Godot’s SDFGI feedback controls how much indirect light feeds later bounces.

`./capture --play 13` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#multi-bounce-indirect-light) · [↑ All options](#on-this-page)

<a name="item-2"></a>

## Real-time GI

**In short** — Updates bounced light as you play, so switching on a lamp can brighten a spot around a corner.

[![Real-time GI. A, left — The lamp comes on behind a divider. B, right — Reflected light builds up around the corner.](../../comparisons/previews/002.png)](../../comparisons/002.gif)

<!-- capture 002 -->
**Gameplay** · [Watch the GIF](../../comparisons/002.gif)

| A · Direct light only | B · Real-time bounce |
| --- | --- |
| The lamp comes on behind a divider. | Reflected light builds up around the corner. |

When the lamp comes on at 0.75 seconds, look for light spreading onto the shaded ball. Godot updates the SDFGI probes over several frames.

`./capture --play 2` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Baked GI](../../wiki/lighting/bounce.md#item-3) — Calculates bounced light ahead of time and saves the result. This saves work during play but makes lighting changes harder.
- [Screen-Space GI (SSGI)](../../wiki/lighting/indirect.md#item-11) — Estimates bounce light from what the camera sees. A bright wall can stop helping when you turn away.
- [Lumen-style Hybrid GI](../../wiki/lighting/indirect.md#item-12) — Looks for reflected light in the current picture first. If the source is missing, it can search the 3D scene beyond the screen.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#real-time-gi) · [↑ All options](#on-this-page)

<a name="item-3"></a>

## Baked GI

**In short** — Calculates bounced light ahead of time and saves the result. This saves work during play but makes lighting changes harder.

![Baked GI. A, left — The sun lights a patch of floor while the ceiling stays dim. B, right — A stored texture adds a warm glow above the sunlit floor.](../../comparisons/003.png)

<!-- capture 003 -->
**Gameplay**

| A · Direct sun only | B · Stored ceiling bounce |
| --- | --- |
| The sun lights a patch of floor while the ceiling stays dim. | A stored texture adds a warm glow above the sunlit floor. |

Match the bright spot in the ceiling preview to the glow above the window. At setup the software calculates one diffuse bounce from the sunlit floor and stores it for the entire replay.

`./capture --play 3` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#baked-gi) · [↑ All options](#on-this-page)

<a name="item-4"></a>

## Lightmaps

**In short** — Store lighting calculated ahead of time in pictures wrapped around walls, floors and other scenery.

![Lightmaps. A, left — The pale floor stays bright under the bench. B, right — The floor texture places soft shadows beside the legs.](../../comparisons/004.png)

<!-- capture 004 -->
**Gameplay**

| A · Bare floor texture | B · Baked bench shadows |
| --- | --- |
| The pale floor stays bright under the bench. | The floor texture places soft shadows beside the legs. |

Find the four dark marks in the inset and follow them to the bench feet. The software bakes a floor texture by tracing 32 rays per texel through the bench geometry, so moving the bench would require a new bake.

`./capture --play 4` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

**Related choices**

- [Baked GI](../../wiki/lighting/bounce.md#item-3) — Calculates bounced light ahead of time and saves the result. This saves work during play but makes lighting changes harder.
- [Light Probes](../../wiki/lighting/bounce.md#item-5) — Sample the light at points in the air so a moving character picks up the room’s colors.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#lightmaps) · [↑ All options](#on-this-page)

<a name="item-5"></a>

## Light Probes

**In short** — Sample the light at points in the air so a moving character picks up the room’s colors.

[![Light Probes. A, left — The courier crosses both window bays in the same gray coat. B, right — The coat turns from amber to blue as the courier passes the windows.](../../comparisons/previews/005.png)](../../comparisons/005.gif)

<!-- capture 005 -->
**Gameplay** · [Watch the GIF](../../comparisons/005.gif)

| A · Fixed gray coat | B · Light probes tint the coat |
| --- | --- |
| The courier crosses both window bays in the same gray coat. | The coat turns from amber to blue as the courier passes the windows. |

Follow the white ring across the probe dots and compare the coat beneath it. The software measures four area lights at eight positions and uses the nearest reading, so the coat can change in steps.

`./capture --play 5` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

**Related choices**

- [Lightmaps](../../wiki/lighting/bounce.md#item-4) — Store lighting calculated ahead of time in pictures wrapped around walls, floors and other scenery.
- [Irradiance Volumes](../../wiki/lighting/bounce.md#item-6) — Fill a region with light samples so objects between them can blend nearby readings.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#light-probes) · [↑ All options](#on-this-page)

<a name="item-6"></a>

## Irradiance Volumes

**In short** — Fill a region with light samples so objects between them can blend nearby readings.

[![Irradiance Volumes. A, left — The coat switches color abruptly near the middle of the hall. B, right — The coat changes gradually between the two window colors.](../../comparisons/previews/006.png)](../../comparisons/006.gif)

<!-- capture 006 -->
**Gameplay** · [Watch the GIF](../../comparisons/006.gif)

| A · Nearest probe only | B · Blend eight nearby probes |
| --- | --- |
| The coat switches color abruptly near the middle of the hall. | The coat changes gradually between the two window colors. |

Watch the coat as the camera tracks past the middle and compare the highlighted dots. The software calculates light at the eight corners of one box and blends them along three axes as the courier moves.

`./capture --play 6` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#irradiance-volumes) · [↑ All options](#on-this-page)

<a name="item-16"></a>

## Skylight Occlusion

**In short** — Checks how much of the sky a spot can see, so the ground under an awning stays darker than the open courtyard.

![Skylight Occlusion. A, left — The courtyard floor receives the same light throughout. B, right — The floor grows darker beneath the awning.](../../comparisons/016.png)

<!-- capture 016 -->
**Gameplay**

| A · Uniform sky light | B · Roof blocks sky light |
| --- | --- |
| The courtyard floor receives the same light throughout. | The floor grows darker beneath the awning. |

Compare the ground on the left with the open ground on the right. The CPU traces 144 directions from each floor sample and bakes sky visibility into a texture for this fixed courtyard.

`./capture --play 16` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#skylight-occlusion) · [↑ All options](#on-this-page)

<a name="item-39"></a>

## Light Leaking Prevention

**In short** — Keeps light from slipping through solid walls, for example by rejecting light samples from the next room.

![Light Leaking Prevention. A, left — Indirect light can leak through a thin wall. B, right — Probe occlusion reduces light crossing the wall.](../../comparisons/039.png)

<!-- capture 039 -->
**Gameplay**

| A · Probe occlusion off | B · Probe occlusion on |
| --- | --- |
| Indirect light can leak through a thin wall. | Probe occlusion reduces light crossing the wall. |

Look along the seam where the wall meets the floor. A hidden lamp tests Godot’s SDFGI occlusion at a fixed grid size.

`./capture --play 39` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#light-leaking-prevention) · [↑ All options](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine)

---

[← Draw attention to a character](direction.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Compare ways to bounce light →](indirect.md)
