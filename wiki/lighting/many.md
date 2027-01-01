[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep many lamps running smoothly

**Try this.** Fill a street with lamps and time the same walk twice. Watch for missing lights and noisy shadows as well as slow frames.

## On this page

[LTC Area Lights](#item-24) · [Clustered Forward / Deferred Lighting](#item-34) · [Tiled Lighting](#item-35) · [Many-Light Sampling](#item-36) · [ReSTIR](#item-37) · [MegaLights-style Stochastic Lighting](#item-38)

<a name="item-24"></a>

## LTC Area Lights

**In short** — Quickly estimates how a broad lamp should shine on a surface, even a glossy one.

![LTC Area Lights screenshot. Without on the left, with on the right.](../../comparisons/024.png)

<!-- capture 024 -->
**Game capture** · [Replay 24](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Switch on a rectangular Godot area light.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ltc-area-lights) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-34"></a>

## Clustered Forward / Deferred Lighting

**In short** — Divides the camera view into 3D blocks so each spot checks only the lights that can reach its block.

![Clustered Forward / Deferred Lighting screenshot. Without on the left, with on the right.](../../comparisons/034.png)

<!-- capture 034 -->
**Game capture** · [Replay 34](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

The right side shows the engine’s clustered light debug view.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#clustered-forward-deferred-lighting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-35"></a>

## Tiled Lighting

**In short** — Splits the screen into small tiles and gives each tile a shorter list of lights to check.

![Tiled Lighting. Without — Every light per screen tile. With — Only lights reaching the tile.](../../comparisons/035.png)

<!-- capture 035 -->
*Illustration* · [Contribute footage for 35](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tiled-lighting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-36"></a>

## Many-Light Sampling

**In short** — Picks a few promising lights to estimate the effect of a crowd of them.

![Many-Light Sampling. Without — Try the entire crowd. With — Pick promising lights.](../../comparisons/036.png)

<!-- capture 036 -->
*Illustration* · [Contribute footage for 36](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#many-light-sampling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-37"></a>

## ReSTIR

**In short** — Keeps a few good lighting samples and shares them with nearby pixels and later frames to save work.

![ReSTIR. Without — Start each search over. With — Neighbors share good samples.](../../comparisons/037.png)

<!-- capture 037 -->
*Illustration* · [Contribute footage for 37](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#restir) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-38"></a>

## MegaLights-style Stochastic Lighting

**In short** — Tests a few likely lights at each pixel and cleans up the speckles, so more lights can cast shadows at once.

![MegaLights-style Stochastic Lighting. Without — A few active lamps. With — Many lamps share a budget.](../../comparisons/038.png)

<!-- capture 038 -->
*Illustration* · [Contribute footage for 38](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Many-Light Sampling](../../wiki/lighting/many.md#item-36) · [ReSTIR](../../wiki/lighting/many.md#item-37) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#megalights-style-stochastic-lighting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine)

---

[← Compare ways to bounce light](indirect.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Make objects feel grounded →](contact.md)
