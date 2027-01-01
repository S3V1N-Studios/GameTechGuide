[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fix stair-stepped or floating shadows

**Try this.** Look at a fence shadow up close and down the road. Tune contact before softening the edge. Check whether it crawls as you move.

## On this page

**Try first** · [Missing cast shadows](#item-43) — Shadow Maps

**If the problem persists** · [The edges look jagged](#item-47) — PCF Soft Shadows

**Go deeper** · [Keep distant shadows sharp](#item-44) — Cascaded Shadow Maps (CSM)

[Shadow Maps](#item-43) · [Shadow Bias / Slope Bias](#item-55) · [PCF Soft Shadows](#item-47) · [PCSS (Percentage-Closer Soft Shadows)](#item-48) · [Cascaded Shadow Maps (CSM)](#item-44) · [Cascade Blending](#item-45) · [Virtual Shadow Maps](#item-46) · [Variance shadow maps](#item-281) · [Shadow map caching](#item-280)

<a name="item-43"></a>

## Shadow Maps

**In short** — Store the distance to the first surface the light can see in each direction. A point farther along the same line falls in shadow.

![Shadow Maps. A, left — Light reaches the floor behind the crate. B, right — The crate blocks the light in a sharp footprint.](../../comparisons/043.png)

<!-- capture 043 -->
**Gameplay**

| A · Shadows off | B · Shadow map on |
| --- | --- |
| Light reaches the floor behind the crate. | The crate blocks the light in a sharp footprint. |

Compare the floor to the right of the crate with the light’s depth view above. The inset renders depth from the spotlight’s viewpoint in both scenes.

`./capture --play 43` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [PCF Soft Shadows](../../wiki/lighting/shadows.md#item-47) — Check several nearby points on a shadow map and average the answers to soften jagged edges.
- [PCSS (Percentage-Closer Soft Shadows)](../../wiki/lighting/shadows.md#item-48) — Estimate the gap between an object and the surface receiving its shadow. The shadow stays sharp where they touch and softens as the gap grows.
- [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) — Follow lines from a surface toward a light to see what gets in the way.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#shadow-maps) · [↑ All options](#on-this-page)

<a name="item-55"></a>

## Shadow Bias / Slope Bias

**In short** — Shifts the shadow test slightly to prevent speckles. Slope bias increases the shift on surfaces that meet the light at a shallow angle.

[![Shadow Bias / Slope Bias. A, left — Too little bias risks speckles and too much opens a gap. B, right — The shadow stays close to the boot.](../../comparisons/previews/055.png)](../../comparisons/055.gif)

<!-- capture 055 -->
**Gameplay** · [Watch the GIF](../../comparisons/055.gif)

| A · Low, then high bias | B · Matched bias |
| --- | --- |
| Too little bias risks speckles and too much opens a gap. | The shadow stays close to the boot. |

Watch the sole when the bias changes halfway through. The working pair of depth and normal offsets depends on this lamp and shadow map.

`./capture --play 55` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#shadow-bias-slope-bias) · [↑ All options](#on-this-page)

<a name="item-47"></a>

## PCF Soft Shadows

**In short** — Check several nearby points on a shadow map and average the answers to soften jagged edges.

[![PCF Soft Shadows. A, left — The moving edge advances in visible steps. B, right — Nearby shadow tests smooth out the steps.](../../comparisons/previews/047.png)](../../comparisons/047.gif)

<!-- capture 047 -->
**Gameplay** · [Watch the GIF](../../comparisons/047.gif)

| A · Single shadow comparison | B · Filtered comparisons |
| --- | --- |
| The moving edge advances in visible steps. | Nearby shadow tests smooth out the steps. |

Watch the tilted edge move across the pale card. The same small shadow atlas is used with Godot’s soft filter enabled and the blur radius set to zero or 2.8.

`./capture --play 47` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [PCSS (Percentage-Closer Soft Shadows)](../../wiki/lighting/shadows.md#item-48) — Estimate the gap between an object and the surface receiving its shadow. The shadow stays sharp where they touch and softens as the gap grows.
- [Cascaded Shadow Maps (CSM)](../../wiki/lighting/shadows.md#item-44) — Give nearby sun shadows a detailed map and distant ones coarser maps.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pcf-soft-shadows) · [↑ All options](#on-this-page)

<a name="item-48"></a>

## PCSS (Percentage-Closer Soft Shadows)

**In short** — Estimate the gap between an object and the surface receiving its shadow. The shadow stays sharp where they touch and softens as the gap grows.

![PCSS (Percentage-Closer Soft Shadows). A, left — Sharp rail shadows run across the sand. B, right — Shadows soften under the elevated end of the fence.](../../comparisons/048.png)

<!-- capture 048 -->
**Gameplay**

| A · Point source | B · Wide source |
| --- | --- |
| Sharp rail shadows run across the sand. | Shadows soften under the elevated end of the fence. |

Trace the shadow from the contact end on the left toward the raised tips. Godot’s PCSS estimates the soft edge from the distance between blocker and receiver.

`./capture --play 48` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [PCF Soft Shadows](../../wiki/lighting/shadows.md#item-47) — Check several nearby points on a shadow map and average the answers to soften jagged edges.
- [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) — Follow lines from a surface toward a light to see what gets in the way.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pcss-percentage-closer-soft-shadows) · [↑ All options](#on-this-page)

<a name="item-44"></a>

## Cascaded Shadow Maps (CSM)

**In short** — Give nearby sun shadows a detailed map and distant ones coarser maps.

[![Cascaded Shadow Maps (CSM). A, left — The rail shadow blurs into the deck. B, right — Near the camera, individual slat shadows are easier to see.](../../comparisons/previews/044.png)](../../comparisons/044.gif)

<!-- capture 044 -->
**Gameplay** · [Watch the GIF](../../comparisons/044.gif)

| A · One shadow map | B · Four shadow maps |
| --- | --- |
| The rail shadow blurs into the deck. | Near the camera, individual slat shadows are easier to see. |

Check the same slat in the magnified inset and compare the far rail past the distance marks. Godot draws the same rail into one large shadow map or four maps covering different distances from the camera.

`./capture --play 44` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cascaded-shadow-maps-csm) · [↑ All options](#on-this-page)

<a name="item-45"></a>

## Cascade Blending

**In short** — Fades between shadow maps so the change in detail doesn’t make a stripe across the ground.

[![Cascade Blending. A, left — Shadow detail jumps at the marked distance. B, right — Two shadow maps overlap and fade into each other.](../../comparisons/previews/045.png)](../../comparisons/045.gif)

<!-- capture 045 -->
**Gameplay** · [Watch the GIF](../../comparisons/045.gif)

| A · Sharp change at the split | B · Blended shadow maps |
| --- | --- |
| Shadow detail jumps at the marked distance. | Two shadow maps overlap and fade into each other. |

When the camera stops, compare the diagonal shadow at the 2.4 metre mark in the enlarged view. Both views use the same two Godot shadow maps and a long view range that makes the drop in detail easier to see.

`./capture --play 45` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cascade-blending) · [↑ All options](#on-this-page)

<a name="item-46"></a>

## Virtual Shadow Maps

**In short** — Split large shadow maps into tiny pages and draw the pieces the camera needs.

![Virtual Shadow Maps. A, left — The boot shadow loses the gaps between tread blocks. B, right — Nine fine pages preserve the gaps in the visible area.](../../comparisons/046.png)

<!-- capture 046 -->
**Gameplay**

| A · One coarse shadow map | B · Allocate fine shadow pages |
| --- | --- |
| The boot shadow loses the gaps between tread blocks. | Nine fine pages preserve the gaps in the visible area. |

Compare the stepped shadow under the toe and the filled portion of the map inset. The software projects the boot into light space and rasterizes fine depth pages only where the visible ground needs them.

`./capture --play 46` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#virtual-shadow-maps) · [↑ All options](#on-this-page)

<a name="item-281"></a>

## Variance shadow maps

**In short** — Store the average distance from the light and how much that distance varies nearby. This can soften shadows but may let light leak through.

![Variance shadow maps. A, left — The slanted shadow has a hard stair-stepped edge. B, right — The edge softens and a bright seam leaks between the two blockers.](../../comparisons/281.png)

<!-- capture 281 -->
**Gameplay**

| A · Single depth comparison | B · Filter two depth moments |
| --- | --- |
| The slanted shadow has a hard stair-stepped edge. | The edge softens and a bright seam leaks between the two blockers. |

Compare the outer edge and the marked interior seam with the two depth previews. The software averages depth and squared depth over a nine by nine region and estimates visibility from their variance.

`./capture --play 281` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-280"></a>

## Shadow map caching

**In short** — Reuses a shadow until the light or something casting that shadow moves.

[![Shadow map caching. A, left — The draw count climbs even when the crate stands still. B, right — The count pauses until the crate moves and stops again when it settles.](../../comparisons/previews/280.png)](../../comparisons/280.gif)

<!-- capture 280 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/280.gif)

| A · Redraw the shadow each tick | B · Reuse until the crate moves |
| --- | --- |
| The draw count climbs even when the crate stands still. | The count pauses until the crate moves and stops again when it settles. |

Follow the history strip under the count as gold marks a redraw and mint marks reuse. This model counts actual software shadow texture updates for one crate and a fixed light.

`./capture --play 280` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Shadow maps](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) · [Virtual shadows](https://dev.epicgames.com/documentation/en-us/unreal-engine/virtual-shadow-maps-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[← Make objects feel grounded](contact.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Decide what can cast a shadow →](blockers.md)
