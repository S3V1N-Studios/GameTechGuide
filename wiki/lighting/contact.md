[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make objects feel grounded

**Try this.** Put a boot beside a wall. Check the heel and the corner separately. Start with one type of corner darkening and avoid dirty black rings.

## On this page

**Try first** · [Feet look like they float](#item-282) — Blob shadows

**If the problem persists** · [A tiny contact shadow is missing](#item-49) — Contact Shadows

**Go deeper** · [Ground objects in creases](#item-59) — GTAO

[Blob shadows](#item-282) · [Contact Shadows](#item-49) · [Ambient Occlusion (AO)](#item-56) · [SSAO](#item-57) · [HBAO+](#item-58) · [GTAO](#item-59) · [Ray-Traced AO (RTAO)](#item-60) · [Distance Field AO](#item-61) · [Baked AO](#item-62) · [Specular Occlusion](#item-63) · [Micro-Shadowing](#item-64) · [Horizon-Based Occlusion](#item-65) · [Screen-space directional occlusion (SSDO)](#item-284)

<a name="item-282"></a>

## Blob shadows

**In short** — Put a soft dark patch beneath an object so you can tell where a jump will land.

[![Blob shadows. A, left — The jumping courier loses contact with the dock. B, right — A soft oval stays below the boots.](../../comparisons/previews/282.png)](../../comparisons/282.gif)

<!-- capture 282 -->
**Gameplay** · [Watch the GIF](../../comparisons/282.gif)

| A · No ground mark | B · Blob shadow |
| --- | --- |
| The jumping courier loses contact with the dock. | A soft oval stays below the boots. |

Follow the mark beneath both feet at the top of the jump. A textured plane follows the courier without tracing any light rays.

`./capture --play 282` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Contact Shadows](../../wiki/lighting/contact.md#item-49) — Add tiny shadows where objects almost touch, like the line under a boot.

[↑ All options](#on-this-page)

<a name="item-49"></a>

## Contact Shadows

**In short** — Add tiny shadows where objects almost touch, like the line under a boot.

[![Contact Shadows. A, left — The sole meets the floor without a dark edge. B, right — A dark seam grows from heel to toe as the boot lands.](../../comparisons/previews/049.png)](../../comparisons/049.gif)

<!-- capture 049 -->
**Gameplay** · [Watch the GIF](../../comparisons/049.gif)

| A · Broad shadow only | B · Contact at the sole |
| --- | --- |
| The sole meets the floor without a dark edge. | A dark seam grows from heel to toe as the boot lands. |

Follow the tread as the heel lands and the toe rolls down. The software pass clips each tread to a short distance above the floor before projecting its shadow.

`./capture --play 49` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

**Related choices**

- [Ambient Occlusion (AO)](../../wiki/lighting/contact.md#item-56) — Darkens sheltered places like corners and seams because less surrounding light reaches them.
- [Blob shadows](../../wiki/lighting/contact.md#item-282) — Put a soft dark patch beneath an object so you can tell where a jump will land.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#contact-shadows) · [↑ All options](#on-this-page)

<a name="item-56"></a>

## Ambient Occlusion (AO)

**In short** — Darkens sheltered places like corners and seams because less surrounding light reaches them.

![Ambient Occlusion (AO). A, left — Ambient light reaches every crate seam equally. B, right — Sheltered corners darken around the crate bases.](../../comparisons/056.png)

<!-- capture 056 -->
**Gameplay**

| A · Uniform ambient light | B · Ambient occlusion |
| --- | --- |
| Ambient light reaches every crate seam equally. | Sheltered corners darken around the crate bases. |

Compare the seam where the two crates meet the floor. Godot’s screen-space method in example 57 supplies the shading here without direct shadows.

`./capture --play 56` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Contact Shadows](../../wiki/lighting/contact.md#item-49) — Add tiny shadows where objects almost touch, like the line under a boot.
- [SSAO](../../wiki/lighting/contact.md#item-57) — Screen-space ambient occlusion uses the depth of visible surfaces to estimate where nearby objects block surrounding light.
- [Ray-Traced AO (RTAO)](../../wiki/lighting/contact.md#item-60) — Sends short rays in many directions to check how enclosed a spot is, even outside the picture.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ambient-occlusion-ao) · [↑ All options](#on-this-page)

<a name="item-57"></a>

## SSAO

**In short** — Screen-space ambient occlusion uses the depth of visible surfaces to estimate where nearby objects block surrounding light.

[![SSAO. A, left — A white mask leaves all ambient light intact. B, right — A depth-based mask darkens visible crevices.](../../comparisons/previews/057.png)](../../comparisons/057.gif)

<!-- capture 057 -->
**Gameplay** · [Watch the GIF](../../comparisons/057.gif)

| A · No occlusion mask | B · Screen-space mask |
| --- | --- |
| A white mask leaves all ambient light intact. | A depth-based mask darkens visible crevices. |

Match the dark areas in the inset to the moving view of the crates. The inset shows the central part of Godot’s SSAO mask as the camera passes the post.

`./capture --play 57` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ssao) · [↑ All options](#on-this-page)

<a name="item-58"></a>

## HBAO+

**In short** — NVIDIA’s HBAO+ darkens tight spaces where nearby surfaces block light, like the groove under a raised ring.

![HBAO+. A, left — The grooves stay bright right up to the raised rings. B, right — Shadows deepen at the foot of each ring and between the outer blocks.](../../comparisons/058.png)

<!-- capture 058 -->
**Gameplay**

| A · Ambient light without AO | B · NVIDIA HBAO+ |
| --- | --- |
| The grooves stay bright right up to the raised rings. | Shadows deepen at the foot of each ring and between the outer blocks. |

Compare the channel below the crystal with the pale upper edges of the rings. Both views use the same geometry and direct light. HBAO+ reads the visible depth to darken the ambient light in tight spaces.

`./capture --play 58` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/winhbao.gd) · [Direct3D source](../../game/native/winhbao/main.cpp)

[SDK setup and credits](../../game/README.md#windows-sdk-examples)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#hbao-plus) · [↑ All options](#on-this-page)

<a name="item-59"></a>

## GTAO

**In short** — Ground-truth ambient occlusion estimates how enclosed a spot is by measuring the angles blocked around it.

![GTAO. A, left — The five slot floors receive the same light. B, right — Deeper slots lose more sky light toward the right.](../../comparisons/059.png)

<!-- capture 059 -->
**Gameplay**

| A · Even light in each slot | B · Blocked sky angles |
| --- | --- |
| The five slot floors receive the same light. | Deeper slots lose more sky light toward the right. |

Compare the middle of the first recess with the middle of the last. This shader integrates the visible sky over twelve directions in the depth buffer, so fine ridges can fall between samples.

`./capture --play 59` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#gtao) · [↑ All options](#on-this-page)

<a name="item-60"></a>

## Ray-Traced AO (RTAO)

**In short** — Sends short rays in many directions to check how enclosed a spot is, even outside the picture.

![Ray-Traced AO (RTAO). A, left — The balls meet a uniformly lit floor. B, right — Small dark patches anchor the balls to the tiles.](../../comparisons/060.png)

<!-- capture 060 -->
**Gameplay**

| A · Even ambient light | B · Short rays find blockers |
| --- | --- |
| The balls meet a uniformly lit floor. | Small dark patches anchor the balls to the tiles. |

Look under the red ball cut off by the left edge. The shader tests 48 short rays per point against the entire scene, including the hidden part of the ball.

`./capture --play 60` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-traced-ao-rtao) · [↑ All options](#on-this-page)

<a name="item-61"></a>

## Distance Field AO

**In short** — Uses distances to nearby objects to estimate how much sky they hide.

[![Distance Field AO. A, left — The wall stays bright as the crate approaches. B, right — The wall darkens near the crate and the gap closes in the slice.](../../comparisons/previews/061.png)](../../comparisons/061.gif)

<!-- capture 061 -->
**Gameplay** · [Watch the GIF](../../comparisons/061.gif)

| A · No nearby shading | B · Distance field AO |
| --- | --- |
| The wall stays bright as the crate approaches. | The wall darkens near the crate and the gap closes in the slice. |

Follow the patch of wall immediately behind the approaching crate. Each wall and floor pixel traces twenty cones through a distance field to estimate how much sky the crate hides.

`./capture --play 61` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#distance-field-ao) · [↑ All options](#on-this-page)

<a name="item-62"></a>

## Baked AO

**In short** — Paints crevice shading into an asset ahead of time, so a moving box won’t change it.

[![Baked AO. A, left — The light panel has plain raised strips. B, right — Dark seams remain fixed to the panel as the crate moves away.](../../comparisons/previews/062.png)](../../comparisons/062.gif)

<!-- capture 062 -->
**Gameplay** · [Watch the GIF](../../comparisons/062.gif)

| A · Plain fluted panel | B · Stored crevice shading |
| --- | --- |
| The light panel has plain raised strips. | Dark seams remain fixed to the panel as the crate moves away. |

Watch the newly uncovered grooves and compare them with the exposed ones. The software bake stores sky visibility in a texture once before play and leaves moving objects out.

`./capture --play 62` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#baked-ao) · [↑ All options](#on-this-page)

<a name="item-63"></a>

## Specular Occlusion

**In short** — Weakens bright reflections where other objects block incoming light, such as the part of a shiny wheel tucked under a fender.

![Specular Occlusion. A, left — The hub reflects bright sky under the fender. B, right — The sheltered part reflects less light.](../../comparisons/063.png)

<!-- capture 063 -->
**Gameplay**

| A · Full sky reflection | B · Occluded reflection |
| --- | --- |
| The hub reflects bright sky under the fender. | The sheltered part reflects less light. |

Check the upper half of the hub in the isolated reflection view. A painted occlusion map marks the shelter and Godot applies it to the metal’s specular light.

`./capture --play 63` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#specular-occlusion) · [↑ All options](#on-this-page)

<a name="item-64"></a>

## Micro-Shadowing

**In short** — Uses tiny surface bumps to reduce direct light in little pits and folds.

[![Micro-Shadowing. A, left — Direct light reaches the flat bottoms of the tiny grooves. B, right — The rims shade their grooves when light arrives at a low angle.](../../comparisons/previews/064.png)](../../comparisons/064.gif)

<!-- capture 064 -->
**Gameplay** · [Watch the GIF](../../comparisons/064.gif)

| A · Normal shading only | B · Grooves block the light |
| --- | --- |
| Direct light reaches the flat bottoms of the tiny grooves. | The rims shade their grooves when light arrives at a low angle. |

Follow the bright spot overhead and compare the enlarged grooves below. The shader uses one height texture for both panels and adds a short ray toward the light for each groove in B.

`./capture --play 64` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#micro-shadowing) · [↑ All options](#on-this-page)

<a name="item-65"></a>

## Horizon-Based Occlusion

**In short** — Looks for the highest obstacle in each direction, like checking how much sky a ring of mountains hides.

[![Horizon-Based Occlusion. A, left — The strip under the white point stays bright as the ridge rises. B, right — The strip dims as the visible angle of sky narrows.](../../comparisons/previews/065.png)](../../comparisons/065.gif)

<!-- capture 065 -->
**Gameplay** · [Watch the GIF](../../comparisons/065.gif)

| A · Fixed probe brightness | B · Sky opening controls light |
| --- | --- |
| The strip under the white point stays bright as the ridge rises. | The strip dims as the visible angle of sky narrows. |

Compare the arc above the white point with the strip directly below it. This software calculation treats the valley as a long straight channel and samples the sky in 64 directions.

`./capture --play 65` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#horizon-based-occlusion) · [↑ All options](#on-this-page)

<a name="item-284"></a>

## Screen-space directional occlusion (SSDO)

**In short** — Uses visible surfaces to estimate which directions lose light and which pick up bounced color. A red crate can shade nearby tiles and tint them red.

[![Screen-space directional occlusion (SSDO). A, left — The red crate dims every side of its surroundings equally. B, right — Shade varies by direction and nearby tiles pick up red light.](../../comparisons/previews/284.png)](../../comparisons/284.gif)

<!-- capture 284 -->
**Gameplay** · [Watch the GIF](../../comparisons/284.gif)

| A · Uniform occlusion | B · Directional color bounce |
| --- | --- |
| The red crate dims every side of its surroundings equally. | Shade varies by direction and nearby tiles pick up red light. |

Compare opposite edges of the moving crate on the same pale tiles. Both sides read the same visible depth and color, so hidden surfaces cannot contribute to the bounce.

`./capture --play 284` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps) · [Shadow maps](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) · [Virtual shadows](https://dev.epicgames.com/documentation/en-us/unreal-engine/virtual-shadow-maps-in-unreal-engine)

---

[← Keep many lamps running smoothly](many.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Fix stair-stepped or floating shadows →](shadows.md)
