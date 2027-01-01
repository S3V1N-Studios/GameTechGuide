[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Decide what can cast a shadow

**Try this.** Walk under a tree, then rotate the camera until the tree leaves the frame. A shadow should usually remain while the sun is blocked.

## On this page

**Try first** · [Ground a moving character](#item-52) — Capsule Shadows

**If the problem persists** · [Move clouds across the ground](#item-54) — Cloud Shadows

**Go deeper** · [Trace the blocker](#item-53) — Ray-Traced Shadows

[Screen-Space Shadows](#item-50) · [Distance Field Shadows](#item-51) · [Capsule Shadows](#item-52) · [Ray-Traced Shadows](#item-53) · [Cloud Shadows](#item-54) · [Cloud Shadow Projection](#item-176)

<a name="item-50"></a>

## Screen-Space Shadows

**In short** — Look along the visible picture toward a light for blockers. Anything off camera can be missed.

[![Screen-Space Shadows. A, left — The tiles stay bright beside the moving rail. B, right — The visible rail casts a shadow that disappears as it exits.](../../comparisons/previews/050.png)](../../comparisons/050.gif)

<!-- capture 050 -->
**Gameplay** · [Watch the GIF](../../comparisons/050.gif)

| A · No rail shadow | B · Visible rail blocks light |
| --- | --- |
| The tiles stay bright beside the moving rail. | The visible rail casts a shadow that disappears as it exits. |

Watch the left edge just as the last post slides out of frame. The shader searches the visible height buffer toward the light, so anything beyond its edges is missing.

`./capture --play 50` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

**Related choices**

- [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) — Follow lines from a surface toward a light to see what gets in the way.
- [RT Shadows](../../wiki/lighting/rays.md#item-85) — Trace rays toward a light to find what blocks it. Even a fence behind the camera can cast shadows across the floor.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-shadows) · [↑ All options](#on-this-page)

<a name="item-51"></a>

## Distance Field Shadows

**In short** — Use a 3D map of distances to nearby surfaces to estimate where light gets blocked.

[![Distance Field Shadows. A, left — The trees leave the ground fully lit. B, right — Soft shadows sweep across the tiles as the light moves.](../../comparisons/previews/051.png)](../../comparisons/051.gif)

<!-- capture 051 -->
**Gameplay** · [Watch the GIF](../../comparisons/051.gif)

| A · Direct light only | B · Distance field shadows |
| --- | --- |
| The trees leave the ground fully lit. | Soft shadows sweep across the tiles as the light moves. |

Compare the crowns and narrow trunks with their shadows and the field slice. The shader steps through a 3D distance field and estimates soft edges from the clearance along each ray.

`./capture --play 51` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#distance-field-shadows) · [↑ All options](#on-this-page)

<a name="item-52"></a>

## Capsule Shadows

**In short** — Use simple rounded shapes in place of a character’s limbs to draw soft shadows with less work.

[![Capsule Shadows. A, left — The elbow drops toward a bright patch of ground. B, right — A soft patch follows the elbow as the courier crouches.](../../comparisons/previews/052.png)](../../comparisons/052.gif)

<!-- capture 052 -->
**Gameplay** · [Watch the GIF](../../comparisons/052.gif)

| A · Foot shadows only | B · Limb capsules |
| --- | --- |
| The elbow drops toward a bright patch of ground. | A soft patch follows the elbow as the courier crouches. |

Watch the rounded limb shapes flash on and follow the right elbow down. Seven moving capsules cast soft shadows by blocking different parts of a broad light.

`./capture --play 52` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#capsule-shadows) · [↑ All options](#on-this-page)

<a name="item-53"></a>

## Ray-Traced Shadows

**In short** — Follow lines from a surface toward a light to see what gets in the way.

[![Ray-Traced Shadows. A, left — The floor stays bright where the ball blocks the lamp. B, right — A single round shadow sweeps across the tiles.](../../comparisons/previews/053.png)](../../comparisons/053.gif)

<!-- capture 053 -->
**Gameplay** · [Watch the GIF](../../comparisons/053.gif)

| A · Light passes through the ball | B · Ball blocks the light |
| --- | --- |
| The floor stays bright where the ball blocks the lamp. | A single round shadow sweeps across the tiles. |

Follow the dark patch as it moves opposite the glint on the ball. The shader tests the line from each surface point to a point light against an analytic sphere.

`./capture --play 53` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [RT Shadows](../../wiki/lighting/rays.md#item-85) — Trace rays toward a light to find what blocks it. Even a fence behind the camera can cast shadows across the floor.
- [Shadow Maps](../../wiki/lighting/shadows.md#item-43) — Store the distance to the first surface the light can see in each direction. A point farther along the same line falls in shadow.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-traced-shadows) · [↑ All options](#on-this-page)

<a name="item-54"></a>

## Cloud Shadows

**In short** — Darken moving patches of the landscape as clouds pass in front of the sun.

[![Cloud Shadows. A, left — The cloud passes without blocking the light. B, right — The cloud blocks sunlight over part of the pier.](../../comparisons/previews/054.png)](../../comparisons/054.gif)

<!-- capture 054 -->
**Gameplay** · [Watch the GIF](../../comparisons/054.gif)

| A · Sunlit pier | B · Cloud casts shade |
| --- | --- |
| The cloud passes without blocking the light. | The cloud blocks sunlight over part of the pier. |

Track the cloud above the shoreline and the dark patch sweeping across the planks. Rounded cloud meshes cast ordinary shadows from the sun.

`./capture --play 54` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

**Related choices**

- [Cloud Shadow Projection](../../wiki/lighting/blockers.md#item-176) — Uses the cloud pattern and the direction of sunlight to decide where moving shadows fall on land and water.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cloud-shadows) · [↑ All options](#on-this-page)

<a name="item-176"></a>

## Cloud Shadow Projection

**In short** — Uses the cloud pattern and the direction of sunlight to decide where moving shadows fall on land and water.

[![Cloud Shadow Projection. A, left — The shore and water stay evenly lit. B, right — The same cloud pattern shades the trees, pier and water.](../../comparisons/previews/176.png)](../../comparisons/176.gif)

<!-- capture 176 -->
**Gameplay** · [Watch the GIF](../../comparisons/176.gif)

| A · Steady sunlight | B · Moving cloud projection |
| --- | --- |
| The shore and water stay evenly lit. | The same cloud pattern shades the trees, pier and water. |

Follow the edge of the shade as it crosses from land onto the water. The moving layer filters direct sunlight while keeping the softer ambient light unchanged.

`./capture --play 176` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

**Related choices**

- [Cloud Shadows](../../wiki/lighting/blockers.md#item-54) — Darken moving patches of the landscape as clouds pass in front of the sun.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cloud-shadow-projection) · [↑ All options](#on-this-page)

## Further reading

[Shadow maps](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) · [Virtual shadows](https://dev.epicgames.com/documentation/en-us/unreal-engine/virtual-shadow-maps-in-unreal-engine)

---

[← Fix stair-stepped or floating shadows](shadows.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Make water, glass and metal reflect the world →](mirrors.md)
