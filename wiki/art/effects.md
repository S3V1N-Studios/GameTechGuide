[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make sparks, smoke and trails

**Try this.** Watch an effect against a wall and against the sky. Check hard intersections, trails that linger too long and sparks going through floors.

## On this page

[Particle Systems](#item-501) · [GPU Particles](#item-502) · [Niagara-style VFX](#item-503) · [Flipbook Textures](#item-504) · [Soft Particles](#item-505) · [Smoke / Fire Simulation](#item-507) · [Particle collision](#item-369) · [Screen-Space Effects](#item-515) · [Sprite trails / afterimages](#item-313) · [Ribbon and trail renderers](#item-314)

<a name="item-501"></a>

## Particle Systems

**In short** — Spawn and move many small pieces to make effects like sparks, snow and dust.

![Particle Systems GIF. Without on the left, with on the right.](../../comparisons/501.gif)

<!-- capture 501 -->
**Game capture** · [Replay 501](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the crate fragments after contact.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#particle-systems) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-502"></a>

## GPU Particles

**In short** — Move the work of updating particles to the graphics chip so large crowds of sparks are possible.

![GPU Particles GIF. Without on the left, with on the right.](../../comparisons/502.gif)

<!-- capture 502 -->
**Game capture** · [Replay 502](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch for the brief flash or particles as the crate breaks.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#gpu-particles) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-503"></a>

## Niagara-style VFX

**In short** — Let artists connect rules for spawning and moving effects, like making sparks become smoke as they cool.

![Niagara-style VFX. Without — One fixed effect. With — Connect stages to shape the effect.](../../comparisons/503.png)

<!-- capture 503 -->
*Illustration* · [Contribute footage for 503](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#niagara-style-vfx) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-504"></a>

## Flipbook Textures

**In short** — Play small pictures from a sheet in sequence, like flipping pages to animate an explosion.

![Flipbook Textures. Without — One still picture. With — A sequence of changing frames.](../../comparisons/504.png)

<!-- capture 504 -->
*Illustration* · [Contribute footage for 504](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#flipbook-textures) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-505"></a>

## Soft Particles

**In short** — Fade smoke and other flat effects near solid objects so they don’t form a hard line through the floor.

![Soft Particles. Without — Hard edge against ground. With — Particle fades near the ground.](../../comparisons/505.png)

<!-- capture 505 -->
*Illustration* · [Contribute footage for 505](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#soft-particles) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-507"></a>

## Smoke / Fire Simulation

**In short** — Moves heat, smoke and swirling air together so a plume curls as it rises.

![Smoke / Fire Simulation. Without — Static flame. With — Hot gas rises and curls.](../../comparisons/507.png)

<!-- capture 507 -->
*Illustration* · [Contribute footage for 507](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#smoke-fire-simulation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-369"></a>

## Particle collision

**In short** — Checks when sparks, rain or other particles hit surfaces so they can bounce, vanish or make splashes.

![Particle collision GIF. Without on the left, with on the right.](../../comparisons/369.gif)

<!-- capture 369 -->
**Game capture** · [Replay 369](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch the crate fragments after contact.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-515"></a>

## Screen-Space Effects

**In short** — Work on the camera’s picture, like putting raindrops on the player’s visor.

![Screen-Space Effects GIF. Without on the left, with on the right.](../../comparisons/515.gif)

<!-- capture 515 -->
**Game capture** · [Replay 515](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Watch the screen effect during the replay.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=motion#screen-space-effects) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-313"></a>

## Sprite trails / afterimages

**In short** — Leave fading copies of a character behind a dash so the direction and speed are easy to read.

![Sprite trails / afterimages GIF. Without on the left, with on the right.](../../comparisons/313.gif)

<!-- capture 313 -->
**Game capture** · [Replay 313](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch what lingers behind the courier.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-314"></a>

## Ribbon and trail renderers

**In short** — Join recent positions into a strip, useful for a sword arc, skid mark or comet tail.

![Ribbon and trail renderers GIF. Without on the left, with on the right.](../../comparisons/314.gif)

<!-- capture 314 -->
**Game capture** · [Replay 314](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

Watch what lingers behind the courier.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Bone weights](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) · [Vertex animation](https://www.sidefx.com/docs/houdini/nodes/out/labs--vertex_animation_textures-3.0.html) · [Blending](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-blueprint-blend-nodes-in-unreal-engine) · [Animation budgets](https://dev.epicgames.com/documentation/en-us/unreal-engine/animation-budget-allocator-in-unreal-engine) · [Water simulation](https://dev.epicgames.com/documentation/en-us/unreal-engine/fluid-simulation-in-unreal-engine---overview) · [2D lighting](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) · [Pixel scaling](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) · [Nine-slice panels](https://docs.godotengine.org/en/stable/classes/class_ninepatchrect.html)

---

[← Improve the outlines of 3D models](shape.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [Make hits feel powerful →](impact.md)
