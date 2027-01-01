[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Clean up speckles in traced light

**Try this.** Check a dim reflection while standing still and during a quick turn. Removing grain can leave trails if the game reuses outdated pixels.

## On this page

**Try first** · [Speckles cover the image](#item-89) — Denoising

**If the problem persists** · [Too few rays hit the light](#item-92) — Importance Sampling

**Go deeper** · [Reuse information across frames](#item-90) — SVGF / Temporal Denoiser

[Denoising](#item-89) · [SVGF / Temporal Denoiser](#item-90) · [NRD-style Denoising](#item-91) · [Ray Reconstruction (DLSS RR)](#item-292) · [Importance Sampling](#item-92) · [Blue Noise Sampling](#item-93)

<a name="item-89"></a>

## Denoising

**In short** — Cleans up the grain left when there’s only time to trace a few rays.

![Denoising. A, left — Single rays leave black speckles near the ball. B, right — The speckles soften while the ball keeps its sharp edge.](../../comparisons/089.png)

<!-- capture 089 -->
**Gameplay**

| A · Raw one-ray samples | B · Filter nearby floor samples |
| --- | --- |
| Single rays leave black speckles near the ball. | The speckles soften while the ball keeps its sharp edge. |

Compare the speckled floor close to the point of contact. A five-by-five Gaussian filter skips the ball but also softens fine shading on the floor.

`./capture --play 89` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#denoising) · [↑ All options](#on-this-page)

<a name="item-90"></a>

## SVGF / Temporal Denoiser

**In short** — Uses past frames and nearby pixels to smooth grainy areas while keeping clear edges sharp.

[![SVGF / Temporal Denoiser. A, left — Grain changes over the moving sphere and background. B, right — Earlier light samples steady the grain while newly uncovered stripes stay distinct.](../../comparisons/previews/090.png)](../../comparisons/090.gif)

<!-- capture 090 -->
**Gameplay** · [Watch the GIF](../../comparisons/090.gif)

| A · Noisy single sample | B · Variance-guided history |
| --- | --- |
| Grain changes over the moving sphere and background. | Earlier light samples steady the grain while newly uncovered stripes stay distinct. |

Watch the left edge of the sphere and check the stripes when it stops. Old samples get up to 11/12 of the weight. A single smoothing pass uses the variation in brightness to decide which neighbors can share light.

`./capture --play 90` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#svgf-temporal-denoiser) · [↑ All options](#on-this-page)

<a name="item-91"></a>

## NRD-style Denoising

**In short** — Filters like NVIDIA Real-Time Denoisers combine similar samples to reduce grain in shadows and reflections while keeping edges sharp.

[![NRD-style Denoising. A, left — Speckles break up the reflected letters. B, right — Nearby samples with similar guide colors smooth the reflection.](../../comparisons/previews/091.png)](../../comparisons/091.gif)

<!-- capture 091 -->
**Teaching model** · [Watch the GIF](../../comparisons/091.gif)

| A · Noisy reflection | B · Guided spatial filter |
| --- | --- |
| Speckles break up the reflected letters. | Nearby samples with similar guide colors smooth the reflection. |

Compare the reflected PIER 7 lettering below the sign. This cross-bilateral teaching filter uses a clean color guide and does not run NVIDIA NRD.

[What is missing from this test?](../../IMPLEMENTATIONS.md#model-91)

`./capture --play 91` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#nrd-style-denoising) · [↑ All options](#on-this-page)

<a name="item-292"></a>

## Ray Reconstruction (DLSS RR)

**In short** — Uses AI to turn sparse ray samples into steadier reflections and lighting, replacing several separate cleanup filters.

[![Ray Reconstruction (DLSS RR). A, left — A box filter softens the lettering along with the grain. B, right — A clean guide helps separate letter strokes from the dark reflection.](../../comparisons/previews/292.png)](../../comparisons/292.gif)

<!-- capture 292 -->
**Teaching model** · [Watch the GIF](../../comparisons/292.gif)

| A · Conventional box filter | B · Guided reconstruction model |
| --- | --- |
| A box filter softens the lettering along with the grain. | A clean guide helps separate letter strokes from the dark reflection. |

Compare the gaps in the reflected P and R at the same sample count. This teaching model uses a hand-coded guided filter and does not run DLSS Ray Reconstruction.

[What is missing from this test?](../../IMPLEMENTATIONS.md#model-292)

`./capture --play 292` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-92"></a>

## Importance Sampling

**In short** — Aims more rays where they are likely to find light, such as a small bright window in a dark room.

[![Importance Sampling. A, left — One of 24 rays from the dot reaches the window and the floor strip looks patchy. B, right — At the same dot, 19 rays reach the window and the floor strip looks smoother.](../../comparisons/previews/092.png)](../../comparisons/092.gif)

<!-- capture 092 -->
**Gameplay** · [Watch the GIF](../../comparisons/092.gif)

| A · Sample all angles | B · Aim more rays at the window |
| --- | --- |
| One of 24 rays from the dot reaches the window and the floor strip looks patchy. | At the same dot, 19 rays reach the window and the floor strip looks smoother. |

Compare the strip under the rays and the floor error once all 24 rays appear. The CPU corrects for uneven sampling in this 2D room and reports total absolute error as a percentage of exact floor light.

`./capture --play 92` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#importance-sampling) · [↑ All options](#on-this-page)

<a name="item-93"></a>

## Blue Noise Sampling

**In short** — Spreads sample points out so the remaining noise looks like fine grain with few distracting clumps.

![Blue Noise Sampling. A, left — Random samples leave visible clusters and gaps. B, right — Spreading the same number of points gives a finer pattern.](../../comparisons/093.png)

<!-- capture 093 -->
**Gameplay**

| A · Random positions | B · Spaced positions |
| --- | --- |
| Random samples leave visible clusters and gaps. | Spreading the same number of points gives a finer pattern. |

Compare the 124 dots and then the middle of each shaded ramp. A software sampler ranks a repeating 32 by 32 tile by choosing the best spaced point from a random set.

`./capture --play 93` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/occlusion.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#blue-noise-sampling) · [↑ All options](#on-this-page)

## Further reading

[Ray queries](https://docs.vulkan.org/tutorial/latest/Building_a_Simple_Engine/Advanced_Topics/Ray_Query_Rendering.html) · [BLAS and TLAS](https://docs.vulkan.org/tutorial/latest/courses/18_Ray_tracing/02_Acceleration_structures.html) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← See what tracing rays can add](rays.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md)
