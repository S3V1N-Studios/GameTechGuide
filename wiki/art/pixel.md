[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep pixel art crisp and build 2D levels

**Try this.** Move the camera one pixel at a time. Check sprite edges, tile seams and text. Resize the window to see which details stretch.

## On this page

**Try first** · [Pixel art turns fuzzy](#item-305) — Integer scaling and pixel snapping

**If the problem persists** · [Tile edges fail to join](#item-303) — Autotiling / terrain sets

**Go deeper** · [Light a flat sprite](#item-306) — 2D normal mapping

[Sprites](#item-301) · [Tilemaps](#item-302) · [Autotiling / terrain sets](#item-303) · [Parallax scrolling](#item-304) · [Integer scaling and pixel snapping](#item-305) · [2D normal mapping](#item-306) · [2D shadow casting](#item-307) · [Palette swapping](#item-308) · [Signed distance field text (SDF / MSDF)](#item-311) · [Nine-slice scaling](#item-312)

<a name="item-301"></a>

## Sprites

**In short** — Use flat pictures for characters, scenery or effects. Swapping pictures creates animation.

[![Sprites. A, left — A plain box follows the ground as the level scrolls. B, right — The courier alternates two images along the same route.](../../comparisons/previews/301.png)](../../comparisons/301.gif)

<!-- capture 301 -->
**Gameplay** · [Watch the GIF](../../comparisons/301.gif)

| A · Collision placeholder | B · Two running poses |
| --- | --- |
| A plain box follows the ground as the level scrolls. | The courier alternates two images along the same route. |

Watch the boots spread apart and the scarf flick up between strides. The same movement and ground check drive both drawings.

`./capture --play 301` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-302"></a>

## Tilemaps

**In short** — Build a level from repeated picture tiles, like making a town from squares of road, grass and roof.

![Tilemaps. A, left — Each stamp specifies a tile and its coordinates. B, right — Each number in the grid selects a tile from the palette.](../../comparisons/302.png)

<!-- capture 302 -->
**Gameplay**

| A · Individually placed tiles | B · Tile index grid |
| --- | --- |
| Each stamp specifies a tile and its coordinates. | Each number in the grid selects a tile from the palette. |

Follow the row of sand tiles across both finished levels. This example draws the same map from two different data structures.

`./capture --play 302` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-303"></a>

## Autotiling / terrain sets

**In short** — Choose the right tile edges and corners automatically as you paint a river or path.

[![Autotiling / terrain sets. A, left — Every new square keeps all four borders. B, right — Neighboring path tiles drop their shared borders.](../../comparisons/previews/303.png)](../../comparisons/303.gif)

<!-- capture 303 -->
**Gameplay** · [Watch the GIF](../../comparisons/303.gif)

| A · Separate path tiles | B · Neighbor-aware borders |
| --- | --- |
| Every new square keeps all four borders. | Neighboring path tiles drop their shared borders. |

Watch the seams disappear as the brush turns right. This terrain rule checks the four sides of each tile and ignores diagonal neighbors.

`./capture --play 303` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-304"></a>

## Parallax scrolling

**In short** — Moves distant background layers more slowly than nearby ones to make a flat scene feel deep.

[![Parallax scrolling. A, left — The pine and the snowcap move left together. B, right — The pine sweeps past the slower snowcap.](../../comparisons/previews/304.png)](../../comparisons/304.gif)

<!-- capture 304 -->
**Gameplay** · [Watch the GIF](../../comparisons/304.gif)

| A · Trees and hills together | B · Slower distant hills |
| --- | --- |
| The pine and the snowcap move left together. | The pine sweeps past the slower snowcap. |

Follow the tall trunk as it crosses the mountain peak. The runner stays in the same place on screen while the scenery scrolls.

`./capture --play 304` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-305"></a>

## Integer scaling and pixel snapping

**In short** — Enlarge pixels by whole numbers and align art to the grid to prevent uneven pixel widths and crawling edges.

[![Integer scaling and pixel snapping. A, left — At 2.75× zoom the stripes differ in width and the moving boots slide between grid lines. B, right — At 2× zoom the stripes match and the moving boots step along the grid.](../../comparisons/previews/305.png)](../../comparisons/305.gif)

<!-- capture 305 -->
**Gameplay** · [Watch the GIF](../../comparisons/305.gif)

| A · Fractional zoom and motion | B · Whole zoom and snapped motion |
| --- | --- |
| At 2.75× zoom the stripes differ in width and the moving boots slide between grid lines. | At 2× zoom the stripes match and the moving boots step along the grid. |

Compare the mint and white stripes on the upper left boot and then follow the heel below. Godot resizes the top image with nearest sampling while the moving sprites below keep the same 3× zoom.

`./capture --play 305` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-306"></a>

## 2D normal mapping

**In short** — A normal map tells the game which way each part of a flat drawing faces. As a torch moves, the highlights make painted bumps look raised.

[![2D normal mapping. A, left — The torch lights a smooth patch of color. B, right — The studs and jewel catch light on different sides.](../../comparisons/previews/306.png)](../../comparisons/306.gif)

<!-- capture 306 -->
**Gameplay** · [Watch the GIF](../../comparisons/306.gif)

| A · Flat shield sprite | B · Shield with a normal map |
| --- | --- |
| The torch lights a smooth patch of color. | The studs and jewel catch light on different sides. |

Look for highlights changing sides on the gold studs as the torch passes. The small square shows the surface directions stored for each pixel of the same flat drawing.

`./capture --play 306` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-307"></a>

## 2D shadow casting

**In short** — Uses outlines of walls or sprites to block light, like a flashlight stopping at a corner.

[![2D shadow casting. A, left — The beam lights rings through the wall. B, right — The wall keeps rings in shadow.](../../comparisons/previews/307.png)](../../comparisons/307.gif)

<!-- capture 307 -->
**Gameplay** · [Watch the GIF](../../comparisons/307.gif)

| A · Light passes through the wall | B · Wall casts a shadow |
| --- | --- |
| The beam lights rings through the wall. | The wall keeps rings in shadow. |

Follow the edge of the shadow from the lower corner of the wall to the rings. A Godot 2D light checks the wall outline when casting its shadow.

`./capture --play 307` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-308"></a>

## Palette swapping

**In short** — Changes a small color table to turn the same sprite into different teams, outfits or seasons.

![Palette swapping. A, left — The helmet, trim and coat use the warm swatches. B, right — Three replacement colors give the same courier a cool outfit.](../../comparisons/308.png)

<!-- capture 308 -->
**Gameplay**

| A · Gold courier | B · Blue courier |
| --- | --- |
| The helmet, trim and coat use the warm swatches. | Three replacement colors give the same courier a cool outfit. |

Match each swatch to the portrait and check the unchanged eyes and outline. Both portraits use the same pixel pattern and nearest filtering.

`./capture --play 308` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-311"></a>

## Signed distance field text (SDF / MSDF)

**In short** — Stores distances from letter edges so words stay sharp at many sizes. Multiple channels help preserve corners.

![Signed distance field text (SDF / MSDF). A, left — The edges get blurry as the type grows. B, right — The edges stay crisp when enlarged.](../../comparisons/311.png)

<!-- capture 311 -->
**Gameplay**

| A · Enlarged bitmap letters | B · Signed distance field letters |
| --- | --- |
| The edges get blurry as the type grows. | The edges stay crisp when enlarged. |

Compare the curve of the O and the corner of the G at all three sizes. This example stores one distance per pixel so very tight corners can still round off.

`./capture --play 311` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-312"></a>

## Nine-slice scaling

**In short** — Stretches the middle and sides of a panel while keeping its corners the same shape.

[![Nine-slice scaling. A, left — The rounded corners and mint dots stretch sideways. B, right — The corners keep their shape as the middle widens.](../../comparisons/previews/312.png)](../../comparisons/312.gif)

<!-- capture 312 -->
**Gameplay** · [Watch the GIF](../../comparisons/312.gif)

| A · Stretched corners | B · Fixed corners |
| --- | --- |
| The rounded corners and mint dots stretch sideways. | The corners keep their shape as the middle widens. |

Follow the mint dot in the upper left as the panel opens. Each protected corner occupies thirty pixels on both edges.

`./capture --play 312` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[2D lighting](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) · [Pixel scaling](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) · [Nine-slice panels](https://docs.godotengine.org/en/stable/classes/class_ninepatchrect.html)

---

[2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [Choose a look for your game →](style.md)
