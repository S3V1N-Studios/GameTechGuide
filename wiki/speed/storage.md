[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fit art into memory

**Try this.** Compare the same asset up close and far away. Measure memory use after it loads as well as download size. They can differ greatly.

## On this page

**Try first** · [Textures fill memory](#item-164) — Texture Streaming

**If the problem persists** · [Prepare assets for a device](#item-330) — Asset cooking

**Go deeper** · [Choose a portable texture container](#item-332) — KTX2 and Basis Universal

[Virtual Texturing](#item-161) · [Runtime Virtual Texturing](#item-162) · [Texture Streaming](#item-164) · [Texture compression (BCn, ASTC, ETC2)](#item-263) · [Asset cooking](#item-330) · [glTF / GLB](#item-331) · [KTX2 and Basis Universal](#item-332) · [Mesh compression and quantization](#item-333) · [Vertex cache optimization](#item-334)

<a name="item-161"></a>

## Virtual Texturing

**In short** — Divides a large texture into small sections called pages so the game can load just the detail needed for the current view.

[![Virtual Texturing. A, left — Every page of the cliff texture stays in the set. B, right — Only pages touched by the camera remain in the set.](../../comparisons/previews/161.png)](../../comparisons/161.gif)

<!-- capture 161 -->
**Gameplay** · [Watch the GIF](../../comparisons/161.gif)

| A · Keep the entire cliff | B · Keep visible pages |
| --- | --- |
| Every page of the cliff texture stays in the set. | Only pages touched by the camera remain in the set. |

Follow the white rectangle and check the page count while the cliff scrolls. The game reads 48 by 48 pixel tiles from a file and keeps a small overview outside the page budget.

`./capture --play 161` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#virtual-texturing) · [↑ All options](#on-this-page)

<a name="item-162"></a>

## Runtime Virtual Texturing

**In short** — Saves details drawn by the game into reusable texture pages, helping roads and rocks blend into terrain.

[![Runtime Virtual Texturing. A, left — Dirt and stone end sharply at the grass. B, right — Cached pages carry tire marks and rock colors across the joins.](../../comparisons/previews/162.png)](../../comparisons/162.gif)

<!-- capture 162 -->
**Gameplay** · [Watch the GIF](../../comparisons/162.gif)

| A · Draw a hard road edge | B · Cache road and rock details |
| --- | --- |
| Dirt and stone end sharply at the grass. | Cached pages carry tire marks and rock colors across the joins. |

Compare the road shoulders and watch pages fill inside the white rectangle. Building a tile takes extra work on first use but later frames can sample the finished texture.

`./capture --play 162` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#runtime-virtual-texturing) · [↑ All options](#on-this-page)

<a name="item-164"></a>

## Texture Streaming

**In short** — Brings in sharper or softer versions of textures as needed to stay within graphics memory limits.

[![Texture Streaming. A, left — Each sign keeps its sharpest picture. B, right — The closest sign gets a larger copy while the others soften.](../../comparisons/previews/164.png)](../../comparisons/164.gif)

<!-- capture 164 -->
**Gameplay** · [Watch the GIF](../../comparisons/164.gif)

| A · Highest resolution everywhere | B · Select texture by distance |
| --- | --- |
| Each sign keeps its sharpest picture. | The closest sign gets a larger copy while the others soften. |

Follow the yellow player marker and compare the pixel sizes under each sign. Only the active RGB copies count toward the total and all three signs stay fixed in size for comparison.

`./capture --play 164` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#texture-streaming) · [↑ All options](#on-this-page)

<a name="item-263"></a>

## Texture compression (BCn, ASTC, ETC2)

**In short** — Stores picture blocks in compact formats the graphics chip can read directly, trading some detail for memory.

![Texture compression (BCn, ASTC, ETC2). A, left — The sky uses three bytes per pixel. B, right — BC1 shares colors within blocks and reduces the payload.](../../comparisons/263.png)

<!-- capture 263 -->
**Measured in this scene**

| A · Uncompressed RGB8 | B · BC1 texture blocks |
| --- | --- |
| The sky uses three bytes per pixel. | BC1 shares colors within blocks and reduces the payload. |

Compare the tiny stars in the enlarged sky and the byte count below the full image. The byte count covers a single texture level and the error is the largest color-channel change in the crop.

`./capture --play 263` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-330"></a>

## Asset cooking

**In short** — Prepares art, sound and models for the target device when the game is built, saving conversion work when it loads.

![Asset cooking. A, left — Loading the gem requires parsing its text records. B, right — The prepared gem loads positions and indices from binary arrays.](../../comparisons/330.png)

<!-- capture 330 -->
**Gameplay**

| A · Read source at first use | B · Cook arrays before packaging |
| --- | --- |
| Loading the gem requires parsing its text records. | The prepared gem loads positions and indices from binary arrays. |

Compare when the OBJ records are parsed and check that the six faces match. A build run generated the binary arrays from the OBJ before packaging and a separate check confirms that they reconstruct the same mesh.

`./capture --play 330` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-331"></a>

## glTF / GLB

**In short** — A common way to bring models, materials and animation into a game. GLB packs the data into a binary file.

[![glTF / GLB. A, left — The scene binds the sign mesh, picture and motion separately. B, right — The GLB provides the same sign and animation together.](../../comparisons/previews/331.png)](../../comparisons/331.gif)

<!-- capture 331 -->
**Gameplay** · [Watch the GIF](../../comparisons/331.gif)

| A · Bind separate resources | B · Import one GLB |
| --- | --- |
| The scene binds the sign mesh, picture and motion separately. | The GLB provides the same sign and animation together. |

Compare the moving sign and inspect the Post and Sign hierarchy. Godot imports a generated glTF 2.0 binary with embedded PNG and motion data while a small player samples its translation track.

`./capture --play 331` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-332"></a>

## KTX2 and Basis Universal

**In short** — A KTX2 file can store a texture compressed with Basis Universal. The same download can then be converted to the format each graphics chip needs.

![KTX2 and Basis Universal. A, left — The two native block streams have separate payloads. B, right — One KTX2 input supplies both target formats.](../../comparisons/332.png)

<!-- capture 332 -->
**Measured in this scene**

| A · Two native texture payloads | B · One Basis texture in KTX2 |
| --- | --- |
| The two native block streams have separate payloads. | One KTX2 input supplies both target formats. |

Compare the total input bytes with the BC1 and ETC2 output sizes. Godot decodes the Basis UASTC payload before re-encoding both target formats in software, so the comparison measures sizes only.

`./capture --play 332` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-333"></a>

## Mesh compression and quantization

**In short** — Mesh compression shrinks the data that describes a model. One method, quantization, rounds the positions of points and can leave gaps along a seam.

![Mesh compression and quantization. A, left — The original coordinates preserve a thin seam. B, right — Rounding coordinates to bytes widens the seam.](../../comparisons/333.png)

<!-- capture 333 -->
**Measured in this scene**

| A · 32-bit positions | B · 8-bit positions |
| --- | --- |
| The original coordinates preserve a thin seam. | Rounding coordinates to bytes widens the seam. |

Compare the magnified gap and the largest vertex displacement. The byte count covers positions alone and error is measured in the mesh’s local units.

`./capture --play 333` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-334"></a>

## Vertex cache optimization

**In short** — Orders triangles so the graphics chip can reuse corner calculations it just did.

[![Vertex cache optimization. A, left — The order pushes useful corners out of the cache. B, right — Nearby triangles can reuse recent corners.](../../comparisons/previews/334.png)](../../comparisons/334.gif)

<!-- capture 334 -->
**Measured in this scene** · [Watch the GIF](../../comparisons/334.gif)

| A · Jump between triangles | B · Visit adjacent triangles |
| --- | --- |
| The order pushes useful corners out of the cache. | Nearby triangles can reuse recent corners. |

Follow the numbered faces and check the lettered cache after each step. The three-entry software cache counts transforms for processed faces only and excludes guide positions for upcoming triangles.

`./capture --play 334` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/streaming.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/) · [CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html)

---

[← Enter a large world without a pause](loading.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Update more objects each frame →](organizing.md)
