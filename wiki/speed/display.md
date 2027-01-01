[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Smooth motion without adding control lag

**Try this.** Pan across a fence and then stop abruptly. Compare tearing, smoothness and how fast stopping feels. Extra pictures alone cannot make input arrive sooner.

## On this page

[Frame rate cap / FPS limiter](#item-317) · [Vertical synchronization (VSync)](#item-318) · [Variable refresh rate (VRR, FreeSync, G-SYNC)](#item-319) · [Double and triple buffering](#item-320) · [Input latency / input-to-photon latency](#item-321) · [Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)](#item-322) · [Frame Generation](#item-225) · [Multi Frame Generation (MFG)](#item-293)

<a name="item-317"></a>

## Frame rate cap / FPS limiter

**In short** — Sets a top speed for drawing frames, which can leave spare processing power and reduce heat.

![Frame rate cap / FPS limiter. Without — Draw whenever possible. With — Leave space between frames.](../../comparisons/317.png)

<!-- capture 317 -->
*Illustration* · [Contribute footage for 317](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-318"></a>

## Vertical synchronization (VSync)

**In short** — Waits for a screen refresh before swapping pictures to prevent a visible tear. It can add delay.

![Vertical synchronization (VSync). Without — Swap during refresh. With — Swap at refresh boundaries.](../../comparisons/318.png)

<!-- capture 318 -->
*Illustration* · [Contribute footage for 318](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-319"></a>

## Variable refresh rate (VRR, FreeSync, G-SYNC)

**In short** — Lets a compatible screen follow the game’s changing frame rate within a supported range, reducing tearing and judder.

![Variable refresh rate (VRR, FreeSync, G-SYNC). Without — Fixed display rhythm. With — Display follows the game.](../../comparisons/319.png)

<!-- capture 319 -->
*Illustration* · [Contribute footage for 319](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-320"></a>

## Double and triple buffering

**In short** — Keep two or three image slots so one can be displayed while another is drawn. Queuing more finished frames can add delay.

![Double and triple buffering. Without — Wait for one image slot. With — Draw while another is visible.](../../comparisons/320.png)

<!-- capture 320 -->
*Illustration* · [Contribute footage for 320](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-321"></a>

## Input latency / input-to-photon latency

**In short** — The time from pressing a button to seeing the result. Game updates, drawing and the display all contribute.

![Input latency / input-to-photon latency GIF. Without on the left, with on the right.](../../comparisons/321.gif)

<!-- capture 321 -->
**Game capture** · [Replay 321](../../game/README.md#play-a-comparison) · [Scene code](../../game/run.gd)

The same stick changes direction with a twelve-tick input queue or immediate response.
<!-- /capture -->

Compare [Frame Generation](../../wiki/speed/display.md#item-225) · [Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)](../../wiki/speed/display.md#item-322) · [Responsive Controls](../../wiki/play/input.md#item-525) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-322"></a>

## Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)

**In short** — Times the main processor’s work so fewer old frames wait for the graphics chip and newer input can appear sooner.

![Low-latency scheduling (Reflex, Anti-Lag 2, XeLL). Without — Commands sit in the queue. With — Newer input just before drawing.](../../comparisons/322.png)

<!-- capture 322 -->
*Illustration* · [Contribute footage for 322](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-225"></a>

## Frame Generation

**In short** — Makes extra pictures between rendered frames. Motion can look smoother without the game reading your controls any faster.

![Frame Generation. Without — Only real frames shown. With — Extra pictures, same inputs.](../../comparisons/225.png)

<!-- capture 225 -->
*Illustration* · [Contribute footage for 225](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Multi Frame Generation (MFG)](../../wiki/speed/display.md#item-293) · [Input latency / input-to-photon latency](../../wiki/speed/display.md#item-321) · [Frame pacing](../../wiki/speed/measure.md#item-315) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#frame-generation) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-293"></a>

## Multi Frame Generation (MFG)

**In short** — Inserts several estimated pictures between game-rendered ones. A low underlying frame rate can still feel sluggish.

![Multi Frame Generation (MFG). Without — Only rendered frames. With — Several pictures inserted per gap.](../../comparisons/293.png)

<!-- capture 293 -->
*Illustration* · [Contribute footage for 293](../../game/README.md#import-matched-footage)
<!-- /capture -->

Compare [Frame Generation](../../wiki/speed/display.md#item-225) · [Input latency / input-to-photon latency](../../wiki/speed/display.md#item-321) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Frame pacing](https://developer.android.com/games/sdk/frame-pacing) · [Variable refresh](https://learn.microsoft.com/en-us/windows/win32/direct3ddxgi/variable-refresh-rate-displays) · [Low latency with Reflex](https://developer.nvidia.com/performance-rendering-tools/reflex) · [XeSS](https://github.com/intel/xess) · [RenderDoc](https://github.com/baldurk/renderdoc) · [Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Find the cause of stutter](measure.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Draw large crowds and forests cheaply →](distance.md)
