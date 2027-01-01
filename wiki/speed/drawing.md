[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Understand how the picture gets drawn

**Try this.** Place a box behind a wall. Think through where the corners land, which surface is closer and which color reaches each dot on the screen.

## On this page

[Mesh, vertices and indices](#item-238) · [Vertex shader](#item-239) · [Rasterization](#item-237) · [Fragment shader / pixel shader](#item-240) · [Depth buffer / Z-buffer](#item-243) · [Reversed Z](#item-244) · [Stencil buffer](#item-245) · [Render to texture / framebuffer object (FBO)](#item-249) · [Signed distance field (SDF)](#item-276) · [Sphere tracing / distance-field ray marching](#item-277)

<a name="item-238"></a>

## Mesh, vertices and indices

**In short** — A mesh is a shape. Vertices are its corners, and indices tell the game which corners form each triangle.

![Mesh, vertices and indices. Without — Unconnected corners. With — Connect the corners in order.](../../comparisons/238.png)

<!-- capture 238 -->
*Illustration* · [Contribute footage for 238](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-239"></a>

## Vertex shader

**In short** — A tiny program that moves each corner of a model into place for the camera.

![Vertex shader GIF. Without on the left, with on the right.](../../comparisons/239.gif)

<!-- capture 239 -->
**Game capture** · [Replay 239](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

The vertex shader waves the surface of the slab.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-237"></a>

## Rasterization

**In short** — Turns triangles into the little patches of screen they cover. This is how most games draw solid objects.

![Rasterization. Without — Triangle outline. With — Covered pixels filled in.](../../comparisons/237.png)

<!-- capture 237 -->
*Illustration* · [Contribute footage for 237](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-240"></a>

## Fragment shader / pixel shader

**In short** — A tiny program that works out a surface’s color at a spot on the screen.

![Fragment shader / pixel shader screenshot. Without on the left, with on the right.](../../comparisons/240.png)

<!-- capture 240 -->
**Game capture** · [Replay 240](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

The fragment shader colors the tiles from procedural noise.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-243"></a>

## Depth buffer / Z-buffer

**In short** — Remembers the nearest solid surface at each pixel so the wall hides the chair behind it.

![Depth buffer / Z-buffer screenshot. Without on the left, with on the right.](../../comparisons/243.png)

<!-- capture 243 -->
**Game capture** · [Replay 243](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Inspect the visibility of the ball behind the plank or through the cutouts.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-244"></a>

## Reversed Z

**In short** — Flips the depth scale. With the right floating-point setup, distant surfaces are less likely to flicker through each other.

![Reversed Z. Without — Two far surfaces fight. With — Separate their depths.](../../comparisons/244.png)

<!-- capture 244 -->
*Illustration* · [Contribute footage for 244](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-245"></a>

## Stencil buffer

**In short** — Gives pixels little labels so the game can draw only inside a portal or around a selected object.

![Stencil buffer. Without — Paint across the whole screen. With — Restrict paint to a shape.](../../comparisons/245.png)

<!-- capture 245 -->
*Illustration* · [Contribute footage for 245](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-249"></a>

## Render to texture / framebuffer object (FBO)

**In short** — Draws into an image the game can use later, like the live picture on a security monitor.

![Render to texture / framebuffer object (FBO). Without — Send view to the display. With — Show the view inside a scene.](../../comparisons/249.png)

<!-- capture 249 -->
*Illustration* · [Contribute footage for 249](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-276"></a>

## Signed distance field (SDF)

**In short** — Stores how far a point is from a surface and which side it’s on. Useful for smooth shapes and soft shadows.

![Signed distance field (SDF) screenshot. Without on the left, with on the right.](../../comparisons/276.png)

<!-- capture 276 -->
**Game capture** · [Replay 276](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

A sphere-tracing loop steps through a signed distance field to reveal a rounded block.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-277"></a>

## Sphere tracing / distance-field ray marching

**In short** — Moves along a ray in safe steps based on the distance to the nearest surface, slowing near a hit.

![Sphere tracing / distance-field ray marching screenshot. Without on the left, with on the right.](../../comparisons/277.png)

<!-- capture 277 -->
**Game capture** · [Replay 277](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)

A sphere-tracing loop steps through a signed distance field to reveal a rounded block.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Drawing triangles](https://learnopengl.com/Getting-Started/Hello-Triangle) · [Depth precision](https://developer.nvidia.com/blog/visualizing-depth-precision/) · [Deferred shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) · [Forward+](https://gpuopen.com/learn/forwardplus11-directx-11-sdk-sample/) · [Visibility buffers](https://jcgt.org/published/0002/02/04/) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[← Update more objects each frame](organizing.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Choose how to light and draw each frame →](rendering.md)
