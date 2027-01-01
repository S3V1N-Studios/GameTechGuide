[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep roads sharp and hide texture seams

**Try this.** Lay a checkerboard over a road and a cliff. Check for stretching up close, blur at an angle and repeating marks from far away.

## On this page

[UV mapping](#item-254) · [Texel density](#item-255) · [Triplanar Mapping](#item-105) · [Mipmapping](#item-163) · [Nearest-neighbor filtering](#item-256) · [Bilinear filtering](#item-257) · [Trilinear filtering](#item-258) · [Anisotropic filtering (AF)](#item-259) · [Mipmap bias](#item-260) · [Tileable Textures](#item-124) · [Texture Bombing / Anti-Tiling](#item-125) · [Stochastic Texturing](#item-126) · [Procedural Materials](#item-137)

<a name="item-254"></a>

## UV mapping

**In short** — Tells the game how to wrap a flat picture around a 3D shape, like a label on a bottle.

![UV mapping. Without — Texture stretched on a face. With — Line up a flat image with the box.](../../comparisons/254.png)

<!-- capture 254 -->
*Illustration* · [Play example 254](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-255"></a>

## Texel density

**In short** — Controls how many texture dots cover a meter of surface so one wall doesn’t look blurrier than its neighbor.

![Texel density. Without — Different detail on the sides. With — Match the size of the squares.](../../comparisons/255.png)

<!-- capture 255 -->
*Illustration* · [Play example 255](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-105"></a>

## Triplanar Mapping

**In short** — Projects a texture from three directions and blends them, keeping grass from stretching down a cliff.

![Triplanar Mapping. Without — Stretched texture on the side. With — Project from several directions.](../../comparisons/105.png)

<!-- capture 105 -->
*Illustration* · [Play example 105](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#triplanar-mapping) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-163"></a>

## Mipmapping

**In short** — Stores smaller copies of a texture so distant patterns flicker less as you move.

![Mipmapping. Without — One large texture size. With — Choose smaller versions far away.](../../comparisons/163.png)

<!-- capture 163 -->
*Illustration* · [Play example 163](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Trilinear filtering](../../wiki/surfaces/coverage.md#item-258) · [Anisotropic filtering (AF)](../../wiki/surfaces/coverage.md#item-259) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#mipmapping) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-256"></a>

## Nearest-neighbor filtering

**In short** — Picks one texture dot without mixing. Good for crisp pixel art at whole-number zoom levels.

![Nearest-neighbor filtering. Without — Soft pixel boundaries. With — Square pixels stay sharp.](../../comparisons/256.png)

<!-- capture 256 -->
*Illustration* · [Play example 256](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-257"></a>

## Bilinear filtering

**In short** — Mixes the four closest texture dots so a close-up looks smoother.

![Bilinear filtering. Without — Hard squares. With — Blend neighboring colors.](../../comparisons/257.png)

<!-- capture 257 -->
*Illustration* · [Play example 257](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-258"></a>

## Trilinear filtering

**In short** — Blends between two mipmap sizes so the floor doesn’t show a sudden line where detail changes.

![Trilinear filtering. Without — A sudden band of detail. With — Blend the change in resolution.](../../comparisons/258.png)

<!-- capture 258 -->
*Illustration* · [Play example 258](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-259"></a>

## Anisotropic filtering (AF)

**In short** — Keeps textures sharp at shallow angles, especially roads and floors stretching into the distance.

![Anisotropic filtering (AF). Without — Blurry at a shallow angle. With — Detail farther down the road.](../../comparisons/259.png)

<!-- capture 259 -->
*Illustration* · [Play example 259](../../game/README.md#play-a-comparison)
<!-- /capture -->

Compare [Mipmapping](../../wiki/surfaces/coverage.md#item-163) · [Trilinear filtering](../../wiki/surfaces/coverage.md#item-258) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-260"></a>

## Mipmap bias

**In short** — Asks for a sharper or softer texture size. Too much sharpening can make distant details sparkle.

![Mipmap bias. Without — Sharp, busy distance. With — Soften distant texture samples.](../../comparisons/260.png)

<!-- capture 260 -->
*Illustration* · [Play example 260](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-124"></a>

## Tileable Textures

**In short** — Match at opposite edges so one small image can cover an entire floor without seams.

![Tileable Textures. Without — Dark seams between repeats. With — Tiles meet cleanly.](../../comparisons/124.png)

<!-- capture 124 -->
*Illustration* · [Play example 124](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tileable-textures) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-125"></a>

## Texture Bombing / Anti-Tiling

**In short** — Scatter little patches or rotate repeated pieces so the same stain doesn’t appear every few steps.

![Texture Bombing / Anti-Tiling. Without — Weeds repeat in rows. With — Small patches break the pattern.](../../comparisons/125.png)

<!-- capture 125 -->
*Illustration* · [Play example 125](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#texture-bombing-anti-tiling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-126"></a>

## Stochastic Texturing

**In short** — Randomly choose and blend texture samples to hide repeating patterns across large surfaces.

![Stochastic Texturing. Without — Same patch in every square. With — Random offsets disguise repeats.](../../comparisons/126.png)

<!-- capture 126 -->
*Illustration* · [Play example 126](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#stochastic-texturing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-137"></a>

## Procedural Materials

**In short** — Build surface patterns from rules, so changing a number can make marble veins wider.

![Procedural Materials. Without — One fixed pattern. With — Rules place varied tufts.](../../comparisons/137.png)

<!-- capture 137 -->
*Illustration* · [Play example 137](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#procedural-materials) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/) · [PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html) · [Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Make paint, cloth, skin and glass believable](coatings.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Add age, dirt and weather to surfaces →](age.md)
