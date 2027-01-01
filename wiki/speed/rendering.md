[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Choose how to light and draw each frame

**Try this.** Compare a few large objects with a crowd of small ones. Add more lamps. Count drawing requests and compare how long each approach takes.

## On this page

**Try first** · [Too many drawing requests](#item-228) — Draw Call Batching

**If the problem persists** · [Trace the work for one surface](#item-250) — Forward rendering

**Go deeper** · [Sort lights for a busy scene](#item-252) — Forward+

[Forward rendering](#item-250) · [Deferred shading and G-buffer](#item-251) · [Forward+](#item-252) · [Visibility buffer](#item-253) · [GPU-Driven Rendering](#item-142) · [Indirect Draw](#item-143) · [Draw Call Batching](#item-228) · [Bindless Rendering](#item-235) · [Render Graph](#item-236)

<a name="item-250"></a>

## Forward rendering

**In short** — Lights each object as it’s drawn. A straightforward choice for scenes with few lights.

[![Forward rendering. A, left — The renderer saves each orb’s surface data and lights the visible pixels at the end. B, right — Each orb receives its highlight as soon as it appears.](../../comparisons/previews/250.png)](../../comparisons/250.gif)

<!-- capture 250 -->
**Teaching model** · [Watch the GIF](../../comparisons/250.gif)

| A · Deferred rendering | B · Forward rendering |
| --- | --- |
| The renderer saves each orb’s surface data and lights the visible pixels at the end. | Each orb receives its highlight as soon as it appears. |

Watch the middle orb during the second draw and compare the final frames. This software renderer pauses between draws to show work normally completed inside one frame.

`./capture --play 250` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-251"></a>

## Deferred shading and G-buffer

**In short** — Stores the color, surface direction and depth of visible points in images called the G-buffer. A later step uses those images to calculate lighting.

![Deferred shading and G-buffer. A, left — Each preview adds another lit object to the scene. B, right — The renderer reads base color, surface direction and depth together to light the scene.](../../comparisons/251.png)

<!-- capture 251 -->
**Teaching model**

| A · Forward lighting | B · Deferred shading and G-buffer |
| --- | --- |
| Each preview adds another lit object to the scene. | The renderer reads base color, surface direction and depth together to light the scene. |

Compare the three small images under the matching final views. The miniature renderer maps surface directions to colors and shows nearer depths as brighter gray.

`./capture --play 251` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-252"></a>

## Forward+

**In short** — Builds a list of lights that could reach each part of the screen. When drawing an object, the game checks just the relevant lights.

![Forward+. A, left — The center tile tests every lamp. B, right — A short list preserves the same light at the center.](../../comparisons/252.png)

<!-- capture 252 -->
**Teaching model**

| A · All 15 lamps checked | B · 4 nearby lamps checked |
| --- | --- |
| The center tile tests every lamp. | A short list preserves the same light at the center. |

Count the lamps marked with gold squares, then compare the brightness of the center tile. This model filters light spheres against one tile to illustrate Forward+ candidate lists.

`./capture --play 252` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-253"></a>

## Visibility buffer

**In short** — Stores which triangle won each pixel and looks up surface details later, saving space compared with storing many properties.

![Visibility buffer. A, left — The selected pixel stores two four-byte values for color and surface direction. B, right — The pixel stores a two-byte number that points back to the highlighted face.](../../comparisons/253.png)

<!-- capture 253 -->
**Teaching model**

| A · Store color and normal | B · Store a triangle ID |
| --- | --- |
| The selected pixel stores two four-byte values for color and surface direction. | The pixel stores a two-byte number that points back to the highlighted face. |

Trace the white dot to its stored data and compare the bytes per pixel. These counts cover only the surface records for this flat-shaded gem and exclude geometry and final color output.

`./capture --play 253` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-142"></a>

## GPU-Driven Rendering

**In short** — Lets the graphics chip choose what to draw, leaving less work for the main processor.

[![GPU-Driven Rendering. A, left — The CPU picks couriers whose centers fall inside the white frame. B, right — The CPU moves the same crowd and a compute shader picks the visible couriers.](../../comparisons/previews/142.png)](../../comparisons/142.gif)

<!-- capture 142 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/142.gif)

| A · CPU builds the visible list | B · GPU builds the visible list |
| --- | --- |
| The CPU picks couriers whose centers fall inside the white frame. | The CPU moves the same crowd and a compute shader picks the visible couriers. |

Watch the list change at the frame edges and find Build list on the CPU or GPU row. The inspector reads the GPU list back to display it and the lanes show operation order without timing.

`./capture --play 142` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#gpu-driven-rendering) · [↑ All options](#on-this-page)

<a name="item-143"></a>

## Indirect Draw

**In short** — Lets the graphics chip read drawing instructions from memory, including how many birds to draw in a flock. The chip can also prepare those instructions itself.

[![Indirect Draw. A, left — The CPU supplies the number of birds directly. B, right — The draw loop reads the number of birds from a four-field buffer.](../../comparisons/previews/143.png)](../../comparisons/143.gif)

<!-- capture 143 -->
**Teaching model** · [Watch the GIF](../../comparisons/143.gif)

| A · Direct draw count | B · Count from an argument buffer |
| --- | --- |
| The CPU supplies the number of birds directly. | The draw loop reads the number of birds from a four-field buffer. |

Watch the Birds field as the flock enters and leaves the frame. This model decodes a real argument buffer in script and issues no hardware indirect draws.

`./capture --play 143` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#indirect-draw) · [↑ All options](#on-this-page)

<a name="item-228"></a>

## Draw Call Batching

**In short** — Groups objects into fewer drawing requests so the main processor can spend less time sending instructions to the graphics chip.

![Draw Call Batching. A, left — Each plank has a separate mesh to draw. B, right — The fence uses one combined mesh with the same triangle count.](../../comparisons/228.png)

<!-- capture 228 -->
**Measured in this scene**

| A · Separate fence planks | B · One combined fence |
| --- | --- |
| Each plank has a separate mesh to draw. | The fence uses one combined mesh with the same triangle count. |

Check the top of the fence, then read the number of drawing requests below it. The counter covers the whole view. Combining the planks makes individual edits harder.

`./capture --play 228` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/work.gd)
<!-- /capture -->

**Related choices**

- [Instancing](../../wiki/speed/distance.md#item-144) — Draws many copies of one model together while letting each copy have its own position, size or color.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#draw-call-batching) · [↑ All options](#on-this-page)

<a name="item-235"></a>

## Bindless Rendering

**In short** — Lets the graphics chip pick from a large list of textures without asking the main processor to switch each one.

[![Bindless Rendering. A, left — Each change of coat adds a binding mark under the next draw. B, right — One binding supplies all four fabrics and the shader selects a layer for each coat.](../../comparisons/previews/235.png)](../../comparisons/235.gif)

<!-- capture 235 -->
**Teaching model** · [Watch the GIF](../../comparisons/235.gif)

| A · Bind each coat texture | B · Index one texture array |
| --- | --- |
| Each change of coat adds a binding mark under the next draw. | One binding supplies all four fabrics and the shader selects a layer for each coat. |

Follow the white outline across eight couriers and count the marks below the swatches. This model uses a texture array to teach bindless indexing and counts bindings in the example before engine batching.

`./capture --play 235` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bindless-rendering) · [↑ All options](#on-this-page)

<a name="item-236"></a>

## Render Graph

**In short** — Maps which drawing jobs need results from other jobs so the engine can order work and reuse memory.

![Render Graph. A, left — The hills wait for the sky and all three images keep separate storage. B, right — The hills can start alongside the sky and the clouds overwrite the sky image in place.](../../comparisons/236.png)

<!-- capture 236 -->
**Teaching model**

| A · Hills wait for the sky | B · Independent passes can overlap |
| --- | --- |
| The hills wait for the sky and all three images keep separate storage. | The hills can start alongside the sky and the clouds overwrite the sky image in place. |

Compare the Hills start point and the image number next to Clouds. The model schedules independent passes together and executes them in sequence on the CPU.

`./capture --play 236` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#render-graph) · [↑ All options](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer) · [Rendering speed](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) · [Shader stutters](https://docs.godotengine.org/en/latest/tutorials/performance/pipeline_compilations.html)

---

[← Understand how the picture gets drawn](drawing.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Make better use of graphics hardware →](hardware.md)
