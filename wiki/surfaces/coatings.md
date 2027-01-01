[Home](../../README.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Make paint, cloth, skin and glass believable

**Try this.** Move a light behind each object. Watch the glow through skin, the shine across fabric and how much scenery shows through glass.

## On this page

**Try first** · [Car paint needs a top coat](#item-110) — Clear Coat

**If the problem persists** · [Brushed metal needs a long glint](#item-111) — Anisotropy

**Go deeper** · [Light should travel through skin](#item-114) — Subsurface Scattering (SSS)

[Clear Coat](#item-110) · [Anisotropy](#item-111) · [Sheen](#item-112) · [Thin-Film Iridescence](#item-113) · [Subsurface Scattering (SSS)](#item-114) · [Screen-Space Subsurface Scattering](#item-115) · [Translucency](#item-116) · [Transmission](#item-118)

<a name="item-110"></a>

## Clear Coat

**In short** — Adds a smooth transparent layer over a material, like lacquer over car paint.

[![Clear Coat. A, left — A broad reflection travels over the dark red fender. B, right — A narrow white streak moves inside the broader reflection.](../../comparisons/previews/110.png)](../../comparisons/110.gif)

<!-- capture 110 -->
**Gameplay** · [Watch the GIF](../../comparisons/110.gif)

| A · Enamel alone | B · Enamel and clear coat |
| --- | --- |
| A broad reflection travels over the dark red fender. | A narrow white streak moves inside the broader reflection. |

Look above the wheel as the light strip crosses the middle of the paint. The shader accounts for light crossing the coat in both directions and reflects part of it at the smooth outer surface.

`./capture --play 110` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

**Related choices**

- [Roughness Maps](../../wiki/surfaces/finish.md#item-99) — Mark which patches give a sharp reflection and which spread it out, like greasy fingerprints on glass.
- [Metallic / Roughness Workflow](../../wiki/surfaces/finish.md#item-95) — Describes a surface by how metallic and how rough it is. Metal can tint a reflection, and roughness spreads it out.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#clear-coat) · [↑ All options](#on-this-page)

<a name="item-111"></a>

## Anisotropy

**In short** — Stretches highlights along a preferred direction, like the shine on brushed metal or hair.

[![Anisotropy. A, left — The highlight stays round as the brush axis turns. B, right — The streak turns with the gold arrow.](../../comparisons/previews/111.png)](../../comparisons/111.gif)

<!-- capture 111 -->
**Gameplay** · [Watch the GIF](../../comparisons/111.gif)

| A · Round highlight | B · Directional highlight |
| --- | --- |
| The highlight stays round as the brush axis turns. | The streak turns with the gold arrow. |

Compare the width and direction of the highlight halfway through the turn. The shader gives tiny surface slopes different spreads along and across the brush axis.

`./capture --play 111` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#anisotropy) · [↑ All options](#on-this-page)

<a name="item-112"></a>

## Sheen

**In short** — Recreates the soft highlights you see when you look across the fine fibers of a fabric like velvet.

[![Sheen. A, left — The moving lamp lights the folds of dark red cloth. B, right — Soft pink highlights appear along the folds viewed at shallow angles.](../../comparisons/previews/112.png)](../../comparisons/112.gif)

<!-- capture 112 -->
**Gameplay** · [Watch the GIF](../../comparisons/112.gif)

| A · Diffuse velvet | B · Velvet with sheen |
| --- | --- |
| The moving lamp lights the folds of dark red cloth. | Soft pink highlights appear along the folds viewed at shallow angles. |

Follow a fold near the middle as the lamp crosses the cloth. The Charlie cloth distribution and Neubelt visibility term calculate sheen on the folds without drawing individual fibers.

`./capture --play 112` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#sheen) · [↑ All options](#on-this-page)

<a name="item-113"></a>

## Thin-Film Iridescence

**In short** — Makes a thin coating change color with the viewing angle, like a soap bubble.

[![Thin-Film Iridescence. A, left — The sphere keeps its neutral finish as the view turns. B, right — Soft colored bands shift over the sphere.](../../comparisons/previews/113.png)](../../comparisons/113.gif)

<!-- capture 113 -->
**Gameplay** · [Watch the GIF](../../comparisons/113.gif)

| A · Neutral coating | B · Thin-film color bands |
| --- | --- |
| The sphere keeps its neutral finish as the view turns. | Soft colored bands shift over the sphere. |

Look just inside the curved rim as the camera swings past. The shader uses a stylized interference pattern based on viewing angle and coating thickness.

`./capture --play 113` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/trace.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#thin-film-iridescence) · [↑ All options](#on-this-page)

<a name="item-114"></a>

## Subsurface Scattering (SSS)

**In short** — Lets light enter a material and come out nearby, giving skin or wax a soft glow.

[![Subsurface Scattering (SSS). A, left — Backlight shines through the thin parts of the wax with a hard boundary. B, right — Scattered light crosses the boundary and warms the thin tip more than the thick base.](../../comparisons/previews/114.png)](../../comparisons/114.gif)

<!-- capture 114 -->
**Gameplay** · [Watch the GIF](../../comparisons/114.gif)

| A · Direct light on red wax | B · Light spreads through wax |
| --- | --- |
| Backlight shines through the thin parts of the wax with a hard boundary. | Scattered light crosses the boundary and warms the thin tip more than the thick base. |

Watch the boundary travel across the top fold of the ear. The shader traces light from the back of the wax and allows one scattering event along each path.

`./capture --play 114` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

**Related choices**

- [Skin Shading](../../wiki/movement/personality.md#item-498) — Models how light reflects off skin and spreads beneath it. Thin areas like the edge of an ear can glow when lit from behind.
- [Screen-Space Subsurface Scattering](../../wiki/surfaces/coatings.md#item-115) — Blends light across nearby visible pixels to mimic the soft look of skin.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#subsurface-scattering-sss) · [↑ All options](#on-this-page)

<a name="item-115"></a>

## Screen-Space Subsurface Scattering

**In short** — Blends light across nearby visible pixels to mimic the soft look of skin.

[![Screen-Space Subsurface Scattering. A, left — The shadow crosses the fingers with a hard edge. B, right — A blur softens the shadow inside the hand and preserves its outline.](../../comparisons/previews/115.png)](../../comparisons/115.gif)

<!-- capture 115 -->
**Gameplay** · [Watch the GIF](../../comparisons/115.gif)

| A · Sharp shadow on skin | B · Masked screen blur |
| --- | --- |
| The shadow crosses the fingers with a hard edge. | A blur softens the shadow inside the hand and preserves its outline. |

Compare the moving shadow on the palm with the gaps between the fingers in the mask. Two screen passes spread red farther than blue and stop at the first gap in the skin mask.

`./capture --play 115` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#screen-space-subsurface-scattering) · [↑ All options](#on-this-page)

<a name="item-116"></a>

## Translucency

**In short** — Lets some light pass through while scattering it, like frosted glass.

[![Translucency. A, left — The lamp disappears behind the panel. B, right — A broad glow follows the hidden lamp without revealing its outline.](../../comparisons/previews/116.png)](../../comparisons/116.gif)

<!-- capture 116 -->
**Gameplay** · [Watch the GIF](../../comparisons/116.gif)

| A · Opaque panel | B · Frosted panel |
| --- | --- |
| The lamp disappears behind the panel. | A broad glow follows the hidden lamp without revealing its outline. |

Watch the bulb pass behind the left edge and follow the light toward the middle. The shader calculates how much light arrives from each part of the disk lamp and scatters it diffusely through a thin sheet.

`./capture --play 116` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#translucency) · [↑ All options](#on-this-page)

<a name="item-118"></a>

## Transmission

**In short** — Describes how much light passes through a material and which colors get through. A thicker piece of tinted glass can cast a dimmer patch of light.

[![Transmission. A, left — The samples block the moving beams and leave both white cards dim. B, right — Tinted spots reach the cards and the thicker sample transmits less light.](../../comparisons/previews/118.png)](../../comparisons/118.gif)

<!-- capture 118 -->
**Gameplay** · [Watch the GIF](../../comparisons/118.gif)

| A · Light blocked | B · Light transmitted |
| --- | --- |
| The samples block the moving beams and leave both white cards dim. | Tinted spots reach the cards and the thicker sample transmits less light. |

Compare the two moving spots on the white cards to the right of the samples. Both the beam and the white card use the Beer–Lambert law for straight paths through colored material.

`./capture --play 118` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/surfaces.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#transmission) · [↑ All options](#on-this-page)

## Further reading

[PBR basics](https://learnopengl.com/PBR/Theory) · [Detailed material models](https://google.github.io/filament/Filament.md.html)

---

[← Give flat stone a rough surface](depth.md) · [Materials and textures](README.md) · [A–Z](../../INDEX.md) · [Keep roads sharp and hide texture seams →](coverage.md)
