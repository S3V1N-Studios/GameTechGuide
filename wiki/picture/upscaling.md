[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Draw fewer pixels and keep the picture sharp

**Try this.** Lower the drawing resolution and compare a moving fence against the full-size view. Pick one supported upscaler. Keep text at display size.

## On this page

**Try first** · [Lower the drawing resolution](#item-325) — Resolution scaling

**If the problem persists** · [Restore detail from one frame](#item-286) — Spatial upscaling

**Go deeper** · [Reuse previous views with FSR 2](#item-214) — Temporal upscaling with FSR 2

[Resolution scaling](#item-325) · [Dynamic Resolution](#item-224) · [Spatial upscaling](#item-286) · [Temporal upscaling](#item-287) · [Temporal upscaling with FSR 2](#item-214) · [DLSS Super Resolution](#item-215) · [FSR](#item-216) · [XeSS](#item-217) · [NVIDIA Image Scaling (NIS)](#item-289) · [MetalFX upscaling](#item-290) · [Checkerboard rendering](#item-288) · [Contrast Adaptive Sharpening (CAS)](#item-297)

<a name="item-325"></a>

## Resolution scaling

**In short** — Changes how many pixels the world is drawn with. Drawing fewer saves graphics work, while menus can stay sharp.

![Resolution scaling. A, left — Scene and HUD use the full output size. B, right — The world softens under an unchanged full-size HUD.](../../comparisons/325.png)

<!-- capture 325 -->
**Gameplay**

| A · 576 × 324 world | B · 288 × 162 world |
| --- | --- |
| Scene and HUD use the full output size. | The world softens under an unchanged full-size HUD. |

Compare the thin rail with the boxed H in the top right. Halving both world dimensions leaves one quarter of the pixels to draw before enlargement.

`./capture --play 325` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-224"></a>

## Dynamic Resolution

**In short** — Lowers the resolution of the scene when drawing takes too long and raises it again when time allows. Menus and counters can stay sharp.

[![Dynamic Resolution. A, left — The world stays at 576 × 324 throughout the load interval. B, right — The world drops to 288 × 162 and returns while the HUD stays sharp.](../../comparisons/previews/224.png)](../../comparisons/224.gif)

<!-- capture 224 -->
**Gameplay** · [Watch the GIF](../../comparisons/224.gif)

| A · Fixed world resolution | B · Dynamic world resolution |
| --- | --- |
| The world stays at 576 × 324 throughout the load interval. | The world drops to 288 × 162 and returns while the HUD stays sharp. |

Compare the pier and the boxed H when the marker enters the gold interval. A scripted interval triggers the change independently of actual GPU load.

`./capture --play 224` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [Resolution scaling](../../wiki/picture/upscaling.md#item-325) — Changes how many pixels the world is drawn with. Drawing fewer saves graphics work, while menus can stay sharp.
- [Frame Generation](../../wiki/speed/display.md#item-225) — Makes extra pictures between rendered frames. Motion can look smoother without the game reading your controls any faster.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#dynamic-resolution) · [↑ All options](#on-this-page)

<a name="item-286"></a>

## Spatial upscaling

**In short** — Enlarges just the current frame. It can’t leave trails from older frames but has fewer clues for tiny details.

![Spatial upscaling. A, left — Nearest enlargement leaves blocky letters. B, right — FSR 1 smooths and sharpens the current frame.](../../comparisons/286.png)

<!-- capture 286 -->
**Gameplay**

| A · Nearest from 48% | B · FSR 1 from 48% |
| --- | --- |
| Nearest enlargement leaves blocky letters. | FSR 1 smooths and sharpens the current frame. |

Compare the outlines of PIER7 in the enlarged sign. Both methods receive the same small image without earlier frames.

`./capture --play 286` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-287"></a>

## Temporal upscaling

**In short** — The game enlarges a small frame using details from earlier frames. If the details don’t line up as objects move, they can leave trails.

[![Temporal upscaling. A, left — Single-frame reconstruction can lose pieces of the cable. B, right — Temporal reconstruction uses earlier samples to steady the cable.](../../comparisons/previews/287.png)](../../comparisons/287.gif)

<!-- capture 287 -->
**Gameplay** · [Watch the GIF](../../comparisons/287.gif)

| A · FSR 1 from 48% | B · FSR 2 from 48% |
| --- | --- |
| Single-frame reconstruction can lose pieces of the cable. | Temporal reconstruction uses earlier samples to steady the cable. |

Follow the patch newly revealed behind the moving orange marker. FSR 2 uses motion history that can leave traces when a surface becomes visible.

`./capture --play 287` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [Temporal upscaling with FSR 2](../../wiki/picture/upscaling.md#item-214) — FSR 2 combines smaller frames over time to reconstruct a larger view.
- [Motion Vectors](../../wiki/picture/ghosting.md#item-223) — Give pixels little arrows showing how far and which way things moved between frames.
- [Disocclusion detection](../../wiki/picture/ghosting.md#item-294) — Detects areas that have just come into view so colors from a moving character don’t linger on the wall behind it.

[↑ All options](#on-this-page)

<a name="item-214"></a>

## Temporal upscaling with FSR 2

**In short** — FSR 2 combines smaller frames over time to reconstruct a larger view.

[![Temporal upscaling with FSR 2. A, left — A single small frame gives the thin rail a soft edge. B, right — FSR 2 uses earlier views to reconstruct the rail during the pan.](../../comparisons/previews/214.png)](../../comparisons/214.gif)

<!-- capture 214 -->
**Gameplay** · [Watch the GIF](../../comparisons/214.gif)

| A · Bilinear from 48% | B · FSR 2 from 48% |
| --- | --- |
| A single small frame gives the thin rail a soft edge. | FSR 2 uses earlier views to reconstruct the rail during the pan. |

Follow the thin line above the main beam in the enlarged patch. Godot demonstrates FSR 2 here while Unreal Engine calls its own temporal upscaler TSR.

`./capture --play 214` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [Temporal upscaling](../../wiki/picture/upscaling.md#item-287) — The game enlarges a small frame using details from earlier frames. If the details don’t line up as objects move, they can leave trails.
- [FSR](../../wiki/picture/upscaling.md#item-216) — AMD’s FidelityFX Super Resolution can enlarge a picture drawn at a lower resolution. FSR 1 uses just the current frame, while FSR 2 also uses earlier frames.

[Unreal Engine’s Temporal Super Resolution (TSR)](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tsr-temporal-super-resolution) · [↑ All options](#on-this-page)

<a name="item-215"></a>

## DLSS Super Resolution

**In short** — NVIDIA’s DLSS Super Resolution uses AI and earlier frames to rebuild a larger, more detailed picture from a smaller one.

[![DLSS Super Resolution. A, left — The arrow’s diagonal strokes look soft and break into steps. B, right — The strokes look finer and stay separated as the tram moves.](../../comparisons/previews/215.png)](../../comparisons/215.gif)

<!-- capture 215 -->
**Gameplay** · [Watch the GIF](../../comparisons/215.gif)

| A · Bilinear enlargement | B · NVIDIA DLSS Super Resolution |
| --- | --- |
| The arrow’s diagonal strokes look soft and break into steps. | The strokes look finer and stay separated as the tram moves. |

Watch the two thin gold strokes beside the arrow in the 3× detail view. Both sides draw at 288 × 144 and display at 576 × 288. B uses DLSS Performance mode with slightly shifted samples, depth and motion. This compares image quality. It does not measure speed.

`./capture --play 215` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkngx.gd) · [Vulkan source](../../game/native/vkngx/main.cpp)

[NVIDIA SDK setup and credits](../../game/README.md#nvidia-sdk-examples)
<!-- /capture -->

**Related choices**

- [FSR](../../wiki/picture/upscaling.md#item-216) — AMD’s FidelityFX Super Resolution can enlarge a picture drawn at a lower resolution. FSR 1 uses just the current frame, while FSR 2 also uses earlier frames.
- [XeSS](../../wiki/picture/upscaling.md#item-217) — Intel’s XeSS uses AI and earlier frames to rebuild fine details when enlarging a picture.
- [Frame Generation](../../wiki/speed/display.md#item-225) — Makes extra pictures between rendered frames. Motion can look smoother without the game reading your controls any faster.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#dlss) · [↑ All options](#on-this-page)

<a name="item-216"></a>

## FSR

**In short** — AMD’s FidelityFX Super Resolution can enlarge a picture drawn at a lower resolution. FSR 1 uses just the current frame, while FSR 2 also uses earlier frames.

[![FSR. A, left — Bilinear enlargement blends neighboring pixels. B, right — FSR 1 reconstructs and sharpens edges in the same small frame.](../../comparisons/previews/216.png)](../../comparisons/216.gif)

<!-- capture 216 -->
**Gameplay** · [Watch the GIF](../../comparisons/216.gif)

| A · Bilinear from 48% | B · FSR 1 from 48% |
| --- | --- |
| Bilinear enlargement blends neighboring pixels. | FSR 1 reconstructs and sharpens edges in the same small frame. |

Compare the upper rail crop to the native reference directly below it. FSR 1 works on one frame at a time and cannot recover every missing line.

`./capture --play 216` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [DLSS Super Resolution](../../wiki/picture/upscaling.md#item-215) — NVIDIA’s DLSS Super Resolution uses AI and earlier frames to rebuild a larger, more detailed picture from a smaller one.
- [XeSS](../../wiki/picture/upscaling.md#item-217) — Intel’s XeSS uses AI and earlier frames to rebuild fine details when enlarging a picture.
- [Spatial upscaling](../../wiki/picture/upscaling.md#item-286) — Enlarges just the current frame. It can’t leave trails from older frames but has fewer clues for tiny details.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#fsr) · [↑ All options](#on-this-page)

<a name="item-217"></a>

## XeSS

**In short** — Intel’s XeSS uses AI and earlier frames to rebuild fine details when enlarging a picture.

[![XeSS. A, left — The diagonal strokes look wide and uneven as the tram moves. B, right — The strokes look thinner and more distinct.](../../comparisons/previews/217.png)](../../comparisons/217.gif)

<!-- capture 217 -->
**Gameplay** · [Watch the GIF](../../comparisons/217.gif)

| A · Bilinear enlargement | B · Intel XeSS Super Resolution |
| --- | --- |
| The diagonal strokes look wide and uneven as the tram moves. | The strokes look thinner and more distinct. |

Watch the leg of the R and the stem of the 7 in the 3× detail view. Both views start at 288 × 144 and end at 576 × 288. XeSS Balanced uses slightly shifted samples, depth and motion from the tram scene. This compares picture quality on an RTX 4060 Ti.

`./capture --play 217` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/winxess.gd) · [Direct3D source](../../game/native/winxess/main.cpp) · [Tram inputs](../../game/native/winxess/source.cpp)

[SDK setup and credits](../../game/README.md#windows-sdk-examples)
<!-- /capture -->

**Related choices**

- [DLSS Super Resolution](../../wiki/picture/upscaling.md#item-215) — NVIDIA’s DLSS Super Resolution uses AI and earlier frames to rebuild a larger, more detailed picture from a smaller one.
- [FSR](../../wiki/picture/upscaling.md#item-216) — AMD’s FidelityFX Super Resolution can enlarge a picture drawn at a lower resolution. FSR 1 uses just the current frame, while FSR 2 also uses earlier frames.
- [Temporal upscaling](../../wiki/picture/upscaling.md#item-287) — The game enlarges a small frame using details from earlier frames. If the details don’t line up as objects move, they can leave trails.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#xess) · [↑ All options](#on-this-page)

<a name="item-289"></a>

## NVIDIA Image Scaling (NIS)

**In short** — Enlarges and sharpens a single frame without needing a record of how objects moved.

![NVIDIA Image Scaling (NIS). A, left — Bilinear sampling softens the white letters on the pier sign. B, right — NVIDIA Image Scaling sharpens the same strokes as it enlarges the frame.](../../comparisons/289.png)

<!-- capture 289 -->
**Gameplay**

| A · Bilinear enlargement | B · NVIDIA Image Scaling |
| --- | --- |
| Bilinear sampling softens the white letters on the pier sign. | NVIDIA Image Scaling sharpens the same strokes as it enlarges the frame. |

Compare the curve of the P and the vertical stroke of the I in the 4× close-up. NVIDIA’s NVScaler runs on Vulkan at 75% sharpness using just the current 288 × 144 frame.

`./capture --play 289` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vknis.gd) · [Vulkan source](../../game/native/vknis/main.cpp)

[NVIDIA Image Scaling SDK, version and license](../../game/native/vknis/UPSTREAM.md)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-290"></a>

## MetalFX upscaling

**In short** — Apple’s tools for making a smaller rendered picture fill a larger display, with options that can reuse earlier frames.

![MetalFX upscaling. A, left — Blending nearby pixels softens the diagonal stripes on the sign. B, right — A wider filter uses more of the same frame to define the stripes.](../../comparisons/290.png)

<!-- capture 290 -->
**Teaching model**

| A · Simple enlargement | B · Spatial scaling model |
| --- | --- |
| Blending nearby pixels softens the diagonal stripes on the sign. | A wider filter uses more of the same frame to define the stripes. |

Look at the gold hatching to the left of the P and compare the enlarged edges below. This spatial teaching model uses a Lanczos filter to enlarge 128 × 40 to 256 × 80, without running MetalFX or testing Apple hardware.

[What is missing from this test?](../../IMPLEMENTATIONS.md#model-290)

`./capture --play 290` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-288"></a>

## Checkerboard rendering

**In short** — Draws alternating groups of pixels and reconstructs the missing ones from nearby samples or earlier frames.

[![Checkerboard rendering. A, left — Every dot marks a pixel drawn directly on the arrows. B, right — Hollow circles mark colors averaged from four neighboring dots.](../../comparisons/previews/288.png)](../../comparisons/288.gif)

<!-- capture 288 -->
**Gameplay** · [Watch the GIF](../../comparisons/288.gif)

| A · Every pixel drawn | B · Alternate pixels filled |
| --- | --- |
| Every dot marks a pixel drawn directly on the arrows. | Hollow circles mark colors averaged from four neighboring dots. |

Follow one diagonal edge as dots and circles trade places every few frames. The enlarged grid switches patterns slowly so you can follow which pixels supply the missing colors.

`./capture --play 288` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-297"></a>

## Contrast Adaptive Sharpening (CAS)

**In short** — Adjusts sharpening to the nearby detail so soft parts gain definition without pushing every edge equally hard.

![Contrast Adaptive Sharpening (CAS). A, left — The lettering and weave look soft next to the black seam. B, right — The weave gains contrast while the sharp black seam keeps its original edges.](../../comparisons/297.png)

<!-- capture 297 -->
**Gameplay**

| A · Soft woven sign | B · CAS on the CPU |
| --- | --- |
| The lettering and weave look soft next to the black seam. | The weave gains contrast while the sharp black seam keeps its original edges. |

Compare the cloth texture beside the hard black seam in the enlarged strip. This software version of CAS sharpens each color channel separately at full strength without resizing the sign.

`./capture --play 297` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Frame pacing](https://developer.android.com/games/sdk/frame-pacing) · [Variable refresh](https://learn.microsoft.com/en-us/windows/win32/direct3ddxgi/variable-refresh-rate-displays) · [Low latency with Reflex](https://developer.nvidia.com/performance-rendering-tools/reflex) · [XeSS](https://github.com/intel/xess) · [RenderDoc](https://github.com/baldurk/renderdoc) · [Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Smooth jagged and shimmering edges](jaggies.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Stop trails behind moving objects →](ghosting.md)
