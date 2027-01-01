[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Add age, dirt and weather to surfaces

**Try this.** Pick a single cause of wear. Put scuffs where hands touch, dirt where water collects and snow where it can sit.

## On this page

**Try first** · [Edges look factory new](#item-130) — Wear & Tear / Edge Wear

**If the problem persists** · [Dirt misses the grooves](#item-132) — Grime / Dirt Masks

**Go deeper** · [Blend surfaces by height](#item-109) — Height-Based Blending

[Layered Materials](#item-106) · [Material Blending](#item-107) · [Vertex Color Blending](#item-108) · [Height-Based Blending](#item-109) · [Wear & Tear / Edge Wear](#item-130) · [Weathering](#item-131) · [Grime / Dirt Masks](#item-132) · [Curvature Maps](#item-133) · [Wetness / Rain Puddles](#item-134) · [Snow Accumulation](#item-135) · [Moss / Age Layers](#item-136)

<a name="item-106"></a>

## Layered Materials

**In short** — Stack materials like paint over metal so a scratch can expose what’s underneath.

![Layered Materials. A, left — Teal paint covers the whole plate. B, right — A jagged scratch reveals brushed metal under the paint.](../../comparisons/106.png)

<!-- capture 106 -->
**Gameplay**

| A · Unbroken enamel | B · Peeled enamel |
| --- | --- |
| Teal paint covers the whole plate. | A jagged scratch reveals brushed metal under the paint. |

Compare the highlight through the middle of the bolted panel. A cutout in the painted layer exposes a second surface with its own metallic response.

`./capture --play 106` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#layered-materials) · [↑ All options](#on-this-page)

<a name="item-107"></a>

## Material Blending

**In short** — Mixes two surfaces across a boundary so grass can gradually give way to bare soil.

![Material Blending. A, left — Dirt ends exactly where grass begins. B, right — A strip of mixed grass and soil softens the transition.](../../comparisons/107.png)

<!-- capture 107 -->
**Gameplay**

| A · Hard boundary | B · Gradual material blend |
| --- | --- |
| Dirt ends exactly where grass begins. | A strip of mixed grass and soil softens the transition. |

Compare the middle of the path with the unchanged material on each end. The shader mixes surface colors and adds no individual grass geometry.

`./capture --play 107` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#material-blending) · [↑ All options](#on-this-page)

<a name="item-108"></a>

## Vertex Color Blending

**In short** — Uses colors painted on points of a model to control a material blend. The game fills in the values between points to spread moss across stone.

[![Vertex Color Blending. A, left — Every corner contributes the same amount of moss. B, right — A stroke brightens selected red points and pulls moss across the stone.](../../comparisons/previews/108.png)](../../comparisons/108.gif)

<!-- capture 108 -->
**Gameplay** · [Watch the GIF](../../comparisons/108.gif)

| A · Equal vertex weights | B · Painted vertex weights |
| --- | --- |
| Every corner contributes the same amount of moss. | A stroke brightens selected red points and pulls moss across the stone. |

Follow the bright red points on the left and the green patch growing on the right. The mesh blends the corner values between vertices so a coarse grid limits brush detail.

`./capture --play 108` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#vertex-color-blending) · [↑ All options](#on-this-page)

<a name="item-109"></a>

## Height-Based Blending

**In short** — Uses surface height when mixing materials so sand settles into cracks before covering rocks.

![Height-Based Blending. A, left — The sand color coats the ridges and joints alike. B, right — The same amount of sand gathers between the stones.](../../comparisons/109.png)

<!-- capture 109 -->
**Gameplay**

| A · Even sand mix | B · Sand settles in low spots |
| --- | --- |
| The sand color coats the ridges and joints alike. | The same amount of sand gathers between the stones. |

Compare the centers of the stones with the narrow gaps around them. The two masks have the same average sand weight and use the same stone heights.

`./capture --play 109` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#height-based-blending) · [↑ All options](#on-this-page)

<a name="item-130"></a>

## Wear & Tear / Edge Wear

**In short** — Expose worn corners and scratches where an object gets handled or bumped.

![Wear & Tear / Edge Wear. A, left — The chest handle and raised corner guards keep their paint. B, right — Patches of warm primer show through where the chest gets handled.](../../comparisons/130.png)

<!-- capture 130 -->
**Gameplay**

| A · Clean paint | B · Worn grip and guards |
| --- | --- |
| The chest handle and raised corner guards keep their paint. | Patches of warm primer show through where the chest gets handled. |

Check the center of the grip and the two upper front corners. A mask selects exposed parts of the prop without simulating physical contact.

`./capture --play 130` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#wear-and-tear-edge-wear) · [↑ All options](#on-this-page)

<a name="item-131"></a>

## Weathering

**In short** — Adds changes from time and exposure, like rust below a bolt or fading on a sunny wall.

![Weathering. A, left — The wall below the bolt is clean. B, right — Orange stains start at the washer and trail downward.](../../comparisons/131.png)

<!-- capture 131 -->
**Gameplay**

| A · Clean wall | B · Rust runoff |
| --- | --- |
| The wall below the bolt is clean. | Orange stains start at the washer and trail downward. |

Follow the longest streak from the lower edge of the washer. The material draws a runoff pattern from the bolt position without simulating corrosion.

`./capture --play 131` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#weathering) · [↑ All options](#on-this-page)

<a name="item-132"></a>

## Grime / Dirt Masks

**In short** — Mark where dirt collects so the artist can vary the amount without repainting the object.

[![Grime / Dirt Masks. A, left — The slider darkens each tile evenly. B, right — The bright parts of the mask collect the most grime.](../../comparisons/previews/132.png)](../../comparisons/132.gif)

<!-- capture 132 -->
**Gameplay** · [Watch the GIF](../../comparisons/132.gif)

| A · Uniform dirt mask | B · Dirt along the joints |
| --- | --- |
| The slider darkens each tile evenly. | The bright parts of the mask collect the most grime. |

Compare the small mask with the joints as the grime slider rises. The slider scales a fixed mask so the artist can change the amount without repainting.

`./capture --play 132` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#grime-dirt-masks) · [↑ All options](#on-this-page)

<a name="item-133"></a>

## Curvature Maps

**In short** — Identify ridges and grooves so a tool can put chipped paint on edges and dirt in recesses.

![Curvature Maps. A, left — The single-color mask leaves the paint intact. B, right — Gold ridges lose paint and mint grooves collect dirt.](../../comparisons/133.png)

<!-- capture 133 -->
**Gameplay**

| A · Uniform paint mask | B · Wear follows the curves |
| --- | --- |
| The single-color mask leaves the paint intact. | Gold ridges lose paint and mint grooves collect dirt. |

Trace the wheel on the map at left and find its chipped edges and dark grooves on the hatch. The paint tool measures how the surface normals change across the hatch and uses the sign to separate ridges from grooves.

`./capture --play 133` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/texture.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#curvature-maps) · [↑ All options](#on-this-page)

<a name="item-134"></a>

## Wetness / Rain Puddles

**In short** — Darken soaked areas and add shiny pools in low spots when it rains.

[![Wetness / Rain Puddles. A, left — The dry paving shows rough stones and joints. B, right — Wet stone darkens around a bright window reflection in the low spots.](../../comparisons/previews/134.png)](../../comparisons/134.gif)

<!-- capture 134 -->
**Gameplay** · [Watch the GIF](../../comparisons/134.gif)

| A · Dry paving | B · Pooled rainwater |
| --- | --- |
| The dry paving shows rough stones and joints. | Wet stone darkens around a bright window reflection in the low spots. |

Follow the window bars as their reflection moves across the puddle. The shader intersects reflection rays with this one window and fills shallow hollows to a fixed level.

`./capture --play 134` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#wetness-rain-puddles) · [↑ All options](#on-this-page)

<a name="item-135"></a>

## Snow Accumulation

**In short** — Builds up snow where it can rest, like rooftops and branch tops.

![Snow Accumulation. A, left — The roof and chimney cap stay bare. B, right — Snow covers the sloped roof and cap while the upright walls stay clear.](../../comparisons/135.png)

<!-- capture 135 -->
**Gameplay**

| A · Bare roof | B · Snow on upward faces |
| --- | --- |
| The roof and chimney cap stay bare. | Snow covers the sloped roof and cap while the upright walls stay clear. |

Compare the roof slope with the vertical face of the chimney. The material checks which way a surface faces and does not simulate falling flakes.

`./capture --play 135` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#snow-accumulation) · [↑ All options](#on-this-page)

<a name="item-136"></a>

## Moss / Age Layers

**In short** — Add growth or discoloration where conditions suit it, like moss on damp shaded stone.

![Moss / Age Layers. A, left — Bare mortar shows across the wall. B, right — Moss follows the lower joints under the left ledge.](../../comparisons/136.png)

<!-- capture 136 -->
**Gameplay**

| A · Clean joints | B · Moss in damp joints |
| --- | --- |
| Bare mortar shows across the wall. | Moss follows the lower joints under the left ledge. |

Compare the sheltered lower left with the dry stones on the right. A painted dampness gradient and the joint pattern control the growth.

`./capture --play 136` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/stone.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#moss-age-layers) · [↑ All options](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html)

---

[← Keep roads sharp and hide texture seams](coverage.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Add signs, tracks and painted details →](markings.md)
