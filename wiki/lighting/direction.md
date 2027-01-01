[Home](../../README.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [How to read the pictures](../../READING.md)

# Draw attention to a character

**Try this.** Stand your character against a dark doorway. Add a rim light, then walk away and check whether its outline stays clear.

## On this page

**Try first** · [A character blends into the background](#item-31) — Rim Light

**If the problem persists** · [A face needs more shape](#item-30) — Three-Point Lighting

**Go deeper** · [Match a real fixture](#item-25) — IES Light Profiles

[Practical Lights](#item-28) · [Motivated Lighting](#item-29) · [Three-Point Lighting](#item-30) · [Rim Light](#item-31) · [Bounce Card / Fill Light](#item-32) · [Emissive Lighting](#item-27) · [Light Functions / Gobos / Cookies](#item-26) · [IES Light Profiles](#item-25) · [Light linking / lighting channels](#item-283)

<a name="item-28"></a>

## Practical Lights

**In short** — Put visible light sources in the scene, like a desk lamp beside a book.

![Practical Lights. A, left — A pool of light falls on an open book. B, right — A desk lamp shows where that light comes from.](../../comparisons/028.png)

<!-- capture 028 -->
**Gameplay**

| A · Hidden source | B · Visible desk lamp |
| --- | --- |
| A pool of light falls on an open book. | A desk lamp shows where that light comes from. |

Compare the pages beneath the bulb and check that the pool stays in place. Only the fixture meshes change and the lamp casts no direct shadows.

`./capture --play 28` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

**Related choices**

- [Motivated Lighting](../../wiki/lighting/direction.md#item-29) — Makes added light appear to come from something in the scene, like a desk lamp lighting the nearer cheek.
- [Three-Point Lighting](../../wiki/lighting/direction.md#item-30) — Uses a main light to show shape, a softer light to fill shadows and a light from behind to outline the subject.

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#practical-lights) · [↑ All options](#on-this-page)

<a name="item-29"></a>

## Motivated Lighting

**In short** — Makes added light appear to come from something in the scene, like a desk lamp lighting the nearer cheek.

[![Motivated Lighting. A, left — The courier’s bright cheek faces away from the desk lamp. B, right — The bright cheek faces the visible lamp.](../../comparisons/previews/029.png)](../../comparisons/029.gif)

<!-- capture 029 -->
**Gameplay** · [Watch the GIF](../../comparisons/029.gif)

| A · Key opposite the lamp | B · Key at the lamp |
| --- | --- |
| The courier’s bright cheek faces away from the desk lamp. | The bright cheek faces the visible lamp. |

Follow the warm edge of the helmet through the turn. Both views move the courier through the same turn under one fixed light.

`./capture --play 29` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#motivated-lighting) · [↑ All options](#on-this-page)

<a name="item-30"></a>

## Three-Point Lighting

**In short** — Uses a main light to show shape, a softer light to fill shadows and a light from behind to outline the subject.

[![Three-Point Lighting. A, left — One light shapes the left side of the face. B, right — Fill reveals the mask and a rim outlines the helmet.](../../comparisons/previews/030.png)](../../comparisons/030.gif)

<!-- capture 030 -->
**Gameplay** · [Watch the GIF](../../comparisons/030.gif)

| A · Key alone | B · Key, then fill, then rim |
| --- | --- |
| One light shapes the left side of the face. | Fill reveals the mask and a rim outlines the helmet. |

Watch for the second eye first and the bright edge above the shoulder next. The fill and rim each target the courier’s lighting layer.

`./capture --play 30` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#three-point-lighting) · [↑ All options](#on-this-page)

<a name="item-31"></a>

## Rim Light

**In short** — Draws a bright edge along a character so they stand out against the background.

![Rim Light. A, left — The dark coat blends into the wall. B, right — A thin light traces the helmet and shoulder.](../../comparisons/031.png)

<!-- capture 031 -->
**Gameplay**

| A · No rim light | B · Rim light |
| --- | --- |
| The dark coat blends into the wall. | A thin light traces the helmet and shoulder. |

Follow the courier’s right outline against the wall. A lighting mask keeps the rim light off the background.

`./capture --play 31` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#rim-light) · [↑ All options](#on-this-page)

<a name="item-32"></a>

## Bounce Card / Fill Light

**In short** — Brightens the dark side of a subject with a reflector or an extra light.

![Bounce Card / Fill Light. A, left — Only a sliver of the right eye catches the key light. B, right — A broad fill lights the eye and the mask around it.](../../comparisons/032.png)

<!-- capture 032 -->
**Gameplay**

| A · Key alone | B · Soft fill |
| --- | --- |
| Only a sliver of the right eye catches the key light. | A broad fill lights the eye and the mask around it. |

Compare the eye on the right and the curve of the mask below it. The weaker fill leaves some shadow on the face.

`./capture --play 32` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#bounce-card-fill-light) · [↑ All options](#on-this-page)

<a name="item-27"></a>

## Emissive Lighting

**In short** — Lets a glowing surface cast light onto nearby objects. A red panel can light the floor and tint a white ball.

![Emissive Lighting. A, left — The red panel looks bright by itself. B, right — The panel casts a red glow onto the floor and ball.](../../comparisons/027.png)

<!-- capture 027 -->
**Gameplay**

| A · Glowing panel | B · Glow lights nearby objects |
| --- | --- |
| The red panel looks bright by itself. | The panel casts a red glow onto the floor and ball. |

Compare the floor between the panel and the ball. Both panels emit equally and only the second scene computes the spill with SDFGI.

`./capture --play 27` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#emissive-lighting) · [↑ All options](#on-this-page)

<a name="item-26"></a>

## Light Functions / Gobos / Cookies

**In short** — Put a stencil in front of a light to project patterns like moving leaves or window blinds.

[![Light Functions / Gobos / Cookies. A, left — The beam sweeps across the wall in one solid patch. B, right — The projector cuts the moving beam into stripes.](../../comparisons/previews/026.png)](../../comparisons/026.gif)

<!-- capture 026 -->
**Gameplay** · [Watch the GIF](../../comparisons/026.gif)

| A · Plain spotlight | B · Moving window stencil |
| --- | --- |
| The beam sweeps across the wall in one solid patch. | The projector cuts the moving beam into stripes. |

Watch the dark slats slide across the middle of the wall. The spotlight uses a black and white projector texture.

`./capture --play 26` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#light-functions-gobos-cookies) · [↑ All options](#on-this-page)

<a name="item-25"></a>

## IES Light Profiles

**In short** — Reproduce a real fixture’s measured light pattern, including the shape it casts on a wall.

![IES Light Profiles. A, left — The lamp makes a round pool on a plain wall. B, right — The fixture sends light above and below a dark central band.](../../comparisons/025.png)

<!-- capture 025 -->
**Gameplay**

| A · Constant intensity | B · Measured light profile |
| --- | --- |
| The lamp makes a round pool on a plain wall. | The fixture sends light above and below a dark central band. |

Compare the two lobes of the side profile with the bright patches on the wall. The software interpolates measured candela samples from Precision Architectural Lighting’s Delgada report LTL 10333 and projects them from a point source.

`./capture --play 25` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/illumination.gd)
<!-- /capture -->

[Fixture measurements, LTL 10333, page 3](https://pal-lighting.com/files/Delgada/DCS02_4_OP_PBW_T5HO_LTL10333_PDF.pdf#page=3) · [WorkflowShelf example](https://workflowshelf.com/vocab/?domain=games#ies-light-profiles) · [↑ All options](#on-this-page)

<a name="item-283"></a>

## Light linking / lighting channels

**In short** — Let a lamp light selected objects, so one courier can keep a warm highlight while the other stays in shadow.

![Light linking / lighting channels. A, left — Both couriers receive the warm key light. B, right — The right courier loses only the key light.](../../comparisons/283.png)

<!-- capture 283 -->
**Gameplay**

| A · Lamp reaches both layers | B · Lamp reaches layer 1 |
| --- | --- |
| Both couriers receive the warm key light. | The right courier loses only the key light. |

Compare the helmets marked layer 1 and layer 2. The lamp’s mask includes or excludes the second courier’s mesh layer.

`./capture --play 283` · [How to replay](../../game/README.md#play-a-comparison) · [Scene code](../../game/room.gd)
<!-- /capture -->

[↑ All options](#on-this-page)

## Further reading

[Light and materials](https://google.github.io/filament/Filament.md.html) · [DDGI](https://research.nvidia.com/publication/2019-05_dynamic-diffuse-global-illumination-ray-traced-irradiance-fields) · [Lumen](https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-technical-details-in-unreal-engine) · [ReSTIR](https://developer.nvidia.com/blog/rendering-millions-of-dynamics-lights-in-realtime/) · [MegaLights](https://dev.epicgames.com/documentation/en-us/unreal-engine/megalights-in-unreal-engine) · [Light and color](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) · [SDFGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html) · [Soft shadows](https://developer.nvidia.com/gpugems/gpugems3/part-ii-light-and-shadows/chapter-8-summed-area-variance-shadow-maps)

---

[← Give a flat scene depth](lamps.md) · [Light and shadow](README.md) · [A–Z](../../INDEX.md) · [Brighten dark rooms naturally →](bounce.md)
