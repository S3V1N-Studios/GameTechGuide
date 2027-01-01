[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# See inside a dark room and out the window

**Try this.** Move between a dark room and a sunny courtyard. Keep detail in the sky and time how long it takes to see in the room.

## On this page

[HDR Rendering](#item-437) · [Tone Mapping](#item-438) · [ACES](#item-439) · [Filmic Tone Curve](#item-440) · [AgX](#item-441) · [Auto-Exposure / Eye Adaptation](#item-444) · [EV100 Exposure](#item-445) · [Local Exposure](#item-446) · [HDR display output (HDR10, scRGB)](#item-298)

The examples show the goal each option shares. Engines and devices can produce different results. Compare one option at a time in the same scene.

<a name="item-437"></a>

## HDR Rendering

**In short** — Keeps a wide range of brightness inside the game, so a lamp can stay much brighter than a white wall.

![HDR Rendering screenshot. Without on the left, with on the right.](../../comparisons/437.png)

<!-- capture 437 -->
**Game capture** · [Replay 437](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Compare clipping radiance before tone mapping with retaining highlights.
<!-- /capture -->

Compare [Tone Mapping](../../wiki/picture/brightness.md#item-438) · [HDR display output (HDR10, scRGB)](../../wiki/picture/brightness.md#item-298) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#hdr-rendering) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-438"></a>

## Tone Mapping

**In short** — Fits the scene’s bright and dark areas into what your display can show without losing all the cloud detail.

![Tone Mapping. Without — Highlights wash out. With — Fit detail onto the display.](../../comparisons/438.png)

<!-- capture 438 -->
*Illustration* · [Play example 438](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [HDR Rendering](../../wiki/picture/brightness.md#item-437) · [ACES](../../wiki/picture/brightness.md#item-439) · [AgX](../../wiki/picture/brightness.md#item-441) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#tone-mapping) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-439"></a>

## ACES

**In short** — A color management system for keeping colors consistent. Games often borrow its way of showing bright highlights.

![ACES screenshot. Without on the left, with on the right.](../../comparisons/439.png)

<!-- capture 439 -->
**Game capture** · [Replay 439](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare linear output with the selected tone curve under bright light.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#aces) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-440"></a>

## Filmic Tone Curve

**In short** — Gradually compresses bright and dark extremes for a softer, film-like picture.

![Filmic Tone Curve screenshot. Without on the left, with on the right.](../../comparisons/440.png)

<!-- capture 440 -->
**Game capture** · [Replay 440](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare linear output with the selected tone curve under bright light.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#filmic-tone-curve) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-441"></a>

## AgX

**In short** — A way to fit light onto a display that eases intense colors toward white as they get brighter.

![AgX screenshot. Without on the left, with on the right.](../../comparisons/441.png)

<!-- capture 441 -->
**Game capture** · [Replay 441](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Compare linear output with the selected tone curve under bright light.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#agx) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-444"></a>

## Auto-Exposure / Eye Adaptation

**In short** — Adjusts brightness over time, like your eyes getting used to a dark tunnel.

![Auto-Exposure / Eye Adaptation GIF. Without on the left, with on the right.](../../comparisons/444.gif)

<!-- capture 444 -->
**Game capture** · [Replay 444](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

A lamp brightens suddenly. Watch how the exposure settles.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#auto-exposure-eye-adaptation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-445"></a>

## EV100 Exposure

**In short** — A camera exposure scale referenced to ISO 100. One step represents a factor of two in light.

![EV100 Exposure screenshot. Without on the left, with on the right.](../../comparisons/445.png)

<!-- capture 445 -->
**Game capture** · [Replay 445](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Change exposure by 1.5 stops.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#ev100-exposure) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-446"></a>

## Local Exposure

**In short** — Adjusts brightness in different parts of the picture so you can see both a dark room and a bright window.

![Local Exposure. Without — Foreground too dark. With — Lift the dark parts.](../../comparisons/446.png)

<!-- capture 446 -->
*Illustration* · [Contribute footage for 446](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#local-exposure) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-298"></a>

## HDR display output (HDR10, scRGB)

**In short** — Sends a wider brightness range to a compatible screen so a bright sky can really outshine the room beneath it.

![HDR display output (HDR10, scRGB). Without — Highlights limited by the display. With — A brighter range for sunlight.](../../comparisons/298.png)

<!-- capture 298 -->
*Illustration* · [Contribute footage for 298](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Exposure, glow and tone mapping](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Stop trails behind moving objects](ghosting.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Give the scene a consistent mood →](color.md)
