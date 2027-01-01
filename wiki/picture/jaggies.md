[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Smooth jagged and shimmering edges

**Try this.** Look at a wire fence while standing still, then walk sideways. Compare one smoothing method at a time and check tiny lettering for blur.

## On this page

[MSAA](#item-218) · [FXAA](#item-219) · [SMAA](#item-220) · [TAA (Temporal Anti-Aliasing)](#item-213) · [Supersampling (SSAA)](#item-285) · [DLAA (Deep Learning Anti-Aliasing)](#item-291)

The examples show the goal each option shares. Engines and devices can produce different results. Compare one option at a time in the same scene.

<a name="item-218"></a>

## MSAA

**In short** — Multisample anti-aliasing checks several spots in each pixel along triangle edges. It does less for shimmering textures.

![MSAA screenshot. Without on the left, with on the right.](../../comparisons/218.png)

<!-- capture 218 -->
**Game capture** · [Replay 218](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Inspect the thin railings and far window edges.
<!-- /capture -->

Compare [FXAA](../../wiki/picture/jaggies.md#item-219) · [SMAA](../../wiki/picture/jaggies.md#item-220) · [TAA (Temporal Anti-Aliasing)](../../wiki/picture/jaggies.md#item-213) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#msaa) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-219"></a>

## FXAA

**In short** — Fast approximate anti-aliasing smooths edges in the finished picture quickly, sometimes softening fine detail too.

![FXAA screenshot. Without on the left, with on the right.](../../comparisons/219.png)

<!-- capture 219 -->
**Game capture** · [Replay 219](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Inspect the thin railings and far window edges.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#fxaa) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-220"></a>

## SMAA

**In short** — Subpixel morphological anti-aliasing recognizes patterns like stair steps and blends the edges they form.

![SMAA screenshot. Without on the left, with on the right.](../../comparisons/220.png)

<!-- capture 220 -->
**Game capture** · [Replay 220](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Inspect the thin railings and far window edges.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#smaa) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-213"></a>

## TAA (Temporal Anti-Aliasing)

**In short** — Combines information from several frames to calm flickering edges. Moving objects can leave faint trails.

![TAA (Temporal Anti-Aliasing) GIF. Without on the left, with on the right.](../../comparisons/213.gif)

<!-- capture 213 -->
**Game capture** · [Replay 213](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Compare Godot temporal AA during the camera pan.
<!-- /capture -->

Compare [MSAA](../../wiki/picture/jaggies.md#item-218) · [SMAA](../../wiki/picture/jaggies.md#item-220) · [Motion Vectors](../../wiki/picture/ghosting.md#item-223) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#taa-temporal-anti-aliasing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-285"></a>

## Supersampling (SSAA)

**In short** — Draws the whole picture larger and shrinks it down. Cleans up fine details but costs a lot of drawing time.

![Supersampling (SSAA) screenshot. Without on the left, with on the right.](../../comparisons/285.png)

<!-- capture 285 -->
**Game capture** · [Replay 285](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Inspect the thin railings and far window edges.
<!-- /capture -->

Compare [MSAA](../../wiki/picture/jaggies.md#item-218) · [DLAA (Deep Learning Anti-Aliasing)](../../wiki/picture/jaggies.md#item-291) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-291"></a>

## DLAA (Deep Learning Anti-Aliasing)

**In short** — Uses NVIDIA’s AI smoothing at the target resolution when picture quality matters more than saving drawing work.

![DLAA (Deep Learning Anti-Aliasing). Without — Native resolution with jaggies. With — AI smooths edges at native size.](../../comparisons/291.png)

<!-- capture 291 -->
*Illustration* · [Contribute footage for 291](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [XeSS](https://github.com/intel/xess) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Draw fewer pixels and keep the picture sharp →](upscaling.md)
