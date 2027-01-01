[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Clean up speckles in traced light

**Try this.** Check a dim reflection while standing still and during a quick turn. Removing grain can leave trails if the game reuses outdated pixels.

## On this page

[Denoising](#item-89) · [SVGF / Temporal Denoiser](#item-90) · [NRD-style Denoising](#item-91) · [Ray Reconstruction (DLSS RR)](#item-292) · [Importance Sampling](#item-92) · [Blue Noise Sampling](#item-93)

The examples show the goal each option shares. Engines and devices can produce different results. Compare one option at a time in the same scene.

<a name="item-89"></a>

## Denoising

**In short** — Cleans up the grain left when there’s only time to trace a few rays.

![Denoising screenshot. Without on the left, with on the right.](../../comparisons/089.png)

<!-- capture 089 -->
**Game capture** · [Replay 89](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Compare noisy single-ray occlusion with a Gaussian filter over neighboring random samples.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#denoising) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-90"></a>

## SVGF / Temporal Denoiser

**In short** — Uses past frames and nearby pixels to smooth grainy areas while keeping clear edges sharp.

![SVGF / Temporal Denoiser. Without — Grain changes every frame. With — Blend reliable earlier samples.](../../comparisons/090.png)

<!-- capture 090 -->
*Illustration* · [Contribute footage for 90](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#svgf-temporal-denoiser) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-91"></a>

## NRD-style Denoising

**In short** — Uses NVIDIA Real-Time Denoisers or similar filters to clean up effects like noisy shadows and reflections.

![NRD-style Denoising. Without — Scattered noisy points. With — Cleaned lighting signal.](../../comparisons/091.png)

<!-- capture 091 -->
*Illustration* · [Contribute footage for 91](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#nrd-style-denoising) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-292"></a>

## Ray Reconstruction (DLSS RR)

**In short** — Uses AI to turn sparse ray samples into steadier reflections and lighting, replacing several separate cleanup filters.

![Ray Reconstruction (DLSS RR). Without — Grainy ray samples. With — Reconstructed light and detail.](../../comparisons/292.png)

<!-- capture 292 -->
*Illustration* · [Contribute footage for 292](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-92"></a>

## Importance Sampling

**In short** — Spends more guesses on things likely to matter, like a small, bright window in a dark room.

![Importance Sampling screenshot. Without on the left, with on the right.](../../comparisons/092.png)

<!-- capture 092 -->
**Game capture** · [Replay 92](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

Inspect the spheres and floor. The analytic shader uses one indirect bounce for path sampling.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#importance-sampling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-93"></a>

## Blue Noise Sampling

**In short** — Spaces guesses so leftover noise looks like fine grain instead of distracting clumps.

![Blue Noise Sampling. Without — Random points form clumps. With — More even spacing.](../../comparisons/093.png)

<!-- capture 093 -->
*Illustration* · [Contribute footage for 93](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#blue-noise-sampling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Ray queries](https://docs.vulkan.org/tutorial/latest/Building_a_Simple_Engine/Advanced_Topics/Ray_Query_Rendering.html) · [BLAS and TLAS](https://docs.vulkan.org/tutorial/latest/courses/18_Ray_tracing/02_Acceleration_structures.html) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← See what tracing rays can add](rays.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md)
