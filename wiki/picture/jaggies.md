[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Smooth jagged and shimmering edges

**Try this.** Look at a wire fence while standing still, then walk sideways. Compare one smoothing method at a time and check tiny lettering for blur.

## On this page

**Try first** · [Jagged edges while standing still](#item-218) — MSAA

**If the problem persists** · [Thin edges shimmer in motion](#item-213) — TAA (Temporal Anti-Aliasing)

**Go deeper** · [Compare with extra samples](#item-285) — Supersampling (SSAA)

[MSAA](#item-218) · [FXAA](#item-219) · [SMAA](#item-220) · [TAA (Temporal Anti-Aliasing)](#item-213) · [Supersampling (SSAA)](#item-285) · [DLAA (Deep Learning Anti-Aliasing)](#item-291)

<a name="item-218"></a>

## MSAA

**In short** — Multisample anti-aliasing checks several spots in each pixel along triangle edges. It does less for shimmering textures.

![MSAA. A, left — The diagonal steel edge has hard steps. B, right — Four coverage samples soften the steel edge.](../../comparisons/218.png)

<!-- capture 218 -->
**Gameplay**

| A · One sample | B · 4× MSAA |
| --- | --- |
| The diagonal steel edge has hard steps. | Four coverage samples soften the steel edge. |

Compare the enlarged black rail and then the painted stripes on the sign. MSAA checks triangle coverage and leaves most texture aliasing alone.

`./capture --play 218` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [FXAA](../../wiki/picture/jaggies.md#item-219) — Fast approximate anti-aliasing smooths edges in the finished picture quickly, sometimes softening fine detail too.
- [SMAA](../../wiki/picture/jaggies.md#item-220) — Subpixel morphological anti-aliasing recognizes patterns like stair steps and blends the edges they form.
- [TAA (Temporal Anti-Aliasing)](../../wiki/picture/jaggies.md#item-213) — Combines information from several frames to calm flickering edges. Moving objects can leave faint trails.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#msaa) · [↑ All options](#on-this-page)

<a name="item-219"></a>

## FXAA

**In short** — Fast approximate anti-aliasing smooths edges in the finished picture quickly, sometimes softening fine detail too.

![FXAA. A, left — Hard steps outline the beam and sign lettering. B, right — A screen filter smooths steps and can soften the lettering.](../../comparisons/219.png)

<!-- capture 219 -->
**Gameplay**

| A · No edge filter | B · FXAA |
| --- | --- |
| Hard steps outline the beam and sign lettering. | A screen filter smooths steps and can soften the lettering. |

Look at the tilted white letters and the diagonal beam above them. FXAA uses contrast in the finished picture to find edges.

`./capture --play 219` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#fxaa) · [↑ All options](#on-this-page)

<a name="item-220"></a>

## SMAA

**In short** — Subpixel morphological anti-aliasing recognizes patterns like stair steps and blends the edges they form.

![SMAA. A, left — The roof edge forms dark steps against the sky. B, right — SMAA blends pixels along the diagonal.](../../comparisons/220.png)

<!-- capture 220 -->
**Gameplay**

| A · Unfiltered roof | B · Godot SMAA |
| --- | --- |
| The roof edge forms dark steps against the sky. | SMAA blends pixels along the diagonal. |

Compare the top edge of the black roof trim in the sixfold enlargement. Pattern detection on one frame cannot recover all subpixel details.

`./capture --play 220` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#smaa) · [↑ All options](#on-this-page)

<a name="item-213"></a>

## TAA (Temporal Anti-Aliasing)

**In short** — Combines information from several frames to calm flickering edges. Moving objects can leave faint trails.

[![TAA (Temporal Anti-Aliasing). A, left — Thin cables sparkle during the pan. B, right — Godot blends samples across frames to steady the cable.](../../comparisons/previews/213.png)](../../comparisons/213.gif)

<!-- capture 213 -->
**Gameplay** · [Watch the GIF](../../comparisons/213.gif)

| A · No temporal AA | B · Godot TAA |
| --- | --- |
| Thin cables sparkle during the pan. | Godot blends samples across frames to steady the cable. |

Compare the enlarged rail as the bright orange marker crosses it. History can soften moving edges and GIF compression can add shimmer.

`./capture --play 213` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [MSAA](../../wiki/picture/jaggies.md#item-218) — Multisample anti-aliasing checks several spots in each pixel along triangle edges. It does less for shimmering textures.
- [SMAA](../../wiki/picture/jaggies.md#item-220) — Subpixel morphological anti-aliasing recognizes patterns like stair steps and blends the edges they form.
- [Motion Vectors](../../wiki/picture/ghosting.md#item-223) — Give pixels little arrows showing how far and which way things moved between frames.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#taa-temporal-anti-aliasing) · [↑ All options](#on-this-page)

<a name="item-285"></a>

## Supersampling (SSAA)

**In short** — The game draws a larger picture and averages several samples into each final pixel. This smooths jagged edges but takes extra drawing work.

![Supersampling (SSAA). A, left — Thin rail segments lose pixel coverage. B, right — The larger world image shrinks to a smoother diagonal.](../../comparisons/285.png)

<!-- capture 285 -->
**Gameplay**

| A · 576 × 324 | B · 2× each axis then downsample |
| --- | --- |
| Thin rail segments lose pixel coverage. | The larger world image shrinks to a smoother diagonal. |

Inspect the upper cable and the stair steps in the sixfold crop. Doubling both dimensions draws four times as many world pixels.

`./capture --play 285` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [MSAA](../../wiki/picture/jaggies.md#item-218) — Multisample anti-aliasing checks several spots in each pixel along triangle edges. It does less for shimmering textures.
- [DLAA (Deep Learning Anti-Aliasing)](../../wiki/picture/jaggies.md#item-291) — NVIDIA’s DLAA uses AI to smooth jagged edges and reduce flicker in fine details while keeping the game at its target resolution.

[↑ All options](#on-this-page)

<a name="item-291"></a>

## DLAA (Deep Learning Anti-Aliasing)

**In short** — NVIDIA’s DLAA uses AI to smooth jagged edges and reduce flicker in fine details while keeping the game at its target resolution.

[![DLAA (Deep Learning Anti-Aliasing). A, left — The fine diagonals break into moving dots and stairs. B, right — The wire edges look softer and more continuous in motion.](../../comparisons/previews/291.png)](../../comparisons/291.gif)

<!-- capture 291 -->
**Gameplay** · [Watch the GIF](../../comparisons/291.gif)

| A · No anti-aliasing | B · NVIDIA DLAA |
| --- | --- |
| The fine diagonals break into moving dots and stairs. | The wire edges look softer and more continuous in motion. |

Watch the crossing wires above the tram in the 3× detail view. Both sides draw and display 576 × 288. DLAA uses slightly shifted samples and motion from earlier frames to smooth the wires without enlarging the image.

`./capture --play 291` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkngx.gd) · [Vulkan source](../../game/native/vkngx/main.cpp)

[NVIDIA SDK setup and credits](../../game/README.md#nvidia-sdk-examples)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Anti-aliasing comparisons](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html) · [TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [FSR upscaling](https://gpuopen.com/amd-fsr-upscaling/) · [FSR frame generation](https://gpuopen.com/amd-fsr-framegeneration/) · [XeSS](https://github.com/intel/xess) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Draw fewer pixels and keep the picture sharp →](upscaling.md)
