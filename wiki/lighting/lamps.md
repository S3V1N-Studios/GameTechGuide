[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give a flat scene depth

**Try this.** Put a ball on a floor. Turn on one angled sun, then raise the sky light just enough to see the dark side.

## On this page

[Directional Light](#item-22) · [Point / Spot / Rect / Area Lights](#item-23) · [Direct lighting](#item-270) · [Sky Light](#item-15) · [Physical Sun & Sky](#item-21) · [Kelvin Color Temperature](#item-41) · [Physically Based Light Units (Lux, Lumens, Candela)](#item-40) · [Inverse-square falloff](#item-274) · [Time-of-Day Lighting](#item-42)

<a name="item-22"></a>

## Directional Light

**In short** — Sends parallel light across the whole world, like a distant sun.

![Directional Light screenshot. Without on the left, with on the right.](../../comparisons/022.png)

<!-- capture 022 -->
**Game capture** · [Replay 22](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

The directional light illuminates the entire pier.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#directional-light) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-23"></a>

## Point / Spot / Rect / Area Lights

**In short** — A point light shines all around. A spotlight makes a cone. An area light shines from a shape like a rectangular window.

![Point / Spot / Rect / Area Lights screenshot. Without on the left, with on the right.](../../comparisons/023.png)

<!-- capture 023 -->
**Game capture** · [Replay 23](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Switch the shadow-casting point light on.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#point-spot-rect-area-lights) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-270"></a>

## Direct lighting

**In short** — Handles light that reaches a surface straight from a source, like sunlight on the roof.

![Direct lighting screenshot. Without on the left, with on the right.](../../comparisons/270.png)

<!-- capture 270 -->
**Game capture** · [Replay 270](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Switch the shadow-casting point light on.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-15"></a>

## Sky Light

**In short** — Lights the scene from the surrounding sky, including places the sun misses.

![Sky Light screenshot. Without on the left, with on the right.](../../comparisons/015.png)

<!-- capture 015 -->
**Game capture** · [Replay 15](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Sky ambient light reaches the unlit surfaces.
<!-- /capture -->

Compare [Skylight Occlusion](../../wiki/lighting/bounce.md#item-16) · [Directional Light](../../wiki/lighting/lamps.md#item-22) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#sky-light) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-21"></a>

## Physical Sun & Sky

**In short** — Links the sky’s color and brightness to the sun’s position and the air around it.

![Physical Sun & Sky screenshot. Without on the left, with on the right.](../../comparisons/021.png)

<!-- capture 021 -->
**Game capture** · [Replay 21](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Compare the sky over the lighthouse and the horizon.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#physical-sun-and-sky) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-41"></a>

## Kelvin Color Temperature

**In short** — Describes light color by temperature. Lower values look candle-warm and higher values look cool blue.

![Kelvin Color Temperature screenshot. Without on the left, with on the right.](../../comparisons/041.png)

<!-- capture 041 -->
**Game capture** · [Replay 41](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare warm and cool light colors on the same materials.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#kelvin-color-temperature) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-40"></a>

## Physically Based Light Units (Lux, Lumens, Candela)

**In short** — Lumens measure total output. Candelas measure strength in one direction. Lux measures how much light arrives per square meter.

![Physically Based Light Units (Lux, Lumens, Candela). Without — Guess by eye. With — Measure light on the surface.](../../comparisons/040.png)

<!-- capture 040 -->
*Illustration* · [Contribute footage for 40](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#physically-based-light-units-lux-lumens-candela) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-274"></a>

## Inverse-square falloff

**In short** — Makes an ideal point light deliver one quarter as much light when you double the distance.

![Inverse-square falloff screenshot. Without on the left, with on the right.](../../comparisons/274.png)

<!-- capture 274 -->
**Game capture** · [Replay 274](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare shallow point-light falloff with inverse-square attenuation.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-42"></a>

## Time-of-Day Lighting

**In short** — Moves the sun and changes the sky, light colors and shadows as the game clock advances.

![Time-of-Day Lighting GIF. Without on the left, with on the right.](../../comparisons/042.gif)

<!-- capture 042 -->
**Game capture** · [Replay 42](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Watch the sun color and shadows change toward sunset.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#time-of-day-lighting) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Draw attention to a character →](direction.md)
