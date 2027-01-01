[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# See inside a dark room and out the window

**Try this.** Move between a dark room and a sunny courtyard. Keep detail in the sky and time how long it takes to see in the room.

## On this page

**Try first** · [Bright stripes turn solid white](#item-438) — Tone Mapping

**If the problem persists** · [Adapt when entering a dark room](#item-444) — Auto-Exposure / Eye Adaptation

**Go deeper** · [Balance a bright window locally](#item-446) — Local Exposure

[HDR Rendering](#item-437) · [Tone Mapping](#item-438) · [ACES](#item-439) · [Filmic Tone Curve](#item-440) · [AgX](#item-441) · [Auto-Exposure / Eye Adaptation](#item-444) · [EV100 Exposure](#item-445) · [Local Exposure](#item-446) · [HDR display output (HDR10, scRGB)](#item-298)

<a name="item-437"></a>

## HDR Rendering

**In short** — Keeps a wide range of brightness inside the game, so a lamp can stay much brighter than a white wall.

[![HDR Rendering. A, left — The lamp loses its brighter center before tone mapping. B, right — The lamp keeps a bright core as its intensity rises.](../../comparisons/previews/437.png)](../../comparisons/437.gif)

<!-- capture 437 -->
**Gameplay** · [Watch the GIF](../../comparisons/437.gif)

| A · Clip the lamp at 1.00 | B · Keep the lamp up to 8.00 |
| --- | --- |
| The lamp loses its brighter center before tone mapping. | The lamp keeps a bright core as its intensity rises. |

Watch the lamp value while the gray card holds at 0.18. These numbers are internal rendering values and both panels use the same output curve for an ordinary display.

`./capture --play 437` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

**Related choices**

- [Tone Mapping](../../wiki/picture/brightness.md#item-438) — Fits a scene’s range of brightness onto a display. Compressing the brightest values can keep details such as window stripes visible.
- [HDR display output (HDR10, scRGB)](../../wiki/picture/brightness.md#item-298) — Sends a wider brightness range to a compatible screen so a bright sky can really outshine the room beneath it.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#hdr-rendering) · [↑ All options](#on-this-page)

<a name="item-438"></a>

## Tone Mapping

**In short** — Fits a scene’s range of brightness onto a display. Compressing the brightest values can keep details such as window stripes visible.

![Tone Mapping. A, left — The brightest window stripes merge into white. B, right — The curve preserves differences between the stripes.](../../comparisons/438.png)

<!-- capture 438 -->
**Gameplay**

| A · Linear output | B · Reinhard highlight curve |
| --- | --- |
| The brightest window stripes merge into white. | The curve preserves differences between the stripes. |

Start at the stripe marked 1.0 and count distinct shades toward the right. The Reinhard curve uses a white reference of four with exposure held fixed.

`./capture --play 438` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

**Related choices**

- [HDR Rendering](../../wiki/picture/brightness.md#item-437) — Keeps a wide range of brightness inside the game, so a lamp can stay much brighter than a white wall.
- [ACES](../../wiki/picture/brightness.md#item-439) — A color management system for keeping colors consistent. Games often borrow its way of showing bright highlights.
- [AgX](../../wiki/picture/brightness.md#item-441) — A way to fit light onto a display that eases intense colors toward white as they get brighter.

[Godot tone mapping](https://docs.godotengine.org/en/stable/classes/class_environment.html#class-environment-constant-tone-mapper-reinhardt) · [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#tone-mapping) · [↑ All options](#on-this-page)

<a name="item-439"></a>

## ACES

**In short** — A color management system for keeping colors consistent. Games often borrow its way of showing bright highlights.

![ACES. A, left — High light levels clip in the stripes and bulbs. B, right — The curve compresses the bright end of the chart.](../../comparisons/439.png)

<!-- capture 439 -->
**Gameplay**

| A · Linear output | B · ACES-style curve |
| --- | --- |
| High light levels clip in the stripes and bulbs. | The curve compresses the bright end of the chart. |

Compare the saturated bulbs under the last four stripes. Godot demonstrates an ACES-style display curve, one part of a broader color workflow.

`./capture --play 439` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#aces) · [↑ All options](#on-this-page)

<a name="item-440"></a>

## Filmic Tone Curve

**In short** — Gradually compresses bright and dark extremes for a softer, film-like picture.

![Filmic Tone Curve. A, left — The bright end of the window becomes solid white. B, right — Successive stripes get brighter in smaller steps.](../../comparisons/440.png)

<!-- capture 440 -->
**Gameplay**

| A · Linear output | B · Filmic curve |
| --- | --- |
| The bright end of the window becomes solid white. | Successive stripes get brighter in smaller steps. |

Check where separate stripes disappear on the right side of the window. Exposure and the 0.18 gray input stay fixed while the curve changes.

`./capture --play 440` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#filmic-tone-curve) · [↑ All options](#on-this-page)

<a name="item-441"></a>

## AgX

**In short** — A way to fit light onto a display that eases intense colors toward white as they get brighter.

![AgX. A, left — The strongest color channels hit their limit. B, right — The brightest lamps move toward softer, paler colors.](../../comparisons/441.png)

<!-- capture 441 -->
**Gameplay**

| A · Linear output | B · AgX curve |
| --- | --- |
| The strongest color channels hit their limit. | The brightest lamps move toward softer, paler colors. |

Follow each row of colored bulbs from left to right. All three rows use the same sequence of light levels as the window above them.

`./capture --play 441` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#agx) · [↑ All options](#on-this-page)

<a name="item-444"></a>

## Auto-Exposure / Eye Adaptation

**In short** — Gradually adjusts the camera’s brightness as the lighting changes, like your eyes adapting when a light comes on.

[![Auto-Exposure / Eye Adaptation. A, left — Bright light pushes the gray card above its original level. B, right — Exposure falls until the card returns close to its starting level.](../../comparisons/previews/444.png)](../../comparisons/444.gif)

<!-- capture 444 -->
**Gameplay** · [Watch the GIF](../../comparisons/444.gif)

| A · Fixed exposure | B · Automatic exposure |
| --- | --- |
| Bright light pushes the gray card above its original level. | Exposure falls until the card returns close to its starting level. |

Watch the chart jump at the light switch and follow its return toward the baseline. The meter reads the lit gray card alone and adjusts the whole scene gradually after an eightfold light increase.

`./capture --play 444` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#auto-exposure-eye-adaptation) · [↑ All options](#on-this-page)

<a name="item-445"></a>

## EV100 Exposure

**In short** — Describes camera exposure at ISO 100. Lowering the value by one stop, for example from EV10 to EV9, doubles the light captured.

![EV100 Exposure. A, left — The gray card receives the reference exposure. B, right — One stop more doubles the card’s linear light level.](../../comparisons/445.png)

<!-- capture 445 -->
**Gameplay**

| A · EV10 at ISO 100 | B · EV9 at ISO 100 |
| --- | --- |
| The gray card receives the reference exposure. | One stop more doubles the card’s linear light level. |

Compare the card as the shutter time changes from 1/64 to 1/32 second. The camera uses f/4 and ISO 100 with brightness measured relative to EV10.

`./capture --play 445` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#ev100-exposure) · [↑ All options](#on-this-page)

<a name="item-446"></a>

## Local Exposure

**In short** — Adjusts brightness in different parts of the picture so you can see both a dark room and a bright window.

![Local Exposure. A, left — The bright window leaves the courier’s face deep in shadow. B, right — The dark area around the face gets more exposure while the window stays bright.](../../comparisons/446.png)

<!-- capture 446 -->
**Gameplay**

| A · One exposure for the room | B · Shadows lifted locally |
| --- | --- |
| The bright window leaves the courier’s face deep in shadow. | The dark area around the face gets more exposure while the window stays bright. |

Look for the eyes under the helmet, then compare the sun and water on both sides. The software filter measures light in nine-by-nine pixel blocks and gives less weight to neighbors with very different brightness.

`./capture --play 446` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#local-exposure) · [↑ All options](#on-this-page)

<a name="item-298"></a>

## HDR display output (HDR10, scRGB)

**In short** — Sends a wider brightness range to a compatible screen so a bright sky can really outshine the room beneath it.

![HDR display output (HDR10, scRGB). A, left — Bright clouds and the sun merge into a white patch. B, right — Compressing high values preserves the sun and cloud outlines in the same picture.](../../comparisons/298.png)

<!-- capture 298 -->
**Teaching model**

| A · Clipped sky on SDR | B · Highlight detail on SDR |
| --- | --- |
| Bright clouds and the sun merge into a white patch. | Compressing high values preserves the sun and cloud outlines in the same picture. |

Compare the cloud just below the sun and the reflections in the water. Both panels are SDR simulations, so they cannot show native HDR10 or scRGB output or measure display brightness.

[What is missing from this test?](../../IMPLEMENTATIONS.md#model-298)

`./capture --play 298` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Exposure, glow and tone mapping](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Stop trails behind moving objects](ghosting.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Give the scene a consistent mood →](color.md)
