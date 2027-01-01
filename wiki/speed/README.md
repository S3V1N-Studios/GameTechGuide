[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Performance and loading

The game stutters, controls lag or large areas take too long to load. Pick the closest match below.

| I want to… | Examples | Options |
| --- | --- | --- |
| [Find the cause of stutter](measure.md) | Frame Budget, Frame pacing, Frame-time graph and 99th percentile | 7 |
| [Smooth motion without adding control lag](display.md) | Frame rate cap / FPS limiter, Vertical synchronization (VSync), Variable refresh rate (VRR, FreeSync, G-SYNC) | 8 |
| [Draw large crowds and forests cheaply](distance.md) | Level of Detail (LOD), HLOD (Hierarchical LOD), Virtual Geometry (Nanite-style) | 10 |
| [Skip work the player cannot see](visibility.md) | Frustum Culling, Occlusion Culling, Hi-Z Occlusion | 9 |
| [Enter a large world without a pause](loading.md) | Streaming, World Partition / Streaming, Open World Streaming | 9 |
| [Fit art into memory](storage.md) | Virtual Texturing, Runtime Virtual Texturing, Texture Streaming | 9 |
| [Update more objects each frame](organizing.md) | Object pooling, Job system / task graph, Data-oriented design | 5 |
| [Understand how the picture gets drawn](drawing.md) | Mesh, vertices and indices, Vertex shader, Rasterization | 10 |
| [Choose how to light and draw each frame](rendering.md) | Forward rendering, Deferred shading and G-buffer, Forward+ | 9 |
| [Make better use of graphics hardware](hardware.md) | Compute shader, Async Compute, Shader Caching | 7 |

## One change to look for

[Frame Budget](../../wiki/speed/measure.md#item-226) — The time available for each picture. At 60 frames per second, you get about 16.7 milliseconds.

![Frame Budget. Without — Slow frames cross the target. With — Frames fit the time available.](../../comparisons/226.png)

<!-- capture 226 -->
*Illustration* · [Contribute footage for 226](../../game/README.md#import-matched-footage)
<!-- /capture -->

## All options

**[Find the cause of stutter](measure.md)**

[Frame Budget](measure.md#item-226) · [Frame pacing](measure.md#item-315) · [Frame-time graph and 99th percentile](measure.md#item-316) · [GPU Profiling](measure.md#item-227) · [CPU profiling](measure.md#item-323) · [Frame debugger (RenderDoc)](measure.md#item-324) · [Graphics quality presets and scalability](measure.md#item-326)

**[Smooth motion without adding control lag](display.md)**

[Frame rate cap / FPS limiter](display.md#item-317) · [Vertical synchronization (VSync)](display.md#item-318) · [Variable refresh rate (VRR, FreeSync, G-SYNC)](display.md#item-319) · [Double and triple buffering](display.md#item-320) · [Input latency / input-to-photon latency](display.md#item-321) · [Low-latency scheduling (Reflex, Anti-Lag 2, XeLL)](display.md#item-322) · [Frame Generation](display.md#item-225) · [Multi Frame Generation (MFG)](display.md#item-293)

**[Draw large crowds and forests cheaply](distance.md)**

[Level of Detail (LOD)](distance.md#item-138) · [HLOD (Hierarchical LOD)](distance.md#item-139) · [Virtual Geometry (Nanite-style)](distance.md#item-140) · [Meshlets / Cluster Culling](distance.md#item-141) · [Instancing](distance.md#item-144) · [Hierarchical Instanced Meshes](distance.md#item-145) · [Impostors](distance.md#item-146) · [Octahedral Impostors](distance.md#item-147) · [Billboards](distance.md#item-148) · [Dithered LOD Transition](distance.md#item-206)

**[Skip work the player cannot see](visibility.md)**

[Frustum Culling](visibility.md#item-156) · [Occlusion Culling](visibility.md#item-157) · [Hi-Z Occlusion](visibility.md#item-158) · [Distance Culling](visibility.md#item-159) · [Back-face culling](visibility.md#item-246) · [Depth prepass / Z-prepass](visibility.md#item-247) · [Early Z](visibility.md#item-248) · [Overdraw Reduction](visibility.md#item-233) · [Portal and room culling](visibility.md#item-341)

**[Enter a large world without a pause](loading.md)**

[Streaming](loading.md#item-160) · [World Partition / Streaming](loading.md#item-544) · [Open World Streaming](loading.md#item-545) · [Asynchronous loading](loading.md#item-327) · [Prefetching](loading.md#item-328) · [DirectStorage and GPU decompression](loading.md#item-329) · [Floating origin / origin rebasing](loading.md#item-340) · [Simulation LOD / update throttling](loading.md#item-342) · [Memory Streaming](loading.md#item-234)

**[Fit art into memory](storage.md)**

[Virtual Texturing](storage.md#item-161) · [Runtime Virtual Texturing](storage.md#item-162) · [Texture Streaming](storage.md#item-164) · [Texture compression (BCn, ASTC, ETC2)](storage.md#item-263) · [Asset cooking](storage.md#item-330) · [glTF / GLB](storage.md#item-331) · [KTX2 and Basis Universal](storage.md#item-332) · [Mesh compression and quantization](storage.md#item-333) · [Vertex cache optimization](storage.md#item-334)

**[Update more objects each frame](organizing.md)**

[Object pooling](organizing.md#item-335) · [Job system / task graph](organizing.md#item-336) · [Data-oriented design](organizing.md#item-337) · [Entity component system (ECS)](organizing.md#item-338) · [Spatial partitioning (grid, quadtree, octree)](organizing.md#item-339)

**[Understand how the picture gets drawn](drawing.md)**

[Mesh, vertices and indices](drawing.md#item-238) · [Vertex shader](drawing.md#item-239) · [Rasterization](drawing.md#item-237) · [Fragment shader / pixel shader](drawing.md#item-240) · [Depth buffer / Z-buffer](drawing.md#item-243) · [Reversed Z](drawing.md#item-244) · [Stencil buffer](drawing.md#item-245) · [Render to texture / framebuffer object (FBO)](drawing.md#item-249) · [Signed distance field (SDF)](drawing.md#item-276) · [Sphere tracing / distance-field ray marching](drawing.md#item-277)

**[Choose how to light and draw each frame](rendering.md)**

[Forward rendering](rendering.md#item-250) · [Deferred shading and G-buffer](rendering.md#item-251) · [Forward+](rendering.md#item-252) · [Visibility buffer](rendering.md#item-253) · [GPU-Driven Rendering](rendering.md#item-142) · [Indirect Draw](rendering.md#item-143) · [Draw Call Batching](rendering.md#item-228) · [Bindless Rendering](rendering.md#item-235) · [Render Graph](rendering.md#item-236)

**[Make better use of graphics hardware](hardware.md)**

[Compute shader](hardware.md#item-241) · [Async Compute](hardware.md#item-229) · [Shader Caching](hardware.md#item-230) · [PSO Precaching](hardware.md#item-231) · [Variable Rate Shading](hardware.md#item-232) · [Foveated rendering](hardware.md#item-299) · [Stereo rendering and multiview](hardware.md#item-300)

[Home](../../README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)
