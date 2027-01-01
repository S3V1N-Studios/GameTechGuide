[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Fix see-through layers and fringes

**Try this.** Cross two sheets of colored glass and place a cutout fence behind them. Turn the camera to catch broken overlaps and dark borders.

## On this page

[Alpha testing / cutout](#item-264) · [Alpha blending](#item-265) · [Premultiplied alpha](#item-266) · [Weighted blended order-independent transparency (OIT)](#item-267) · [Depth peeling](#item-268) · [Alpha-to-Coverage](#item-205)

<a name="item-264"></a>

## Alpha testing / cutout

**In short** — Keeps or discards each spot based on opacity, making holes in a fence without modeling every wire.

![Alpha testing / cutout. Without — A solid rectangle. With — Holes in a cutout.](../../comparisons/264.png)

<!-- capture 264 -->
*Illustration* · [Play example 264](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-265"></a>

## Alpha blending

**In short** — Mixes see-through pixels with what’s behind them. Drawing overlapping glass in the wrong order can look strange.

![Alpha blending. Without — One surface hides another. With — See through the overlap.](../../comparisons/265.png)

<!-- capture 265 -->
*Illustration* · [Play example 265](../../game/README.md#play-a-comparison)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-266"></a>

## Premultiplied alpha

**In short** — Stores colors already scaled by opacity, which helps prevent dark borders around filtered sprites when blended correctly.

![Premultiplied alpha. Without — Dark fringe on the border. With — Color fades with opacity.](../../comparisons/266.png)

<!-- capture 266 -->
*Illustration* · [Contribute footage for 266](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-267"></a>

## Weighted blended order-independent transparency (OIT)

**In short** — Combines layers like smoke without sorting every piece. The overlap is approximate.

![Weighted blended order-independent transparency (OIT). Without — Overlap in drawing order. With — Blend layers by weight.](../../comparisons/267.png)

<!-- capture 267 -->
*Illustration* · [Contribute footage for 267](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-268"></a>

## Depth peeling

**In short** — Draws transparent surfaces one layer at a time for better ordering at the cost of extra drawing passes.

![Depth peeling. Without — Layer order unclear. With — Process one depth at a time.](../../comparisons/268.png)

<!-- capture 268 -->
*Illustration* · [Contribute footage for 268](../../game/README.md#import-matched-footage)
<!-- /capture -->

[↑ Top](#on-this-page)

<a name="item-205"></a>

## Alpha-to-Coverage

**In short** — Turns opacity into partial coverage of a pixel’s samples, helping thin leaves and fences look smoother with MSAA.

![Alpha-to-Coverage. Without — Ragged leaf edges. With — Partial coverage at the edges.](../../comparisons/205.png)

<!-- capture 205 -->
*Illustration* · [Play example 205](../../game/README.md#play-a-comparison)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#alpha-to-coverage) &nbsp; · &nbsp; [↑ Top](#on-this-page)

## Further reading

[Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/)

---

[← Add signs, tracks and painted details](markings.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md)
