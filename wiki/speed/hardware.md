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

[![Async Compute. A, left — Dust waits eight ticks for the hills to finish. B, right — Dust runs alongside the hills and both feed the final pass.](../../comparisons/previews/229.png)](../../comparisons/229.gif)

<!-- capture 229 -->
**Teaching model** · [Watch the GIF](../../comparisons/229.gif)

| A · Compute waits | B · Independent jobs overlap |
| --- | --- |
| Dust waits eight ticks for the hills to finish. | Dust runs alongside the hills and both feed the final pass. |

Watch when the green combine step can start on the shared time scale. This queue model assumes spare compute capacity and counts ticks through the final dependency.

`./capture --play 229` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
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

![PSO Precaching. A, left — Creating the pipeline adds work to the first sunset frame. B, right — The same creation cost moves to loading.](../../comparisons/231.png)

<!-- capture 231 -->
**Teaching model**

| A · Create pipeline on first use | B · Prepare during loading |
| --- | --- |
| Creating the pipeline adds work to the first sunset frame. | The same creation cost moves to loading. |

Track the gold section between the two bars and compare first-use times. This scheduling model uses one measured compute pipeline and its three passes with the same compiled shader in both panels.

`./capture --play 231` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pso-precaching) · [↑ All options](#on-this-page)

<a name="item-232"></a>

## Variable Rate Shading

**In short** — Shares a shading calculation across several pixels where the eye is less likely to notice.

![Variable Rate Shading. A, left — The pier uses a separate color calculation at every pixel. B, right — The gold regions reuse one color across each four-by-four block.](../../comparisons/232.png)

<!-- capture 232 -->
**Teaching model**

| A · One sample per pixel | B · Share samples at the edges |
| --- | --- |
| The pier uses a separate color calculation at every pixel. | The gold regions reuse one color across each four-by-four block. |

Compare the plank grain in the enlarged crop with the colored mask below the pier. A software shader samples a 192 by 84 scene to demonstrate a rate mask without hardware variable rate shading.

`./capture --play 232` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#variable-rate-shading) · [↑ All options](#on-this-page)

<a name="item-299"></a>

## Foveated rendering

**In short** — Spends more drawing effort near the center of vision and less around the edges, especially in a headset.

[![Foveated rendering. A, left — All planks and ripples keep their detail. B, right — The high-detail region moves with the white marker.](../../comparisons/previews/299.png)](../../comparisons/299.gif)

<!-- capture 299 -->
**Teaching model** · [Watch the GIF](../../comparisons/299.gif)

| A · Fine shading across the view | B · Fine shading follows gaze |
| --- | --- |
| All planks and ripples keep their detail. | The high-detail region moves with the white marker. |

Watch the water and boards regain texture as the circle passes over them. This software model moves a simulated gaze point with the replay or arrow keys and uses no eye tracker.

`./capture --play 299` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-300"></a>

## Stereo rendering and multiview

**In short** — Draw slightly different views for each eye. Multiview lets them share some drawing work.

![Stereo rendering and multiview. A, left — The object loop runs once for each eye. B, right — One loop projects every object to both eyes.](../../comparisons/300.png)

<!-- capture 300 -->
**Teaching model**

| A · Two scene passes | B · One shared scene pass |
| --- | --- |
| The object loop runs once for each eye. | One loop projects every object to both eyes. |

Check the drone against the crates in each eye and compare the object visit counts. These counts come from a CPU stereo projection model and describe scene traversal without hardware multiview.

`./capture --play 300` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/budget.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Choose how to light and draw each frame](rendering.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md)
