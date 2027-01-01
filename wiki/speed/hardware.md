[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make better use of graphics hardware

**Try this.** Visit a new area twice. A pause only on the first trip can point to shader preparation. Check target devices before choosing hardware-dependent features.

## On this page

[Compute shader](#item-241) · [Async Compute](#item-229) · [Shader Caching](#item-230) · [PSO Precaching](#item-231) · [Variable Rate Shading](#item-232) · [Foveated rendering](#item-299) · [Stereo rendering and multiview](#item-300)

<a name="item-241"></a>

## Compute shader

**In short** — Gives the graphics chip jobs beyond drawing triangles, like moving thousands of particles in parallel.

![Compute shader. Without — Update items in turn. With — Work on many items together.](../../comparisons/241.png)

<!-- capture 241 -->
*Illustration* · [Contribute footage for 241](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-229"></a>

## Async Compute

**In short** — Runs calculations alongside drawing when the graphics chip has room and neither job needs the other’s results.

![Async Compute. Without — Jobs wait in line. With — Independent jobs overlap.](../../comparisons/229.png)

<!-- capture 229 -->
*Illustration* · [Contribute footage for 229](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#async-compute) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-230"></a>

## Shader Caching

**In short** — Saves prepared graphics programs so the game can reuse them without rebuilding them every time.

![Shader Caching. Without — Build shader again. With — Use the saved program.](../../comparisons/230.png)

<!-- capture 230 -->
*Illustration* · [Contribute footage for 230](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#shader-caching) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-231"></a>

## PSO Precaching

**In short** — Prepares combinations of graphics programs and drawing settings, called pipeline state objects, to reduce first-use hiccups.

![PSO Precaching. Without — First use pauses play. With — Prepare settings while loading.](../../comparisons/231.png)

<!-- capture 231 -->
*Illustration* · [Contribute footage for 231](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#pso-precaching) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-232"></a>

## Variable Rate Shading

**In short** — Shares a shading calculation across several pixels where the eye is less likely to notice.

![Variable Rate Shading. Without — Same effort across the view. With — Spend less work at the sides.](../../comparisons/232.png)

<!-- capture 232 -->
*Illustration* · [Contribute footage for 232](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#variable-rate-shading) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-299"></a>

## Foveated rendering

**In short** — Spends more drawing effort near the center of vision and less around the edges, especially in a headset.

![Foveated rendering. Without — Same effort across the view. With — Fine detail near the gaze point.](../../comparisons/299.png)

<!-- capture 299 -->
*Illustration* · [Contribute footage for 299](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-300"></a>

## Stereo rendering and multiview

**In short** — Draw slightly different views for each eye. Multiview lets them share some drawing work.

![Stereo rendering and multiview. Without — Draw each eye separately. With — Share work between both eyes.](../../comparisons/300.png)

<!-- capture 300 -->
*Illustration* · [Contribute footage for 300](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html) · [DLAA and ray reconstruction](https://developer.nvidia.com/rtx/dlss) · [NIS](https://developer.nvidia.com/rtx/image-scaling) · [MetalFX](https://developer.apple.com/documentation/metalfx/mtlfxtemporalscalerbase) · [Reactive masks](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/super-resolution-temporal/) · [CAS](https://gpuopen.com/manuals/fidelityfx_sdk/techniques/contrast-adaptive-sharpening/) · [HDR output](https://learn.microsoft.com/en-us/windows/win32/direct3darticles/high-dynamic-range) · [Multiview](https://docs.vulkan.org/tutorial/latest/OpenXR_Vulkan_Spatial_Computing/08_Slang_Spatial_Shaders/02_native_multiview.html)

---

[← Choose how to light and draw each frame](rendering.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md)
