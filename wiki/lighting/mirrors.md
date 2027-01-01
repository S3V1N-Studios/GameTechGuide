[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make water, glass and metal reflect the world

**Try this.** Stand beside a puddle. Turn until the reflected tree leaves the picture. A flat mirror, a metal helmet and a lake can use different methods.

## On this page

**Try first** · [Reflections disappear near the edge](#item-66) — Screen-Space Reflections (SSR)

**If the problem persists** · [Reflect the room off camera](#item-68) — Reflection Probes

**Go deeper** · [Match a flat mirror](#item-71) — Planar Reflections

[Screen-Space Reflections (SSR)](#item-66) · [Reflection Probes](#item-68) · [Reflection Captures](#item-69) · [Box-Projected / Parallax-Corrected Cubemaps](#item-70) · [Planar Reflections](#item-71) · [Ray-Traced Reflections](#item-72) · [Hybrid Reflections (SSR + RT Fallback)](#item-73) · [Hi-Z SSR](#item-67) · [Stochastic SSR](#item-74) · [Glossy Reflections](#item-75) · [Fresnel](#item-76) · [Specular Highlights](#item-77) · [Specular Anti-Aliasing](#item-78)

<a name="item-66"></a>

## Screen-Space Reflections (SSR)

**In short** — Reuses visible pixels for reflections. A mirror can lose an object as soon as it leaves the screen.

[![Screen-Space Reflections (SSR). A, left — The polished floor lacks the moving courier. B, right — The courier appears in the floor until the camera looks down.](../../comparisons/previews/066.png)](../../comparisons/066.gif)

<!-- capture 066 -->
**Gameplay** · [Watch the GIF](../../comparisons/066.gif)

| A · Screen reflections off | B · Screen reflections on |
| --- | --- |
| The polished floor lacks the moving courier. | The courier appears in the floor until the camera looks down. |

Follow the reflected boots as the courier leaves the top of the screen. Screen-space reflections depend on objects visible in the current image.

`./capture --play 66` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Planar Reflections](../../wiki/lighting/mirrors.md#item-71) — Draw the scene again from a mirrored camera for a convincing flat mirror or still lake.
- [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) — Follow a reflected ray into the 3D scene so a mirror can show a beacon behind the camera.
- [Hybrid Reflections (SSR + RT Fallback)](../../wiki/lighting/mirrors.md#item-73) — Look for a reflection in the current picture first. Trace rays through the 3D scene to fill in missing parts.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-reflections-ssr) · [↑ All options](#on-this-page)

<a name="item-68"></a>

## Reflection Probes

**In short** — Supply nearby objects with a stored view of their surroundings, useful for shiny metal.

[![Reflection Probes. A, left — The ball reflects the distant sky. B, right — The ball reflects a yellow window inside the workshop.](../../comparisons/previews/068.png)](../../comparisons/068.gif)

<!-- capture 068 -->
**Gameplay** · [Watch the GIF](../../comparisons/068.gif)

| A · Distant sky | B · Room probe |
| --- | --- |
| The ball reflects the distant sky. | The ball reflects a yellow window inside the workshop. |

Match the yellow rectangles in the metal to the window on the left. The probe records the room from one fixed point.

`./capture --play 68` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#reflection-probes) · [↑ All options](#on-this-page)

<a name="item-69"></a>

## Reflection Captures

**In short** — Record the surrounding view used by a reflection probe, often as six pictures facing different ways.

[![Reflection Captures. A, left — A new red crate is missing from the stored view. B, right — Refreshing the probe brings the crate into the reflection.](../../comparisons/previews/069.png)](../../comparisons/069.gif)

<!-- capture 069 -->
**Gameplay** · [Watch the GIF](../../comparisons/069.gif)

| A · Old capture | B · Refreshed capture |
| --- | --- |
| A new red crate is missing from the stored view. | Refreshing the probe brings the crate into the reflection. |

Wait for the crate to arrive and compare the inset with the ball after the refresh. A second camera records the same forward cubemap face whenever the probe captures the room.

`./capture --play 69` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#reflection-captures) · [↑ All options](#on-this-page)

<a name="item-70"></a>

## Box-Projected / Parallax-Corrected Cubemaps

**In short** — Adjust a stored reflection as you move through a room so the reflected walls appear in the right place.

[![Box-Projected / Parallax-Corrected Cubemaps. A, left — An oversized window reflection slides across the panel. B, right — The smaller reflection stays near the left edge of the panel.](../../comparisons/previews/070.png)](../../comparisons/070.gif)

<!-- capture 070 -->
**Gameplay** · [Watch the GIF](../../comparisons/070.gif)

| A · Fixed cubemap | B · Box projection |
| --- | --- |
| An oversized window reflection slides across the panel. | The smaller reflection stays near the left edge of the panel. |

Track the reflected crossbar against the real window frame as the camera slides. The probe uses a box to estimate where each reflection ray meets the room.

`./capture --play 70` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#box-projected-parallax-corrected-cubemaps) · [↑ All options](#on-this-page)

<a name="item-71"></a>

## Planar Reflections

**In short** — Draw the scene again from a mirrored camera for a convincing flat mirror or still lake.

![Planar Reflections. A, left — The dark floor shows only lighting and shadows. B, right — The same floor reflects the balls and back windows.](../../comparisons/071.png)

<!-- capture 071 -->
**Gameplay**

| A · Plain floor | B · Mirrored camera |
| --- | --- |
| The dark floor shows only lighting and shadows. | The same floor reflects the balls and back windows. |

Match each colored ball with its upside-down image beneath it. The shader mirrors the camera and its rays across the floor and clips them at the plane.

`./capture --play 71` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [Screen-Space Reflections (SSR)](../../wiki/lighting/mirrors.md#item-66) — Reuses visible pixels for reflections. A mirror can lose an object as soon as it leaves the screen.
- [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) — Follow a reflected ray into the 3D scene so a mirror can show a beacon behind the camera.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#planar-reflections) · [↑ All options](#on-this-page)

<a name="item-72"></a>

## Ray-Traced Reflections

**In short** — Follow a reflected ray into the 3D scene so a mirror can show a beacon behind the camera.

[![Ray-Traced Reflections. A, left — The metal shows the ground and sky. B, right — The same surface also shows a red beacon behind the camera.](../../comparisons/previews/072.png)](../../comparisons/072.gif)

<!-- capture 072 -->
**Gameplay** · [Watch the GIF](../../comparisons/072.gif)

| A · Empty metal reflection | B · Red beacon reflected |
| --- | --- |
| The metal shows the ground and sky. | The same surface also shows a red beacon behind the camera. |

Find the white stripe in the rear-view inset and follow it across the mirror after the inset closes. The shader tests reflected rays against the moving beacon only in B.

`./capture --play 72` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [RT Reflections](../../wiki/lighting/rays.md#item-84) — Trace reflected rays from a shiny surface into the scene. The curve of a helmet visor can squeeze a wide reflection into a narrow strip.
- [Hybrid Reflections (SSR + RT Fallback)](../../wiki/lighting/mirrors.md#item-73) — Look for a reflection in the current picture first. Trace rays through the 3D scene to fill in missing parts.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-traced-reflections) · [↑ All options](#on-this-page)

<a name="item-73"></a>

## Hybrid Reflections (SSR + RT Fallback)

**In short** — Look for a reflection in the current picture first. Trace rays through the 3D scene to fill in missing parts.

[![Hybrid Reflections (SSR + RT Fallback). A, left — The reflection loses its right edge as the lantern leaves the view. B, right — A ray finds the missing portion after it crosses the screen edge.](../../comparisons/previews/073.png)](../../comparisons/073.gif)

<!-- capture 073 -->
**Gameplay** · [Watch the GIF](../../comparisons/073.gif)

| A · Screen reflection only | B · Offscreen ray fallback |
| --- | --- |
| The reflection loses its right edge as the lantern leaves the view. | A ray finds the missing portion after it crosses the screen edge. |

Watch the handoff as the lower strip marks recovered pixels in mint. This shader can recover the lantern beyond the screen edge because its position and shape are available to the second ray.

`./capture --play 73` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

**Related choices**

- [Screen-Space Reflections (SSR)](../../wiki/lighting/mirrors.md#item-66) — Reuses visible pixels for reflections. A mirror can lose an object as soon as it leaves the screen.
- [Ray-Traced Reflections](../../wiki/lighting/mirrors.md#item-72) — Follow a reflected ray into the 3D scene so a mirror can show a beacon behind the camera.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hybrid-reflections-ssr-plus-rt-fallback) · [↑ All options](#on-this-page)

<a name="item-67"></a>

## Hi-Z SSR

**In short** — Searches a map of visible surface distances in large steps first. It checks smaller areas where a reflected ray might hit something.

[![Hi-Z SSR. A, left — The ray checks every small step before the gold surface. B, right — The ray checks broad spans first and narrows its search near the hit.](../../comparisons/previews/067.png)](../../comparisons/067.gif)

<!-- capture 067 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/067.gif)

| A · One depth at a time | B · Skip empty groups |
| --- | --- |
| The ray checks every small step before the gold surface. | The ray checks broad spans first and narrows its search near the hit. |

Follow the green spans to the white circle and compare the depth read counts above. The software search counts depth reads in one row of 64 pixels and leaves out the work of building the pyramid.

`./capture --play 67` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hi-z-ssr) · [↑ All options](#on-this-page)

<a name="item-74"></a>

## Stochastic SSR

**In short** — Vary reflection directions across pixels or frames, then blend the results to imitate rough surfaces.

[![Stochastic SSR. A, left — The mirror keeps a sharp lighthouse in both crops. B, right — One jittered ray leaves grain and averaging 32 rays softens the reflection.](../../comparisons/previews/074.png)](../../comparisons/074.gif)

<!-- capture 074 -->
**Gameplay** · [Watch the GIF](../../comparisons/074.gif)

| A · One mirror direction | B · Jittered directions |
| --- | --- |
| The mirror keeps a sharp lighthouse in both crops. | One jittered ray leaves grain and averaging 32 rays softens the reflection. |

Compare the single sample on the left of each panel with the average on its right. The shader compares one ray with an average of 32 rays in one frame at the same roughness setting.

`./capture --play 74` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#stochastic-ssr) · [↑ All options](#on-this-page)

<a name="item-75"></a>

## Glossy Reflections

**In short** — Spread reflected light on a slightly rough surface, blurring details such as window panes reflected in copper.

[![Glossy Reflections. A, left — The window has distinct edges in the copper. B, right — A wider reflection blurs the window panes together.](../../comparisons/previews/075.png)](../../comparisons/075.gif)

<!-- capture 075 -->
**Gameplay** · [Watch the GIF](../../comparisons/075.gif)

| A · Smooth copper | B · Rough copper |
| --- | --- |
| The window has distinct edges in the copper. | A wider reflection blurs the window panes together. |

Compare the reflected panes with the sharp original on the left. Only the metal’s roughness changes between 0.065 and 0.440.

`./capture --play 75` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#glossy-reflections) · [↑ All options](#on-this-page)

<a name="item-76"></a>

## Fresnel

**In short** — Makes many surfaces more reflective at shallow angles. Look straight down into water, then across it.

[![Fresnel. A, left — The water reflects the same fraction of sky at every angle. B, right — The sky takes over as the view skims the water.](../../comparisons/previews/076.png)](../../comparisons/076.gif)

<!-- capture 076 -->
**Gameplay** · [Watch the GIF](../../comparisons/076.gif)

| A · Fixed reflection | B · Angle-dependent reflection |
| --- | --- |
| The water reflects the same fraction of sky at every angle. | The sky takes over as the view skims the water. |

Watch the center reflection percentage rise as the distant tiles fade. The shader uses a fifth-power Fresnel approximation on one flat water surface.

`./capture --play 76` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#fresnel) · [↑ All options](#on-this-page)

<a name="item-77"></a>

## Specular Highlights

**In short** — Create bright glints where a light reflects toward your eye.

[![Specular Highlights. A, left — The copper lacks a pinpoint highlight. B, right — A lamp glint travels across the curved surface.](../../comparisons/previews/077.png)](../../comparisons/077.gif)

<!-- capture 077 -->
**Gameplay** · [Watch the GIF](../../comparisons/077.gif)

| A · Specular off | B · Specular on |
| --- | --- |
| The copper lacks a pinpoint highlight. | A lamp glint travels across the curved surface. |

Follow the small bright dot above the middle of the ball. The lamp and the metal stay fixed as the camera moves.

`./capture --play 77` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#specular-highlights) · [↑ All options](#on-this-page)

<a name="item-78"></a>

## Specular Anti-Aliasing

**In short** — Reduces flicker by combining tiny shiny details that would otherwise flash on and off as the camera moves.

[![Specular Anti-Aliasing. A, left — Tiny bright points flicker as the metal scales move. B, right — Blending nearby highlights calms the sparkle during the same pan.](../../comparisons/previews/078.png)](../../comparisons/078.gif)

<!-- capture 078 -->
**Gameplay** · [Watch the GIF](../../comparisons/078.gif)

| A · One highlight sample | B · Filtered highlights |
| --- | --- |
| Tiny bright points flicker as the metal scales move. | Blending nearby highlights calms the sparkle during the same pan. |

Look inside the gold rims while the metal moves a few pixels. This shader averages 25 lighting samples inside each pixel, which adds work to the shading pass.

`./capture --play 78` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#specular-anti-aliasing) · [↑ All options](#on-this-page)

## Further reading

[Surface reflections](https://learnopengl.com/PBR/Theory) · [Screen and world reflections](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine)

---

[← Decide what can cast a shadow](blockers.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [See what tracing rays can add →](rays.md)
