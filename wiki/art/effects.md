[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make sparks, smoke and trails

**Try this.** Watch an effect against a wall and against the sky. Check hard intersections, trails that linger too long and sparks going through floors.

## On this page

**Try first** · [Add a burst of particles](#item-501) — Particle Systems

**If the problem persists** · [Smoke cuts into the floor](#item-505) — Soft Particles

**Go deeper** · [Move the particle update to the GPU](#item-502) — GPU Particles

[Particle Systems](#item-501) · [GPU Particles](#item-502) · [Niagara-style VFX](#item-503) · [Flipbook Textures](#item-504) · [Soft Particles](#item-505) · [Smoke / Fire Simulation](#item-507) · [Particle collision](#item-369) · [Screen-Space Effects](#item-515) · [Sprite trails / afterimages](#item-313) · [Ribbon and trail renderers](#item-314)

<a name="item-501"></a>

## Particle Systems

**In short** — Spawn and move many small pieces to make effects like sparks, snow and dust.

[![Particle Systems. A, left — The crate vanishes when hit. B, right — Bright sparks spread from the impact and fade.](../../comparisons/previews/501.png)](../../comparisons/501.gif)

<!-- capture 501 -->
**Gameplay** · [Watch the GIF](../../comparisons/501.gif)

| A · Clean break | B · Burst of sparks |
| --- | --- |
| The crate vanishes when hit. | Bright sparks spread from the impact and fade. |

Track the bright tips from the instant the crate breaks until they disappear. Individual particles have different launch speeds and lifetimes.

`./capture --play 501` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#particle-systems) · [↑ All options](#on-this-page)

<a name="item-502"></a>

## GPU Particles

**In short** — Use the graphics chip to update many particles at once, such as the sparks in a fountain.

[![GPU Particles. A, left — The CPU updates each spark’s position. B, right — A vertex shader computes each spark’s position.](../../comparisons/previews/502.png)](../../comparisons/502.gif)

<!-- capture 502 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/502.gif)

| A · CPU particle updates | B · GPU particle updates |
| --- | --- |
| The CPU updates each spark’s position. | A vertex shader computes each spark’s position. |

Compare the matching fountains and the CPU time per tick above them. The running mean times CPU transform updates or shader parameter submission and excludes GPU execution and drawing.

`./capture --play 502` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#gpu-particles) · [↑ All options](#on-this-page)

<a name="item-503"></a>

## Niagara-style VFX

**In short** — Let artists combine rules for visual effects, such as starting a puff of smoke when a spark slows down.

[![Niagara-style VFX. A, left — Each spark fades when its timer runs out. B, right — A slowing spark triggers a puff at its own position.](../../comparisons/previews/503.png)](../../comparisons/503.gif)

<!-- capture 503 -->
**Gameplay** · [Watch the GIF](../../comparisons/503.gif)

| A · Sparks fade on a timer | B · Slow sparks emit smoke |
| --- | --- |
| Each spark fades when its timer runs out. | A slowing spark triggers a puff at its own position. |

Watch the speed limit light up above the first puffs, then use Left and Right in play mode to change the limit. This Niagara-style effect connects two particle emitters in Godot without using Unreal Engine’s Niagara editor.

`./capture --play 503` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#niagara-style-vfx) · [↑ All options](#on-this-page)

<a name="item-504"></a>

## Flipbook Textures

**In short** — Animate an effect by showing pictures from a single sheet in order, like a flash turning into a smoke ring.

[![Flipbook Textures. A, left — One bright flash stays in place. B, right — Eight tiles turn the flash into a smoke ring.](../../comparisons/previews/504.png)](../../comparisons/504.gif)

<!-- capture 504 -->
**Gameplay** · [Watch the GIF](../../comparisons/504.gif)

| A · Frozen explosion tile | B · Flipbook animation |
| --- | --- |
| One bright flash stays in place. | Eight tiles turn the flash into a smoke ring. |

Follow the outlined tile along the sheet and compare it with the large square above. The large sprite keeps the same size while its source rectangle moves along one texture.

`./capture --play 504` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#flipbook-textures) · [↑ All options](#on-this-page)

<a name="item-505"></a>

## Soft Particles

**In short** — Fade smoke and other flat effects near solid objects so they don’t form a hard line through the floor.

[![Soft Particles. A, left — The step cuts a sharp line across the puff. B, right — Smoke fades where it meets the step.](../../comparisons/previews/505.png)](../../comparisons/505.gif)

<!-- capture 505 -->
**Gameplay** · [Watch the GIF](../../comparisons/505.gif)

| A · Hard smoke intersection | B · Soft smoke intersection |
| --- | --- |
| The step cuts a sharp line across the puff. | Smoke fades where it meets the step. |

As the puff stops halfway into the step, compare the lower edge and then the top. The material fades the smoke using the depth gap to the solid surface behind it.

`./capture --play 505` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#soft-particles) · [↑ All options](#on-this-page)

<a name="item-507"></a>

## Smoke / Fire Simulation

**In short** — Moves heat, smoke and swirling air together so a plume curls as it rises.

[![Smoke / Fire Simulation. A, left — The flame repeats even during the gust. B, right — The gust carries smoke around the beam as fresh fuel burns below.](../../comparisons/previews/507.png)](../../comparisons/507.gif)

<!-- capture 507 -->
**Gameplay** · [Watch the GIF](../../comparisons/507.gif)

| A · Repeating flame and smoke | B · Wind moves the live plume |
| --- | --- |
| The flame repeats even during the gust. | The gust carries smoke around the beam as fresh fuel burns below. |

Follow the smoke near the beam when the green arrows appear, then hold Space in play mode to apply wind. A repeats one calm second while B carries fuel, heat and soot on a two-dimensional grid with a constant oxygen supply.

`./capture --play 507` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#smoke-fire-simulation) · [↑ All options](#on-this-page)

<a name="item-369"></a>

## Particle collision

**In short** — Checks when sparks, rain or other particles hit surfaces so they can bounce, vanish or make splashes.

[![Particle collision. A, left — Sparks fall through the boards. B, right — Each spark rebounds when it hits the slope.](../../comparisons/previews/369.png)](../../comparisons/369.gif)

<!-- capture 369 -->
**Gameplay** · [Watch the GIF](../../comparisons/369.gif)

| A · Sparks pass through | B · Sparks bounce |
| --- | --- |
| Sparks fall through the boards. | Each spark rebounds when it hits the slope. |

Find the mint ring marking the first contact and follow the sparks above it. The collision test reflects each spark’s velocity against a sloped plane and removes some speed.

`./capture --play 369` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-515"></a>

## Screen-Space Effects

**In short** — Work on the camera’s picture, like putting raindrops on the player’s visor.

[![Screen-Space Effects. A, left — The striped tower pans cleanly across the marked spot. B, right — The glass bends the stripes under a fixed drop.](../../comparisons/previews/515.png)](../../comparisons/515.gif)

<!-- capture 515 -->
**Gameplay** · [Watch the GIF](../../comparisons/515.gif)

| A · Clear glass | B · Screen-space drops |
| --- | --- |
| The striped tower pans cleanly across the marked spot. | The glass bends the stripes under a fixed drop. |

Follow a tower stripe through the gold brackets as the camera turns. The drops sample nearby screen pixels and stay attached to the camera.

`./capture --play 515` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#screen-space-effects) · [↑ All options](#on-this-page)

<a name="item-313"></a>

## Sprite trails / afterimages

**In short** — Leave fading copies of a character behind a dash so the direction and speed are easy to read.

[![Sprite trails / afterimages. A, left — Only the current pose moves across the floor. B, right — Older poses fade along the dash path.](../../comparisons/previews/313.png)](../../comparisons/313.gif)

<!-- capture 313 -->
**Gameplay** · [Watch the GIF](../../comparisons/313.gif)

| A · One courier | B · Fading dash poses |
| --- | --- |
| Only the current pose moves across the floor. | Older poses fade along the dash path. |

Follow the helmet and boots left behind each time the courier covers another stretch of floor. Spacing copies by distance keeps the silhouettes distinct at high speed.

`./capture --play 313` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-314"></a>

## Ribbon and trail renderers

**In short** — Join recent positions into a strip, useful for a sword arc, skid mark or comet tail.

[![Ribbon and trail renderers. A, left — The blade cuts through the air. B, right — A curved ribbon follows the tip.](../../comparisons/previews/314.png)](../../comparisons/314.gif)

<!-- capture 314 -->
**Gameplay** · [Watch the GIF](../../comparisons/314.gif)

| A · Blade alone | B · Tapered trail |
| --- | --- |
| The blade cuts through the air. | A curved ribbon follows the tip. |

Follow the ribbon as the blade stops and its older trail fades away. The strip joins recent tip positions and grows thinner with age.

`./capture --play 314` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/physics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Bone weights](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Vertex animation](https://www.sidefx.com/docs/houdini/nodes/out/labs--vertex_animation_textures-3.0.html) · [Blending](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-blend-nodes-in-unreal-engine) · [Animation budgets](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-budget-allocator-in-unreal-engine) · [Water simulation](https://dev.epicgames.com/documentation/en-us/unreal-engine/fluid-simulation-in-unreal-engine---overview) · [2D lighting](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) · [Pixel scaling](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) · [Nine-slice panels](https://docs.godotengine.org/en/stable/classes/class_ninepatchrect.html)

---

[← Improve the outlines of 3D models](shape.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [Make hits feel powerful →](impact.md)
