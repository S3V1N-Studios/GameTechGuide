[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Clean up speckles in traced light

**Try this.** Check a dim reflection while standing still and during a quick turn. Removing grain can leave trails if the game reuses outdated pixels.

## On this page

**Try first** · [Speckles cover the image](#item-89) — Denoising

**If the problem persists** · [Too few rays hit the light](#item-92) — Importance Sampling

**Go deeper** · [Reuse information across frames](#item-90) — SVGF / Temporal Denoiser

[Denoising](#item-89) · [SVGF / Temporal Denoiser](#item-90) · [NRD (NVIDIA Real-Time Denoisers)](#item-91) · [Ray Reconstruction (DLSS RR)](#item-292) · [Importance Sampling](#item-92) · [Blue Noise Sampling](#item-93)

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

## NRD (NVIDIA Real-Time Denoisers)

**In short** — NVIDIA’s denoisers combine noisy samples from nearby pixels and earlier frames. They use the shape and motion of surfaces to keep separate objects from blurring together.

[![NRD (NVIDIA Real-Time Denoisers). A, left — Bright specks flicker across the reflected letters. B, right — The letters stay visible through a soft, steadier reflection.](../../comparisons/previews/091.png)](../../comparisons/091.gif)

<!-- capture 091 -->
**Gameplay** · [Watch the GIF](../../comparisons/091.gif)

| A · Raw reflection | B · NVIDIA NRD · RELAX |
| --- | --- |
| Bright specks flicker across the reflected letters. | The letters stay visible through a soft, steadier reflection. |

Look below the sign as the camera slides past. Follow the cyan letters and the amber 7 across the wet floor. Both sides start with the same single ray per floor pixel. RELAX uses nearby pixels, earlier frames and surface information to reduce the grain.

`./capture --play 91` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vknrd.gd) · [Vulkan source](../../game/native/vknrd/main.cpp)

[NVIDIA SDK setup and credits](../../game/README.md#nvidia-sdk-examples)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#nrd-style-denoising) · [↑ All options](#on-this-page)

<a name="item-292"></a>

## Ray Reconstruction (DLSS RR)

**In short** — NVIDIA’s Ray Reconstruction uses AI to turn scattered ray samples into steadier reflections and lighting.

[![Ray Reconstruction (DLSS RR). A, left — Bright dots dance across the reflected sign. B, right — The reflection settles into recognizable, slightly blurred letters.](../../comparisons/previews/292.png)](../../comparisons/292.gif)

<!-- capture 292 -->
**Gameplay** · [Watch the GIF](../../comparisons/292.gif)

| A · Raw reflection | B · NVIDIA DLSS Ray Reconstruction |
| --- | --- |
| Bright dots dance across the reflected sign. | The reflection settles into recognizable, slightly blurred letters. |

Compare the gold letters and turquoise 7 in the water with the sign above them. Both views use the same noisy input with one reflection ray per water pixel. Ray Reconstruction uses surface details, ray distances and earlier frames at the original resolution.

`./capture --play 292` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkngx.gd) · [Vulkan source](../../game/native/vkngx/main.cpp)

[NVIDIA SDK setup and credits](../../game/README.md#nvidia-sdk-examples)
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
