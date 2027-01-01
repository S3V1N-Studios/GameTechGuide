[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Decide what can cast a shadow

**Try this.** Walk under a tree, then rotate the camera until the tree leaves the frame. A shadow should usually remain while the sun is blocked.

## On this page

[Screen-Space Shadows](#item-50) · [Distance Field Shadows](#item-51) · [Capsule Shadows](#item-52) · [Ray-Traced Shadows](#item-53) · [Cloud Shadows](#item-54) · [Cloud Shadow Projection](#item-176)

<a name="item-50"></a>

## Screen-Space Shadows

**In short** — Look along the visible picture toward a light for blockers. Anything off camera can be missed.

![Screen-Space Shadows. Without — Missing small shadows. With — Visible trees block the light.](../../comparisons/050.png)

<!-- capture 050 -->
*Illustration* · [Contribute footage for 50](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Ray-Traced Shadows](../../wiki/lighting/blockers.md#item-53) · [RT Shadows](../../wiki/lighting/rays.md#item-85) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-51"></a>

## Distance Field Shadows

**In short** — Use a 3D map of distances to nearby surfaces to estimate where light gets blocked.

![Distance Field Shadows. Without — No distance information. With — Soft shade follows the trees.](../../comparisons/051.png)

<!-- capture 051 -->
*Illustration* · [Contribute footage for 51](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#distance-field-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-52"></a>

## Capsule Shadows

**In short** — Stand in for a character’s limbs with rounded sticks to cast cheap, soft shadows.

![Capsule Shadows. Without — No shade under the runner. With — Soft limb shadows.](../../comparisons/052.png)

<!-- capture 052 -->
*Illustration* · [Contribute footage for 52](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#capsule-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-53"></a>

## Ray-Traced Shadows

**In short** — Follow lines from a surface toward a light to see what gets in the way.

![Ray-Traced Shadows. Without — No rays toward the sun. With — Trees interrupt sunlight.](../../comparisons/053.png)

<!-- capture 053 -->
*Illustration* · [Play example 53](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [RT Shadows](../../wiki/lighting/rays.md#item-85) · [Shadow Maps](../../wiki/lighting/shadows.md#item-43) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ray-traced-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-54"></a>

## Cloud Shadows

**In short** — Darken moving patches of the landscape as clouds pass in front of the sun.

![Cloud Shadows. Without — Even light on the ground. With — Clouds darken the hillside.](../../comparisons/054.png)

<!-- capture 054 -->
*Illustration* · [Play example 54](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Cloud Shadow Projection](../../wiki/lighting/blockers.md#item-176) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cloud-shadows) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-176"></a>

## Cloud Shadow Projection

**In short** — Projects the cloud pattern onto the landscape to make the moving shade called cloud shadows.

![Cloud Shadow Projection. Without — Even ground brightness. With — Cloud shapes cast shade.](../../comparisons/176.png)

<!-- capture 176 -->
*Illustration* · [Play example 176](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Cloud Shadows](../../wiki/lighting/blockers.md#item-54) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#cloud-shadow-projection) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Shadow maps](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) · [Virtual shadows](https://dev.epicgames.com/documentation/en-us/unreal-engine/virtual-shadow-maps-in-unreal-engine)

---

[← Fix stair-stepped or floating shadows](shadows.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Make water, glass and metal reflect the world →](mirrors.md)
