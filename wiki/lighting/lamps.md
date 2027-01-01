[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give a flat scene depth

**Try this.** Put a ball on a floor. Turn on one angled sun, then raise the sky light just enough to see the dark side.

## On this page

**Try first** · [Flat outdoor light](#item-22) — Directional Light

**If the problem persists** · [A lamp should light only its corner](#item-23) — Point / Spot / Rect / Area Lights

**Go deeper** · [Brightness falls off too slowly](#item-274) — Inverse-square falloff

[Directional Light](#item-22) · [Point / Spot / Rect / Area Lights](#item-23) · [Direct lighting](#item-270) · [Sky Light](#item-15) · [Physical Sun & Sky](#item-21) · [Kelvin Color Temperature](#item-41) · [Physically Based Light Units (Lux, Lumens, Candela)](#item-40) · [Inverse-square falloff](#item-274) · [Time-of-Day Lighting](#item-42)

<a name="item-22"></a>

## Directional Light

**In short** — Sends parallel light across the whole world, like a distant sun.

![Directional Light. A, left — Soft ambient light reaches both posts. B, right — Both posts cast long parallel shadows across the dock.](../../comparisons/022.png)

<!-- capture 022 -->
**Gameplay**

| A · Ambient light alone | B · Directional sunlight |
| --- | --- |
| Soft ambient light reaches both posts. | Both posts cast long parallel shadows across the dock. |

Trace each shadow from the base of its post toward the far edge of the dock. The overhead camera keeps parallel lines parallel on screen.

`./capture --play 22` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#directional-light) · [↑ All options](#on-this-page)

<a name="item-23"></a>

## Point / Spot / Rect / Area Lights

**In short** — A point light shines in all directions and a spotlight narrows the beam to a cone. An area light shines from a surface such as a rectangular panel.

![Point / Spot / Rect / Area Lights. A, left — Each wall receives the same round pool of light. B, right — The spot narrows the pool and the panel spreads it sideways.](../../comparisons/023.png)

<!-- capture 023 -->
**Gameplay**

| A · Three point lights | B · Point, spot and rectangle |
| --- | --- |
| Each wall receives the same round pool of light. | The spot narrows the pool and the panel spreads it sideways. |

Use the left patch as a reference for the two to its right. Each Godot light illuminates a separate wall at the same distance.

`./capture --play 23` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#point-spot-rect-area-lights) · [↑ All options](#on-this-page)

<a name="item-270"></a>

## Direct lighting

**In short** — Comes straight from a source to a surface. A divider blocks direct light from a lamp on the other side.

![Direct lighting. A, left — Both cards sit in dim ambient light. B, right — The exposed card brightens while the divider shields the other.](../../comparisons/270.png)

<!-- capture 270 -->
**Gameplay**

| A · Point lamp off | B · Point lamp on |
| --- | --- |
| Both cards sit in dim ambient light. | The exposed card brightens while the divider shields the other. |

Compare the two cards on opposite sides of the divider. Only direct light from the point lamp changes and indirect bounce is disabled.

`./capture --play 270` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-15"></a>

## Sky Light

**In short** — Lights the scene from the surrounding sky, including places the sun misses.

![Sky Light. A, left — The side facing away from the lamp fades to black. B, right — Cool sky light reveals the shaded side.](../../comparisons/015.png)

<!-- capture 015 -->
**Gameplay**

| A · Sky fill off | B · Sky fill on |
| --- | --- |
| The side facing away from the lamp fades to black. | Cool sky light reveals the shaded side. |

Look at the right half of the ball beneath the skylight. The sky supplies ambient light across the scene.

`./capture --play 15` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Skylight Occlusion](../../wiki/lighting/bounce.md#item-16) — Checks how much of the sky a spot can see, so the ground under an awning stays darker than the open courtyard.
- [Directional Light](../../wiki/lighting/lamps.md#item-22) — Sends parallel light across the whole world, like a distant sun.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#sky-light) · [↑ All options](#on-this-page)

<a name="item-21"></a>

## Physical Sun & Sky

**In short** — Links the sky’s color and brightness to the sun’s position and the air around it.

[![Physical Sun & Sky. A, left — The sky keeps its initial colors as the sun moves. B, right — The sky warms as the sun sinks over the same pier.](../../comparisons/previews/021.png)](../../comparisons/021.gif)

<!-- capture 021 -->
**Gameplay** · [Watch the GIF](../../comparisons/021.gif)

| A · Fixed sky color | B · Sky follows the sun |
| --- | --- |
| The sky keeps its initial colors as the sun moves. | The sky warms as the sun sinks over the same pier. |

Follow the same shadows in both views and compare the color above the roofs at the end. The sky shader follows sunlight through air of varying density and keeps the same exposure on both sides.

`./capture --play 21` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#physical-sun-and-sky) · [↑ All options](#on-this-page)

<a name="item-41"></a>

## Kelvin Color Temperature

**In short** — Describes light color by temperature. Lower values look candle-warm and higher values look cool blue.

![Kelvin Color Temperature. A, left — A low temperature warms the gray card. B, right — A higher temperature cools the same card.](../../comparisons/041.png)

<!-- capture 041 -->
**Gameplay**

| A · Warm white · 2800 K | B · Cool white · 11500 K |
| --- | --- |
| A low temperature warms the gray card. | A higher temperature cools the same card. |

Compare the center of the card above the five gray steps. Godot converts each temperature to a light color while white balance stays fixed.

`./capture --play 41` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#kelvin-color-temperature) · [↑ All options](#on-this-page)

<a name="item-40"></a>

## Physically Based Light Units (Lux, Lumens, Candela)

**In short** — Lumens measure a lamp’s total light output and candelas measure its strength in one direction. Lux measures the light that reaches each square meter of a surface.

[![Physically Based Light Units (Lux, Lumens, Candela). A, left — A hand-set gain falls from 1.00 to 0.65 as the meter moves. B, right — The meter reads about 950 lux at one meter and 238 lux at two meters.](../../comparisons/previews/040.png)](../../comparisons/040.gif)

<!-- capture 040 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/040.gif)

| A · Manual brightness | B · Physical light units |
| --- | --- |
| A hand-set gain falls from 1.00 to 0.65 as the meter moves. | The meter reads about 950 lux at one meter and 238 lux at two meters. |

Compare the readings as the meter doubles its distance inside the same 60° cone. The model spreads 800 lumens uniformly inside the cone and keeps the meter perpendicular to its axis.

`./capture --play 40` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#physically-based-light-units-lux-lumens-candela) · [↑ All options](#on-this-page)

<a name="item-274"></a>

## Inverse-square falloff

**In short** — Makes an ideal point light deliver one quarter as much light when you double the distance.

![Inverse-square falloff. A, left — Doubling the distance leaves most of the light. B, right — Doubling the distance leaves one quarter of the light.](../../comparisons/274.png)

<!-- capture 274 -->
**Gameplay**

| A · Shallow falloff | B · Inverse-square falloff |
| --- | --- |
| Doubling the distance leaves most of the light. | Doubling the distance leaves one quarter of the light. |

Read the relative light at the center of each gray card before the picture is tone mapped. Two Godot point lights illuminate separate cards and the readouts use the lamp settings relative to one meter.

`./capture --play 274` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-42"></a>

## Time-of-Day Lighting

**In short** — Moves the sun and changes the sky, light colors and shadows as the game clock advances.

[![Time-of-Day Lighting. A, left — The clock advances while noon light stays fixed. B, right — The sun sinks and the pier turns warm as evening approaches.](../../comparisons/previews/042.png)](../../comparisons/042.gif)

<!-- capture 042 -->
**Gameplay** · [Watch the GIF](../../comparisons/042.gif)

| A · Daylight stays fixed | B · Light follows the clock |
| --- | --- |
| The clock advances while noon light stays fixed. | The sun sinks and the pier turns warm as evening approaches. |

Compare the shadows along the pier as both clocks reach six in the evening. The replay compresses six game hours into about three seconds.

`./capture --play 42` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#time-of-day-lighting) · [↑ All options](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Draw attention to a character →](direction.md)
