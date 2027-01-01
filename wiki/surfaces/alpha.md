[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fix see-through layers and fringes

**Try this.** Cross two sheets of colored glass and place a cutout fence behind them. Turn the camera to catch broken overlaps and dark borders.

## On this page

**Try first** · [Cut holes in a leaf](#item-264) — Alpha testing / cutout

**If the problem persists** · [Stop dark fringes on soft edges](#item-266) — Premultiplied alpha

**Go deeper** · [Layer overlapping glass](#item-267) — Weighted blended order-independent transparency (OIT)

[Alpha testing / cutout](#item-264) · [Alpha blending](#item-265) · [Premultiplied alpha](#item-266) · [Weighted blended order-independent transparency (OIT)](#item-267) · [Depth peeling](#item-268) · [Alpha-to-Coverage](#item-205)

<a name="item-264"></a>

## Alpha testing / cutout

**In short** — Keeps or discards each spot based on opacity, making holes in a fence without modeling every wire.

![Alpha testing / cutout. A, left — The textured rectangle hides the courier and crate. B, right — The cutout drops pixels between the wires and reveals the scene behind them.](../../comparisons/264.png)

<!-- capture 264 -->
**Gameplay**

| A · Opaque fence texture | B · Alpha cutout |
| --- | --- |
| The textured rectangle hides the courier and crate. | The cutout drops pixels between the wires and reveals the scene behind them. |

Look through the diamond shaped openings for the yellow helmet. Both views use one flat mesh and the same texture with a cutout threshold of one half on the right.

`./capture --play 264` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-265"></a>

## Alpha blending

**In short** — Mixes see-through pixels with what’s behind them. Drawing overlapping glass in the wrong order can look strange.

![Alpha blending. A, left — The blue sphere hides the dark stripe on the window. B, right — The stripe shows through the blue surface with a lighter tint.](../../comparisons/265.png)

<!-- capture 265 -->
**Gameplay**

| A · Opaque blue sphere | B · Blended blue sphere |
| --- | --- |
| The blue sphere hides the dark stripe on the window. | The stripe shows through the blue surface with a lighter tint. |

Follow the stripe across the middle of the sphere and compare the alpha labels. The blend uses a constant opacity across the visible surface and leaves the window lines straight.

`./capture --play 265` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-266"></a>

## Premultiplied alpha

**In short** — Stores colors already scaled by opacity, which helps prevent dark borders around filtered sprites when blended correctly.

![Premultiplied alpha. A, left — The feathered star develops a dark rim. B, right — The star fades cleanly into both backgrounds.](../../comparisons/266.png)

<!-- capture 266 -->
**Gameplay**

| A · Opacity applied twice | B · Opacity applied once |
| --- | --- |
| The feathered star develops a dark rim. | The star fades cleanly into both backgrounds. |

Compare the soft tips of the star against the pale ground and then the dark ground. Both sides store color scaled by opacity and only the second blend accounts for that scaling.

`./capture --play 266` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-267"></a>

## Weighted blended order-independent transparency (OIT)

**In short** — Mixes the colors of overlapping transparent surfaces without sorting them first. Giving nearer panes more weight can approximate the view through layered glass.

[![Weighted blended order-independent transparency (OIT). A, left — The overlap flips color as the nearer center changes. B, right — Depth weights shift the tint gradually.](../../comparisons/previews/267.png)](../../comparisons/267.gif)

<!-- capture 267 -->
**Gameplay** · [Watch the GIF](../../comparisons/267.gif)

| A · Panes sorted by center | B · Weighted color blend |
| --- | --- |
| The overlap flips color as the nearer center changes. | Depth weights shift the tint gradually. |

Watch the center tint bar as the panes turn and compare the upper crop with the per-pixel sort below. The upper crop in B blends the same fragments in reverse order and still gives the same tint, but misses the sharp split at the crossing.

`./capture --play 267` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-268"></a>

## Depth peeling

**In short** — Draws transparent surfaces one layer at a time for better ordering at the cost of extra drawing passes.

![Depth peeling. A, left — The first shape covers parts of nearer shapes. B, right — Each pixel takes its nearest remaining piece in turn.](../../comparisons/268.png)

<!-- capture 268 -->
**Gameplay**

| A · Whole shapes in a fixed order | B · Three depth layers |
| --- | --- |
| The first shape covers parts of nearer shapes. | Each pixel takes its nearest remaining piece in turn. |

Compare the numbered pieces at right and follow the color change across the central overlap. This software renderer runs one depth pass per layer on the CPU and blends the extracted layers from back to front.

`./capture --play 268` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-205"></a>

## Alpha-to-Coverage

**In short** — Uses opacity to decide how many sample points inside each pixel a surface covers. This softens the edges of thin wires and leaves.

[![Alpha-to-Coverage. A, left — The moving fence switches whole pixels on and off. B, right — Partial coverage softens the moving wire edges.](../../comparisons/previews/205.png)](../../comparisons/205.gif)

<!-- capture 205 -->
**Gameplay** · [Watch the GIF](../../comparisons/205.gif)

| A · Hard cutout · 4× MSAA | B · Alpha to coverage · 4× MSAA |
| --- | --- |
| The moving fence switches whole pixels on and off. | Partial coverage softens the moving wire edges. |

Compare the steps along a diagonal wire in the enlarged square as the fence moves. The inset magnifies resolved pixels from a four sample viewport on both sides.

`./capture --play 205` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#alpha-to-coverage) · [↑ All options](#on-this-page)

## Further reading

[Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/)

---

[← Add signs, tracks and painted details](markings.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md)
