[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make objects feel grounded

**Try this.** Put a boot beside a wall. Check the heel and the corner separately. Start with one type of corner darkening and avoid dirty black rings.

## On this page

[Blob shadows](#item-282) · [Contact Shadows](#item-49) · [Ambient Occlusion (AO)](#item-56) · [SSAO](#item-57) · [HBAO+](#item-58) · [GTAO](#item-59) · [Ray-Traced AO (RTAO)](#item-60) · [Distance Field AO](#item-61) · [Baked AO](#item-62) · [Specular Occlusion](#item-63) · [Micro-Shadowing](#item-64) · [Horizon-Based Occlusion](#item-65) · [Screen-space directional occlusion (SSDO)](#item-284)

The examples show the goal each option shares. Engines and devices can produce different results. Compare one option at a time in the same scene.

<a name="item-282"></a>

## Blob shadows

**In short** — Put a soft dark patch beneath an object so you can tell where a jump will land.

![Blob shadows GIF. Without on the left, with on the right.](../../comparisons/282.gif)

<!-- capture 282 -->
**Game capture** · [Replay 282](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

A dark flattened mesh tracks the courier’s feet.
<!-- /capture -->

Compare [Contact Shadows](../../wiki/lighting/contact.md#item-49) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-49"></a>

## Contact Shadows

**In short** — Add tiny shadows where objects almost touch, like the line under a boot.

![Contact Shadows. Without — Ball seems to float. With — A dark seam under the ball.](../../comparisons/049.png)

<!-- capture 049 -->
*Illustration* · [Contribute footage for 49](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Ambient Occlusion (AO)](../../wiki/lighting/contact.md#item-56) · [Blob shadows](../../wiki/lighting/contact.md#item-282) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#contact-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-56"></a>

## Ambient Occlusion (AO)

**In short** — Darkens sheltered places like corners and seams because less surrounding light reaches them.

![Ambient Occlusion (AO) screenshot. Without on the left, with on the right.](../../comparisons/056.png)

<!-- capture 056 -->
**Game capture** · [Replay 56](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Godot SSAO darkens recesses around the stand and crates.
<!-- /capture -->

Compare [Contact Shadows](../../wiki/lighting/contact.md#item-49) · [SSAO](../../wiki/lighting/contact.md#item-57) · [Ray-Traced AO (RTAO)](../../wiki/lighting/contact.md#item-60) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ambient-occlusion-ao) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-57"></a>

## SSAO

**In short** — Uses distances in the current picture to guess which corners need darkening. Short for screen-space ambient occlusion.

![SSAO screenshot. Without on the left, with on the right.](../../comparisons/057.png)

<!-- capture 057 -->
**Game capture** · [Replay 57](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Godot SSAO darkens recesses around the stand and crates.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ssao) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-58"></a>

## HBAO+

**In short** — NVIDIA’s horizon-based method looks for raised edges in the picture that block surrounding light.

![HBAO+. Without — Open and sheltered look alike. With — Raised edges shade the gaps.](../../comparisons/058.png)

<!-- capture 058 -->
*Illustration* · [Contribute footage for 58](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hbao-plus) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-59"></a>

## GTAO

**In short** — Ground-truth ambient occlusion estimates how enclosed a spot is by measuring the angles blocked around it.

![GTAO. Without — Bright cracks. With — Blocked angles darken the cracks.](../../comparisons/059.png)

<!-- capture 059 -->
*Illustration* · [Contribute footage for 59](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#gtao) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-60"></a>

## Ray-Traced AO (RTAO)

**In short** — Sends short rays in many directions to check how enclosed a spot is, even outside the picture.

![Ray-Traced AO (RTAO) screenshot. Without on the left, with on the right.](../../comparisons/060.png)

<!-- capture 060 -->
**Game capture** · [Replay 60](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Inspect the spheres and floor. The analytic shader uses one indirect bounce for path sampling.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-traced-ao-rtao) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-61"></a>

## Distance Field AO

**In short** — Uses distances to nearby objects to estimate how much sky they hide.

![Distance Field AO. Without — No nearby shelter detected. With — Surfaces shield each other.](../../comparisons/061.png)

<!-- capture 061 -->
*Illustration* · [Contribute footage for 61](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#distance-field-ao) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-62"></a>

## Baked AO

**In short** — Paints crevice shading into an asset ahead of time, so a moving box won’t change it.

![Baked AO. Without — Unpainted crevices. With — Shading stored on the model.](../../comparisons/062.png)

<!-- capture 062 -->
*Illustration* · [Contribute footage for 62](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#baked-ao) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-63"></a>

## Specular Occlusion

**In short** — Dials down shiny reflections in sheltered spots, so the underside of a car doesn’t gleam like open sky.

![Specular Occlusion screenshot. Without on the left, with on the right.](../../comparisons/063.png)

<!-- capture 063 -->
**Game capture** · [Replay 63](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare specular occlusion on the metal.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#specular-occlusion) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-64"></a>

## Micro-Shadowing

**In short** — Uses tiny surface bumps to reduce direct light in little pits and folds.

![Micro-Shadowing. Without — Flat light on tiny details. With — Each bump shades its base.](../../comparisons/064.png)

<!-- capture 064 -->
*Illustration* · [Contribute footage for 64](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#micro-shadowing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-65"></a>

## Horizon-Based Occlusion

**In short** — Looks for the highest obstacle in each direction, like checking how much sky a ring of mountains hides.

![Horizon-Based Occlusion. Without — Same brightness in the hollows. With — Nearby ridges hide the sky.](../../comparisons/065.png)

<!-- capture 065 -->
*Illustration* · [Contribute footage for 65](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#horizon-based-occlusion) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-284"></a>

## Screen-space directional occlusion (SSDO)

**In short** — Estimates which directions are blocked and where nearby color may bounce, instead of just darkening a corner.

![Screen-space directional occlusion (SSDO). Without — Bright in every gap. With — Shade from nearby shapes.](../../comparisons/284.png)

<!-- capture 284 -->
*Illustration* · [Contribute footage for 284](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps) · [Shadow maps](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) · [Virtual shadows](https://dev.epicgames.com/documentation/en-us/unreal-engine/virtual-shadow-maps-in-unreal-engine)

---

[← Keep many lamps running smoothly](many.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Fix stair-stepped or floating shadows →](shadows.md)
