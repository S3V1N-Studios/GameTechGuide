[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fix stair-stepped or floating shadows

**Try this.** Look at a fence shadow up close and down the road. Tune contact before softening the edge. Check whether it crawls as you move.

## On this page

[Shadow Maps](#item-43) · [Shadow Bias / Slope Bias](#item-55) · [PCF Soft Shadows](#item-47) · [PCSS (Percentage-Closer Soft Shadows)](#item-48) · [Cascaded Shadow Maps (CSM)](#item-44) · [Cascade Blending](#item-45) · [Virtual Shadow Maps](#item-46) · [Variance shadow maps](#item-281) · [Shadow map caching](#item-280)

<a name="item-43"></a>

## Shadow Maps

**In short** — Draw the scene from a light’s viewpoint to find what blocks the light.

![Shadow Maps screenshot. Without on the left, with on the right.](../../comparisons/043.png)

<!-- capture 043 -->
**Game capture** · [Replay 43](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the point light’s shadow under the display stand.
<!-- /capture -->

Compare [PCF Soft Shadows](../../wiki/lighting/shadows.md#item-47) · [PCSS (Percentage-Closer Soft Shadows)](../../wiki/lighting/shadows.md#item-48) · [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#shadow-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-55"></a>

## Shadow Bias / Slope Bias

**In short** — Nudges the shadow comparison to stop speckles. Too much makes shadows detach from feet.

![Shadow Bias / Slope Bias screenshot. Without on the left, with on the right.](../../comparisons/055.png)

<!-- capture 055 -->
**Game capture** · [Replay 55](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the point light’s shadow under the display stand.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#shadow-bias-slope-bias) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-47"></a>

## PCF Soft Shadows

**In short** — Check several nearby points on a shadow map and average the answers to soften jagged edges.

![PCF Soft Shadows screenshot. Without on the left, with on the right.](../../comparisons/047.png)

<!-- capture 047 -->
**Game capture** · [Replay 47](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the point light’s shadow under the display stand.
<!-- /capture -->

Compare [PCSS (Percentage-Closer Soft Shadows)](../../wiki/lighting/shadows.md#item-48) · [Cascaded Shadow Maps (CSM)](../../wiki/lighting/shadows.md#item-44) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pcf-soft-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-48"></a>

## PCSS (Percentage-Closer Soft Shadows)

**In short** — Measure the gap between an object and its shadow to make the shadow sharper nearby and softer farther away.

![PCSS (Percentage-Closer Soft Shadows) screenshot. Without on the left, with on the right.](../../comparisons/048.png)

<!-- capture 048 -->
**Game capture** · [Replay 48](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare the point light’s shadow under the display stand.
<!-- /capture -->

Compare [PCF Soft Shadows](../../wiki/lighting/shadows.md#item-47) · [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pcss-percentage-closer-soft-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-44"></a>

## Cascaded Shadow Maps (CSM)

**In short** — Give nearby sun shadows a detailed map and distant ones coarser maps.

![Cascaded Shadow Maps (CSM) GIF. Without on the left, with on the right.](../../comparisons/044.gif)

<!-- capture 044 -->
**Game capture** · [Replay 44](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Check shadow edges along the pier as the camera moves.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cascaded-shadow-maps-csm) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-45"></a>

## Cascade Blending

**In short** — Fades between shadow maps so the change in detail doesn’t make a stripe across the ground.

![Cascade Blending GIF. Without on the left, with on the right.](../../comparisons/045.gif)

<!-- capture 045 -->
**Game capture** · [Replay 45](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Check shadow edges along the pier as the camera moves.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cascade-blending) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-46"></a>

## Virtual Shadow Maps

**In short** — Split large shadow maps into tiny pages and draw the pieces the camera needs.

![Virtual Shadow Maps. Without — Jagged blocks at the edges. With — Spend detail on visible shadows.](../../comparisons/046.png)

<!-- capture 046 -->
*Illustration* · [Contribute footage for 46](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#virtual-shadow-maps) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-281"></a>

## Variance shadow maps

**In short** — Store depth statistics that can be blurred for soft shadows, sometimes letting light through where it shouldn’t.

![Variance shadow maps. Without — Hard shadow edge. With — Blur using stored depth statistics.](../../comparisons/281.png)

<!-- capture 281 -->
*Illustration* · [Contribute footage for 281](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-280"></a>

## Shadow map caching

**In short** — Reuses a shadow until the light or something casting that shadow moves.

![Shadow map caching. Without — Redraw the same shadow. With — Keep it until something moves.](../../comparisons/280.png)

<!-- capture 280 -->
*Illustration* · [Contribute footage for 280](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Shadow maps](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) · [Virtual shadows](https://dev.epicgames.com/documentation/en-us/unreal-engine/virtual-shadow-maps-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[← Make objects feel grounded](contact.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Decide what can cast a shadow →](blockers.md)
