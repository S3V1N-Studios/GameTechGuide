[Home](../../README.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Give the scene a consistent mood

**Try this.** Place a white card in the scene before adjusting color. Try the look on a face, a sky and a dark doorway. Check that signs remain readable.

## On this page

**Try first** · [White surfaces look tinted](#item-463) — White Balance

**If the problem persists** · [Give a scene a mood](#item-442) — Color Grading

**Go deeper** · [Smooth bands in a gradient](#item-269) — Dithering for color banding

[White Balance](#item-463) · [Color Grading](#item-442) · [LUTs](#item-443) · [Dithering for color banding](#item-269) · [Vignette](#item-455) · [Film Grain](#item-456) · [Chromatic Aberration](#item-454) · [Sharpening](#item-458)

<a name="item-463"></a>

## White Balance

**In short** — Adjusts colors so a white object can still look white under a yellow lamp.

![White Balance. A, left — The warm harbor light tints a white card and the tower. B, right — Measured channel gains bring the card back to neutral and correct the whole image.](../../comparisons/463.png)

<!-- capture 463 -->
**Gameplay**

| A · White card under amber light | B · White balance from the card |
| --- | --- |
| The warm harbor light tints a white card and the tower. | Measured channel gains bring the card back to neutral and correct the whole image. |

Compare the white card and pale tower stripes, then check the RGB gains below. The game meters a patch of the lit card once and scales each color in linear light.

`./capture --play 463` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#white-balance) · [↑ All options](#on-this-page)

<a name="item-442"></a>

## Color Grading

**In short** — Adjusts the colors and contrast of a finished image, for example to give a daylight scene a warm evening look.

![Color Grading. A, left — The gray swatch stays neutral. B, right — The grade warms the harbor and the same gray swatch.](../../comparisons/442.png)

<!-- capture 442 -->
**Gameplay**

| A · Clear daylight | B · Warm evening |
| --- | --- |
| The gray swatch stays neutral. | The grade warms the harbor and the same gray swatch. |

Compare the reference patch and the tower’s pale bands. The color pass changes the image while lighting and geometry stay fixed.

`./capture --play 442` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#color-grading) · [↑ All options](#on-this-page)

<a name="item-443"></a>

## LUTs

**In short** — A lookup table stores the output color or brightness for each sampled input. The game looks up nearby entries to recolor each pixel.

![LUTs. A, left — The input and output swatches match. B, right — The stored ramp remaps the workshop colors.](../../comparisons/443.png)

<!-- capture 443 -->
**Gameplay**

| A · Original workshop colors | B · One-dimensional lookup table |
| --- | --- |
| The input and output swatches match. | The stored ramp remaps the workshop colors. |

Compare the three gray samples with the output swatches directly below them. The ramp maps each color channel independently and the swatches show neutral inputs.

`./capture --play 443` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#luts) · [↑ All options](#on-this-page)

<a name="item-269"></a>

## Dithering for color banding

**In short** — Adds a tiny pattern or noise to hide visible stripes in smooth skies and dark gradients.

![Dithering for color banding. A, left — The dusk sky changes color in broad steps. B, right — A fine pattern mixes neighboring colors near each step.](../../comparisons/269.png)

<!-- capture 269 -->
**Gameplay**

| A · Eight plain sky tones | B · Eight dithered sky tones |
| --- | --- |
| The dusk sky changes color in broad steps. | A fine pattern mixes neighboring colors near each step. |

Compare the sky above the trees, then look for the tiny dots in the enlarged strip. The still uses a repeating four-by-four pattern and only eight sky colors to make banding easy to see.

`./capture --play 269` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/screen.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-455"></a>

## Vignette

**In short** — Darkens the picture near the corners to draw attention inward.

![Vignette. A, left — The corners keep their original brightness. B, right — The edges darken around the centered courier.](../../comparisons/455.png)

<!-- capture 455 -->
**Gameplay**

| A · Even exposure | B · Vignette |
| --- | --- |
| The corners keep their original brightness. | The edges darken around the centered courier. |

Compare the corners and the unchanged white delivery label. The vignette runs before the HUD so it only darkens the world.

`./capture --play 455` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#vignette) · [↑ All options](#on-this-page)

<a name="item-456"></a>

## Film Grain

**In short** — Adds fine moving speckles for a film texture. It can make small details harder to read.

[![Film Grain. A, left — The dark panel stays uniform. B, right — Speckles change across the panel until the final hold.](../../comparisons/previews/456.png)](../../comparisons/456.gif)

<!-- capture 456 -->
**Gameplay** · [Watch the GIF](../../comparisons/456.gif)

| A · Clean shadow | B · Animated film grain |
| --- | --- |
| The dark panel stays uniform. | Speckles change across the panel until the final hold. |

Check the boxed shadow at original size and in the enlarged frozen patch. GIF compression can hide or exaggerate grain, especially in dark regions.

`./capture --play 456` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#film-grain) · [↑ All options](#on-this-page)

<a name="item-454"></a>

## Chromatic Aberration

**In short** — Separates colors slightly near edges to mimic the colored fringes of a real lens.

![Chromatic Aberration. A, left — Outer and central posts have clean edges. B, right — Color fringes appear along the outer post.](../../comparisons/454.png)

<!-- capture 454 -->
**Gameplay**

| A · Neutral edges | B · Chromatic aberration |
| --- | --- |
| Outer and central posts have clean edges. | Color fringes appear along the outer post. |

Compare the enlarged outer edge with the post at the center. This optional lens effect offsets red and blue more strongly away from the center.

`./capture --play 454` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#chromatic-aberration) · [↑ All options](#on-this-page)

<a name="item-458"></a>

## Sharpening

**In short** — Increases contrast around edges to make a soft image look crisper. Too much adds halos.

[![Sharpening. A, left — The roof edge stays slightly blurred. B, right — Sharpening increases local contrast and then produces a stronger halo.](../../comparisons/previews/458.png)](../../comparisons/458.gif)

<!-- capture 458 -->
**Gameplay** · [Watch the GIF](../../comparisons/458.gif)

| A · Soft source | B · Moderate then high sharpening |
| --- | --- |
| The roof edge stays slightly blurred. | Sharpening increases local contrast and then produces a stronger halo. |

Check the narrow roof edge in the enlarged view as the strength rises. An unsharp mask can create bright or dark rims around edges.

`./capture --play 458` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=film#sharpening) · [↑ All options](#on-this-page)

## Further reading

[Exposure, glow and tone mapping](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html) · [Textures and filters](https://learnopengl.com/Getting-started/Textures) · [Anisotropic filtering](https://learn.microsoft.com/en-us/windows/win32/direct3d9/anisotropic-texture-filtering) · [Transparent layers](https://jcgt.org/published/0002/02/09/)

---

[← See inside a dark room and out the window](brightness.md) · [Picture quality and camera](README.md) · [A–Z](../../INDEX.md) · [Control glow, focus and lens effects →](lens.md)
