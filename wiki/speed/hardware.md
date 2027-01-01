[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make better use of graphics hardware

**Try this.** Visit a new area twice. A pause only on the first trip can point to shader preparation. Check target devices before choosing hardware-dependent features.

## On this page

**Try first** · [A new effect stalls the first visit](#item-230) — Shader Caching

**If the problem persists** · [Prepare pipeline combinations early](#item-231) — PSO Precaching

**Go deeper** · [Run other work on the graphics chip](#item-241) — Compute shader

[Compute shader](#item-241) · [Async Compute](#item-229) · [Shader Caching](#item-230) · [PSO Precaching](#item-231) · [Variable Rate Shading](#item-232) · [Foveated rendering](#item-299) · [Stereo rendering and multiview](#item-300)

<a name="item-241"></a>

## Compute shader

**In short** — A program that runs calculations on the graphics chip. It can update many dust particles at once.

[![Compute shader. A, left — A script advances each dust mote through 120 steps. B, right — One compute dispatch assigns a GPU invocation to each mote.](../../comparisons/previews/241.png)](../../comparisons/241.gif)

<!-- capture 241 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/241.gif)

| A · CPU particle loop | B · GPU compute dispatch |
| --- | --- |
| A script advances each dust mote through 120 steps. | One compute dispatch assigns a GPU invocation to each mote. |

Compare the matching dust trails and the total time for all 512 paths. The GPU timer includes submission and waiting but excludes setup and readback, and this example uses a single CPU thread.

`./capture --play 241` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-229"></a>

## Async Compute

**In short** — Runs calculations alongside drawing when the graphics chip has room and neither job needs the other’s results.

![Async Compute. A, left — Dust waits for the hills before it starts. B, right — Dust and hills can run independently before the combine pass.](../../comparisons/229.png)

<!-- capture 229 -->
**Measured in this scene**

| A · One queue in sequence | B · Separate Vulkan queues |
| --- | --- |
| Dust waits for the hills before it starts. | Dust and hills can run independently before the combine pass. |

Look for horizontal overlap between the gold and mint bars and compare the total GPU time. Each panel shows the run with the median total of 31 trials on the same scale. Overlapping queue intervals do not guarantee a speedup.

`./capture --play 229` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkqueue.gd) · [Vulkan source](../../game/native/vkqueue/main.cpp)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#async-compute) · [↑ All options](#on-this-page)

<a name="item-230"></a>

## Shader Caching

**In short** — Saves prepared graphics programs so the game can reuse them without rebuilding them every time.

![Shader Caching. A, left — A cache miss triggers compilation of the sky shader. B, right — A second lookup finds the same compiled shader in memory.](../../comparisons/230.png)

<!-- capture 230 -->
**Measured in this scene**

| A · First shader lookup | B · Repeat shader lookup |
| --- | --- |
| A cache miss triggers compilation of the sky shader. | A second lookup finds the same compiled shader in memory. |

Read the lookup time under each copy of the sunset. The timer covers an in-memory lookup and any required compilation to SPIR-V, while driver and pipeline warming are outside it.

`./capture --play 230` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#shader-caching) · [↑ All options](#on-this-page)

<a name="item-231"></a>

## PSO Precaching

**In short** — Prepares combinations of graphics programs and drawing settings, called pipeline state objects, to reduce first-use hiccups.

![PSO Precaching. A, left — Creating the pipeline adds work to the first sunset frame. B, right — The pipeline is already in the cache when the sunset first appears.](../../comparisons/231.png)

<!-- capture 231 -->
**Measured in this scene**

| A · Create pipeline on first use | B · Prepare during loading |
| --- | --- |
| Creating the pipeline adds work to the first sunset frame. | The pipeline is already in the cache when the sunset first appears. |

Track the gold section between the two bars and compare first-use times. Both runs use the same compiled shader. Host timings include GPU waits during first use and can vary with driver caching.

`./capture --play 231` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pso-precaching) · [↑ All options](#on-this-page)

<a name="item-232"></a>

## Variable Rate Shading

**In short** — Shares a shading calculation across several pixels where the eye is less likely to notice.

![Variable Rate Shading. A, left — The GPU shades each pixel of the harbor separately. B, right — The center stays sharp while each four by four block at the sides shares one color.](../../comparisons/232.png)

<!-- capture 232 -->
**Gameplay**

| A · One color per pixel | B · Coarser shading at the sides |
| --- | --- |
| The GPU shades each pixel of the harbor separately. | The center stays sharp while each four by four block at the sides shares one color. |

Compare the enlarged plank grain with the gold areas of the rate map and the fragment shader count. Vulkan measures how many times the fragment shader runs for the harbor draw. This count alone cannot tell you the frame rate.

`./capture --play 232` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkrate.gd) · [Vulkan source](../../game/native/vkrate/main.cpp)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#variable-rate-shading) · [↑ All options](#on-this-page)

<a name="item-299"></a>

## Foveated rendering

**In short** — Spends more drawing effort near the center of vision and less around the edges, especially in a headset.

[![Foveated rendering. A, left — All planks and ripples keep their detail. B, right — The GPU shades more finely around the moving white marker.](../../comparisons/previews/299.png)](../../comparisons/299.gif)

<!-- capture 299 -->
**Gameplay** · [Watch the GIF](../../comparisons/299.gif)

| A · Full detail across the view | B · Detail follows the focus point |
| --- | --- |
| All planks and ripples keep their detail. | The GPU shades more finely around the moving white marker. |

Watch the planks in the magnified corner regain their grain as the white circle reaches them. A scripted focus point moves the fine shading region on the GPU. The demo uses no eye tracker.

`./capture --play 299` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/vkrate.gd) · [Vulkan source](../../game/native/vkrate/main.cpp)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-300"></a>

## Stereo rendering and multiview

**In short** — Draw slightly different views for each eye. Multiview lets them share some drawing work.

![Stereo rendering and multiview. A, left — Rendering the two viewpoints takes two GPU draws. B, right — One GPU draw fills both layers of a stereo image.](../../comparisons/300.png)

<!-- capture 300 -->
**Measured in this scene**

| A · Draw each eye separately | B · One multiview draw |
| --- | --- |
| Rendering the two viewpoints takes two GPU draws. | One GPU draw fills both layers of a stereo image. |

Compare the drone against the crates in each eye, then check how many draws produced the pair. The same projected objects feed both eyes. The counter measures scene draws and excludes the interface and readback.

`./capture --play 300` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Choose how to light and draw each frame](rendering.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md)
