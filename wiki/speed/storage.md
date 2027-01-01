[Home](../../README.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fit art into memory

**Try this.** Compare the same asset up close and far away. Measure memory use after it loads as well as download size. They can differ greatly.

## On this page

[Virtual Texturing](#item-161) · [Runtime Virtual Texturing](#item-162) · [Texture Streaming](#item-164) · [Texture compression (BCn, ASTC, ETC2)](#item-263) · [Asset cooking](#item-330) · [glTF / GLB](#item-331) · [KTX2 and Basis Universal](#item-332) · [Mesh compression and quantization](#item-333) · [Vertex cache optimization](#item-334)

<a name="item-161"></a>

## Virtual Texturing

**In short** — Cuts huge textures into pages and keeps the visible pieces at the detail they need.

![Virtual Texturing. Without — All image data kept ready. With — Only lit pages kept ready.](../../comparisons/161.png)

<!-- capture 161 -->
*Illustration* · [Contribute footage for 161](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#virtual-texturing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-162"></a>

## Runtime Virtual Texturing

**In short** — Saves details drawn by the game into reusable texture pages, helping roads and rocks blend into terrain.

![Runtime Virtual Texturing. Without — Rock ends at a hard line. With — Share ground detail across edges.](../../comparisons/162.png)

<!-- capture 162 -->
*Illustration* · [Contribute footage for 162](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#runtime-virtual-texturing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-164"></a>

## Texture Streaming

**In short** — Brings in sharper or softer versions of textures as needed to stay within graphics memory limits.

![Texture Streaming. Without — All pictures stay full size. With — Spend detail where it matters.](../../comparisons/164.png)

<!-- capture 164 -->
*Illustration* · [Contribute footage for 164](../../game/README.md#import-matched-footage)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#texture-streaming) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-263"></a>

## Texture compression (BCn, ASTC, ETC2)

**In short** — Stores picture blocks in compact formats the graphics chip can read directly, trading some detail for memory.

![Texture compression (BCn, ASTC, ETC2). Without — Full texture in memory. With — Compact blocks in memory.](../../comparisons/263.png)

<!-- capture 263 -->
*Illustration* · [Contribute footage for 263](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-330"></a>

## Asset cooking

**In short** — Converts art, sound and models into formats the target device can load quickly before the game ships.

![Asset cooking. Without — Convert at launch. With — Convert before shipping.](../../comparisons/330.png)

<!-- capture 330 -->
*Illustration* · [Contribute footage for 330](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-331"></a>

## glTF / GLB

**In short** — A common way to bring models, materials and animation into a game. GLB packs the data into a binary file.

![glTF / GLB. Without — Several custom files. With — A shared format for a model.](../../comparisons/331.png)

<!-- capture 331 -->
*Illustration* · [Contribute footage for 331](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-332"></a>

## KTX2 and Basis Universal

**In short** — Package textures so one download can be converted into different graphics chips’ preferred formats.

![KTX2 and Basis Universal. Without — Separate downloads to prepare. With — One package adapts on load.](../../comparisons/332.png)

<!-- capture 332 -->
*Illustration* · [Contribute footage for 332](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-333"></a>

## Mesh compression and quantization

**In short** — Store model data in fewer bits to shrink downloads and memory use, sometimes sacrificing tiny amounts of precision.

![Mesh compression and quantization. Without — Keep full precision. With — Use fewer bits per point.](../../comparisons/333.png)

<!-- capture 333 -->
*Illustration* · [Contribute footage for 333](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-334"></a>

## Vertex cache optimization

**In short** — Orders triangles so the graphics chip can reuse corner calculations it just did.

![Vertex cache optimization. Without — Calculate shared corner again. With — Reuse the previous result.](../../comparisons/334.png)

<!-- capture 334 -->
*Illustration* · [Contribute footage for 334](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Mesh compression](https://github.com/zeux/meshoptimizer) · [Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/) · [CPU performance](https://docs.godotengine.org/en/stable/tutorials/performance/cpu_optimization.html) · [KTX textures](https://www.khronos.org/ktx/) · [DirectStorage](https://devblogs.microsoft.com/directx/directstorage-1-1-now-available/) · [Object pooling](https://docs.unity3d.com/6000.0/Documentation/ScriptReference/Pool.ObjectPool_1.html)

---

[← Enter a large world without a pause](loading.md) · [Performance and loading](README.md) · [A–Z](../../INDEX.md) · [Update more objects each frame →](organizing.md)
