[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Keep pixel art crisp and build 2D levels

**Try this.** Move the camera one pixel at a time. Check sprite edges, tile seams and text. Resize the window to see which details stretch.

## On this page

[Sprites](#item-301) · [Tilemaps](#item-302) · [Autotiling / terrain sets](#item-303) · [Parallax scrolling](#item-304) · [Integer scaling and pixel snapping](#item-305) · [2D normal mapping](#item-306) · [2D shadow casting](#item-307) · [Palette swapping](#item-308) · [Signed distance field text (SDF / MSDF)](#item-311) · [Nine-slice scaling](#item-312)

<a name="item-301"></a>

## Sprites

**In short** — Use flat pictures for characters, scenery or effects. Swapping pictures creates animation.

![Sprites screenshot. Without on the left, with on the right.](../../comparisons/301.png)

<!-- capture 301 -->
**Game capture** · [Replay 301](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Look at the courier, tiles and interface.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-302"></a>

## Tilemaps

**In short** — Build a level from repeated picture tiles, like making a town from squares of road, grass and roof.

![Tilemaps screenshot. Without on the left, with on the right.](../../comparisons/302.png)

<!-- capture 302 -->
**Game capture** · [Replay 302](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Look at the courier, tiles and interface.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-303"></a>

## Autotiling / terrain sets

**In short** — Choose the right tile edges and corners automatically as you paint a river or path.

![Autotiling / terrain sets screenshot. Without on the left, with on the right.](../../comparisons/303.png)

<!-- capture 303 -->
**Game capture** · [Replay 303](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Look at the courier, tiles and interface.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-304"></a>

## Parallax scrolling

**In short** — Moves distant background layers more slowly than nearby ones to make a flat scene feel deep.

![Parallax scrolling GIF. Without on the left, with on the right.](../../comparisons/304.gif)

<!-- capture 304 -->
**Game capture** · [Replay 304](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Follow the tiny boots and distant mountain edges during the run.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-305"></a>

## Integer scaling and pixel snapping

**In short** — Enlarge pixels by whole numbers and align art to the grid to prevent uneven pixel widths and crawling edges.

![Integer scaling and pixel snapping GIF. Without on the left, with on the right.](../../comparisons/305.gif)

<!-- capture 305 -->
**Game capture** · [Replay 305](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Follow the tiny boots and distant mountain edges during the run.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-306"></a>

## 2D normal mapping

**In short** — Gives a flat drawing directions for light to bounce from, so a torch reveals bumps as it passes.

![2D normal mapping. Without — Flat color on a sprite. With — Lighting suggests depth.](../../comparisons/306.png)

<!-- capture 306 -->
*Illustration* · [Contribute footage for 306](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-307"></a>

## 2D shadow casting

**In short** — Uses outlines of walls or sprites to block light, like a flashlight stopping at a corner.

![2D shadow casting. Without — No blocking outline. With — The shape casts a shadow.](../../comparisons/307.png)

<!-- capture 307 -->
*Illustration* · [Contribute footage for 307](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-308"></a>

## Palette swapping

**In short** — Changes a small color table to turn the same sprite into different teams, outfits or seasons.

![Palette swapping screenshot. Without on the left, with on the right.](../../comparisons/308.png)

<!-- capture 308 -->
**Game capture** · [Replay 308](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Look at the courier, tiles and interface.
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-311"></a>

## Signed distance field text (SDF / MSDF)

**In short** — Stores distances from letter edges so words stay sharp at many sizes. Multiple channels help preserve corners.

![Signed distance field text (SDF / MSDF). Without — Fuzzy enlarged letters. With — Smooth text at large sizes.](../../comparisons/311.png)

<!-- capture 311 -->
*Illustration* · [Contribute footage for 311](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-312"></a>

## Nine-slice scaling

**In short** — Stretches the middle and sides of a panel while keeping its corners the same shape.

![Nine-slice scaling screenshot. Without on the left, with on the right.](../../comparisons/312.png)

<!-- capture 312 -->
**Game capture** · [Replay 312](../../game/README.md#play-a-comparison) · [Scene code](../../game/pixels.gd)

Look at the courier, tiles and interface.
<!-- /capture -->

[↑ Top](#on-this-page)

## Further reading

[2D lighting](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) · [Pixel scaling](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) · [Nine-slice panels](https://docs.godotengine.org/en/stable/classes/class_ninepatchrect.html)

---

[2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [Choose a look for your game →](style.md)
