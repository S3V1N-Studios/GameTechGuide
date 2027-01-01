[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Choose how to light and draw each frame

**Try this.** Compare a few large objects with a crowd of small ones. Add more lamps. Count drawing requests and compare how long each approach takes.

## On this page

[Forward rendering](#item-250) · [Deferred shading and G-buffer](#item-251) · [Forward+](#item-252) · [Visibility buffer](#item-253) · [GPU-Driven Rendering](#item-142) · [Indirect Draw](#item-143) · [Draw Call Batching](#item-228) · [Bindless Rendering](#item-235) · [Render Graph](#item-236)

<a name="item-250"></a>

## Forward rendering

**In short** — Lights each object as it’s drawn. A straightforward choice for scenes with few lights.

![Forward rendering. Without — Lighting as a later step. With — Light while drawing each object.](../../comparisons/250.png)

<!-- capture 250 -->
*Illustration* · [Contribute footage for 250](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-251"></a>

## Deferred shading and G-buffer

**In short** — Stores surface facts like color and tilt first, then lights the visible surfaces in a separate step.

![Deferred shading and G-buffer. Without — Light one object at a time. With — Light stored surfaces together.](../../comparisons/251.png)

<!-- capture 251 -->
*Illustration* · [Contribute footage for 251](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-252"></a>

## Forward+

**In short** — Builds short lists of nearby lights before drawing objects, making forward rendering practical with more lights.

![Forward+ screenshot. Without on the left, with on the right.](../../comparisons/252.png)

<!-- capture 252 -->
**Game capture** · [Replay 252](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

The right side shows the engine’s clustered light debug view.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-253"></a>

## Visibility buffer

**In short** — Stores which triangle won each pixel and looks up surface details later, saving space compared with storing many properties.

![Visibility buffer. Without — Store many details per pixel. With — Start with a triangle number.](../../comparisons/253.png)

<!-- capture 253 -->
*Illustration* · [Contribute footage for 253](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-142"></a>

## GPU-Driven Rendering

**In short** — Lets the graphics chip choose what to draw, leaving less work for the main processor.

![GPU-Driven Rendering. Without — CPU lists everything to draw. With — Graphics chip chooses the list.](../../comparisons/142.png)

<!-- capture 142 -->
*Illustration* · [Contribute footage for 142](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#gpu-driven-rendering) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-143"></a>

## Indirect Draw

**In short** — Reads drawing instructions from a memory buffer, so the graphics chip can prepare work for itself.

![Indirect Draw. Without — Wait for the main processor. With — Read commands from memory.](../../comparisons/143.png)

<!-- capture 143 -->
*Illustration* · [Contribute footage for 143](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#indirect-draw) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-228"></a>

## Draw Call Batching

**In short** — Groups objects into fewer drawing requests, cutting time spent telling the graphics chip what to do.

![Draw Call Batching. Without — Many separate requests. With — One combined request.](../../comparisons/228.png)

<!-- capture 228 -->
*Illustration* · [Play example 228](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#draw-call-batching) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-235"></a>

## Bindless Rendering

**In short** — Lets the graphics chip pick from a large list of textures without asking the main processor to switch each one.

![Bindless Rendering. Without — Switch images one by one. With — Pick images from one list.](../../comparisons/235.png)

<!-- capture 235 -->
*Illustration* · [Contribute footage for 235](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bindless-rendering) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-236"></a>

## Render Graph

**In short** — Maps which drawing jobs need results from other jobs so the engine can order work and reuse memory.

![Render Graph. Without — Jobs can stall each other. With — Order jobs by what they need.](../../comparisons/236.png)

<!-- capture 236 -->
*Illustration* · [Contribute footage for 236](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#render-graph) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html)

---

[← Understand how the picture gets drawn](drawing.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Make better use of graphics hardware →](hardware.md)
