[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep roads sharp and hide texture seams

**Try this.** Lay a checkerboard over a road and a cliff. Check for stretching up close, blur at an angle and repeating marks from far away.

## On this page

[UV mapping](#item-254) · [Texel density](#item-255) · [Triplanar Mapping](#item-105) · [Mipmapping](#item-163) · [Nearest-neighbor filtering](#item-256) · [Bilinear filtering](#item-257) · [Trilinear filtering](#item-258) · [Anisotropic filtering (AF)](#item-259) · [Mipmap bias](#item-260) · [Tileable Textures](#item-124) · [Texture Bombing / Anti-Tiling](#item-125) · [Stochastic Texturing](#item-126) · [Procedural Materials](#item-137)

<a name="item-254"></a>

## UV mapping

**In short** — Tells the game how to wrap a flat picture around a 3D shape, like a label on a bottle.

![UV mapping screenshot. Without on the left, with on the right.](../../comparisons/254.png)

<!-- capture 254 -->
**Game capture** · [Replay 254](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-255"></a>

## Texel density

**In short** — Controls how many texture dots cover a meter of surface so one wall doesn’t look blurrier than its neighbor.

![Texel density screenshot. Without on the left, with on the right.](../../comparisons/255.png)

<!-- capture 255 -->
**Game capture** · [Replay 255](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-105"></a>

## Triplanar Mapping

**In short** — Projects a texture from three directions and blends them, keeping grass from stretching down a cliff.

![Triplanar Mapping screenshot. Without on the left, with on the right.](../../comparisons/105.png)

<!-- capture 105 -->
**Game capture** · [Replay 105](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#triplanar-mapping) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-163"></a>

## Mipmapping

**In short** — Stores smaller copies of a texture so distant patterns flicker less as you move.

![Mipmapping screenshot. Without on the left, with on the right.](../../comparisons/163.png)

<!-- capture 163 -->
**Game capture** · [Replay 163](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look along the tiled road toward the distance.
<!-- /capture -->

Compare [Trilinear filtering](../../wiki/surfaces/coverage.md#item-258) · [Anisotropic filtering (AF)](../../wiki/surfaces/coverage.md#item-259) &nbsp; · &nbsp; [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#mipmapping) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-256"></a>

## Nearest-neighbor filtering

**In short** — Picks one texture dot without mixing. Good for crisp pixel art at whole-number zoom levels.

![Nearest-neighbor filtering screenshot. Without on the left, with on the right.](../../comparisons/256.png)

<!-- capture 256 -->
**Game capture** · [Replay 256](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Look at the courier, tiles and interface.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-257"></a>

## Bilinear filtering

**In short** — Mixes the four closest texture dots so a close-up looks smoother.

![Bilinear filtering screenshot. Without on the left, with on the right.](../../comparisons/257.png)

<!-- capture 257 -->
**Game capture** · [Replay 257](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Look at the courier, tiles and interface.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-258"></a>

## Trilinear filtering

**In short** — Blends between two mipmap sizes so the floor doesn’t show a sudden line where detail changes.

![Trilinear filtering screenshot. Without on the left, with on the right.](../../comparisons/258.png)

<!-- capture 258 -->
**Game capture** · [Replay 258](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look along the tiled road toward the distance.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-259"></a>

## Anisotropic filtering (AF)

**In short** — Keeps textures sharp at shallow angles, especially roads and floors stretching into the distance.

![Anisotropic filtering (AF) screenshot. Without on the left, with on the right.](../../comparisons/259.png)

<!-- capture 259 -->
**Game capture** · [Replay 259](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look along the tiled road toward the distance.
<!-- /capture -->

Compare [Mipmapping](../../wiki/surfaces/coverage.md#item-163) · [Trilinear filtering](../../wiki/surfaces/coverage.md#item-258) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-260"></a>

## Mipmap bias

**In short** — Asks for a sharper or softer texture size. Too much sharpening can make distant details sparkle.

![Mipmap bias screenshot. Without on the left, with on the right.](../../comparisons/260.png)

<!-- capture 260 -->
**Game capture** · [Replay 260](../../game/README.md#play-a-comparison) · [Scene code](../../game/harbor.gd)

Look along the tiled road toward the distance.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-124"></a>

## Tileable Textures

**In short** — Match at opposite edges so one small image can cover an entire floor without seams.

![Tileable Textures screenshot. Without on the left, with on the right.](../../comparisons/124.png)

<!-- capture 124 -->
**Game capture** · [Replay 124](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the surface of the central sphere.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tileable-textures) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-125"></a>

## Texture Bombing / Anti-Tiling

**In short** — Scatter little patches or rotate repeated pieces so the same stain doesn’t appear every few steps.

![Texture Bombing / Anti-Tiling screenshot. Without on the left, with on the right.](../../comparisons/125.png)

<!-- capture 125 -->
**Game capture** · [Replay 125](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the tile boundaries and coverage on the sloping slab.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#texture-bombing-anti-tiling) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-126"></a>

## Stochastic Texturing

**In short** — Randomly choose and blend texture samples to hide repeating patterns across large surfaces.

![Stochastic Texturing screenshot. Without on the left, with on the right.](../../comparisons/126.png)

<!-- capture 126 -->
**Game capture** · [Replay 126](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the tile boundaries and coverage on the sloping slab.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#stochastic-texturing) &nbsp; · &nbsp; [↑ Top](#on-this-page)

<a name="item-137"></a>

## Procedural Materials

**In short** — Build surface patterns from rules, so changing a number can make marble veins wider.

![Procedural Materials screenshot. Without on the left, with on the right.](../../comparisons/137.png)

<!-- capture 137 -->
**Game capture** · [Replay 137](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)

Look at the tile boundaries and coverage on the sloping slab.
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#procedural-materials) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/) · [PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html) · [Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Make paint, cloth, skin and glass believable](coatings.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Add age, dirt and weather to surfaces →](age.md)
