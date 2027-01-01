[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep roads sharp and hide texture seams

**Try this.** Lay a checkerboard over a road and a cliff. Check for stretching up close, blur at an angle and repeating marks from far away.

## On this page

**Try first** · [A pattern stretches around corners](#item-254) — UV mapping

**If the problem persists** · [A road looks blurry in the distance](#item-259) — Anisotropic filtering (AF)

**Go deeper** · [Texture bands pop as you move](#item-258) — Trilinear filtering

[UV mapping](#item-254) · [Texel density](#item-255) · [Triplanar Mapping](#item-105) · [Mipmapping](#item-163) · [Nearest-neighbor filtering](#item-256) · [Bilinear filtering](#item-257) · [Trilinear filtering](#item-258) · [Anisotropic filtering (AF)](#item-259) · [Mipmap bias](#item-260) · [Tileable Textures](#item-124) · [Texture Bombing / Anti-Tiling](#item-125) · [Stochastic Texturing](#item-126) · [Procedural Materials](#item-137)

<a name="item-254"></a>

## UV mapping

**In short** — Tells the game how to wrap a flat picture around a 3D shape, like a label on a bottle.

![UV mapping. A, left — The emblem stretches and splits across the ends of the label. B, right — The emblem sits together on the bottle front.](../../comparisons/254.png)

<!-- capture 254 -->
**Gameplay**

| A · Stretched label across seam | B · Unwrapped label |
| --- | --- |
| The emblem stretches and splits across the ends of the label. | The emblem sits together on the bottle front. |

Compare the flat label with the bottle and follow the gold marker where the texture wraps. Both bottles use the same image and shape while their texture coordinates differ.

`./capture --play 254` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-255"></a>

## Texel density

**In short** — Measures how many texture pixels fit along a meter of surface. Matching that number helps neighboring walls look equally sharp.

![Texel density. A, left — The right wall uses fewer texture dots per meter and looks soft. B, right — Both walls show equally sharp brick edges.](../../comparisons/255.png)

<!-- capture 255 -->
**Gameplay**

| A · Mismatched texel density | B · Matched texel density |
| --- | --- |
| The right wall uses fewer texture dots per meter and looks soft. | Both walls show equally sharp brick edges. |

Compare the mortar and tiny clay pits on the two equal walls, then read the counts below them. Both walls use the same brick image, reduced from 192 to 24 texels per meter on the softer wall.

`./capture --play 255` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-105"></a>

## Triplanar Mapping

**In short** — Projects the same texture from three directions and blends the results so bricks keep their shape on both flat ground and steep walls.

![Triplanar Mapping. A, left — The top pattern stretches into streaks on the cliff faces. B, right — Rows of bricks continue across the front and side.](../../comparisons/105.png)

<!-- capture 105 -->
**Gameplay**

| A · Projection from above | B · Triplanar projection |
| --- | --- |
| The top pattern stretches into streaks on the cliff faces. | Rows of bricks continue across the front and side. |

Follow a mortar joint over the lip of the terrace. Three projections use the same brick scale and blend according to the surface direction.

`./capture --play 105` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#triplanar-mapping) · [↑ All options](#on-this-page)

<a name="item-163"></a>

## Mipmapping

**In short** — Stores smaller copies of a texture so distant patterns flicker less as you move.

[![Mipmapping. A, left — The small checks flicker as the camera moves. B, right — Smaller texture copies let distant checks settle into a softer patch.](../../comparisons/previews/163.png)](../../comparisons/163.gif)

<!-- capture 163 -->
**Gameplay** · [Watch the GIF](../../comparisons/163.gif)

| A · Full texture at every distance | B · Mipmaps on |
| --- | --- |
| The small checks flicker as the camera moves. | Smaller texture copies let distant checks settle into a softer patch. |

Watch the enlarged road during the walk and when the camera stops. The extra texture sizes take memory and can hide tiny details.

`./capture --play 163` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [Trilinear filtering](../../wiki/surfaces/coverage.md#item-258) — Blends two sizes of the same texture so detail changes gradually as a road stretches into the distance.
- [Anisotropic filtering (AF)](../../wiki/surfaces/coverage.md#item-259) — Keeps textures sharp at shallow angles, especially roads and floors stretching into the distance.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#mipmapping) · [↑ All options](#on-this-page)

<a name="item-256"></a>

## Nearest-neighbor filtering

**In short** — Picks one texture dot without mixing. Good for crisp pixel art at whole-number zoom levels.

![Nearest-neighbor filtering. A, left — The yellow helmet blends into its dark outline. B, right — The same edge has square steps of solid color.](../../comparisons/256.png)

<!-- capture 256 -->
**Gameplay**

| A · Blended helmet edge | B · Nearest texture pixel |
| --- | --- |
| The yellow helmet blends into its dark outline. | The same edge has square steps of solid color. |

Look at the sloped left side of the helmet and the white eyes. Both views enlarge the same source pixels forty times.

`./capture --play 256` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-257"></a>

## Bilinear filtering

**In short** — Mixes the four closest texture dots so a close-up looks smoother.

![Bilinear filtering. A, left — One texture pixel supplies each screen color. B, right — Four nearby texture pixels blend across the corner.](../../comparisons/257.png)

<!-- capture 257 -->
**Gameplay**

| A · One neighbor | B · Four blended neighbors |
| --- | --- |
| One texture pixel supplies each screen color. | Four nearby texture pixels blend across the corner. |

Compare the transition between the four marked pixel centers near the top of the helmet. The dots mark the same neighborhood at the same zoom in both views.

`./capture --play 257` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-258"></a>

## Trilinear filtering

**In short** — Blends two sizes of the same texture so detail changes gradually as a road stretches into the distance.

![Trilinear filtering. A, left — The road changes color abruptly at a mip boundary. B, right — Adjacent levels blend into a gradual transition.](../../comparisons/258.png)

<!-- capture 258 -->
**Gameplay**

| A · Nearest mip level | B · Trilinear blend |
| --- | --- |
| The road changes color abruptly at a mip boundary. | Adjacent levels blend into a gradual transition. |

Follow the tinted bands from the near edge of the road into the distance. The shader gives each texture size a tint so its contribution is visible.

`./capture --play 258` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-259"></a>

## Anisotropic filtering (AF)

**In short** — Keeps textures sharp at shallow angles, especially roads and floors stretching into the distance.

![Anisotropic filtering (AF). A, left — The tilted road loses detail across the stripes and digits. B, right — Filtering along the viewing angle keeps the paint clearer.](../../comparisons/259.png)

<!-- capture 259 -->
**Gameplay**

| A · Isotropic mip filtering | B · Anisotropic filtering |
| --- | --- |
| The tilted road loses detail across the stripes and digits. | Filtering along the viewing angle keeps the paint clearer. |

Compare the enlarged 17 at the same distance and camera height. Anisotropic filtering may use more texture samples at shallow angles.

`./capture --play 259` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

**Related choices**

- [Mipmapping](../../wiki/surfaces/coverage.md#item-163) — Stores smaller copies of a texture so distant patterns flicker less as you move.
- [Trilinear filtering](../../wiki/surfaces/coverage.md#item-258) — Blends two sizes of the same texture so detail changes gradually as a road stretches into the distance.

[↑ All options](#on-this-page)

<a name="item-260"></a>

## Mipmap bias

**In short** — Changes which size of a texture the game chooses. Positive bias favors a softer version, while negative bias favors finer detail that can shimmer in motion.

[![Mipmap bias. A, left — The road uses its usual texture level throughout. B, right — Positive bias softens the checks and negative bias brings back finer detail.](../../comparisons/previews/260.png)](../../comparisons/260.gif)

<!-- capture 260 -->
**Gameplay** · [Watch the GIF](../../comparisons/260.gif)

| A · Zero mip bias | B · Positive then negative bias |
| --- | --- |
| The road uses its usual texture level throughout. | Positive bias softens the checks and negative bias brings back finer detail. |

Watch the enlarged patch as the bias switches from +2.0 to −1.5. Pushing toward sharper texture levels can produce shimmer during motion.

`./capture --play 260` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-124"></a>

## Tileable Textures

**In short** — Match at opposite edges so one small image can cover an entire floor without seams.

![Tileable Textures. A, left — Repeating the image leaves bright and dark seams. B, right — Matching edges let the grain continue into the next copy.](../../comparisons/124.png)

<!-- capture 124 -->
**Gameplay**

| A · Mismatched tile edges | B · Matching tile edges |
| --- | --- |
| Repeating the image leaves bright and dark seams. | Matching edges let the grain continue into the next copy. |

Look for straight breaks through the curved stone pattern. Both panels repeat one image six times across and three times down.

`./capture --play 124` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#tileable-textures) · [↑ All options](#on-this-page)

<a name="item-125"></a>

## Texture Bombing / Anti-Tiling

**In short** — Scatter little patches or rotate repeated pieces so the same stain doesn’t appear every few steps.

![Texture Bombing / Anti-Tiling. A, left — The same stain appears in the same place on every tile. B, right — The stains vary in number, position, size and angle.](../../comparisons/125.png)

<!-- capture 125 -->
**Gameplay**

| A · One stain per tile | B · Scattered stain stamps |
| --- | --- |
| The same stain appears in the same place on every tile. | The stains vary in number, position, size and angle. |

Check for empty tiles and marks that cross horizontal or vertical joints. Checking neighboring cells lets a stain continue beyond the area where it started.

`./capture --play 125` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#texture-bombing-anti-tiling) · [↑ All options](#on-this-page)

<a name="item-126"></a>

## Stochastic Texturing

**In short** — Chooses and blends random patches of a texture to hide repeating patterns across large surfaces.

![Stochastic Texturing. A, left — The same dark stone appears in straight rows. B, right — Three offset samples break up the repeating marks.](../../comparisons/126.png)

<!-- capture 126 -->
**Gameplay**

| A · Repeated rock pattern | B · Stochastic texture samples |
| --- | --- |
| The same dark stone appears in straight rows. | Three offset samples break up the repeating marks. |

Compare the position of the dark inclusions while the grout stays straight. Blending extra samples costs texture reads and can soften the stone pattern.

`./capture --play 126` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#stochastic-texturing) · [↑ All options](#on-this-page)

<a name="item-137"></a>

## Procedural Materials

**In short** — Build surface patterns from rules so changing one setting can give each marble tile a different pattern of veins.

[![Procedural Materials. A, left — The same veins repeat in every tile. B, right — Changing one value shifts the veins differently on each tile.](../../comparisons/previews/137.png)](../../comparisons/137.gif)

<!-- capture 137 -->
**Gameplay** · [Watch the GIF](../../comparisons/137.gif)

| A · One vein pattern | B · Variable marble veins |
| --- | --- |
| The same veins repeat in every tile. | Changing one value shifts the veins differently on each tile. |

Watch the vein variation slider rise and check that the tile borders stay fixed. A formula generates each vein and a fixed seed makes the variation repeatable.

`./capture --play 137` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#procedural-materials) · [↑ All options](#on-this-page)

## Further reading

[Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/) · [PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html) · [Nanite](https://dev.epicgames.com/documentation/en-us/unreal-engine/nanite-virtualized-geometry-in-unreal-engine) · [Optimizing models](https://github.com/zeux/meshoptimizer)

---

[← Make paint, cloth, skin and glass believable](coatings.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Add age, dirt and weather to surfaces →](age.md)
