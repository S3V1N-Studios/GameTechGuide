[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Draw fewer pixels and keep the picture sharp

**Try this.** Lower the drawing resolution and compare a moving fence against the full-size view. Pick one supported upscaler. Keep text at display size.

## On this page

[Resolution scaling](#item-325) · [Dynamic Resolution](#item-224) · [Spatial upscaling](#item-286) · [Temporal upscaling](#item-287) · [TSR (Temporal Super Resolution)](#item-214) · [DLSS](#item-215) · [FSR](#item-216) · [XeSS](#item-217) · [NVIDIA Image Scaling (NIS)](#item-289) · [MetalFX upscaling](#item-290) · [Checkerboard rendering](#item-288) · [Contrast Adaptive Sharpening (CAS)](#item-297)

The examples show the goal each option shares. Engines and devices can produce different results. Compare one option at a time in the same scene.

<a name="item-325"></a>

## Resolution scaling

**In short** — Changes how many pixels the world is drawn with. Drawing fewer saves graphics work, while menus can stay sharp.

![Resolution scaling screenshot. Without on the left, with on the right.](../../comparisons/325.png)

<!-- capture 325 -->
**Game capture** · [Replay 325](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Inspect the railing and distant trees. The HUD stays at full resolution.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-224"></a>

## Dynamic Resolution

**In short** — Shrinks the picture the game draws when the graphics chip gets busy, then enlarges it for display.

![Dynamic Resolution GIF. Without on the left, with on the right.](../../comparisons/224.gif)

<!-- capture 224 -->
**Game capture** · [Replay 224](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

A scripted load window lowers render scale, then restores it. This isolates the resolution change.
<!-- /capture -->

Compare [Resolution scaling](../../wiki/picture/upscaling.md#item-325) · [Frame Generation](../../wiki/speed/display.md#item-225) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#dynamic-resolution) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-286"></a>

## Spatial upscaling

**In short** — Enlarges just the current frame. It can’t leave trails from older frames but has fewer clues for tiny details.

![Spatial upscaling GIF. Without on the left, with on the right.](../../comparisons/286.gif)

<!-- capture 286 -->
**Game capture** · [Replay 286](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Godot FSR 1 reconstructs the moving view from 48% resolution.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-287"></a>

## Temporal upscaling

**In short** — Combines smaller pictures taken over time to reconstruct detail. Wrong motion information can leave trails.

![Temporal upscaling GIF. Without on the left, with on the right.](../../comparisons/287.gif)

<!-- capture 287 -->
**Game capture** · [Replay 287](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Godot FSR 2 demonstrates temporal upscaling from 48% resolution.
<!-- /capture -->

Compare [TSR (Temporal Super Resolution)](../../wiki/picture/upscaling.md#item-214) · [Motion Vectors](../../wiki/picture/ghosting.md#item-223) · [Disocclusion detection](../../wiki/picture/ghosting.md#item-294) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-214"></a>

## TSR (Temporal Super Resolution)

**In short** — Builds a larger, sharper picture from several smaller frames. Unreal Engine’s version is called TSR.

![TSR (Temporal Super Resolution) GIF. Without on the left, with on the right.](../../comparisons/214.gif)

<!-- capture 214 -->
**Game capture** · [Replay 214](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Godot FSR 2 demonstrates temporal upscaling from 48% resolution.
<!-- /capture -->

Compare [Temporal upscaling](../../wiki/picture/upscaling.md#item-287) · [TAA (Temporal Anti-Aliasing)](../../wiki/picture/jaggies.md#item-213) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tsr-temporal-super-resolution) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-215"></a>

## DLSS

**In short** — NVIDIA’s Deep Learning Super Sampling family uses AI to rebuild detail. Super Resolution is the upscaling part.

![DLSS. Without — Low resolution staircase. With — DLSS reconstructs a finer edge.](../../comparisons/215.png)

<!-- capture 215 -->
*Illustration* · [Contribute footage for 215](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [FSR](../../wiki/picture/upscaling.md#item-216) · [XeSS](../../wiki/picture/upscaling.md#item-217) · [Frame Generation](../../wiki/speed/display.md#item-225) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#dlss) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-216"></a>

## FSR

**In short** — AMD’s FidelityFX Super Resolution family includes tools to enlarge a smaller picture. How they do it varies by version.

![FSR GIF. Without on the left, with on the right.](../../comparisons/216.gif)

<!-- capture 216 -->
**Game capture** · [Replay 216](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Godot FSR 1 reconstructs the moving view from 48% resolution.
<!-- /capture -->

Compare [DLSS](../../wiki/picture/upscaling.md#item-215) · [XeSS](../../wiki/picture/upscaling.md#item-217) · [Spatial upscaling](../../wiki/picture/upscaling.md#item-286) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#fsr) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-217"></a>

## XeSS

**In short** — Intel’s Xe Super Sampling uses AI and earlier frames to reconstruct a higher-resolution image.

![XeSS. Without — Coarse diagonal. With — XeSS fills out the edge.](../../comparisons/217.png)

<!-- capture 217 -->
*Illustration* · [Contribute footage for 217](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [DLSS](../../wiki/picture/upscaling.md#item-215) · [FSR](../../wiki/picture/upscaling.md#item-216) · [Temporal upscaling](../../wiki/picture/upscaling.md#item-287) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#xess) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-289"></a>

## NVIDIA Image Scaling (NIS)

**In short** — Enlarges and sharpens a single frame without needing a record of how objects moved.

![NVIDIA Image Scaling (NIS). Without — Plain enlargement. With — Single-frame scaling and sharpening.](../../comparisons/289.png)

<!-- capture 289 -->
*Illustration* · [Contribute footage for 289](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-290"></a>

## MetalFX upscaling

**In short** — Apple’s tools for making a smaller rendered picture fill a larger display, with options that can reuse earlier frames.

![MetalFX upscaling. Without — Small input picture. With — Reconstructed output on Apple devices.](../../comparisons/290.png)

<!-- capture 290 -->
*Illustration* · [Contribute footage for 290](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-288"></a>

## Checkerboard rendering

**In short** — Draws alternating groups of pixels and reconstructs the missing ones from nearby samples or earlier frames.

![Checkerboard rendering. Without — Draw every pixel. With — Alternate drawn and filled pixels.](../../comparisons/288.png)

<!-- capture 288 -->
*Illustration* · [Contribute footage for 288](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-297"></a>

## Contrast Adaptive Sharpening (CAS)

**In short** — Adjusts sharpening to the nearby detail so soft parts gain definition without pushing every edge equally hard.

![Contrast Adaptive Sharpening (CAS). Without — A fuzzy edge. With — Boost nearby contrast.](../../comparisons/297.png)

<!-- capture 297 -->
*Illustration* · [Contribute footage for 297](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Frame pacing](https://developer.android.com/games/sdk/frame-pacing) · [Variable refresh](https://learn.microsoft.com/en-us/windows/win32/direct3ddxgi/variable-refresh-rate-displays) · [Low latency with Reflex](https://developer.nvidia.com/performance-rendering-tools/reflex) · [XeSS](https://github.com/intel/xess) · [RenderDoc](https://github.com/baldurk/renderdoc) · [Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Smooth jagged and shimmering edges](jaggies.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Stop trails behind moving objects →](ghosting.md)
