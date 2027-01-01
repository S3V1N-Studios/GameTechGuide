[Home](../../README.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Choose a look for your game

**Try this.** Try the same shape with smooth shading, flat color bands and outlines. Shrink the view to phone size. Keep the style that reads best.

## On this page

**Try first** · [Turn smooth shading into bands](#item-469) — Cel Shading / Toon Shading

**If the problem persists** · [Add comic ink](#item-475) — Comic Ink & Crosshatching

**Go deeper** · [Find edges from the rendered image](#item-310) — Edge detection / Sobel filter

[Stylized PBR (Painterly Realism)](#item-468) · [Cel Shading / Toon Shading](#item-469) · [Low-Poly / Retro PS1 Aesthetic](#item-472) · [Pixel Art & HD-2D](#item-473) · [Voxel Art](#item-474) · [Comic Ink & Crosshatching](#item-475) · [Outline shaders / inverted hull](#item-309) · [Edge detection / Sobel filter](#item-310)

<a name="item-468"></a>

## Stylized PBR (Painterly Realism)

**In short** — Combines a painted look with surfaces that still respond to changing light, like a ceramic pot with a moving glint over its painted waves.

[![Stylized PBR (Painterly Realism). A, left — The light sweeps over plain blue ceramic. B, right — The same glint travels over painted waves.](../../comparisons/previews/468.png)](../../comparisons/468.gif)

<!-- capture 468 -->
**Gameplay** · [Watch the GIF](../../comparisons/468.gif)

| A · Plain ceramic glaze | B · Painted ceramic glaze |
| --- | --- |
| The light sweeps over plain blue ceramic. | The same glint travels over painted waves. |

Watch the moving highlight cross the gold suns on the belly of the pot. The two pots share the same shape and gloss while a generated brush pattern changes the surface color.

`./capture --play 468` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#stylized-pbr-painterly-realism) · [↑ All options](#on-this-page)

<a name="item-469"></a>

## Cel Shading / Toon Shading

**In short** — Turns gradual shading into a few crisp strips of light and shade for a cartoon look.

[![Cel Shading / Toon Shading. A, left — Light fades gradually across the red sphere. B, right — Two thresholds divide the light into three solid bands.](../../comparisons/previews/469.png)](../../comparisons/469.gif)

<!-- capture 469 -->
**Gameplay** · [Watch the GIF](../../comparisons/469.gif)

| A · Smooth shading | B · Three bands of shade |
| --- | --- |
| Light fades gradually across the red sphere. | Two thresholds divide the light into three solid bands. |

Follow the light across the sphere and compare the edges of the shaded regions. The same moving light direction drives both diffuse shading calculations.

`./capture --play 469` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#cel-shading-toon-shading) · [↑ All options](#on-this-page)

<a name="item-472"></a>

## Low-Poly / Retro PS1 Aesthetic

**In short** — Makes simple angular models and coarse textures part of a deliberate retro style.

![Low-Poly / Retro PS1 Aesthetic. A, left — Curved walls carry smooth painted stripes. B, right — Angular walls carry blocky stripes.](../../comparisons/472.png)

<!-- capture 472 -->
**Gameplay**

| A · Smooth lighthouse | B · Low-poly lighthouse |
| --- | --- |
| Curved walls carry smooth painted stripes. | Angular walls carry blocky stripes. |

Compare the roof silhouette and the jagged edges of the red paint. This retro recipe combines fewer sides with a 16 by 16 texture sampled without smoothing.

`./capture --play 472` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#low-poly-retro-ps1-aesthetic) · [↑ All options](#on-this-page)

<a name="item-473"></a>

## Pixel Art & HD-2D

**In short** — Pixel art uses deliberately placed blocks of color. HD-2D combines flat pixel characters with 3D scenery and lighting.

[![Pixel Art & HD-2D. A, left — The sign and trees slide at one speed. B, right — The sign passes faster than the trees and the courier casts a shadow.](../../comparisons/previews/473.png)](../../comparisons/473.gif)

<!-- capture 473 -->
**Gameplay** · [Watch the GIF](../../comparisons/473.gif)

| A · Flat pixel scene | B · Sprite in a lit 3D forest |
| --- | --- |
| The sign and trees slide at one speed. | The sign passes faster than the trees and the courier casts a shadow. |

Watch the courier pass behind the sign and check the ground under the boots. Godot uses the same pixel sprite with flat cutouts in A and a perspective camera and lit scenery in B.

`./capture --play 473` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/artlab.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#pixel-art-and-hd-2d) · [↑ All options](#on-this-page)

<a name="item-474"></a>

## Voxel Art

**In short** — Builds shapes from small blocks of volume, like constructing a world out of cubes.

![Voxel Art. A, left — A round wall supports a sloping red roof. B, right — Rows of cubes step inward toward the roof peak.](../../comparisons/474.png)

<!-- capture 474 -->
**Gameplay**

| A · Smooth tower | B · Tower built from cubes |
| --- | --- |
| A round wall supports a sloping red roof. | Rows of cubes step inward toward the roof peak. |

Trace the roof from the wide eaves up to the gold tip, then compare the arch over the door. The cube version samples the tower one layer at a time, so small curves turn into steps.

`./capture --play 474` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/garden.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#voxel-art) · [↑ All options](#on-this-page)

<a name="item-475"></a>

## Comic Ink & Crosshatching

**In short** — Uses outlines and crossing pen strokes to show shapes and shadows like a comic artist.

![Comic Ink & Crosshatching. A, left — The wall keeps its painted surface. B, right — Ink lines outline edges and crossing strokes deepen shadows.](../../comparisons/475.png)

<!-- capture 475 -->
**Gameplay**

| A · Colored harbor | B · Ink and crosshatching |
| --- | --- |
| The wall keeps its painted surface. | Ink lines outline edges and crossing strokes deepen shadows. |

Check the wall crop for individual strokes and the tower for simplified colors. The shader reduces colors to an ink palette and adds diagonal strokes according to brightness.

`./capture --play 475` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=story#comic-ink-and-crosshatching) · [↑ All options](#on-this-page)

<a name="item-309"></a>

## Outline shaders / inverted hull

**In short** — Draw a slightly expanded back-facing shell around a model to give it an ink border.

![Outline shaders / inverted hull. A, left — The gold rim blends into the panel. B, right — A dark contour separates helmet and wall.](../../comparisons/309.png)

<!-- capture 309 -->
**Gameplay**

| A · Plain helmet | B · Expanded outline shell |
| --- | --- |
| The gold rim blends into the panel. | A dark contour separates helmet and wall. |

Look along the brim at the arrow and follow the outline over the top of the helmet. A slightly larger copy of each helmet piece draws its back faces to form the border.

`./capture --play 309` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/optics.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

<a name="item-310"></a>

## Edge detection / Sobel filter

**In short** — Finds sudden changes in color, surface angle or depth to draw outlines, including some inside the silhouette.

![Edge detection / Sobel filter. A, left — The harbor keeps its original colors. B, right — Dark lines trace both silhouettes and internal changes in color.](../../comparisons/310.png)

<!-- capture 310 -->
**Gameplay**

| A · Plain harbor | B · Sobel outlines |
| --- | --- |
| The harbor keeps its original colors. | Dark lines trace both silhouettes and internal changes in color. |

Look around the tower and inside its painted bands and windows. A weighted three-by-three Sobel filter measures color gradients in the rendered image.

`./capture --play 310` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/lens.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[2D lighting](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) · [Pixel scaling](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) · [Nine-slice panels](https://docs.godotengine.org/en/stable/classes/class_ninepatchrect.html)

---

[← Keep pixel art crisp and build 2D levels](pixel.md) · [2D, art direction and effects](README.md) · [A–Z](../../INDEX.md) · [Improve the outlines of 3D models →](shape.md)
