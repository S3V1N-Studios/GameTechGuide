[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Understand how the picture gets drawn

**Try this.** Place a box behind a wall. Think through where the corners land, which surface is closer and which color reaches each dot on the screen.

## On this page

**Try first** · [A ball shows through a post](#item-243) — Depth buffer / Z-buffer

**If the problem persists** · [Understand which pixels a triangle covers](#item-237) — Rasterization

**Go deeper** · [Mask a shape with a stencil](#item-245) — Stencil buffer

[Mesh, vertices and indices](#item-238) · [Vertex shader](#item-239) · [Rasterization](#item-237) · [Fragment shader / pixel shader](#item-240) · [Depth buffer / Z-buffer](#item-243) · [Reversed Z](#item-244) · [Stencil buffer](#item-245) · [Render to texture / framebuffer object (FBO)](#item-249) · [Signed distance field (SDF)](#item-276) · [Sphere tracing / distance-field ray marching](#item-277)

<a name="item-238"></a>

## Mesh, vertices and indices

**In short** — A mesh is a shape. Vertices are its corners, and indices tell the game which corners form each triangle.

[![Mesh, vertices and indices. A, left — Four numbered corners move without any faces. B, right — Two lists of three corner numbers form a four-sided surface.](../../comparisons/previews/238.png)](../../comparisons/238.gif)

<!-- capture 238 -->
**Gameplay** · [Watch the GIF](../../comparisons/238.gif)

| A · Four separate vertices | B · Two indexed triangles |
| --- | --- |
| Four numbered corners move without any faces. | Two lists of three corner numbers form a four-sided surface. |

Trace the gold diagonal from 0 to 2 and find those two numbers in both lists. Both triangles read the same corner positions so moving a shared vertex changes both faces.

`./capture --play 238` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-239"></a>

## Vertex shader

**In short** — A tiny program that moves each corner of a model into place for the camera.

[![Vertex shader. A, left — The vertex shader leaves the grid flat. B, right — The same shader lifts and lowers the vertices in sequence.](../../comparisons/previews/239.png)](../../comparisons/239.gif)

<!-- capture 239 -->
**Gameplay** · [Watch the GIF](../../comparisons/239.gif)

| A · Flat tile grid | B · Traveling wave |
| --- | --- |
| The vertex shader leaves the grid flat. | The same shader lifts and lowers the vertices in sequence. |

Follow the three gold markers and the front edge of the grid. The markers follow selected grid vertices using the same sine wave.

`./capture --play 239` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-237"></a>

## Rasterization

**In short** — Finds which parts of the pixel grid a triangle covers so the game knows where to draw it.

[![Rasterization. A, left — The projected outline crosses a grid of pixel centers. B, right — Each center inside the triangle turns its cell mint.](../../comparisons/previews/237.png)](../../comparisons/237.gif)

<!-- capture 237 -->
**Gameplay** · [Watch the GIF](../../comparisons/237.gif)

| A · Project triangle edges | B · Fill covered samples |
| --- | --- |
| The projected outline crosses a grid of pixel centers. | Each center inside the triangle turns its cell mint. |

Check which side of the white edge contains the center of the gold square. This rasterizer tests one sample per pixel and colors a whole cell at once.

`./capture --play 237` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-240"></a>

## Fragment shader / pixel shader

**In short** — A tiny program that works out a surface’s color at a spot on the screen.

![Fragment shader / pixel shader. A, left — The triangles share one plain fill. B, right — The surface changes color within each triangle.](../../comparisons/240.png)

<!-- capture 240 -->
**Gameplay**

| A · Uniform triangle color | B · Procedural color |
| --- | --- |
| The triangles share one plain fill. | The surface changes color within each triangle. |

Follow one diagonal edge and check that the outer shape stays fixed. The fragment shader varies the fill while keeping the wire lines in place.

`./capture --play 240` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-243"></a>

## Depth buffer / Z-buffer

**In short** — Stores the depth of the nearest solid surface at each pixel. The game uses it to hide the part of the ball behind the plank.

![Depth buffer / Z-buffer. A, left — The orange sphere appears through the nearer plank. B, right — The plank hides the middle of the sphere.](../../comparisons/243.png)

<!-- capture 243 -->
**Gameplay**

| A · Depth test off | B · Depth test on |
| --- | --- |
| The orange sphere appears through the nearer plank. | The plank hides the middle of the sphere. |

Which object belongs in front? Look at the edge of the teal plank. The sphere draws last on both sides so its depth test determines which pixels remain visible.

`./capture --play 243` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

**Related choices**

- [Stencil buffer](../../wiki/speed/drawing.md#item-245) — Gives pixels little labels so the game can draw only inside a portal or around a selected object.
- [Reversed Z](../../wiki/speed/drawing.md#item-244) — Assigns larger depth values to nearby surfaces and smaller ones to distant surfaces. This can help the game tell two faraway signs apart so they flicker less.

[↑ All options](#on-this-page)

<a name="item-244"></a>

## Reversed Z

**In short** — Assigns larger depth values to nearby surfaces and smaller ones to distant surfaces. This can help the game tell two faraway signs apart so they flicker less.

[![Reversed Z. A, left — Parts of the red rear sign win depth ties as the camera moves. B, right — The green front sign stays visible across all columns.](../../comparisons/previews/244.png)](../../comparisons/244.gif)

<!-- capture 244 -->
**Gameplay** · [Watch the GIF](../../comparisons/244.gif)

| A · Standard floating-point depth | B · Reversed floating-point depth |
| --- | --- |
| Parts of the red rear sign win depth ties as the camera moves. | The green front sign stays visible across all columns. |

Watch the enlarged arrow while the distance changes near 1,000 meters. Both GPU draws use 32-bit floating-point depth with a 0.1 m near plane and signs 0.3 m apart.

`./capture --play 244` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-245"></a>

## Stencil buffer

**In short** — Gives pixels little labels so the game can draw only inside a portal or around a selected object.

[![Stencil buffer. A, left — The seascape paints over the wall surrounding the arch. B, right — The seascape replaces only the white part of the stencil.](../../comparisons/previews/245.png)](../../comparisons/245.gif)

<!-- capture 245 -->
**Gameplay** · [Watch the GIF](../../comparisons/245.gif)

| A · Stencil test off | B · Stencil test on |
| --- | --- |
| The seascape paints over the wall surrounding the arch. | The seascape replaces only the white part of the stencil. |

Follow the sailboat as it reaches the right edge of the doorway. The arch writes a one into the GPU stencil buffer and a white test draw shows which pixels pass.

`./capture --play 245` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-249"></a>

## Render to texture / framebuffer object (FBO)

**In short** — Draws into an image the game can use later, like the live picture on a security monitor.

[![Render to texture / framebuffer object (FBO). A, left — The monitor holds the first image while the courier crosses door 07. B, right — The second camera redraws the monitor texture as the courier moves.](../../comparisons/previews/249.png)](../../comparisons/249.gif)

<!-- capture 249 -->
**Gameplay** · [Watch the GIF](../../comparisons/249.gif)

| A · Frozen security image | B · Live camera texture |
| --- | --- |
| The monitor holds the first image while the courier crosses door 07. | The second camera redraws the monitor texture as the courier moves. |

Compare the helmet against the mint and red doorposts in both views. The second camera draws a synchronized copy of the corridor into its own viewport.

`./capture --play 249` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pipeline.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-276"></a>

## Signed distance field (SDF)

**In short** — Gives the distance to the nearest surface at each point. The sign tells you whether the point is inside or outside.

[![Signed distance field (SDF). A, left — The probe reports which side of the outline it occupies. B, right — The probe measures the nearest edge and turns negative inside.](../../comparisons/previews/276.png)](../../comparisons/276.gif)

<!-- capture 276 -->
**Gameplay** · [Watch the GIF](../../comparisons/276.gif)

| A · Inside or outside | B · Signed distance to the edge |
| --- | --- |
| The probe reports which side of the outline it occupies. | The probe measures the nearest edge and turns negative inside. |

Follow the dot across the white zero line and compare each 20-pixel contour. The CPU reads the distance from a grid and uses differences between nearby samples to find the direction of the nearest edge.

`./capture --play 276` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-277"></a>

## Sphere tracing / distance-field ray marching

**In short** — Moves along a ray in safe steps based on the distance to the nearest surface, slowing near a hit.

[![Sphere tracing / distance-field ray marching. A, left — Equal steps skip the thin gold gate and hit the large blue sphere. B, right — Shorter steps near the gate find its front edge.](../../comparisons/previews/277.png)](../../comparisons/277.gif)

<!-- capture 277 -->
**Gameplay** · [Watch the GIF](../../comparisons/277.gif)

| A · Fixed 59-pixel steps | B · Steps from nearest distance |
| --- | --- |
| Equal steps skip the thin gold gate and hit the large blue sphere. | Shorter steps near the gate find its front edge. |

Match the center of the upper-right view to the first hit marked in the larger slice. The CPU traces each inset pixel against three spheres and a capsule, and the circles show the center ray’s step sizes.

`./capture --play 277` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[← Update more objects each frame](organizing.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Choose how to light and draw each frame →](rendering.md)
