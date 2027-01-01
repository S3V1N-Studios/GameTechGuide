[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep many lamps running smoothly

**Try this.** Fill a street with lamps and time the same walk twice. Watch for missing lights and noisy shadows as well as slow frames.

## On this page

**Try first** · [Too many lamps affect one spot](#item-34) — Clustered Forward / Deferred Lighting

**If the problem persists** · [Divide the screen into tiles](#item-35) — Tiled Lighting

**Go deeper** · [Choose from many lights](#item-37) — ReSTIR

[LTC Area Lights](#item-24) · [Clustered Forward / Deferred Lighting](#item-34) · [Tiled Lighting](#item-35) · [Many-Light Sampling](#item-36) · [ReSTIR](#item-37) · [MegaLights-style Stochastic Lighting](#item-38)

<a name="item-24"></a>

## LTC Area Lights

**In short** — Estimates how a broad lamp lights a surface, including how the lamp’s shape stretches a highlight on shiny metal.

![LTC Area Lights. A, left — A small light puts a short glint on the cylinder. B, right — A tall light stretches the highlight vertically.](../../comparisons/024.png)

<!-- capture 024 -->
**Gameplay**

| A · Tiny emitter | B · Tall panel |
| --- | --- |
| A small light puts a short glint on the cylinder. | A tall light stretches the highlight vertically. |

Compare the height of the golden highlight on the curved metal. Godot uses linearly transformed cosines for both area lights and keeps their total power equal.

`./capture --play 24` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ltc-area-lights) · [↑ All options](#on-this-page)

<a name="item-34"></a>

## Clustered Forward / Deferred Lighting

**In short** — Divides the camera view into 3D blocks so each spot checks only the lights that can reach its block.

![Clustered Forward / Deferred Lighting. A, left — The marked tile checks every lamp. B, right — Only lamps whose range intersects the tile’s depth slice enter the list.](../../comparisons/034.png)

<!-- capture 034 -->
**Gameplay**

| A · Test all 18 lights | B · Test one cluster’s list |
| --- | --- |
| The marked tile checks every lamp. | Only lamps whose range intersects the tile’s depth slice enter the list. |

Count the rings around candidate lights while checking that the lit room stays the same. The shader uses a light list for each screen tile and depth slice, trading the cost of building lists for fewer lighting calculations.

`./capture --play 34` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#clustered-forward-deferred-lighting) · [↑ All options](#on-this-page)

<a name="item-35"></a>

## Tiled Lighting

**In short** — Splits the screen into small tiles and gives each tile a shorter list of lights to check.

![Tiled Lighting. A, left — The outlined tile considers every light on the screen. B, right — The tile skips lights whose range misses its edges.](../../comparisons/035.png)

<!-- capture 035 -->
**Measured in this scene**

| A · Test every light | B · Cull lights by screen tile |
| --- | --- |
| The outlined tile considers every light on the screen. | The tile skips lights whose range misses its edges. |

Count the ringed lamps for the outlined tile and compare its color on both sides. The software tests each light’s reach against flat screen tiles without dividing those tiles into depth slices.

`./capture --play 35` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tiled-lighting) · [↑ All options](#on-this-page)

<a name="item-36"></a>

## Many-Light Sampling

**In short** — Estimates the combined light from many lamps by checking a few at each pixel. Checking fewer lamps can leave visible grain.

![Many-Light Sampling. A, left — Every pixel sums all twelve lamps for a smooth result. B, right — Each pixel estimates the light from four lamps and leaves visible grain.](../../comparisons/036.png)

<!-- capture 036 -->
**Measured in this scene**

| A · Evaluate all twelve lights | B · Sample four lights |
| --- | --- |
| Every pixel sums all twelve lamps for a smooth result. | Each pixel estimates the light from four lamps and leaves visible grain. |

Compare the rings around the lamps sampled at the boxed pixel and the speckles around it. The software randomly selects one light from each of four groups of three and triples its contribution before applying a common exposure.

`./capture --play 36` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#many-light-sampling) · [↑ All options](#on-this-page)

<a name="item-37"></a>

## ReSTIR

**In short** — Keeps a few good lighting samples and shares them with nearby pixels and later frames to save work.

[![ReSTIR. A, left — Each block tries a new lamp independently. B, right — Neighboring blocks can share the bright lamp while it is on.](../../comparisons/previews/037.png)](../../comparisons/037.gif)

<!-- capture 037 -->
**Gameplay** · [Watch the GIF](../../comparisons/037.gif)

| A · Fresh light candidates | B · Share weighted candidates |
| --- | --- |
| Each block tries a new lamp independently. | Neighboring blocks can share the bright lamp while it is on. |

Follow the arrow between the outlined blocks as the fourth bulb lights up, then watch the shared gold color disappear. This software ReSTIR pass keeps one weighted choice per block and combines it with the previous frame and a neighbor, using a short history.

`./capture --play 37` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#restir) · [↑ All options](#on-this-page)

<a name="item-38"></a>

## MegaLights-style Stochastic Lighting

**In short** — Spreads shadow checks for many lamps across nearby pixels, then combines their results to reduce speckles.

[![MegaLights-style Stochastic Lighting. A, left — Only two lamps test for shadows behind the moving disk. B, right — All eight lamps can contribute shadows through two tests per pixel.](../../comparisons/previews/038.png)](../../comparisons/038.gif)

<!-- capture 038 -->
**Teaching model** · [Watch the GIF](../../comparisons/038.gif)

| A · Shadows from two fixed lamps | B · Sample from all eight lights |
| --- | --- |
| Only two lamps test for shadows behind the moving disk. | All eight lamps can contribute shadows through two tests per pixel. |

Compare the dark trails below the disk while the shadow test counts stay equal. This Godot model spreads eight lamp choices over groups of four pixels and filters nearby samples using two shadow tests per pixel.

[What is missing from this test?](../../IMPLEMENTATIONS.md#model-38)

`./capture --play 38` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

**Related choices**

- [Many-Light Sampling](../../wiki/lighting/many.md#item-36) — Estimates the combined light from many lamps by checking a few at each pixel. Checking fewer lamps can leave visible grain.
- [ReSTIR](../../wiki/lighting/many.md#item-37) — Keeps a few good lighting samples and shares them with nearby pixels and later frames to save work.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#megalights-style-stochastic-lighting) · [↑ All options](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine)

---

[← Compare ways to bounce light](indirect.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Make objects feel grounded →](contact.md)
