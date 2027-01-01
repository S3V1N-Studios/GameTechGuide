[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make water, glass and metal reflect the world

**Try this.** Stand beside a puddle. Turn until the reflected tree leaves the picture. A flat mirror, a metal helmet and a lake can use different methods.

## On this page

[Screen-Space Reflections (SSR)](#item-66) · [Reflection Probes](#item-68) · [Reflection Captures](#item-69) · [Box-Projected / Parallax-Corrected Cubemaps](#item-70) · [Planar Reflections](#item-71) · [Ray-Traced Reflections](#item-72) · [Hybrid Reflections (SSR + RT Fallback)](#item-73) · [Hi-Z SSR](#item-67) · [Stochastic SSR](#item-74) · [Glossy Reflections](#item-75) · [Fresnel](#item-76) · [Specular Highlights](#item-77) · [Specular Anti-Aliasing](#item-78)

<a name="item-66"></a>

## Screen-Space Reflections (SSR)

**In short** — Reuses visible pixels for reflections. A mirror can lose an object as soon as it leaves the screen.

![Screen-Space Reflections (SSR) GIF. Without on the left, with on the right.](../../comparisons/066.gif)

<!-- capture 066 -->
**Game capture** · [Replay 66](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Follow the reflection in the polished floor as the camera moves.
<!-- /capture -->

Compare [Planar Reflections](../../wiki/lighting/mirrors.md#item-71) · [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) · [Hybrid Reflections (SSR + RT Fallback)](../../wiki/lighting/mirrors.md#item-73) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-reflections-ssr) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-68"></a>

## Reflection Probes

**In short** — Supply nearby objects with a stored view of their surroundings, useful for shiny metal.

![Reflection Probes GIF. Without on the left, with on the right.](../../comparisons/068.gif)

<!-- capture 068 -->
**Game capture** · [Replay 68](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch the metal as the camera passes the room’s reflection probe.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#reflection-probes) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-69"></a>

## Reflection Captures

**In short** — Record the surrounding view used by a reflection probe, often as six pictures facing different ways.

![Reflection Captures GIF. Without on the left, with on the right.](../../comparisons/069.gif)

<!-- capture 069 -->
**Game capture** · [Replay 69](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch the metal as the camera passes the room’s reflection probe.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#reflection-captures) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-70"></a>

## Box-Projected / Parallax-Corrected Cubemaps

**In short** — Adjust a stored reflection as you move through a room so the reflected walls appear in the right place.

![Box-Projected / Parallax-Corrected Cubemaps GIF. Without on the left, with on the right.](../../comparisons/070.gif)

<!-- capture 070 -->
**Game capture** · [Replay 70](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch the metal as the camera passes the room’s reflection probe.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#box-projected-parallax-corrected-cubemaps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-71"></a>

## Planar Reflections

**In short** — Draw the scene again from a mirrored camera for a convincing flat mirror or still lake.

![Planar Reflections screenshot. Without on the left, with on the right.](../../comparisons/071.png)

<!-- capture 071 -->
**Game capture** · [Replay 71](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Inspect the spheres and floor. The analytic shader uses one indirect bounce for path sampling.
<!-- /capture -->

Compare [Screen-Space Reflections (SSR)](../../wiki/lighting/mirrors.md#item-66) · [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#planar-reflections) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-72"></a>

## Ray-Traced Reflections

**In short** — Follow a reflected ray into the 3D world so a puddle can show a building behind you.

![Ray-Traced Reflections GIF. Without on the left, with on the right.](../../comparisons/072.gif)

<!-- capture 072 -->
**Game capture** · [Replay 72](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Watch light move across the spheres. A custom GPU shader intersects rays with geometry.
<!-- /capture -->

Compare [RT Reflections](../../wiki/lighting/rays.md#item-84) · [Hybrid Reflections (SSR + RT Fallback)](../../wiki/lighting/mirrors.md#item-73) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-traced-reflections) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-73"></a>

## Hybrid Reflections (SSR + RT Fallback)

**In short** — Try a cheap screen reflection first and trace rays where the picture runs out of information.

![Hybrid Reflections (SSR + RT Fallback). Without — Screen view only. With — Extra ray fills a missing area.](../../comparisons/073.png)

<!-- capture 073 -->
*Illustration* · [Contribute footage for 73](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Screen-Space Reflections (SSR)](../../wiki/lighting/mirrors.md#item-66) · [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hybrid-reflections-ssr-plus-rt-fallback) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-67"></a>

## Hi-Z SSR

**In short** — Searches rough copies of the depth map first, then checks finer ones where a reflection is likely.

![Hi-Z SSR. Without — Check small steps along a ray. With — Skip empty stretches.](../../comparisons/067.png)

<!-- capture 067 -->
*Illustration* · [Contribute footage for 67](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hi-z-ssr) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-74"></a>

## Stochastic SSR

**In short** — Vary reflection directions across pixels or frames, then blend the results to imitate rough surfaces.

![Stochastic SSR. Without — A hard mirror. With — Mixed directions soften details.](../../comparisons/074.png)

<!-- capture 074 -->
*Illustration* · [Contribute footage for 74](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#stochastic-ssr) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-75"></a>

## Glossy Reflections

**In short** — Spread reflected shapes into a blur on slightly rough surfaces, like a face reflected in brushed metal.

![Glossy Reflections GIF. Without on the left, with on the right.](../../comparisons/075.gif)

<!-- capture 075 -->
**Game capture** · [Replay 75](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch reflected highlights travel across the copper.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#glossy-reflections) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-76"></a>

## Fresnel

**In short** — Makes many surfaces more reflective at shallow angles. Look straight down into water, then across it.

![Fresnel GIF. Without on the left, with on the right.](../../comparisons/076.gif)

<!-- capture 076 -->
**Game capture** · [Replay 76](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Watch light move across the spheres. A custom GPU shader intersects rays with geometry.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#fresnel) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-77"></a>

## Specular Highlights

**In short** — Create bright glints where a light reflects toward your eye.

![Specular Highlights GIF. Without on the left, with on the right.](../../comparisons/077.gif)

<!-- capture 077 -->
**Game capture** · [Replay 77](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Watch reflected highlights travel across the copper.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#specular-highlights) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-78"></a>

## Specular Anti-Aliasing

**In short** — Calms sparkles on distant shiny objects by smoothing tiny changes in the direction their surfaces face.

![Specular Anti-Aliasing. Without — Tiny sparkling points. With — Calmer highlights.](../../comparisons/078.png)

<!-- capture 078 -->
*Illustration* · [Contribute footage for 78](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#specular-anti-aliasing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Surface reflections](https://learnopengl.com/PBR/Theory) · [Screen and world reflections](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine)

---

[← Decide what can cast a shadow](blockers.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [See what tracing rays can add →](rays.md)
